using System;
using System.Diagnostics;
using System.IO;
using System.Linq;
using System.Net;
using System.Text.RegularExpressions;
using System.Web.Script.Serialization;

internal static class DependencyInstaller
{
    const string YasbId = "AmN.yasb";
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

    static string WingetPath()
    {
        string path = Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.LocalApplicationData),
            @"Microsoft\WindowsApps\winget.exe");
        return File.Exists(path) ? path : null;
    }

    static string RunWinget(string path, string arguments, out int exitCode)
    {
        var start = new ProcessStartInfo(path, arguments) {
            UseShellExecute = false, CreateNoWindow = true,
            RedirectStandardOutput = true, RedirectStandardError = true
        };
        using (var process = Process.Start(start))
        {
            var errors = process.StandardError.ReadToEndAsync();
            string output = process.StandardOutput.ReadToEnd();
            process.WaitForExit();
            errors.Wait();
            exitCode = process.ExitCode;
            return output;
        }
    }

    // The WinGet YASB package may still be on version 2. Only install version 3.
    internal static string CompatibleWingetVersion(string output)
    {
        var match = Regex.Match(output ?? "", @"(?im)^\s*(?:Version|Versión)\s*:\s*(3\.\d+\.\d+(?:\.\d+)?)\s*$");
        return match.Success ? match.Groups[1].Value : null;
    }

    internal static void Install(Dependency dependency, Action<string> report)
    {
        if (dependency.Find() != null) return;
        if (dependency == Dependency.Yasb)
        {
            string winget = WingetPath();
            string version = null;
            if (winget != null)
            {
                try
                {
                    int code;
                    string output = RunWinget(winget, "show --id " + YasbId +
                        " --exact --source winget --accept-source-agreements --disable-interactivity", out code);
                    if (code == 0) version = CompatibleWingetVersion(output);
                }
                catch (System.ComponentModel.Win32Exception) { }
            }
            if (version != null)
            {
                report("Installing YASB through WinGet…");
                int code;
                RunWinget(winget, "install --id " + YasbId + " --exact --source winget --version " + version +
                    " --accept-source-agreements --accept-package-agreements --disable-interactivity", out code);
                if (code != 0) throw new IOException("WinGet could not install YASB. Exit code " + code + ".");
                if (dependency.Find() == null) throw new IOException("YASB was not found after installation.");
                return;
            }
        }

        // GlazeWM's WinGet package is the universal bundle, which can install Zebar.
        // Use the official standalone MSI to exclude Zebar entirely.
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
