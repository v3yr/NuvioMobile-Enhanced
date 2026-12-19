$ErrorActionPreference = 'Stop'
# FSRCNNX_x2_56 ships with a 1.400 upscale-ratio condition in all 54 passes.
# 1080p -> 1440p is 1.33x, so the shader would not run. Lower it to 1.300
# (the threshold FSRCNNX 16 already uses), like the iOS Overkill adjustment.
$p = Join-Path $env:APPDATA 'Nuvio\shaders\FSRCNNX_x2_56-16-4-1.glsl'
if (-not (Test-Path -LiteralPath $p)) { throw "Missing $p. Put the shader in %APPDATA%\Nuvio\shaders first." }
$lines = Get-Content -LiteralPath $p
$new = @()
$changed = 0
foreach ($line in $lines) {
  if ($line.StartsWith('//!WHEN')) {
    $want = '//!WHEN OUTPUT.w LUMA.w / 1.300 > OUTPUT.h LUMA.h / 1.300 > *'
    if ($line -ne $want) { $changed++ }
    $new += $want
  } else {
    $new += $line
  }
}
Set-Content -LiteralPath $p -Value $new -Encoding ASCII
Write-Output "Updated $changed WHEN lines in $p"
