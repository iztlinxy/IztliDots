using System;
using System.Diagnostics;
using System.IO;
using System.Text;

internal static class SetupDiagnostics
{
    static readonly object Gate = new object();
    internal static readonly string LogPath = Path.Combine(
        Environment.GetFolderPath(Environment.SpecialFolder.UserProfile), ".config", "YACS-logs", "setup.log");

    internal static void Write(string message)
    {
        try
        {
            lock (Gate)
            {
                Directory.CreateDirectory(Path.GetDirectoryName(LogPath));
                if (File.Exists(LogPath) && new FileInfo(LogPath).Length > 1024 * 1024)
                {
                    string previous = LogPath + ".old";
                    if (File.Exists(previous)) File.Delete(previous);
                    File.Move(LogPath, previous);
                }
                string profile = Environment.GetFolderPath(Environment.SpecialFolder.UserProfile);
                string safe = String.IsNullOrEmpty(profile) ? message : message.Replace(profile, "~");
                File.AppendAllText(LogPath, DateTimeOffset.Now.ToString("o") + " " + safe + Environment.NewLine, Encoding.UTF8);
            }
        }
        catch (IOException) { }
        catch (UnauthorizedAccessException) { }
    }

    internal static void Open()
    {
        Write("Diagnostic log opened.");
        Process.Start(new ProcessStartInfo("notepad.exe", "\"" + LogPath + "\"") { UseShellExecute = false }).Dispose();
    }
}
