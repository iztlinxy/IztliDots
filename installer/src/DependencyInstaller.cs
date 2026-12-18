using System;
using System.Diagnostics;
using System.IO;
using System.Linq;
using System.Net;
using System.Text.RegularExpressions;
using System.Web.Script.Serialization;

internal static class DependencyInstaller
{
    const string YasbUrl = "https://github.com/amnweb/yasb/releases/download/dev/yasb-dev-x64.msi";
    const string GlazeUrl = "https://github.com/glzr-io/glazewm/releases/download/v3.10.1/standalone-glazewm-v3.10.1-x64.msi";
    const string GlazeHash = "ad4122dd4420690e502e7df3ce8d1e4772bf1246cc815db0dd2aaac0e4dc583f";

    sealed class Release
    {
        public string name { get; set; }
        public Asset[] assets { get; set; }
    }
    sealed class Asset
    {
        public string browser_download_url { get; set; }
        public string digest { get; set; }
    }

    internal static string YasbDigest(string json)
    {
        var release = new JavaScriptSerializer().Deserialize<Release>(json);
        var asset = (release.assets ?? new Asset[0]).SingleOrDefault(a => a.browser_download_url == YasbUrl);
        if (!Regex.IsMatch(release.name ?? "", @"^YASB 3\.") || asset == null ||
            !Regex.IsMatch(asset.digest ?? "", @"\Asha256:[a-fA-F0-9]{64}\z"))
            throw new InvalidDataException("GitHub does not provide a verifiable YASB 3 Dev x64 build.");
        return asset.digest.Substring(7);
    }

    internal static void Install(Dependency dependency, Action<string> report)
    {
        if (dependency.Find() != null) return;
        // The standalone GlazeWM MSI excludes Zebar.
        report("Downloading standalone " + dependency.Name + "…");
        string folder = Path.Combine(Path.GetTempPath(), "YACS-" + Guid.NewGuid().ToString("N"));
        Directory.CreateDirectory(folder);
        string msi = Path.Combine(folder, "dependency.msi");
        try
        {
            ServicePointManager.SecurityProtocol = SecurityProtocolType.Tls12;
            using (var client = new WebClient())
            {
                client.Headers[HttpRequestHeader.UserAgent] = "YACS-Setup/" + BuildInfo.Version;
                client.Encoding = System.Text.Encoding.UTF8;
                string digest = dependency == Dependency.Yasb
                    ? YasbDigest(client.DownloadString("https://api.github.com/repos/amnweb/yasb/releases/tags/dev"))
                    : GlazeHash;
                client.DownloadFile(dependency == Dependency.Yasb ? YasbUrl : GlazeUrl, msi);
                using (var file = File.OpenRead(msi))
                {
                    if (!Dependency.Hash(file).Equals(digest, StringComparison.OrdinalIgnoreCase))
                        throw new InvalidDataException("SHA-256 verification failed for " + dependency.Name + ".");
                    report("Complete the " + dependency.Name + " installer to continue.");
                    var options = new ProcessStartInfo(Path.Combine(Environment.SystemDirectory, "msiexec.exe"),
                        "/i \"" + msi + "\" /norestart") { UseShellExecute = false };
                    using (var process = Process.Start(options))
                    {
                        process.WaitForExit();
                        if (process.ExitCode == 3010) throw new IOException("Restart Windows and run YACS Setup again.");
                        if (process.ExitCode != 0) throw new IOException(dependency.Name + " installation failed. Exit code " + process.ExitCode + ".");
                    }
                }
            }
            if (dependency.Find() == null) throw new IOException(dependency.Name + " was not found after installation. Use the default install location.");
        }
        finally
        {
            if (File.Exists(msi)) File.Delete(msi);
            Directory.Delete(folder);
        }
    }
}
