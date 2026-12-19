using System;
using System.Diagnostics;
using System.Drawing;
using System.IO;
using System.Linq;
using System.Reflection;
using System.Windows.Forms;

internal static class TestSetup
{
    static void Require(bool ok, string test)
    {
        if (!ok) throw new Exception(test);
        Console.WriteLine("OK  " + test);
    }

    static void Refuse(Action work, string name)
    {
        try { work(); }
        catch (IOException) { Require(true, name); return; }
        catch (InvalidDataException) { Require(true, name); return; }
        throw new Exception(name);
    }

    static void Render(Control parent, Bitmap image, Point offset)
    {
        foreach (Control child in parent.Controls)
        {
            if (child is ProgressBar) continue;
            var bounds = child.Bounds;
            bounds.Offset(offset);
            child.DrawToBitmap(image, bounds);
            Render(child, image, bounds.Location);
        }
    }

    [STAThread]
    static void Main(string[] args)
    {
        string setup = args[0];
        string dir = Path.Combine(Path.GetDirectoryName(setup), "YACS prueba [á] " + Guid.NewGuid().ToString("N"));
        string root = Path.Combine(dir, "YACS");
        Directory.CreateDirectory(dir);
        try
        {
            Require(Setup.SupportsSystem(22000, "Client", true, true, "AMD64"), "Accept Windows 11 x64");
            Require(!Setup.SupportsSystem(20348, "Server", true, true, "AMD64"), "Reject Windows Server");
            Require(!Setup.SupportsSystem(19045, "Client", true, true, "AMD64"), "Reject Windows 10");
            Require(!Setup.SupportsSystem(26100, "Client", true, true, "ARM64"), "Reject ARM64");
            using (var current = Process.GetCurrentProcess())
            {
                Require(Launcher.RunningInSession(current.ProcessName, current.SessionId), "Detect a running process in this session");
                Require(!Launcher.RunningInSession(current.ProcessName, -1), "Ignore processes outside the session");
            }
            string digest = new string('a', 64);
            string release = "{\"name\":\"YASB 3.0.0 Dev\",\"assets\":[{\"browser_download_url\":\"https://github.com/amnweb/yasb/releases/download/dev/yasb-dev-x64.msi\",\"digest\":\"sha256:" + digest + "\"}]}";
            Require(DependencyInstaller.YasbDigest(release) == digest, "Verify YASB release digest");
            Refuse(() => DependencyInstaller.YasbDigest(release.Replace("3.0.0", "2.0.0")), "Reject incompatible YASB release");
            Refuse(() => DependencyInstaller.YasbDigest(release.Replace(digest, "invalid")), "Reject invalid YASB digest");
            Require(Setup.DefaultRoot == Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.UserProfile), ".config", "YACS"),
                "Default path in the user .config folder");
            foreach (var dependency in Dependency.All)
            {
                var found = dependency.Detect();
                Require(found == null || (File.Exists(found.Path) && found.Version != null), "Detection " + dependency.Name);
            }
            Require(!String.IsNullOrEmpty(Setup.PreviousInstallations()), "Previous YACS detection");
            Setup.CheckPackageAndSpace(root);
            Require(!Directory.GetFiles(dir, ".yacs-check-*", SearchOption.AllDirectories).Any(), "Permissions without leftover files");
            using (var stored = Assembly.LoadFile(setup).GetManifestResourceStream("dots.zip"))
                Require(Dependency.Hash(stored) == BuildInfo.Hash, "Executable ZIP");

