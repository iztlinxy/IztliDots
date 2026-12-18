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
            throw new InvalidOperationException(Name + " is incompatible at " + result.Path +
                ". Required: " + minimum.ToString(3) + " or later in the 3.x series.");
        return result.Path;
    }

    internal static string Hash(Stream input)
    {
        using (var sha = SHA256.Create())
            return BitConverter.ToString(sha.ComputeHash(input)).Replace("-", "");
    }

}
