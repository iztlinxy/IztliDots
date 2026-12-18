using System;
using System.Diagnostics;
using System.IO;
using System.IO.Compression;
using System.Linq;
using System.Reflection;
using System.Runtime.InteropServices;
using System.Windows.Forms;
using Microsoft.Win32;

internal static class Setup
{
    internal const string LauncherName = "YACS.exe";
    internal static readonly string DefaultRoot = Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.LocalApplicationData), "YACS");
    internal static readonly string Shortcut = Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.Programs), "YACS.lnk");
    internal static readonly string Startup = Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.Startup), "YACS.lnk");

    [STAThread]
    static int Main(string[] args)
    {
        Application.EnableVisualStyles();
        Application.SetCompatibleTextRenderingDefault(false);
        bool preview = args.Length == 1 && args[0].Equals("-WhatIf", StringComparison.OrdinalIgnoreCase);
        try
        {
            if (preview)
            {
                var utf8 = new System.Text.UTF8Encoding(false);
                Console.SetOut(new StreamWriter(Console.OpenStandardOutput(), utf8) { AutoFlush = true });
                Console.SetError(new StreamWriter(Console.OpenStandardError(), utf8) { AutoFlush = true });
            }
            CheckSystem();
            if (preview)
            {
                using (Payload()) {}
                Console.WriteLine("YACS " + BuildInfo.Version + " | " + DefaultRoot);
                foreach (var dep in Dependency.All) Console.WriteLine(dep.Name + " | " + (dep.Find() ?? "Descargar"));
                CheckDestination(DefaultRoot, Shortcut, null);
                Console.WriteLine("Simulación completada sin cambios.");
            }
            else if (args.Length == 0 && Path.GetFileName(Application.ExecutablePath).Equals(LauncherName, StringComparison.OrdinalIgnoreCase))
                Launch(AppDomain.CurrentDomain.BaseDirectory);
            else if (args.Length == 0) Application.Run(new SetupWindow());
            else return 2;
            return 0;
        }
        catch (Exception ex)
        {
            if (preview) Console.Error.WriteLine(ex.Message);
            else MessageBox.Show(ex.Message, "YACS", MessageBoxButtons.OK, MessageBoxIcon.Warning);
            return 1;
        }
    }

    internal static void CheckSystem()
    {
        int build;
        string value = Registry.GetValue(@"HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows NT\CurrentVersion", "CurrentBuildNumber", "") as string;
        if (!int.TryParse(value, out build) || build < 22000 ||
            !String.Equals(Environment.GetEnvironmentVariable("PROCESSOR_ARCHITECTURE"), "AMD64", StringComparison.OrdinalIgnoreCase))
            throw new PlatformNotSupportedException("Esta edición de YACS requiere Windows 11 x64.");
    }

    internal static void CheckDestination(string root, string shortcut, string startup)
    {
        if (String.IsNullOrWhiteSpace(root) || root.Length < 4 || root[1] != ':' || root[2] != '\\' ||
            Path.GetFullPath(root).TrimEnd('\\') != root || root.Length > 160 || root.EndsWith(".") || root.EndsWith(" "))
            throw new IOException("Elige una carpeta local nueva con una ruta de hasta 160 caracteres.");
        foreach (var path in new[] { root, shortcut, startup })
            if (path != null && (File.Exists(path) || Directory.Exists(path)))
                throw new IOException("Ya existe " + path + ". YACS no reemplaza carpetas ni accesos directos.");
    }

    static Stream Payload()
    {
        var stream = Assembly.GetExecutingAssembly().GetManifestResourceStream("dots.zip");
        if (stream == null || Dependency.Hash(stream) != BuildInfo.Hash)
        {
            if (stream != null) stream.Dispose();
            throw new InvalidDataException("El paquete de YACS está incompleto o dañado.");
        }
        stream.Position = 0;
        return stream;
    }

    static void WriteShortcut(string path, string target)
    {
        Directory.CreateDirectory(Path.GetDirectoryName(path));
        var temp = Path.Combine(Path.GetDirectoryName(path), Guid.NewGuid().ToString("N") + ".lnk");
        dynamic shell = Activator.CreateInstance(Type.GetTypeFromProgID("WScript.Shell", true));
        try
        {
            dynamic link = shell.CreateShortcut(temp);
            try
            {
                link.TargetPath = target;
                link.WorkingDirectory = Path.GetDirectoryName(target);
                link.Description = "Abrir el escritorio YACS";
                link.Save();
            }
            finally { Marshal.FinalReleaseComObject(link); }
            File.Move(temp, path);
        }
        finally
        {
            Marshal.FinalReleaseComObject(shell);
            File.Delete(temp);
        }
    }

    // Publish only after checking and extracting the whole package to a sibling folder.
    internal static void InstallFiles(string root, string shortcut, string startup, string executable)
    {
        CheckDestination(root, shortcut, startup);
        string stage = Path.Combine(Path.GetDirectoryName(root), ".yacs-" + Guid.NewGuid().ToString("N"));
        bool moved = false, linked = false;
        try
        {
            using (var stream = Payload())
            using (var archive = new ZipArchive(stream, ZipArchiveMode.Read))
                archive.ExtractToDirectory(stage);
            foreach (string item in new[] { "version.json", @"yasb\config.yaml", @"glazewm\config.yaml", @"yasb\settings\Desktop.qml",
                @"yasb\settings\Typography.qml", @"yasb\settings\Symbols.qml", @"yasb\fonts\GoogleSansFlex\GoogleSansFlex.ttf",
                @"yasb\fonts\Rubik.ttf", @"yasb\fonts\CaskaydiaCoveNerdFont-Regular.ttf", @"yasb\fonts\MaterialSymbolsRounded.ttf" })
                if (!File.Exists(Path.Combine(stage, item))) throw new InvalidDataException("Falta " + item);
            File.Copy(executable, Path.Combine(stage, LauncherName));
            Directory.Move(stage, root);
            moved = true;
            WriteShortcut(shortcut, Path.Combine(root, LauncherName));
            linked = true;
            if (startup != null)
            {
                Directory.CreateDirectory(Path.GetDirectoryName(startup));
                File.Copy(shortcut, startup);
            }
        }
        catch
        {
            if (linked) File.Delete(shortcut);
            if (moved) Directory.Move(root, stage);
            throw;
        }
        finally
        {
            if (Directory.Exists(stage)) Directory.Delete(stage, true);
        }
    }

    internal static ProcessStartInfo Command(string root, string yasb, string glaze, bool bar)
    {
        string config = Path.Combine(root, @"glazewm\config.yaml");
        var cmd = new ProcessStartInfo(bar ? yasb : glaze, bar ? "start" : "start --config \"" + config + "\"")
        {
            UseShellExecute = false, CreateNoWindow = true, WorkingDirectory = root
        };
        cmd.EnvironmentVariables["YASB_CONFIG_HOME"] = Path.Combine(root, "yasb");
        cmd.EnvironmentVariables["GLAZEWM_CONFIG_PATH"] = config;
        cmd.EnvironmentVariables["PATH"] = Path.GetDirectoryName(glaze) + ";" + Path.GetDirectoryName(yasb) + ";" + cmd.EnvironmentVariables["PATH"];
        return cmd;
    }

    internal static void Launch(string root)
    {
        if (!File.Exists(Path.Combine(root, @"yasb\config.yaml")) || !File.Exists(Path.Combine(root, @"glazewm\config.yaml")))
            throw new IOException("No se encuentran los archivos de configuración de YACS.");
        var yasb = Dependency.Yasb.Find();
        var glaze = Dependency.Glaze.Find();
        if (yasb == null || glaze == null) throw new IOException("Se requieren YASB 3 y GlazeWM para iniciar YACS.");
        int session = Process.GetCurrentProcess().SessionId;
        if (new[] { "yasb", "glazewm" }.Any(name => Process.GetProcessesByName(name).Any(p => p.SessionId == session)))
            throw new InvalidOperationException("Cierra YASB y GlazeWM en tu sesión y vuelve a abrir YACS desde Inicio.");
        using (var bar = Process.Start(Command(root, yasb, glaze, true)))
        {
            if (bar.WaitForExit(2500) && bar.ExitCode != 0)
                throw new IOException("YASB no pudo iniciar. Consulta el registro con yasbc log.");
        }
        Process.Start(Command(root, yasb, glaze, false)).Dispose();
    }
}
