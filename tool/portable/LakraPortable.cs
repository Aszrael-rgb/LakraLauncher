// Lanzador de un solo archivo: lleva dentro toda la aplicación (payload.zip),
// la desempaqueta en %LOCALAPPDATA%\LakraLauncher\runtime y la abre.
// Se compila con tool\build_portable.ps1 (csc de .NET Framework 4, C# 5).
using System;
using System.Diagnostics;
using System.IO;
using System.IO.Compression;
using System.Reflection;
using System.Threading;
using System.Windows.Forms;

internal static class LakraPortable
{
    private const string AppExe = "lakra_launcher.exe";
    private const string Marker = ".payload.sha256";

    [STAThread]
    private static int Main(string[] args)
    {
        try
        {
            string root = Path.Combine(
                Environment.GetFolderPath(Environment.SpecialFolder.LocalApplicationData),
                "LakraLauncher");
            string runtime = Path.Combine(root, "runtime");
            string app = Path.Combine(runtime, AppExe);

            // Evita que dos aperturas simultáneas desempaqueten a la vez.
            using (Mutex mutex = new Mutex(false, @"Local\LakraLauncherPortable"))
            {
                try { mutex.WaitOne(); }
                catch (AbandonedMutexException) { }
                try
                {
                    string hash = ReadPayloadHash();
                    if (!IsInstalled(runtime, hash)) Install(root, runtime, hash);

                    // Si ya hay una copia en segundo plano, la nueva solo le
                    // pide que se muestre y termina (ver windows/runner).
                    // La app recibe la ruta de este .exe para poder reemplazarlo
                    // al actualizarse (ver LauncherUpdateService.scheduleInstall).
                    ProcessStartInfo start = new ProcessStartInfo(app);
                    start.Arguments = string.Join(" ", args) + " --lakra-portable-runtime" +
                        " \"--lakra-portable-exe=" + Application.ExecutablePath + "\"";
                    start.WorkingDirectory = runtime;
                    start.UseShellExecute = false;
                    using (Process process = Process.Start(start))
                    {
                        // Mantiene el candado hasta que exista la ventana.
                        try { process.WaitForInputIdle(5000); }
                        catch (InvalidOperationException) { }
                    }
                    return 0;
                }
                finally
                {
                    mutex.ReleaseMutex();
                }
            }
        }
        catch (Exception error)
        {
            MessageBox.Show(
                "No se pudo abrir Lakra Launcher.\n\n" + error.Message,
                "Lakra Launcher",
                MessageBoxButtons.OK,
                MessageBoxIcon.Error);
            return 1;
        }
    }

    private static Stream OpenResource(string name)
    {
        Stream stream = Assembly.GetExecutingAssembly().GetManifestResourceStream(name);
        if (stream == null) throw new InvalidDataException("Falta el recurso " + name);
        return stream;
    }

    private static string ReadPayloadHash()
    {
        using (StreamReader reader = new StreamReader(OpenResource("payload.sha256")))
        {
            return reader.ReadToEnd().Trim();
        }
    }

    /// Instalado = misma versión y todos los archivos presentes con su tamaño,
    /// de modo que un archivo borrado (p. ej. por el antivirus) se repone.
    private static bool IsInstalled(string runtime, string hash)
    {
        string marker = Path.Combine(runtime, Marker);
        if (!File.Exists(marker) || File.ReadAllText(marker).Trim() != hash) return false;
        using (ZipArchive zip = new ZipArchive(OpenResource("payload.zip"), ZipArchiveMode.Read))
        {
            foreach (ZipArchiveEntry entry in zip.Entries)
            {
                if (entry.Name.Length == 0) continue;
                FileInfo file = new FileInfo(Path.Combine(runtime, entry.FullName));
                if (!file.Exists || file.Length != entry.Length) return false;
            }
        }
        return true;
    }

    private static void Install(string root, string runtime, string hash)
    {
        if (FindProcess(Path.Combine(runtime, AppExe)) != null)
        {
            throw new IOException(
                "Sal de Lakra Launcher desde su icono junto al reloj y vuelve a abrir " +
                "este archivo para actualizarlo.");
        }
        // Un backend huérfano mantendría bloqueados los archivos anteriores.
        string backend = Path.Combine(runtime, "corner-catalog-api.exe");
        Process orphan;
        while ((orphan = FindProcess(backend)) != null)
        {
            orphan.Kill();
            orphan.WaitForExit(5000);
        }

        Directory.CreateDirectory(root);
        string staging = Path.Combine(root, "runtime.new");
        string previous = Path.Combine(root, "runtime.old");
        DeleteDirectory(staging);
        DeleteDirectory(previous);

        using (ZipArchive zip = new ZipArchive(OpenResource("payload.zip"), ZipArchiveMode.Read))
        {
            zip.ExtractToDirectory(staging);
        }
        File.WriteAllText(Path.Combine(staging, Marker), hash);

        if (Directory.Exists(runtime)) Directory.Move(runtime, previous);
        Directory.Move(staging, runtime);
        try { DeleteDirectory(previous); }
        catch (IOException) { }
        catch (UnauthorizedAccessException) { }
    }

    private static void DeleteDirectory(string path)
    {
        if (Directory.Exists(path)) Directory.Delete(path, true);
    }

    private static Process FindProcess(string path)
    {
        foreach (Process process in Process.GetProcessesByName(Path.GetFileNameWithoutExtension(path)))
        {
            try
            {
                if (!process.HasExited &&
                    string.Equals(process.MainModule.FileName, path, StringComparison.OrdinalIgnoreCase))
                {
                    return process;
                }
            }
            catch (System.ComponentModel.Win32Exception) { }
            catch (InvalidOperationException) { }
        }
        return null;
    }
}
