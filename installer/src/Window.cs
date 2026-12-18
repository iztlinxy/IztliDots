using System;
using System.Drawing;
using System.Drawing.Drawing2D;
using System.IO;
using System.Threading;
using System.Threading.Tasks;
using System.Windows.Forms;

internal sealed class SetupWindow : Form
{
    static readonly Color Paper = Color.FromArgb(31, 23, 26);
    static readonly Color Card = Color.FromArgb(51, 40, 44);
    static readonly Color Pink = Color.FromArgb(255, 176, 202);
    static readonly Color Ink = Color.FromArgb(249, 225, 232);
    static readonly Color Muted = Color.FromArgb(210, 188, 197);
    readonly TextBox destination;
    readonly Button browse, install, close, uninstall;
    readonly Label message;
    readonly ProgressBar progress;
    bool busy, ready;
    CancellationTokenSource cancellation;

    internal SetupWindow()
    {
        SuspendLayout();
        Text = "YACS Setup";
        BackColor = Paper;
        ForeColor = Ink;
        Font = new Font("Segoe UI", 10);
        FormBorderStyle = FormBorderStyle.FixedSingle;
        MaximizeBox = false;
        StartPosition = FormStartPosition.CenterScreen;
        ClientSize = new Size(768, 514);
        AutoScaleDimensions = new SizeF(96, 96);
        AutoScaleMode = AutoScaleMode.Dpi;

        var sidebar = new Panel { Bounds = new Rectangle(0, 0, 232, 514), BackColor = Color.FromArgb(50, 33, 41) };
        Controls.Add(sidebar);
        sidebar.Paint += DrawDesktop;
        sidebar.Controls.Add(Caption("YACS", 24, 25, 180, 55, 27, Pink, true));
        sidebar.Controls.Add(Caption("Yet Another Caelestia Style", 26, 80, 202, 34, 9, Ink));
        sidebar.Controls.Add(Caption("WINDOWS 11   /   X64", 26, 431, 180, 28, 9, Pink, true));
        sidebar.Controls.Add(Caption("Version " + BuildInfo.Version, 26, 456, 180, 30, 10, Ink));

        Controls.Add(Caption("Configure your desktop", 263, 20, 480, 50, 21, Ink, true));
        Controls.Add(Caption("Compatible applications are reused. Missing dependencies will be installed. Zebar is excluded.", 266, 77, 466, 52, 10, Muted));

        int y = 139;
        for (int i = 0; i < Dependency.All.Length; i++)
        {
            var app = Dependency.All[i];
            Controls.Add(Caption(app.Name, 267, y, 180, 33, 11, Ink, true));
            string status;
            try
            {
                var found = app.Detect();
                status = found == null ? "Install required" : found.Version + (found.Compatible ? "" : " · incompatible");
            }
            catch (Exception) { status = "Detection error"; }
            var badge = Caption(status, 455, y, 276, 33, 10, Pink);
            badge.TextAlign = ContentAlignment.MiddleRight;
            Controls.Add(badge);
            y += 36;
        }

        Controls.Add(Caption("Installation folder", 267, 224, 360, 30, 10, Ink, true));
        destination = new TextBox { Text = Setup.DefaultRoot, Bounds = new Rectangle(269, 264, 354, 30),
            BackColor = Card, ForeColor = Ink, BorderStyle = BorderStyle.FixedSingle, Font = new Font("Segoe UI", 11) };
        Controls.Add(destination);
        browse = ActionButton("Browse…", 634, 258, 98, false);
        browse.Click += delegate {
            using (var dialog = new FolderBrowserDialog { Description = "Choose a folder in which to create the YACS subfolder." })
                if (dialog.ShowDialog(this) == DialogResult.OK) destination.Text = Path.Combine(dialog.SelectedPath, "YACS");
        };
        string detection = Setup.PreviousInstallations();
        string previous = detection == "None detected" ? "No previous installations detected." :
            detection == "Application registry inaccessible" ? "The application registry could not be read." :
            "Previous YACS installations were detected.";
        message = Caption(previous + " Space, permissions and integrity will be checked during setup.", 267, 309, 465, 82, 10, Muted);
        Controls.Add(message);
        var log = new LinkLabel { Text = "View setup log", Bounds = new Rectangle(269, 390, 160, 26),
            LinkColor = Pink, ActiveLinkColor = Ink, BackColor = Paper };
        log.LinkClicked += delegate {
            try { SetupDiagnostics.Open(); }
            catch (Exception ex) { MessageBox.Show(this, ex.Message, "YACS", MessageBoxButtons.OK, MessageBoxIcon.Warning); }
        };
        Controls.Add(log);
        progress = new ProgressBar { Bounds = new Rectangle(269, 420, 463, 5), Style = ProgressBarStyle.Marquee, Visible = false };
        Controls.Add(progress);
        close = ActionButton("Cancel", 449, 447, 116, false);
        close.Click += delegate {
            if (busy && cancellation != null) RequestCancellation();
            else if (!busy) Close();
        };
        uninstall = ActionButton("Uninstall", 269, 447, 130, false);
        uninstall.Click += Uninstall;
        install = ActionButton("Install YACS", 577, 447, 155, true);
        destination.TextChanged += delegate { RefreshAction(); };
        RefreshAction();
        install.Click += Install;
        CancelButton = close;
        FormClosing += (s, e) => {
            if (busy && e.CloseReason == CloseReason.UserClosing)
            {
                e.Cancel = true;
                if (cancellation != null) RequestCancellation();
            }
        };
        ResumeLayout(true);
    }

