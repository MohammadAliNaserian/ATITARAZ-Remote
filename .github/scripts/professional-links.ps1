# Disposable GitHub-hosted machine only. Never exercise live customer links.
$ErrorActionPreference = 'Stop'
if ($env:DIAN_RUNNER -ne 'github-hosted' -or $env:RUNNER_OS -ne 'Windows') { throw 'Hosted Windows required' }
$exe = (Resolve-Path 'package/DIAN-EasyDesk-Professional.exe').Path
$client = Join-Path $env:LOCALAPPDATA 'DIAN-EasyDesk-Professional-Runtime\rustdesk.exe'
if ((Get-FileHash $exe).Hash -ne (Get-Content package/SHA256.txt -Raw).Split(' ')[0]) { throw 'Invalid checksum' }
if (Test-Path $client) { throw 'Expected a clean runner' }
$profiles = @(Get-NetFirewallProfile -PolicyStore ActiveStore)
if ($profiles.Count -ne 3 -or @($profiles | Where-Object Enabled -ne True).Count) { throw 'Firewall not enabled' }
foreach ($program in @($exe,$client)) {
    foreach ($direction in 'Inbound','Outbound') {
        $name = [guid]::NewGuid().ToString()
        New-NetFirewallRule -Name $name -DisplayName "Offline DIAN protocol $direction" -Direction $direction -Program $program -Action Block -Profile Any -Enabled True | Out-Null
        $rule = Get-NetFirewallRule -Name $name -PolicyStore ActiveStore
        if ($rule.Action -ne 'Block' -or $rule.Enabled -ne 'True') { throw 'Isolation failed' }
    }
}
Add-Type @'
using System;
using System.Runtime.InteropServices;
using System.Text;
public static class SessionProbe {
    [DllImport("user32.dll")] public static extern bool SetForegroundWindow(IntPtr hwnd);
    [DllImport("user32.dll")] public static extern IntPtr GetForegroundWindow();
    [DllImport("user32.dll")] public static extern bool SetCursorPos(int x,int y);
    [DllImport("user32.dll")] public static extern void mouse_event(uint flags,uint x,uint y,uint data,UIntPtr info);
    delegate bool Callback(IntPtr hwnd, IntPtr data);
    [DllImport("user32.dll")] static extern bool EnumWindows(Callback callback, IntPtr data);
    [DllImport("user32.dll")] static extern uint GetWindowThreadProcessId(IntPtr hwnd,out uint pid);
    [DllImport("user32.dll",CharSet=CharSet.Unicode)] static extern int GetWindowText(IntPtr hwnd,StringBuilder title,int size);
    [DllImport("user32.dll")] static extern bool IsWindowVisible(IntPtr hwnd);
    [DllImport("user32.dll")] static extern bool EnumThreadWindows(uint tid, Callback callback, IntPtr data);
    public static bool Session(int pid,string id,bool report) {
        bool ok=false;
        Callback check = (h,d)=>{
            uint owner;
            GetWindowThreadProcessId(h,out owner);
            if(owner!=pid) return true;
            var text=new StringBuilder(512);
            GetWindowText(h,text,text.Capacity);
            if(report && text.Length>0) Console.WriteLine("DIAN window visible="+IsWindowVisible(h)+" title="+text);
            if(IsWindowVisible(h) && text.ToString().Replace(" ","").Contains(id)) ok=true;
            return !ok;
        };
        EnumWindows(check,IntPtr.Zero);
        try {
            foreach(System.Diagnostics.ProcessThread t in System.Diagnostics.Process.GetProcessById(pid).Threads)
                EnumThreadWindows((uint)t.Id,check,IntPtr.Zero);
        } catch(ArgumentException) {}

        return ok;
    }
}
'@
function Find-Session([string]$id) {
    foreach ($proc in @(Get-CimInstance Win32_Process -Filter "Name='rustdesk.exe'")) {
        if ($proc.ExecutablePath -and [IO.Path]::GetFullPath($proc.ExecutablePath) -eq $client -and [SessionProbe]::Session($proc.ProcessId,$id,($i -eq 16))) { return $proc.ProcessId }
    }
    return 0
}
function Wait-Session([string]$id) {
    for ($i=0;$i -lt 50;$i++) {
        if ($i -eq 16) {
            Write-Host "Extracted: $(Test-Path $client)"
            Get-CimInstance Win32_Process -Filter "Name='rustdesk.exe'" | ForEach-Object {
                Write-Host "DIAN process $($_.ProcessId) path=$($_.ExecutablePath) has test ID=$($_.CommandLine.Contains($id))"
            }
        }
        $found = Find-Session $id
        if ($found) { return $found }
        Start-Sleep -Milliseconds 500
    }
    throw "No visible session for offline test ID $id"
}
function Open-BrowserLink([string]$browser, [string]$id) {
    Add-Type -AssemblyName WindowsBase
    Add-Type -AssemblyName UIAutomationClient
    Add-Type -AssemblyName UIAutomationTypes
    $path = if ($browser -eq 'Chrome') { "$env:ProgramFiles\Google\Chrome\Application\chrome.exe" } else { "${env:ProgramFiles(x86)}\Microsoft\Edge\Application\msedge.exe" }
    if (!(Test-Path $path)) { throw "$browser unavailable" }
    if ($id -eq '987654321') {
        $page = Join-Path $env:RUNNER_TEMP 'DIAN-QA.html'
        '<title>DIAN-QA</title><a href="dian://connect/987654321">Open DIAN 987654321</a><br><a href="dian://connect/987654322">Open DIAN 987654322</a>' | Set-Content -Encoding ascii $page
        $url = ([uri]$page).AbsoluteUri
        $profile = Join-Path $env:RUNNER_TEMP "diantest-$browser"
        Start-Process $path -ArgumentList "--new-window --no-first-run --no-default-browser-check --force-renderer-accessibility --user-data-dir=`"$profile`" $url"
    } else {
        Start-Sleep 4
    }
    $clicked = $false
    $root = [System.Windows.Automation.AutomationElement]::RootElement
    $all = [System.Windows.Automation.Condition]::TrueCondition
    $child = [System.Windows.Automation.TreeScope]::Children
    $desc = [System.Windows.Automation.TreeScope]::Descendants
    for ($i=0;$i -lt 30;$i++) {
        Start-Sleep -Seconds 1
        if (Find-Session $id) { return }
        foreach ($w in $root.FindAll($child,$all)) {
            if ($w.Current.Name -notlike "*DIAN-QA*") { continue }
            if ((Get-Process -Id $w.Current.ProcessId).Path -ne $path) { continue }
            $elements = $w.FindAll($desc,$all)
            $prompt = $false
            foreach ($item in $elements) {
                if ($item.Current.Name -match 'DIAN EasyDesk Professional|DIAN-EasyDesk-Professional') { $prompt = $true }
            }
            foreach ($el in $elements) {
                $label = $el.Current.Name
                if ($i -eq 8 -and $el.Current.ControlType.ProgrammaticName -eq 'ControlType.Button') { Write-Host "Browser button: $label" }
                if (!$clicked -and $label -eq "Open DIAN $id" -and $el.Current.ControlType.ProgrammaticName -eq 'ControlType.Hyperlink') {
                    $hwnd = [IntPtr]$w.Current.NativeWindowHandle
                    [void][SessionProbe]::SetForegroundWindow($hwnd)
                    Start-Sleep -Milliseconds 600
                    Write-Host "Foreground browser: $([SessionProbe]::GetForegroundWindow() -eq $hwnd)"
                    $rect = $el.Current.BoundingRectangle
                    if ($rect.IsEmpty -or $el.Current.IsOffscreen -or [SessionProbe]::GetForegroundWindow() -ne $hwnd) { throw 'Test link not visible' }
                    $x = [int]($rect.X + $rect.Width/2)
                    $y = [int]($rect.Y + $rect.Height/2)
                    if (![SessionProbe]::SetCursorPos($x,$y)) { throw 'No input desktop' }
                    Start-Sleep -Milliseconds 250
                    $hit = [System.Windows.Automation.AutomationElement]::FromPoint([System.Windows.Point]::new($x,$y))
                    if ($hit.Current.Name -ne "Open DIAN $id") { throw 'Unexpected click target' }
                    [SessionProbe]::mouse_event(2,0,0,0,[UIntPtr]::Zero)
                    [SessionProbe]::mouse_event(4,0,0,0,[UIntPtr]::Zero)
                    $clicked = $true
                    Write-Host "$browser activated local link"
                    break
                }
                if ($clicked -and ($label -match '^Open (DIAN EasyDesk Professional|DIAN-EasyDesk-Professional(.exe)?)$' -or ($browser -eq 'Edge' -and $prompt -and $label -eq 'Open')) -and $el.Current.ControlType.ProgrammaticName -eq 'ControlType.Button') {
                    $el.GetCurrentPattern([System.Windows.Automation.InvokePattern]::Pattern).Invoke()
                    Write-Host "$browser confirmed DIAN handoff"
                    return
                }
            }
        }
    }
    throw "$browser browser confirmation unavailable"
}
$key = 'HKCU:\Software\Classes\dian'
if (Test-Path 'Registry::HKEY_CLASSES_ROOT\dian') { throw 'Existing handler' }
# Mirror the exact command verified separately by the Flutter registry test.
New-Item $key -ErrorAction Stop | Out-Null
try {
    Set-Item $key -Value 'URL:DIAN EasyDesk Professional'
    New-ItemProperty $key -Name 'URL Protocol' -Value '' -PropertyType String | Out-Null
    New-Item "$key\shell\open\command" -Force -Value ('"'+$exe+'" --dian-url "%1"') | Out-Null
    $first = 0
    foreach ($id in '987654321','987654322') {
        if ($env:DIAN_BROWSER -eq 'Shell') {
            Start-Process "dian://connect/$id"
        } else {
            Open-BrowserLink $env:DIAN_BROWSER $id
        }
        $session = Wait-Session $id
        if ($first -and $session -ne $first) { throw 'New process instead of existing session manager' }
        Write-Host "$env:DIAN_BROWSER opened $id in process $session"
        $first = $session
    }
} finally {
    Remove-Item $key -Recurse -Force
    Get-Process rustdesk -ErrorAction SilentlyContinue | Where-Object Path -eq $client | Stop-Process -Force
}
