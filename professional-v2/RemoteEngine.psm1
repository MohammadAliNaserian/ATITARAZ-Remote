Set-StrictMode -Version Latest
function New-DianConnectionRequest {
    param([Parameter(Mandatory)][string]$ClientPath,[Parameter(Mandatory)][string]$PeerId)
    $peer = $PeerId.Trim().Replace(' ','')
    if ($peer -notmatch '^[0-9]{6,16}$') { throw 'Invalid numeric peer ID.' }
    $client = Get-Item -LiteralPath $ClientPath -ErrorAction Stop
    if ($client.PSIsContainer -or $client.Extension -ne '.exe') { throw 'Select a trusted full client executable.' }
    [pscustomobject]@{ FilePath=$client.FullName; WorkingDirectory=$client.DirectoryName; Arguments=@('--connect',$peer) }
}
function Start-DianConnection {
    param([Parameter(Mandatory)][string]$ClientPath,[Parameter(Mandatory)][string]$PeerId)
    $request = New-DianConnectionRequest -ClientPath $ClientPath -PeerId $PeerId
    Start-Process -FilePath $request.FilePath -WorkingDirectory $request.WorkingDirectory -ArgumentList $request.Arguments -ErrorAction Stop
    [pscustomobject]@{ State='LaunchRequested'; SessionVerified=$false }
}
Export-ModuleMember -Function New-DianConnectionRequest,Start-DianConnection
