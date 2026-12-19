$ErrorActionPreference = 'Stop'
$repo = Split-Path -Parent $PSScriptRoot
$build = Join-Path $repo 'build'
$dll = Join-Path $build 'player_bridge.dll'
$js = Join-Path $build 'controls.js'
$html = Join-Path $build 'controls.html'
foreach ($f in @($dll, $js, $html)) {
  if (-not (Test-Path -LiteralPath $f)) { throw "Missing $f. Copy player_bridge.dll, controls.js and controls.html into $build first." }
}
Add-Type -AssemblyName System.IO.Compression.FileSystem
$appDir = 'C:\Program Files\Nuvio\app'
$jar = Get-ChildItem -LiteralPath $appDir -Filter 'composeApp-desktop-*.jar' | Sort-Object LastWriteTime -Descending | Select-Object -First 1
if (-not $jar) { throw "No Nuvio jar found in $appDir" }
$backupDir = Join-Path $env:APPDATA 'Nuvio\backup'
New-Item -ItemType Directory -Force -Path $backupDir | Out-Null
$backup = Join-Path $backupDir ($jar.BaseName + '.before-upscale-update.jar')
if (-not (Test-Path -LiteralPath $backup)) {
  Copy-Item -LiteralPath $jar.FullName -Destination $backup
  Write-Output "BACKUP $backup"
}
$updates = @{
  'native/windows/player_bridge.dll' = $dll
  'player-ui/controls.js' = $js
  'player-ui/controls.html' = $html
}
$zip = [System.IO.Compression.ZipFile]::Open($jar.FullName, 'Update')
try {
  foreach ($name in $updates.Keys) {
    $entry = $zip.GetEntry($name)
    if ($entry) { $entry.Delete() }
    [System.IO.Compression.ZipFileExtensions]::CreateEntryFromFile($zip, $updates[$name], $name, [System.IO.Compression.CompressionLevel]::Optimal) | Out-Null
    Write-Output "REPLACED $name"
  }
} finally {
  $zip.Dispose()
}
Write-Output 'JAR_UPDATE_DONE. Start Nuvio.'
