using System;
using System.Diagnostics;
using System.IO;
using System.Linq;
using System.Net;
using System.Security.Cryptography;
using System.Text.RegularExpressions;
using System.Web.Script.Serialization;

internal sealed class Dependency
{
    internal static readonly Dependency Yasb = new Dependency("YASB", @"YASB\yasbc.exe", new Version(3, 0, 0, 0));
    internal static readonly Dependency Glaze = new Dependency("GlazeWM", @"glzr.io\GlazeWM\cli\glazewm.exe", new Version(3, 10, 1, 0));
    internal static readonly Dependency[] All = { Yasb, Glaze };

    internal readonly string Name;
    readonly string relative;
    readonly Version minimum;

    Dependency(string name, string path, Version version)
    {
        Name = name;
        relative = path;
        minimum = version;
    }

    internal sealed class Detection
    {
        internal string Path;
        internal Version Version;
        internal bool Compatible;
    }

    internal Detection Detect()
    {
        var roots = new[] {
            Environment.GetFolderPath(Environment.SpecialFolder.ProgramFiles),
            Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.LocalApplicationData), "Programs")
        };
        var paths = roots.Select(p => Path.Combine(p, relative))
            .Concat((Environment.GetEnvironmentVariable("PATH") ?? "").Split(';')
                .Select(p => p.Trim(' ', '"')).Where(p => p.Length > 2 && p[1] == ':' && p[2] == '\\')
                .Select(p => Path.Combine(p, Path.GetFileName(relative))));
        foreach (var path in paths)
        {
            if (!File.Exists(path)) continue;
            var info = FileVersionInfo.GetVersionInfo(path);
            var version = new Version(info.FileMajorPart, info.FileMinorPart, info.FileBuildPart, info.FilePrivatePart);
            bool compatible = version.Major == minimum.Major && version >= minimum &&
                (this != Yasb || Directory.Exists(Path.Combine(Path.GetDirectoryName(path), @"core\qml\Yasb")));
            return new Detection { Path = path, Version = version, Compatible = compatible };
        }
        return null;
    }

    internal string Find()
    {
        var result = Detect();
        if (result == null) return null;
        if (!result.Compatible)
            throw new InvalidOperationException(Name + " incompatible en " + result.Path +
                ". Required: " + minimum.ToString(3) + " or later in the 3.x series.");
        return result.Path;
    }

    internal static string Hash(Stream input)
    {
        using (var sha = SHA256.Create())
            return BitConverter.ToString(sha.ComputeHash(input)).Replace("-", "");
    }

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

    internal void Install(Action<string> report)
    {
        if (Find() != null) return;
        if (this == Yasb)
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
                if (Find() == null) throw new IOException("YASB was not found after installation.");
                return;
            }
        }

        // GlazeWM's WinGet package is the universal bundle, which can install Zebar.
        // Use the official standalone MSI to exclude Zebar entirely.
        report("Downloading standalone " + Name + "…");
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
                string digest = this == Yasb
                    ? YasbDigest(client.DownloadString("https://api.github.com/repos/amnweb/yasb/releases/tags/dev"))
                    : GlazeHash;
                client.DownloadFile(this == Yasb ? YasbUrl : GlazeUrl, msi);
                using (var file = File.OpenRead(msi))
                {
                    if (!Hash(file).Equals(digest, StringComparison.OrdinalIgnoreCase))
                        throw new InvalidDataException("SHA-256 verification failed for " + Name + ".");
                    report("Complete the " + Name + " installer to continue.");
                    var options = new ProcessStartInfo(Path.Combine(Environment.SystemDirectory, "msiexec.exe"),
                        "/i \"" + msi + "\" /norestart") { UseShellExecute = false };
                    using (var process = Process.Start(options))
                    {
                        process.WaitForExit();
                        if (process.ExitCode == 3010) throw new IOException("Restart Windows and run YACS Setup again.");
                        if (process.ExitCode != 0) throw new IOException(Name + " installation failed. Exit code " + process.ExitCode + ".");
                    }
                }
            }
            if (Find() == null) throw new IOException(Name + " was not found after installation. Use the default install location.");
        }
        finally
        {
            if (File.Exists(msi)) File.Delete(msi);
            Directory.Delete(folder);
        }
    }
}
