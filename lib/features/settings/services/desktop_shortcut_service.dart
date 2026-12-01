import 'dart:io';

/// Acceso directo a Lakra en el escritorio de Windows.
class DesktopShortcutService {
  const DesktopShortcutService();

  /// Devuelve `false` si PowerShell no pudo crearlo.
  Future<bool> create() async {
    final exe = Platform.resolvedExecutable;
    final script = r"""
$ErrorActionPreference = 'Stop'
$exe = $env:LAKRA_EXE
$desktop = [Environment]::GetFolderPath('Desktop')
$shell = New-Object -ComObject WScript.Shell
$link = $shell.CreateShortcut((Join-Path $desktop 'Lakra Launcher.lnk'))
$link.TargetPath = $exe
$link.WorkingDirectory = Split-Path $exe
$link.IconLocation = "$exe,0"
$link.Description = 'Lakra Launcher'
$link.Save()
""";
    final result = await Process.run(
      'powershell',
      ['-NoProfile', '-NonInteractive', '-Command', script],
      environment: {'LAKRA_EXE': exe},
    );
    return result.exitCode == 0;
  }
}
