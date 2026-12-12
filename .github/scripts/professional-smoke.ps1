# Only for an ephemeral, dedicated GitHub-hosted Windows job.
$ErrorActionPreference = 'Stop'
if ($env:DIAN_RUNNER -ne 'github-hosted' -or $env:RUNNER_OS -ne 'Windows') {
    throw 'Expected a GitHub-hosted Windows runner'
}
$package = (Resolve-Path 'package/DIAN-EasyDesk-Professional.exe').Path
$client = Join-Path $env:LOCALAPPDATA 'rustdesk\rustdesk.exe'
if (Test-Path $client) { throw 'Expected a fresh profile' }
$expected = (Get-Content 'package/SHA256.txt' -Raw).Split(' ')[0]
if ((Get-FileHash $package).Hash -ne $expected) { throw 'Unexpected portable checksum' }
if (!(Select-String -Quiet -SimpleMatch "Commit: $env:GITHUB_SHA" -Path package/BUILD-INFO.txt)) { throw 'Wrong build' }
$profiles = @(Get-NetFirewallProfile -PolicyStore ActiveStore)
if ($profiles.Count -ne 3 -or @($profiles | Where-Object Enabled -ne True).Count) {
    throw 'Windows Firewall is not active on every profile. Skipping launch.'
}
foreach ($program in @($package, $client)) {
    foreach ($direction in @('Inbound','Outbound')) {
        $name = [guid]::NewGuid().ToString()
        New-NetFirewallRule -Name $name -DisplayName "Offline Professional $direction" -Direction $direction -Program $program -Action Block -Profile Any -Enabled True | Out-Null
        $rule = Get-NetFirewallRule -Name $name -PolicyStore ActiveStore
        if ($rule.Action -ne 'Block' -or $rule.Enabled -ne 'True') { throw 'Isolation failed' }
    }
}
# Application blocks stay in place until the hosted VM is discarded.
Add-Type -AssemblyName System.Drawing
Add-Type @'
using System;
using System.Runtime.InteropServices;
public static class WindowProbe {
    [StructLayout(LayoutKind.Sequential)]
    public struct Rect { public int Left, Top, Right, Bottom; }
    [DllImport("user32.dll")] public static extern bool GetWindowRect(IntPtr h, out Rect r);
    [DllImport("user32.dll")] public static extern bool PrintWindow(IntPtr h, IntPtr dc, uint flags);
    [DllImport("user32.dll")] public static extern int GetWindowLongW(IntPtr h, int index);
    [DllImport("user32.dll")] public static extern bool SetWindowPos(IntPtr h, IntPtr after, int x, int y, int w, int height, uint flags);
}
'@
New-Item -ItemType Directory -Path qc | Out-Null
function Get-ClientWindow {
    Get-Process -Name rustdesk -ErrorAction SilentlyContinue |
        Where-Object { $_.Path -eq $client -and $_.MainWindowHandle -ne 0 } |
        Select-Object -First 1
}
function Save-WindowEvidence([IntPtr] $handle) {
    $rect = New-Object WindowProbe+Rect
    if (![WindowProbe]::GetWindowRect($handle, [ref]$rect)) { throw 'No window bounds' }
    $w = $rect.Right - $rect.Left
    $h = $rect.Bottom - $rect.Top
    if ($w -ne 1280 -or $h -ne 853) { throw "Reference size unavailable ($w x $h)" }
    $bitmap = [Drawing.Bitmap]::new($w,$h)
    try {
        $graphics = [Drawing.Graphics]::FromImage($bitmap)
        try {
            $dc = $graphics.GetHdc()
            try { $ok = [WindowProbe]::PrintWindow($handle,$dc,2) }
            finally { $graphics.ReleaseHdc($dc) }
            if (!$ok) { throw 'Window capture unsupported' }
            # Cover both possible positions of the entire identity and password card.
            $graphics.FillRectangle([Drawing.Brushes]::DimGray,0,145,440,280)
            $graphics.FillRectangle([Drawing.Brushes]::DimGray,840,145,440,280)
        } finally { $graphics.Dispose() }
        $colors = @(foreach ($y in 60,90,470,510,590,700,780) {
            for ($x = 10; $x -lt $w; $x += 12) { $bitmap.GetPixel($x,$y).ToArgb() }
        })
        if (($colors | Sort-Object -Unique).Count -lt 20) { throw 'Blank or incomplete frame' }
        $bitmap.Save((Join-Path $pwd 'qc/window-redacted.png'),[Drawing.Imaging.ImageFormat]::Png)
    } finally { $bitmap.Dispose() }
}
$process = Start-Process -FilePath $package -PassThru
try {
    for ($i=0; $i -lt 60; $i++) {
        Start-Sleep 1
        $app = Get-ClientWindow
        if ($app) { break }
    }
    if (!$app) { throw 'No visible main window within 60 seconds' }
    Start-Sleep 10
    $app = Get-ClientWindow
    if (!$app -or !$app.Responding) { throw 'Main window not responding' }
    $handle = $app.MainWindowHandle
    $rect = New-Object WindowProbe+Rect
    if (![WindowProbe]::GetWindowRect($handle, [ref]$rect)) { throw 'No startup bounds' }
    $width = $rect.Right - $rect.Left
    $height = $rect.Bottom - $rect.Top
    $style = [WindowProbe]::GetWindowLongW($handle,-16)
    "Startup $width x $height, responsive, maximize style = $(($style -band 0x10000) -ne 0)" | Tee-Object qc/startup.txt
    if ($width -le 405) { throw 'Unexpected Quick Support frame' }
    if (![WindowProbe]::SetWindowPos($handle,[IntPtr]::Zero,0,0,1280,853,4)) { throw 'Resize failed' }
    Start-Sleep 3
    Save-WindowEvidence $handle
} finally {
    Get-Process -Name rustdesk -ErrorAction SilentlyContinue | Where-Object { $_.Path -eq $client } | Stop-Process
    if (!$process.HasExited) { $process.Kill() }
}
