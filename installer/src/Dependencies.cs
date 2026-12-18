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
    internal static readonly Dependency Yasb = new Dependency("YASB 3 · Dev", @"YASB\yasbc.exe", new Version(3, 0, 0, 0));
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

    internal string Find()
    {
        var paths = new[] { Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.ProgramFiles), relative) }
            .Concat((Environment.GetEnvironmentVariable("PATH") ?? "").Split(';')
                .Select(p => p.Trim(' ', '"')).Where(p => p.Length > 2 && p[1] == ':' && p[2] == '\\')
                .Select(p => Path.Combine(p, Path.GetFileName(relative))));
        foreach (var path in paths)
        {
            if (!File.Exists(path)) continue;
            var info = FileVersionInfo.GetVersionInfo(path);
            var version = new Version(info.FileMajorPart, info.FileMinorPart, info.FileBuildPart, info.FilePrivatePart);
            if (version.Major != minimum.Major || version < minimum ||
                (this == Yasb && !Directory.Exists(Path.Combine(Path.GetDirectoryName(path), @"core\qml\Yasb"))))
                throw new InvalidOperationException(Name + " incompatible en " + path +
                    ". Revisa la versión instalada antes de continuar. Se requiere " + minimum.ToString(3) + " o superior de la rama 3.");
            return path;
        }
        return null;
    }

    internal static string Hash(Stream input)
    {
        using (var sha = SHA256.Create())
            return BitConverter.ToString(sha.ComputeHash(input)).Replace("-", "");
    }

    // GitHub replaces the dev release in place. Require a v3 title and an exact x64 asset.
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
    internal const string YasbUrl = "https://github.com/amnweb/yasb/releases/download/dev/yasb-dev-x64.msi";
    internal static string YasbDigest(string json)
    {
        var release = new JavaScriptSerializer().Deserialize<Release>(json);
        var asset = (release.assets ?? new Asset[0]).SingleOrDefault(a => a.browser_download_url == YasbUrl);
        if (!Regex.IsMatch(release.name ?? "", @"^YASB 3\.") || asset == null ||
            !Regex.IsMatch(asset.digest ?? "", @"\Asha256:[a-fA-F0-9]{64}\z"))
            throw new InvalidDataException("GitHub no ofrece una compilación verificable de YASB 3 Dev para x64.");
        return asset.digest.Substring(7);
    }

    internal FileStream Download(string msi)
    {
        ServicePointManager.SecurityProtocol = SecurityProtocolType.Tls12;
        using (var client = new WebClient())
        {
            client.Headers[HttpRequestHeader.UserAgent] = "YACS-Setup/" + BuildInfo.Version;
            client.Encoding = System.Text.Encoding.UTF8;
            string digest = this == Yasb
                ? YasbDigest(client.DownloadString("https://api.github.com/repos/amnweb/yasb/releases/tags/dev"))
                : "ad4122dd4420690e502e7df3ce8d1e4772bf1246cc815db0dd2aaac0e4dc583f";
            client.DownloadFile(this == Yasb ? YasbUrl :
                "https://github.com/glzr-io/glazewm/releases/download/v3.10.1/standalone-glazewm-v3.10.1-x64.msi", msi);
            var file = File.OpenRead(msi);
            try
            {
                if (!Hash(file).Equals(digest, StringComparison.OrdinalIgnoreCase))
                    throw new InvalidDataException("SHA-256 incorrecto para " + Name + ". Se canceló la instalación.");
                return file;
            }
            catch { file.Dispose(); throw; }
        }
    }

    internal void Install(Action<string> report)
    {
        if (Find() != null) return;
        report("Descargando " + Name + " desde GitHub…");
        string folder = Path.Combine(Path.GetTempPath(), "YACS-" + Guid.NewGuid().ToString("N"));
        Directory.CreateDirectory(folder);
        string msi = Path.Combine(folder, this == Yasb ? "yasb.msi" : "glazewm.msi");
        try
        {
            using (Download(msi))
            {
                report("Completa el asistente de " + Name + " para continuar.");
                var options = new ProcessStartInfo(Path.Combine(Environment.SystemDirectory, "msiexec.exe"),
                    "/i \"" + msi + "\" /norestart") { UseShellExecute = false };
                using (var process = Process.Start(options))
                {
                    process.WaitForExit();
                    if (process.ExitCode == 3010)
                        throw new InvalidOperationException("Reinicia Windows y vuelve a abrir el instalador de YACS.");
                    if (process.ExitCode != 0)
                        throw new InvalidOperationException(Name + " no se instaló. Código de Windows Installer " + process.ExitCode + ".");
                }
            }
            if (Find() == null) throw new FileNotFoundException("No se encontró " + Name + ". Usa la ruta predeterminada del instalador.");
        }
        finally
        {
            File.Delete(msi);
            Directory.Delete(folder);
        }
    }
}