    void RequestCancellation()
    {
        cancellation.Cancel();
        close.Enabled = false;
        message.Text = "Cancellation requested. Waiting for the current dependency installer to finish.";
        SetupDiagnostics.Write("Cancellation requested.");
    }

    void RefreshAction()
    {
        if (ready) return;
        string root = destination.Text.Trim().TrimEnd('\\');
        try
        {
            uninstall.Enabled = Deployment.CanRemove(root);
            install.Text = Deployment.CanUpdate(root) ? "Update YACS" : "Install YACS";
        }
        catch (Exception) { uninstall.Enabled = false; install.Text = "Install YACS"; }
    }

    async void Uninstall(object sender, EventArgs e)
    {
        string root = destination.Text.Trim().TrimEnd('\\');
        if (MessageBox.Show(this, "Remove managed YACS files from " + root +
            "? Modified and personal files will be kept. YASB and GlazeWM will remain installed.",
            "Uninstall YACS", MessageBoxButtons.YesNo, MessageBoxIcon.Warning) != DialogResult.Yes) return;
        busy = true;
        install.Enabled = close.Enabled = browse.Enabled = destination.Enabled = uninstall.Enabled = false;
        progress.Visible = true;
        try
        {
            int preserved = await Task.Run(() => Deployment.Remove(root));
            message.Text = "YACS removed. Personal or modified files retained: " + preserved + ".";
            install.Enabled = true;
            close.Text = "Finish";
        }
        catch (Exception ex)
        {
            SetupDiagnostics.Write(ex.GetType().Name + ": " + ex.Message);
            MessageBox.Show(this, ex.Message, "YACS", MessageBoxButtons.OK, MessageBoxIcon.Warning);
        }
        finally
        {
            busy = false;
            progress.Visible = false;
            close.Enabled = browse.Enabled = destination.Enabled = install.Enabled = true;
            RefreshAction();
        }
    }

    static Label Caption(string text, int x, int y, int w, int h, float size, Color color, bool bold = false)
    {
        return new Label { Text = text, Bounds = new Rectangle(x, y, w, h), ForeColor = color,
            TextAlign = ContentAlignment.MiddleLeft, Font = new Font("Segoe UI", size, bold ? FontStyle.Bold : FontStyle.Regular) };
    }

    Button ActionButton(string text, int x, int y, int width, bool primary)
    {
        var b = new Button { Text = text, Bounds = new Rectangle(x, y, width, 40), FlatStyle = FlatStyle.Flat,
            BackColor = primary ? Pink : Card, ForeColor = primary ? Paper : Ink };
        b.FlatAppearance.BorderSize = 0;
        Controls.Add(b);
        return b;
    }