            string existing = Path.Combine(dir, "existing");
            Directory.CreateDirectory(existing);
            string marker = Path.Combine(existing, "marker");
            File.WriteAllText(marker, "preserve");
            Refuse(() => Setup.InstallFiles(existing, setup), "Reject an existing destination");
            Require(File.ReadAllText(marker) == "preserve", "Preserve existing files");
            Setup.InstallFiles(root, setup);
            Require(!Directory.GetFiles(dir, "*.lnk", SearchOption.AllDirectories).Any(), "No shortcuts created");
            foreach (string item in new[] { "version.json", "YACS.exe", "LICENSE", 
                @"docs\licenses\GPL-3.0.txt", @"docs\licenses\notices.md", @"yasb\config.yaml", @"glazewm\config.yaml",
                @"yasb\services\Get-Hardware.ps1", @"yasb\services\Get-YacsReleases.ps1", @"yasb\settings\qmldir",
                @"yasb\modules\launcher\Actions.js", @"yasb\modules\dashboard\dashboard-cat.svg" })
                Require(File.Exists(Path.Combine(root, item)), item);
            Require(Directory.GetFiles(root, ".env*", SearchOption.AllDirectories).Length == 0, "Exclude .env files");
            var fonts = Directory.GetFiles(Path.Combine(root, @"yasb\fonts"), "*.ttf", SearchOption.AllDirectories);
            Require(fonts.Length == 4, "Four local YACS fonts");
            foreach (string font in fonts)
            {
                using (var reader = new BinaryReader(File.OpenRead(font)))
                    Require(reader.ReadUInt32() == 0x00000100, "TrueType " + Path.GetFileName(font));
            }
            foreach (string item in new[] { @"yasb\yasb.log", @"yasb\.qmlls.ini", @"yasb\.qmllint.ini",
                @"Scripts\maintenance", @"Scripts\Build-Installer.ps1", ".git", ".vscode", "installer",
                @"docs\previews", @"docs\releases", @"docs\en", @"docs\es", "tests", "dist" })
                Require(!File.Exists(Path.Combine(root, item)) && !Directory.Exists(Path.Combine(root, item)), "Exclude " + item);
            Refuse(() => Setup.InstallFiles(root, setup), "Do not overwrite installation");
            File.WriteAllText(Path.Combine(root, "version.json"), "{\"name\":\"YACS\",\"version\":\"0.0.1\"}");
            string config = Path.Combine(root, @"yasb\config.yaml");
            File.WriteAllText(config, "local customization");
            File.WriteAllText(Path.Combine(root, "personal.txt"), "personal");
            Require(Deployment.CanUpdate(root), "Recognize an older managed installation");
            using (var locked = File.Open(config, FileMode.Open, FileAccess.ReadWrite, FileShare.None))
                Refuse(() => Deployment.Update(root, setup), "Reject an update with locked files");
            Require(File.ReadAllText(config) == "local customization" &&
                !Directory.GetDirectories(dir, "YACS.update-*").Any(), "Clean up failed update without changing the installation");
            string backup = Deployment.Update(root, setup);
            Require(Directory.Exists(backup) && File.ReadAllText(config) == "local customization" &&
                File.ReadAllText(Path.Combine(root, "personal.txt")) == "personal", "Preserve local changes and backup");
            Require(!Deployment.CanUpdate(root), "Reject same-version updates");
            Require(!Deployment.CanRemove(existing), "Reject unmanaged folders");
            int preserved = Deployment.Remove(root);
            Require(preserved == 2 && File.ReadAllText(config) == "local customization" &&
                File.ReadAllText(Path.Combine(root, "personal.txt")) == "personal" &&
                !File.Exists(Path.Combine(root, "YACS.exe")) && Directory.Exists(backup),
                "Uninstall preserves modified files and backups");
            string original = Environment.GetEnvironmentVariable("YASB_CONFIG_HOME");
            var cmd = Launcher.Command(root, @"C:\a\yasbc.exe", @"C:\b\glazewm.exe", false);
            Require(cmd.EnvironmentVariables["YASB_CONFIG_HOME"] == Path.Combine(root, "yasb") &&
                cmd.Arguments == "start --config \"" + Path.Combine(root, @"glazewm\config.yaml") + "\"" &&
                Environment.GetEnvironmentVariable("YASB_CONFIG_HOME") == original, "Process-local paths");

            Application.EnableVisualStyles();
            using (var window = new SetupWindow())
            {
                foreach (Control control in window.Controls)
                    if (control is TextBox) control.Text = @"C:\Users\Alex\.config\YACS";
                window.PerformAutoScale();
                window.PerformLayout();
                using (var image = new Bitmap(window.ClientSize.Width, window.ClientSize.Height))
                {
                    using (var g = Graphics.FromImage(image)) g.Clear(window.BackColor);
                    Render(window, image, Point.Empty);
                    image.Save(Path.Combine(Path.GetDirectoryName(setup), "preview.png"));
                }
            }
        }
        finally { Directory.Delete(dir, true); }
    }
}

