# Windows PowerShell 5.1; run as current user, not administrator.
Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing
$form = New-Object Windows.Forms.Form
$form.Text = 'DIAN EasyDesk Professional - Connection Test'
$form.ClientSize = New-Object Drawing.Size(530,220)
$form.StartPosition = 'CenterScreen'
$label = New-Object Windows.Forms.Label
$label.Text = 'Select trusted full RustDesk client (not Quick Support):'
$label.SetBounds(15,15,500,24)
$path = New-Object Windows.Forms.TextBox
$path.SetBounds(15,45,410,25)
$browse = New-Object Windows.Forms.Button
$browse.Text = 'Browse'
$browse.SetBounds(435,43,80,28)
$browse.Add_Click({
  $dialog = New-Object Windows.Forms.OpenFileDialog
  $dialog.Filter = 'Executable (*.exe)|*.exe'
  if ($dialog.ShowDialog() -eq 'OK') { $path.Text = $dialog.FileName }
  $dialog.Dispose()
})
$idLabel = New-Object Windows.Forms.Label
$idLabel.Text = 'Authorized remote numeric ID:'
$idLabel.SetBounds(15,83,500,24)
$id = New-Object Windows.Forms.TextBox
$id.SetBounds(15,110,250,25)
$connect = New-Object Windows.Forms.Button
$connect.Text = 'Connect'
$connect.SetBounds(280,108,235,30)
$status = New-Object Windows.Forms.Label
$status.SetBounds(15,155,500,55)
$status.Text = 'Verify server and public key in the full client before connecting.'
$connect.Add_Click({
  try {
    $peer = $id.Text.Trim() -replace ' ', ''
    if ($peer -notmatch '^[0-9]{6,16}$') { throw 'Enter a numeric remote ID (6-16 digits).' }
    $exe = Get-Item -LiteralPath $path.Text -ErrorAction Stop
    if ($exe.PSIsContainer -or $exe.Extension -ne '.exe') { throw 'Select an executable file.' }
    Start-Process -FilePath $exe.FullName -ArgumentList @('--connect', $peer) -WorkingDirectory $exe.DirectoryName -ErrorAction Stop
    $status.Text = 'Launch requested. Confirm authentication and remote control in the client.'
  } catch { $status.Text = $_.Exception.Message }
})
$form.Controls.AddRange(@($label,$path,$browse,$idLabel,$id,$connect,$status))
[void]$form.ShowDialog()
$form.Dispose()
