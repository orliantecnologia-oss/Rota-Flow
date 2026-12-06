# Gera os icones 1024x1024 e splash logo da RotaFlow com curvas Bezier suaves e safe-zone adaptativa Android (66dp / 108dp)
Add-Type -AssemblyName System.Drawing

$iconDir = Join-Path $PSScriptRoot "..\01_APLICATIVO_CLIENTE\assets\icon"
New-Item -ItemType Directory -Path $iconDir -Force | Out-Null

function Draw-RotaFlowEmblem {
    param(
        [System.Drawing.Graphics]$g,
        [float]$size,
        [System.Drawing.Color]$primaryColor,
        [System.Drawing.Color]$accentColor,
        [System.Drawing.Color]$cutoutColor,
        [float]$scale = 0.56
    )

    $g.SmoothingMode = [System.Drawing.Drawing2D.SmoothingMode]::HighQuality
    $g.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
    $g.PixelOffsetMode = [System.Drawing.Drawing2D.PixelOffsetMode]::HighQuality

    $pad = $size * (1.0 - $scale) / 2.0
    $w = $size * $scale
    $h = $size * $scale

    function Pt([float]$nx, [float]$ny) {
        return [System.Drawing.PointF]::new($pad + ($nx / 64.0) * $w, $pad + ($ny / 56.0) * $h)
    }

    # 1. Sweeping orange route ribbon emerging from bottom-left to top-right
    $roadPath = New-Object System.Drawing.Drawing2D.GraphicsPath
    $roadPath.AddBezier((Pt 5 49), (Pt 14 27), (Pt 31 14), (Pt 58 9))
    $roadPath.AddLine((Pt 58 9), (Pt 60 15))
    $roadPath.AddBezier((Pt 60 15), (Pt 36 22), (Pt 24 32), (Pt 18 49))
    $roadPath.CloseFigure()

    $accentBrush = New-Object System.Drawing.SolidBrush($accentColor)
    $g.FillPath($accentBrush, $roadPath)
    $accentBrush.Dispose()
    $roadPath.Dispose()

    # 2. Smooth dashed road center line along the orange ribbon
    $dashPen = New-Object System.Drawing.Pen($cutoutColor, [float]($w * 0.032))
    $dashPen.StartCap = [System.Drawing.Drawing2D.LineCap]::Round
    $dashPen.EndCap = [System.Drawing.Drawing2D.LineCap]::Round
    $dashPen.DashPattern = [float[]]@(2.0, 2.2)
    $dashPath = New-Object System.Drawing.Drawing2D.GraphicsPath
    $dashPath.AddBezier((Pt 11.5 47.5), (Pt 19 29), (Pt 33 18.5), (Pt 55.5 12))
    $g.DrawPath($dashPen, $dashPath)
    $dashPen.Dispose()
    $dashPath.Dispose()

    # 3. Bold geometric italic "R" with smooth Bezier bowl
    $rPath = New-Object System.Drawing.Drawing2D.GraphicsPath
    $rPath.AddLine((Pt 22 10), (Pt 42 10))
    $rPath.AddBezier((Pt 42 10), (Pt 53 10), (Pt 57 15), (Pt 57 22))
    $rPath.AddBezier((Pt 57 22), (Pt 57 28.5), (Pt 52.5 33), (Pt 46 35))
    $rPath.AddLine((Pt 46 35), (Pt 56 49))
    $rPath.AddLine((Pt 56 49), (Pt 44 49))
    $rPath.AddLine((Pt 44 49), (Pt 36 36.5))
    $rPath.AddLine((Pt 36 36.5), (Pt 30 36.5))
    $rPath.AddLine((Pt 30 36.5), (Pt 26.5 49))
    $rPath.AddLine((Pt 26.5 49), (Pt 16.5 49))
    $rPath.CloseFigure()

    # Subtract inner counter smoothly using FillMode Winding/Alternate
    $rPath.StartFigure()
    $rPath.AddLine((Pt 31.5 17), (Pt 41.5 17))
    $rPath.AddBezier((Pt 41.5 17), (Pt 47 17), (Pt 48.5 19.2), (Pt 48.5 22.5))
    $rPath.AddBezier((Pt 48.5 22.5), (Pt 48.5 26), (Pt 46.5 28.5), (Pt 41.5 28.5))
    $rPath.AddLine((Pt 41.5 28.5), (Pt 29 28.5))
    $rPath.CloseFigure()

    $rPath.FillMode = [System.Drawing.Drawing2D.FillMode]::Alternate
    $primaryBrush = New-Object System.Drawing.SolidBrush($primaryColor)
    $g.FillPath($primaryBrush, $rPath)
    $primaryBrush.Dispose()
    $rPath.Dispose()
}

