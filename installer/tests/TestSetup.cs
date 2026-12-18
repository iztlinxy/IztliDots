using System;
using System.Diagnostics;
using System.Drawing;
using System.IO;
using System.Reflection;
using System.Runtime.InteropServices;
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
        if (args[0] == "--downloads")
        {
            foreach (var app in Dependency.All)
            {
                string path = Path.Combine(Path.GetTempPath(), Guid.NewGuid().ToString("N") + ".msi");
                try
                {
                    using (var file = app.Download(path))
                        Require(file.Length > 0, app.Name + " SHA-256, bytes " + file.Length);
                }
                finally { File.Delete(path); }
            }
            return;
        }
        string setup = args[0];
        string dir = Path.Combine(Path.GetDirectoryName(setup), "YACS prueba [á] " + Guid.NewGuid().ToString("N"));
        string root = Path.Combine(dir, "YACS");
        string menu = Path.Combine(dir, "Menu", "YACS.lnk");
        string startup = Path.Combine(dir, "Startup", "YACS.lnk");
        Directory.CreateDirectory(dir);
        Directory.CreateDirectory(Path.GetDirectoryName(startup));
        try
        {
            Setup.CheckSystem();
            string hash = new string('a', 64);
            string json = "{\"name\":\"YASB 3.0.0 Dev\",\"assets\":[{\"browser_download_url\":\"" +
                Dependency.YasbUrl + "\",\"digest\":\"sha256:" + hash + "\"}]}";
            Require(Dependency.YasbDigest(json) == hash, "YASB 3 Dev x64");
            Refuse(() => Dependency.YasbDigest(json.Replace("3.0.0", "2.0.0")), "Rechazar YASB 2");
            Refuse(() => Dependency.YasbDigest(json.Replace("x64", "aarch64")), "Rechazar arquitectura incorrecta");
            Refuse(() => Dependency.YasbDigest(json.Replace(hash, "000")), "Rechazar SHA inválido");
            using (var stored = Assembly.LoadFile(setup).GetManifestResourceStream("dots.zip"))
                Require(Dependency.Hash(stored) == BuildInfo.Hash, "ZIP del ejecutable");

            // A failed shortcut must not leave a partial installation.
            string blocked = Path.Combine(dir, "file");
            File.WriteAllText(blocked, "preserve");
            Refuse(() => Setup.InstallFiles(root, menu, Path.Combine(blocked, "YACS.lnk"), setup), "Fallo del segundo acceso directo");
            Require(!Directory.Exists(root) && !File.Exists(menu) && File.ReadAllText(blocked) == "preserve", "Reversión");

            Setup.InstallFiles(root, menu, startup, setup);
            Require(File.Exists(startup) && File.Exists(menu), "Accesos directos aislados");
            dynamic shell = Activator.CreateInstance(Type.GetTypeFromProgID("WScript.Shell"));
            dynamic link = shell.CreateShortcut(menu);
            Require(link.TargetPath == Path.Combine(root, "YACS.exe"), "Destino del acceso directo");
            Marshal.FinalReleaseComObject(link);
            Marshal.FinalReleaseComObject(shell);
            foreach (string item in new[] { "version.json", "YACS.exe", "LICENSE", 
                @"docs\licenses\GPL-3.0.txt", @"docs\licenses\notices.md", @"yasb\config.yaml", @"glazewm\config.yaml",
                @"yasb\services\Get-Hardware.ps1", @"yasb\settings\qmldir", @"yasb\modules\launcher\Actions.js", @"yasb\modules\dashboard\dashboard-cat.svg" })
                Require(File.Exists(Path.Combine(root, item)), item);
            Require(Directory.GetFiles(root, ".env*", SearchOption.AllDirectories).Length == 0, "Excluir archivos .env");
            var fonts = Directory.GetFiles(Path.Combine(root, @"yasb\fonts"), "*.ttf", SearchOption.AllDirectories);
            Require(fonts.Length == 4, "Cuatro fuentes locales para YACS");
            foreach (string font in fonts)
            {
                using (var reader = new BinaryReader(File.OpenRead(font)))
                    Require(reader.ReadUInt32() == 0x00000100, "TrueType " + Path.GetFileName(font));
            }
            foreach (string item in new[] { @"yasb\yasb.log", @"yasb\.qmlls.ini", @"yasb\.qmllint.ini",
                @"Scripts\maintenance", @"Scripts\Build-Installer.ps1", ".git", ".vscode", "installer",
                @"docs\previews", @"docs\releases", @"docs\en", @"docs\es", "tests", "dist" })
                Require(!File.Exists(Path.Combine(root, item)) && !Directory.Exists(Path.Combine(root, item)), "Excluir " + item);
            Refuse(() => Setup.InstallFiles(root, menu + ".lnk", null, setup), "No sobrescribir instalación");
            Refuse(() => Setup.CheckDestination(root + "2", menu, null), "No sobrescribir acceso directo");
            string original = Environment.GetEnvironmentVariable("YASB_CONFIG_HOME");
            var cmd = Setup.Command(root, @"C:\a\yasbc.exe", @"C:\b\glazewm.exe", false);
            Require(cmd.EnvironmentVariables["YASB_CONFIG_HOME"] == Path.Combine(root, "yasb") &&
                cmd.Arguments == "start --config \"" + Path.Combine(root, @"glazewm\config.yaml") + "\"" &&
                Environment.GetEnvironmentVariable("YASB_CONFIG_HOME") == original, "Rutas aisladas por proceso");

            Application.EnableVisualStyles();
            using (var window = new SetupWindow())
            {
                foreach (Control control in window.Controls)
                    if (control is TextBox) control.Text = @"C:\Users\Alex\AppData\Local\YACS";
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

