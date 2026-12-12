# Only for an ephemeral, dedicated GitHub-hosted Windows job.
$ErrorActionPreference = 'Stop'
if ($env:DIAN_RUNNER -ne 'github-hosted' -or $env:RUNNER_OS -ne 'Windows') {
    throw 'Expected a GitHub-hosted Windows runner'
}
$package = (Resolve-Path 'SignOutput/DIAN-EasyDesk-QS.exe').Path
if ($env:PINNED_HASH -and (Get-FileHash $package).Hash -ne $env:PINNED_HASH) { throw 'Wrong build' }
$client = Join-Path $env:LOCALAPPDATA 'rustdesk\rustdesk.exe'
if (Test-Path $client) { throw 'Expected a fresh profile' }
$profiles = @(Get-NetFirewallProfile -PolicyStore ActiveStore)
if ($profiles.Count -ne 3 -or @($profiles | Where-Object Enabled -ne True).Count) {
    throw 'Windows Firewall is not active on every profile. Skipping launch.'
}
foreach ($program in @($package, $client)) {
    foreach ($direction in @('Inbound','Outbound')) {
        $name = [guid]::NewGuid().ToString()
        New-NetFirewallRule -Name $name -DisplayName "Offline Quick Support $direction" -Direction $direction -Program $program -Action Block -Profile Any -Enabled True | Out-Null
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
    [DllImport("user32.dll", CharSet=CharSet.Unicode)] static extern IntPtr FindWindowEx(IntPtr parent, IntPtr prev, string cls, string name);
    [DllImport("user32.dll")] static extern uint GetWindowThreadProcessId(IntPtr h, out uint pid);
    [DllImport("user32.dll")] public static extern bool IsWindowVisible(IntPtr h);
    [DllImport("user32.dll")] public static extern bool IsHungAppWindow(IntPtr h);
    [DllImport("kernel32.dll",SetLastError=true)] static extern IntPtr OpenProcess(uint rights,bool inherit,int id);
    [DllImport("kernel32.dll",CharSet=CharSet.Unicode)] static extern bool QueryFullProcessImageName(IntPtr process,uint flags,System.Text.StringBuilder path,ref int length);
    [DllImport("kernel32.dll")] static extern bool CloseHandle(IntPtr handle);
    public static string ImagePath(int id) {
        IntPtr h = OpenProcess(0x1000,false,id);
        if(h==IntPtr.Zero) return "";
        try {
            int length=4096;
            var path=new System.Text.StringBuilder(length);
            return QueryFullProcessImageName(h,0,path,ref length) ? path.ToString() : "";
        } finally { CloseHandle(h); }
    }
    delegate bool Callback(IntPtr window, IntPtr data);
    [DllImport("user32.dll")] static extern bool EnumThreadWindows(uint tid, Callback cb, IntPtr data);
    [DllImport("user32.dll",CharSet=CharSet.Unicode)] static extern int GetClassName(IntPtr hwnd,System.Text.StringBuilder buf,int size);
    public static IntPtr FindThreadWindow(int pid, bool report) {
        IntPtr found = IntPtr.Zero;
        foreach (System.Diagnostics.ProcessThread t in System.Diagnostics.Process.GetProcessById(pid).Threads) {
            EnumThreadWindows((uint)t.Id,(h,d)=>{
                var cls = new System.Text.StringBuilder(256);
                GetClassName(h,cls,cls.Capacity);
                if(report) Console.WriteLine("Window class: "+cls+" visible: "+IsWindowVisible(h));
                if(cls.ToString()=="FLUTTER_RUNNER_WIN32_WINDOW") found = h;
                return true;
            },IntPtr.Zero);
        }
        return found;
    }
    public static IntPtr Find(uint pid) {
        IntPtr h = IntPtr.Zero;
        while ((h = FindWindowEx(IntPtr.Zero,h,"FLUTTER_RUNNER_WIN32_WINDOW",null)) != IntPtr.Zero) {
            uint owner;
            GetWindowThreadProcessId(h,out owner);
            if (owner == pid) return h;
        }
        return IntPtr.Zero;
    }
    [StructLayout(LayoutKind.Sequential)]
    public struct Rect { public int Left, Top, Right, Bottom; }
    [DllImport("user32.dll")] public static extern bool GetWindowRect(IntPtr h, out Rect r);
    [DllImport("user32.dll")] public static extern bool PrintWindow(IntPtr h, IntPtr dc, uint flags);
    [DllImport("user32.dll")] public static extern int GetWindowLongW(IntPtr h, int index);
    [DllImport("user32.dll")] public static extern bool ShowWindowAsync(IntPtr h, int cmd);
    [DllImport("user32.dll")] public static extern bool IsZoomed(IntPtr h);
    [DllImport("user32.dll")] public static extern bool IsIconic(IntPtr h);
    [DllImport("user32.dll")] public static extern bool SetWindowPos(IntPtr h, IntPtr after, int x, int y, int w, int height, uint flags);
}
'@
New-Item -ItemType Directory -Path qc | Out-Null
function Get-ClientWindow {
    foreach ($candidate in @(Get-Process -Name rustdesk -ErrorAction SilentlyContinue)) {
        $imagePath = [WindowProbe]::ImagePath($candidate.Id)
        if ($i % 10 -eq 0) {
            Write-Host "Image path: $imagePath"
            "Client PID $($candidate.Id), session $($candidate.SessionId), path match $($candidate.Path -eq $client), main $($candidate.MainWindowHandle), responding $($candidate.Responding)" | Tee-Object -Append qc/probe.txt | Out-Host
        }
        if ($imagePath -ne $client) { continue }
        $window = [WindowProbe]::Find($candidate.Id)
        if ($window -eq [IntPtr]::Zero) {
            $window = [WindowProbe]::FindThreadWindow($candidate.Id, ($i % 10 -eq 0))
        }
        if ($window -ne [IntPtr]::Zero) { return $window }
    }
    return [IntPtr]::Zero
}
function Save-WindowEvidence([IntPtr] $handle) {
    $rect = New-Object WindowProbe+Rect
    if (![WindowProbe]::GetWindowRect($handle, [ref]$rect)) { throw 'No window bounds' }
    $w = $rect.Right - $rect.Left
    $h = $rect.Bottom - $rect.Top
    if ($w -ne 400 -or $h -ne 700) { throw "Unsupported capture size ($w x $h)" }
    "Capture size $w x $h" | Tee-Object -Append qc/startup.txt
    $bitmap = [Drawing.Bitmap]::new($w,$h)
    try {
        $graphics = [Drawing.Graphics]::FromImage($bitmap)
        try {
            $dc = $graphics.GetHdc()
            try { $ok = [WindowProbe]::PrintWindow($handle,$dc,2) }
            finally { $graphics.ReleaseHdc($dc) }
            if (!$ok) { throw 'Window capture unsupported' }
            # Mask the entire credentials area before saving the frame.
            $graphics.FillRectangle([Drawing.Brushes]::DimGray,0,142,400,298)
        } finally { $graphics.Dispose() }
        $colors = @(foreach ($y in 60,90,470,510,590,700,780) {
            if ($y -ge $h) { continue }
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
        $handle = Get-ClientWindow
        if (($i % 10) -eq 0) {
            $count = @(Get-Process -Name rustdesk -ErrorAction SilentlyContinue).Count
            "Elapsed $i s, extracted $(Test-Path $client), client processes $count, handle $handle" | Tee-Object -Append qc/probe.txt
        }
        if ($handle -ne [IntPtr]::Zero -and [WindowProbe]::IsWindowVisible($handle)) { break }
    }
    if ($handle -eq [IntPtr]::Zero) {
        Get-WinEvent -FilterHashtable @{LogName='Application';StartTime=(Get-Date).AddMinutes(-3)} -ErrorAction SilentlyContinue |
            Where-Object { $_.Message -match 'rustdesk.exe' } | ForEach-Object { Write-Host "Application event $($_.Id), provider $($_.ProviderName)" }
        throw 'Flutter window missing'
    }
    Start-Sleep 8
    "Visible $([WindowProbe]::IsWindowVisible($handle)), hung $([WindowProbe]::IsHungAppWindow($handle))" | Tee-Object -Append qc/probe.txt
    if ([WindowProbe]::IsHungAppWindow($handle)) { throw 'Main window not responding' }
    $rect = New-Object WindowProbe+Rect
    if (![WindowProbe]::GetWindowRect($handle, [ref]$rect)) { throw 'No startup bounds' }
    $width = $rect.Right - $rect.Left
    $height = $rect.Bottom - $rect.Top
    $style = [WindowProbe]::GetWindowLongW($handle,-16)
    "Startup $width x $height, responsive, maximize style = $(($style -band 0x10000) -ne 0)" | Tee-Object qc/startup.txt
    Save-WindowEvidence $handle
} finally {
    foreach ($candidate in @(Get-Process -Name rustdesk -ErrorAction SilentlyContinue)) {
        try {
            if ($candidate.Path -eq $client) { $candidate.Kill() }
        } catch { Write-Warning 'Client already closing or unavailable' }
    }
    try { if (!$process.HasExited) { $process.Kill() } } catch { Write-Warning 'Launcher cleanup unavailable' }
}