$size = 1024
$navy = [System.Drawing.Color]::FromArgb(255, 16, 36, 58)
$navyDeep = [System.Drawing.Color]::FromArgb(255, 23, 61, 89)
$orange = [System.Drawing.Color]::FromArgb(255, 242, 140, 56)
$white = [System.Drawing.Color]::FromArgb(255, 255, 255, 255)
$transparent = [System.Drawing.Color]::FromArgb(0, 0, 0, 0)

# 1. Launcher Icon
$bmpIcon = New-Object System.Drawing.Bitmap($size, $size)
$gIcon = [System.Drawing.Graphics]::FromImage($bmpIcon)
$gradBrush = New-Object System.Drawing.Drawing2D.LinearGradientBrush(
    [System.Drawing.Point]::new(0, 0),
    [System.Drawing.Point]::new($size, $size),
    $navy,
    $navyDeep
)
$gIcon.FillRectangle($gradBrush, 0, 0, $size, $size)
$gradBrush.Dispose()
Draw-RotaFlowEmblem -g $gIcon -size $size -primaryColor $white -accentColor $orange -cutoutColor $white -scale 0.62
$gIcon.Dispose()
$bmpIcon.Save((Join-Path $iconDir "icon.png"), [System.Drawing.Imaging.ImageFormat]::Png)
$bmpIcon.Dispose()

# 2. Adaptive Foreground
$bmpFg = New-Object System.Drawing.Bitmap($size, $size)
$gFg = [System.Drawing.Graphics]::FromImage($bmpFg)
$gFg.Clear($transparent)
Draw-RotaFlowEmblem -g $gFg -size $size -primaryColor $white -accentColor $orange -cutoutColor $white -scale 0.56
$gFg.Dispose()
$bmpFg.Save((Join-Path $iconDir "foreground.png"), [System.Drawing.Imaging.ImageFormat]::Png)
$bmpFg.Dispose()

# 3. Adaptive Monochrome
$bmpMono = New-Object System.Drawing.Bitmap($size, $size)
$gMono = [System.Drawing.Graphics]::FromImage($bmpMono)
$gMono.Clear($transparent)
Draw-RotaFlowEmblem -g $gMono -size $size -primaryColor $white -accentColor ([System.Drawing.Color]::FromArgb(210, 255, 255, 255)) -cutoutColor $navy -scale 0.56
$gMono.Dispose()
$bmpMono.Save((Join-Path $iconDir "monochrome.png"), [System.Drawing.Imaging.ImageFormat]::Png)
$bmpMono.Dispose()

# 4. Splash Logo
$bmpSplash = New-Object System.Drawing.Bitmap(512, 512)
$gSplash = [System.Drawing.Graphics]::FromImage($bmpSplash)
$gSplash.Clear($transparent)
Draw-RotaFlowEmblem -g $gSplash -size 512 -primaryColor $white -accentColor $orange -cutoutColor $white -scale 0.68
$gSplash.Dispose()
$bmpSplash.Save((Join-Path $iconDir "splash_logo.png"), [System.Drawing.Imaging.ImageFormat]::Png)
$bmpSplash.Dispose()

Write-Host "Refined icons generated successfully"
