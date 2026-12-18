using System;
using System.Drawing;
using System.Drawing.Drawing2D;
using System.IO;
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
    readonly CheckBox login;
    readonly Button browse, install, close;
    readonly Label message;
    readonly ProgressBar progress;
    bool busy, ready;

    internal SetupWindow()
    {
        SuspendLayout();
        Text = "Instalación de YACS";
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
        sidebar.Controls.Add(Caption("Versión " + BuildInfo.Version, 26, 456, 180, 30, 10, Ink));

        Controls.Add(Caption("Configura tu escritorio", 263, 20, 480, 50, 21, Ink, true));
        Controls.Add(Caption("Comprobación de aplicaciones instaladas. YACS no modifica ni instala estas dependencias.", 266, 77, 466, 52, 10, Muted));

        int y = 139;
        for (int i = 0; i < Dependency.All.Length; i++)
        {
            var app = Dependency.All[i];
            Controls.Add(Caption(app.Name, 267, y, 180, 33, 11, Ink, true));
            string status;
            try
            {
                var found = app.Detect();
                status = found == null ? "No detectado" : found.Version + (found.Compatible ? "" : " · incompatible");
            }
            catch (Exception) { status = "Error de detección"; }
            var badge = Caption(status, 455, y, 276, 33, 10, Pink);
            badge.TextAlign = ContentAlignment.MiddleRight;
            Controls.Add(badge);
            y += 36;
        }

        Controls.Add(Caption("Carpeta de instalación", 267, 224, 360, 30, 10, Ink, true));
        destination = new TextBox { Text = Setup.DefaultRoot, Bounds = new Rectangle(269, 264, 354, 30),
            BackColor = Card, ForeColor = Ink, BorderStyle = BorderStyle.FixedSingle, Font = new Font("Segoe UI", 11) };
        Controls.Add(destination);
        browse = ActionButton("Elegir…", 634, 258, 98, false);
        browse.Click += delegate {
            using (var dialog = new FolderBrowserDialog { Description = "Elige la carpeta donde se creará la subcarpeta YACS." })
                if (dialog.ShowDialog(this) == DialogResult.OK) destination.Text = Path.Combine(dialog.SelectedPath, "YACS");
        };
        login = new CheckBox { Text = "Abrir YACS al iniciar sesión en Windows", Bounds = new Rectangle(269, 309, 456, 32) };
        Controls.Add(login);
        string detection = Setup.PreviousInstallations();
        string previous = detection == "No detectadas" ? "Sin instalaciones anteriores detectadas." :
            detection == "Registro de aplicaciones no accesible" ? "No se pudo consultar el registro de aplicaciones." :
            "Se detectaron instalaciones anteriores de YACS.";
        message = Caption(previous + " Se comprobarán espacio, permisos e integridad al instalar.", 267, 352, 465, 58, 10, Muted);
        Controls.Add(message);
        progress = new ProgressBar { Bounds = new Rectangle(269, 420, 463, 5), Style = ProgressBarStyle.Marquee, Visible = false };
        Controls.Add(progress);
        close = ActionButton("Cancelar", 449, 447, 116, false);
        close.Click += delegate { Close(); };
        install = ActionButton("Instalar YACS", 577, 447, 155, true);
        Shown += delegate {
            string previousDetails = Setup.PreviousInstallations();
            if (previousDetails != "No detectadas")
                MessageBox.Show(this, previousDetails, "YACS anteriores", MessageBoxButtons.OK, MessageBoxIcon.Information);
        };
        install.Click += Install;
        CancelButton = close;
        FormClosing += (s, e) => { if (busy && e.CloseReason == CloseReason.UserClosing) e.Cancel = true; };
        ResumeLayout(true);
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
        bool autostart = login.Checked;
        busy = true;
        install.Enabled = close.Enabled = browse.Enabled = destination.Enabled = login.Enabled = false;
        progress.Visible = true;
        try
        {
            if (ready)
            {
                await Task.Run(() => Setup.Launch(root));
                busy = false;
                Close();
                return;
            }
            string startup = autostart ? Setup.Startup : null;
            Setup.CheckDestination(root, Setup.Shortcut, startup);
            var path = Application.ExecutablePath;
            IProgress<string> status = new Progress<string>(text => message.Text = text);
            await Task.Run(() => {
                status.Report("Verificando y preparando el escritorio…");
                Setup.InstallFiles(root, Setup.Shortcut, startup, path);
            });
            ready = true;
            message.Text = "YACS está instalado. Para abrirlo necesitas YASB 3 y GlazeWM 3 compatibles.";
            install.Text = "Abrir YACS";
            close.Text = "Finalizar";
        }
        catch (Exception ex)
        {
            message.Text = ready ? "Puedes abrir YACS desde Inicio." : "No se completó la instalación. Puedes volver a intentarlo.";
            MessageBox.Show(this, ex.Message, "YACS", MessageBoxButtons.OK, MessageBoxIcon.Warning);
        }
        finally
        {
            busy = false;
            if (!IsDisposed)
            {
                progress.Visible = false;
                install.Enabled = close.Enabled = true;
                browse.Enabled = destination.Enabled = login.Enabled = !ready;
            }
        }
    }
}
