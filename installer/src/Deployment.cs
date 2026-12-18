using System;
using System.Collections.Generic;
using System.IO;
using System.Linq;
using System.Web.Script.Serialization;

internal static class Deployment
{
    const string Inventory = ".yacs-files";
    const string Header = "YACS-MANIFEST-1";

    static IEnumerable<string> Files(string root)
    {
        if ((File.GetAttributes(root) & FileAttributes.ReparsePoint) != 0)
            throw new IOException("Linked installation folders cannot be managed: " + root);
        foreach (string entry in Directory.GetFileSystemEntries(root))
        {
            var attributes = File.GetAttributes(entry);
            if ((attributes & FileAttributes.ReparsePoint) != 0)
                throw new IOException("Linked files cannot be managed: " + entry);
            if ((attributes & FileAttributes.Directory) != 0)
            {
                foreach (string child in Files(entry)) yield return child;
            }
            else yield return entry;
        }
    }

    static string Hash(string file)
    {
        using (var stream = File.OpenRead(file)) return Dependency.Hash(stream);
    }

    internal static void Record(string root)
    {
        var lines = new List<string> { Header };
        foreach (string file in Files(root))
        {
            string relative = file.Substring(root.Length + 1);
            if (relative.Equals(Inventory, StringComparison.OrdinalIgnoreCase)) continue;
            lines.Add(Hash(file) + " " + relative);
        }
        File.WriteAllLines(Path.Combine(root, Inventory), lines);
    }

    static Dictionary<string, string> ReadInventory(string root)
    {
        string path = Path.Combine(root, Inventory);
        if (!File.Exists(path)) throw new IOException("This installation has no YACS file inventory. Install into a new folder.");
        string[] lines = File.ReadAllLines(path);
        if (lines.Length == 0 || lines[0] != Header) throw new IOException("Invalid YACS file inventory.");
        var result = new Dictionary<string, string>(StringComparer.OrdinalIgnoreCase);
        foreach (string line in lines.Skip(1))
        {
            if (line.Length < 66 || line[64] != ' ' || !line.Take(64).All(c => Uri.IsHexDigit(c)))
                throw new IOException("Invalid YACS file inventory.");
            string relative = line.Substring(65);
            if (Path.IsPathRooted(relative) || relative.Split('\\', '/').Any(p => p == ".." || p == "." || p.Length == 0) ||
                relative.Contains(":") || result.ContainsKey(relative))
                throw new IOException("Invalid YACS file inventory path.");
            result.Add(relative, line.Substring(0, 64));
        }
        if (!result.ContainsKey("version.json") || !result.ContainsKey(Setup.LauncherName))
            throw new IOException("Incomplete YACS file inventory.");
        return result;
    }

    static string VersionAt(string root)
    {
        var manifest = new JavaScriptSerializer().Deserialize<Dictionary<string, object>>(
            File.ReadAllText(Path.Combine(root, "version.json")));
        if (!manifest.ContainsKey("name") || (string)manifest["name"] != "YACS" || !manifest.ContainsKey("version"))
            throw new IOException("This folder is not a recognized YACS installation.");
        return (string)manifest["version"];
    }

    static Version NumericVersion(string version, out int prerelease)
    {
        var match = System.Text.RegularExpressions.Regex.Match(version ?? "", @"\A(\d+\.\d+\.\d+)(?:-beta\.([1-9]\d*))?\z");
        int beta;
        Version parsed;
        if (!match.Success || !Version.TryParse(match.Groups[1].Value, out parsed) ||
            (match.Groups[2].Success && !Int32.TryParse(match.Groups[2].Value, out beta)))
            throw new IOException("Invalid YACS version.");
        prerelease = match.Groups[2].Success ? Int32.Parse(match.Groups[2].Value) : Int32.MaxValue;
        return parsed;
    }

    internal static bool CanUpdate(string root)
    {
        if (!File.Exists(Path.Combine(root, Inventory))) return false;
        ReadInventory(root);
        int oldBeta, newBeta;
        int comparison = NumericVersion(VersionAt(root), out oldBeta).CompareTo(NumericVersion(BuildInfo.Version, out newBeta));
        return comparison < 0 || (comparison == 0 && oldBeta < newBeta);
    }

    internal static bool CanRemove(string root)
    {
        Setup.CheckPath(root);
        if (!Directory.Exists(root) || !File.Exists(Path.Combine(root, Inventory))) return false;
        ReadInventory(root);
        VersionAt(root);
        return true;
    }

    internal static int Remove(string root)
    {
        if (!CanRemove(root)) throw new IOException("This folder is not a managed YACS installation.");
        string running = System.Windows.Forms.Application.ExecutablePath;
        if (running.StartsWith(root + Path.DirectorySeparatorChar, StringComparison.OrdinalIgnoreCase))
            throw new IOException("Run YACS Setup from outside the installation folder to uninstall.");
        var baseline = ReadInventory(root);
        var files = Files(root).ToArray();
        var removable = new List<string>();
        int preserved = 0;
        foreach (string file in files)
        {
            string relative = file.Substring(root.Length + 1);
            if (relative.Equals(Inventory, StringComparison.OrdinalIgnoreCase)) continue;
            string hash;
            if (baseline.TryGetValue(relative, out hash) && Hash(file).Equals(hash, StringComparison.OrdinalIgnoreCase))
                removable.Add(file);
            else preserved++;
        }
        // Check locks before deleting any managed files.
        foreach (string file in removable)
            using (File.Open(file, FileMode.Open, FileAccess.Read, FileShare.None)) { }
        foreach (string file in removable.OrderBy(f => f.EndsWith("version.json", StringComparison.OrdinalIgnoreCase) ? 1 : 0))
            File.Delete(file);
        File.Delete(Path.Combine(root, Inventory));
        foreach (string directory in Directory.GetDirectories(root, "*", SearchOption.AllDirectories).OrderByDescending(d => d.Length))
            if (!Directory.EnumerateFileSystemEntries(directory).Any()) Directory.Delete(directory);
        if (!Directory.EnumerateFileSystemEntries(root).Any()) Directory.Delete(root);
        return preserved;
    }

    internal static string Update(string root, string executable)
    {
        if (!CanUpdate(root)) throw new IOException("This installation cannot be updated with this version.");
        var baseline = ReadInventory(root);
        var oldFiles = Files(root).ToArray();
        string suffix = Guid.NewGuid().ToString("N");
        string stage = root + ".update-" + suffix;
        string backup = root + ".backup-" + suffix;
        try
        {
            Setup.InstallFiles(stage, executable);
            foreach (string file in oldFiles)
            {
                string relative = file.Substring(root.Length + 1);
                if (relative.Equals(Inventory, StringComparison.OrdinalIgnoreCase) ||
                    relative.Equals("version.json", StringComparison.OrdinalIgnoreCase) ||
                    relative.Equals(Setup.LauncherName, StringComparison.OrdinalIgnoreCase)) continue;
                string originalHash;
                if (baseline.TryGetValue(relative, out originalHash) && Hash(file).Equals(originalHash, StringComparison.OrdinalIgnoreCase))
                    continue;
                string destination = Path.Combine(stage, relative);
                Directory.CreateDirectory(Path.GetDirectoryName(destination));
                File.Copy(file, destination, true);
            }
            Directory.Move(root, backup);
            try { Directory.Move(stage, root); }
            catch
            {
                Directory.Move(backup, root);
                throw;
            }
            return backup;
        }
        finally
        {
            if (Directory.Exists(stage)) Directory.Delete(stage, true);
        }
    }
}