    static void DrawDesktop(object sender, PaintEventArgs e)
    {
        var g = e.Graphics;
        float scale = ((Panel)sender).Width / 232f;
        g.ScaleTransform(scale, scale);
        g.SmoothingMode = SmoothingMode.AntiAlias;
        using (var line = new Pen(Pink, 2))
        using (var fill = new SolidBrush(Color.FromArgb(92, 60, 74)))
        using (var accent = new SolidBrush(Pink))
        {
            g.DrawRectangle(line, 24, 183, 184, 127);
            g.FillRectangle(fill, 48, 192, 88, 109);
            g.FillRectangle(fill, 143, 192, 56, 51);
            g.FillRectangle(fill, 143, 250, 56, 51);
            for (int i = 0; i < 4; i++) g.FillEllipse(i == 0 ? accent : fill, 33, 194 + 13 * i, 6, 6);
            g.DrawLine(line, 59, 206, 79, 206);
            g.DrawLine(line, 59, 214, 114, 214);
            g.DrawLine(line, 59, 222, 98, 222);
            g.FillEllipse(accent, 162, 208, 18, 18);
            g.DrawLine(line, 89, 324, 143, 324);
        }
    }

    async void Install(object sender, EventArgs e)
    {
        string root = destination.Text.Trim().TrimEnd('\\');
        bool update = false;
        try
        {
            if (!ready && Directory.Exists(root))
            {
                update = Deployment.CanUpdate(root);
                if (!update) throw new IOException("This folder cannot be updated. Choose a new folder or a newer YACS release.");
                if (MessageBox.Show(this, "Update this installation? Local changes will be preserved and the previous folder will be backed up.",
                    "Update YACS", MessageBoxButtons.YesNo, MessageBoxIcon.Question) != DialogResult.Yes) return;
            }
        }
        catch (Exception ex)
        {
            MessageBox.Show(this, ex.Message, "YACS", MessageBoxButtons.OK, MessageBoxIcon.Warning);
            return;
        }
        busy = true;
        install.Enabled = close.Enabled = browse.Enabled = destination.Enabled = uninstall.Enabled = false;
        progress.Visible = true;
        try
        {
            if (ready)
            {
                await Task.Run(() => Launcher.Launch(root));
                busy = false;
                Close();
                return;
            }
            if (!update) Setup.CheckDestination(root);
            var path = Application.ExecutablePath;
            cancellation = new CancellationTokenSource();
            var token = cancellation.Token;
            close.Enabled = true;
            close.Text = "Cancel";
            IProgress<string> status = new Progress<string>(text => {
                SetupDiagnostics.Write(text);
                if (!token.IsCancellationRequested) message.Text = text;
            });
            await Task.Run(() => {
                foreach (var app in Dependency.All)
                {
                    token.ThrowIfCancellationRequested();
                    DependencyInstaller.Install(app, status.Report);
                }
            });
            token.ThrowIfCancellationRequested();
            cancellation.Dispose();
            cancellation = null;
            close.Enabled = false;
            message.Text = "Verifying and preparing the desktop…";
            SetupDiagnostics.Write(message.Text);
            string backup = await Task.Run(() => {
                if (update) return Deployment.Update(root, path);
                Setup.InstallFiles(root, path);
                return null;
            });
            ready = true;
            message.Text = backup == null ? "YACS is installed. Close any running YASB or GlazeWM instances before opening it." :
                "Update complete. Backup: " + backup;
            install.Text = "Open YACS";
            close.Text = "Finish";
        }
        catch (OperationCanceledException)
        {
            message.Text = "Setup cancelled. Dependencies already installed remain on your system.";
            SetupDiagnostics.Write(message.Text);
        }
        catch (Exception ex)
        {
            SetupDiagnostics.Write(ex.GetType().Name + ": " + ex.Message);
            message.Text = ready ? "You can open YACS.exe from the installation folder." : "Setup did not complete. You can try again.";
            MessageBox.Show(this, ex.Message, "YACS", MessageBoxButtons.OK, MessageBoxIcon.Warning);
        }
        finally
        {
            busy = false;
            if (cancellation != null) { cancellation.Dispose(); cancellation = null; }
            if (!IsDisposed)
            {
                progress.Visible = false;
                install.Enabled = close.Enabled = true;
                browse.Enabled = destination.Enabled = !ready;
                uninstall.Enabled = false;
                if (!ready) RefreshAction();
            }
        }
    }
}
