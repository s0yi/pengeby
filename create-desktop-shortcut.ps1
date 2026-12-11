$ErrorActionPreference = "Stop"
$root = (Resolve-Path $PSScriptRoot).Path
$serverScript = Join-Path $root ".vscode\serve.ps1"
$logoPath = Join-Path $root "images\universe\pengeby-logo.png"
$iconPath = Join-Path $root "Pengeby.ico"
$desktopPath = [Environment]::GetFolderPath("Desktop")
$shortcutPath = Join-Path $desktopPath "Pengeby.lnk"

if (-not (Test-Path -LiteralPath $serverScript -PathType Leaf)) {
    throw "Pengeby server script not found: $serverScript"
}
if (-not (Test-Path -LiteralPath $logoPath -PathType Leaf)) {
    throw "Pengeby logo not found: $logoPath"
}
if ([string]::IsNullOrWhiteSpace($desktopPath)) {
    throw "Windows did not provide a Desktop folder."
}

Add-Type -AssemblyName System.Drawing
if (-not ("PengebyIconNativeMethods" -as [type])) {
    Add-Type -TypeDefinition @"
using System;
using System.Runtime.InteropServices;

public static class PengebyIconNativeMethods
{
    [DllImport("user32.dll", SetLastError = true)]
    public static extern bool DestroyIcon(IntPtr handle);
}
"@
}

$source = [System.Drawing.Image]::FromFile($logoPath)
$bitmap = New-Object System.Drawing.Bitmap(128, 128, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
$graphics = [System.Drawing.Graphics]::FromImage($bitmap)
$nativeIcon = [IntPtr]::Zero
$icon = $null
$stream = $null

try {
    $graphics.Clear([System.Drawing.Color]::Transparent)
    $graphics.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
    $scale = [Math]::Min(128 / [double]$source.Width, 128 / [double]$source.Height)
    $width = [int]($source.Width * $scale)
    $height = [int]($source.Height * $scale)
    $x = [int]((128 - $width) / 2)
    $y = [int]((128 - $height) / 2)
    $graphics.DrawImage($source, $x, $y, $width, $height)

    $nativeIcon = $bitmap.GetHicon()
    $icon = [System.Drawing.Icon]::FromHandle($nativeIcon)
    $stream = [System.IO.File]::Create($iconPath)
    $icon.Save($stream)
} finally {
    if ($null -ne $stream) {
        $stream.Dispose()
    }
    if ($null -ne $icon) {
        $icon.Dispose()
    }
    if ($nativeIcon -ne [IntPtr]::Zero) {
        [PengebyIconNativeMethods]::DestroyIcon($nativeIcon) | Out-Null
    }
    $graphics.Dispose()
    $bitmap.Dispose()
    $source.Dispose()
}

$shell = New-Object -ComObject WScript.Shell
$shortcut = $shell.CreateShortcut($shortcutPath)
$shortcut.TargetPath = Join-Path $PSHOME "powershell.exe"
$shortcut.Arguments = "-NoProfile -ExecutionPolicy Bypass -File `"$serverScript`" -OpenBrowser"
$shortcut.WorkingDirectory = $root
$shortcut.IconLocation = "$iconPath,0"
$shortcut.Description = "Start Pengeby in your browser"
$shortcut.Save()

Write-Output "Created desktop shortcut: $shortcutPath"
