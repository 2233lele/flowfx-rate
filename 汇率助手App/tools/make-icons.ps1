param(
  [string]$Source     = 'C:\Users\zipfu\Doubao\chats\2026-12-09\new-chat-4\头像-图标1024.png',
  [string]$SourceRound= 'C:\Users\zipfu\Doubao\chats\2026-12-09\new-chat-4\头像-图标1024-圆形.png',
  [string]$ResDir     = 'C:\Users\zipfu\Doubao\chats\2026-12-09\new-chat-4\汇率助手App\res'
)

Add-Type -AssemblyName System.Drawing

function Export-Png {
  param([string]$Src, [string]$Dst, [int]$Size, [double]$Scale = 1.0)
  $img = [System.Drawing.Image]::FromFile($Src)
  $bmp = New-Object System.Drawing.Bitmap($Size, $Size, [System.Drawing.Imaging.PixelFormat]::Format32bppArgb)
  $g = [System.Drawing.Graphics]::FromImage($bmp)
  $g.Clear([System.Drawing.Color]::Transparent)
  $g.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
  $g.CompositingQuality = [System.Drawing.Drawing2D.CompositingQuality]::HighQuality
  $g.PixelOffsetMode = [System.Drawing.Drawing2D.PixelOffsetMode]::HighQuality
  $g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::HighQuality
  $inner = [int][Math]::Round($Size * $Scale)
  $off = [int][Math]::Floor(($Size - $inner) / 2)
  $g.DrawImage($img, $off, $off, $inner, $inner)
  $g.Dispose()
  $dir = Split-Path -Parent $Dst
  if(-not (Test-Path $dir)) { New-Item -ItemType Directory -Force -Path $dir | Out-Null }
  $bmp.Save($Dst, [System.Drawing.Imaging.ImageFormat]::Png)
  $bmp.Dispose()
  $img.Dispose()
}

$densities = @(
  @{ dir = 'mipmap-mdpi';    legacy = 48;  fg = 108 },
  @{ dir = 'mipmap-hdpi';    legacy = 72;  fg = 162 },
  @{ dir = 'mipmap-xhdpi';   legacy = 96;  fg = 216 },
  @{ dir = 'mipmap-xxhdpi';  legacy = 144; fg = 324 },
  @{ dir = 'mipmap-xxxhdpi'; legacy = 192; fg = 432 }
)

foreach($d in $densities){
  $base = Join-Path $ResDir $d.dir
  Export-Png -Src $Source      -Dst (Join-Path $base 'ic_launcher.png')          -Size $d.legacy -Scale 1.0
  Export-Png -Src $SourceRound -Dst (Join-Path $base 'ic_launcher_round.png')    -Size $d.legacy -Scale 1.0
  Export-Png -Src $SourceRound -Dst (Join-Path $base 'ic_launcher_foreground.png') -Size $d.fg   -Scale 0.70
}

Export-Png -Src $SourceRound -Dst (Join-Path $ResDir 'drawable-xxhdpi\splash_logo.png') -Size 360 -Scale 1.0

Write-Output 'icons done'
Get-ChildItem $ResDir -Recurse -Filter '*.png' | ForEach-Object { Write-Output ($_.FullName.Replace($ResDir, '') + '  ' + $_.Length) }
