using System;
using System.Diagnostics;
using System.IO;
using System.Linq;
using System.Threading;

internal static class Launcher
{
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

    internal static bool RunningInSession(string name, int session)
    {
        var processes = Process.GetProcessesByName(name);
        try
        {
            return processes.Any(p => {
                try { return p.SessionId == session && !p.HasExited; }
                catch (InvalidOperationException) { return false; }
            });
        }
        finally { foreach (var process in processes) process.Dispose(); }
    }

    static void StartAndVerify(ProcessStartInfo command, string processName, int session)
    {
        using (var starter = Process.Start(command))
        {
            var timer = Stopwatch.StartNew();
            long stableSince = -1;
            while (timer.ElapsedMilliseconds < 15000)
            {
                if (starter.HasExited && starter.ExitCode != 0)
                    throw new IOException(processName + " failed to start. Exit code " + starter.ExitCode + ".");
                if (RunningInSession(processName, session))
                {
                    if (stableSince < 0) stableSince = timer.ElapsedMilliseconds;
                    if (timer.ElapsedMilliseconds - stableSince >= 2000) return;
                }
                else stableSince = -1;
                Thread.Sleep(200);
            }
            throw new IOException(processName + " did not start within 15 seconds. Check its application logs.");
        }
    }

    internal static void Launch(string root)
    {
        if (!File.Exists(Path.Combine(root, @"yasb\config.yaml")) || !File.Exists(Path.Combine(root, @"glazewm\config.yaml")))
            throw new IOException("YACS configuration files were not found.");
        var yasb = Dependency.Yasb.Find();
        var glaze = Dependency.Glaze.Find();
        if (yasb == null || glaze == null) throw new IOException("YASB 3 and GlazeWM are required to start YACS.");
        int session = Process.GetCurrentProcess().SessionId;
        if (RunningInSession("yasb", session) || RunningInSession("glazewm", session))
            throw new InvalidOperationException("Close YASB and GlazeWM in your session, then open YACS.exe from its installation folder.");
        StartAndVerify(Command(root, yasb, glaze, true), "yasb", session);
        try { StartAndVerify(Command(root, yasb, glaze, false), "glazewm", session); }
        catch (Exception ex)
        {
            throw new IOException(ex.Message + " YASB may still be running. Close it before retrying.", ex);
        }
    }
}
