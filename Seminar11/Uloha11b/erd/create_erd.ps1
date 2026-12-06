$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Drawing

$outputPath = Join-Path $PSScriptRoot 'amazonbooks_star.png'
$bitmap = New-Object Drawing.Bitmap(1800, 1120)
$graphics = [Drawing.Graphics]::FromImage($bitmap)
$graphics.SmoothingMode = [Drawing.Drawing2D.SmoothingMode]::AntiAlias
$graphics.TextRenderingHint = [Drawing.Text.TextRenderingHint]::ClearTypeGridFit
$graphics.Clear([Drawing.Color]::White)

$navy = [Drawing.Color]::FromArgb(20, 33, 61)
$blue = [Drawing.Color]::FromArgb(52, 120, 246)
$light = [Drawing.Color]::FromArgb(246, 249, 253)
$line = [Drawing.Color]::FromArgb(120, 137, 161)
$white = [Drawing.Color]::White
$titleFont = New-Object Drawing.Font('Segoe UI', 27, [Drawing.FontStyle]::Bold)
$subtitleFont = New-Object Drawing.Font('Segoe UI', 12, [Drawing.FontStyle]::Regular)
$headerFont = New-Object Drawing.Font('Segoe UI', 15, [Drawing.FontStyle]::Bold)
$bodyFont = New-Object Drawing.Font('Segoe UI', 11, [Drawing.FontStyle]::Regular)
$smallFont = New-Object Drawing.Font('Segoe UI', 10, [Drawing.FontStyle]::Bold)
$titleBrush = New-Object Drawing.SolidBrush($navy)
$whiteBrush = New-Object Drawing.SolidBrush($white)
$bodyBrush = New-Object Drawing.SolidBrush([Drawing.Color]::FromArgb(50, 62, 80))
$headerBrush = New-Object Drawing.SolidBrush($blue)
$cardBrush = New-Object Drawing.SolidBrush($light)
$borderPen = New-Object Drawing.Pen([Drawing.Color]::FromArgb(195, 207, 223), 1)
$relationPen = New-Object Drawing.Pen($line, 2)

$graphics.DrawString('AmazonBooks | Dimensional model', $titleFont, $titleBrush, 40, 22)
$graphics.DrawString('Gold layer - rating grain; user dimension history is tracked as SCD Type 2.', $subtitleFont, $bodyBrush, 43, 64)

function Draw-Entity {
    param([int]$X, [int]$Y, [int]$Width, [string]$Name, [string[]]$Fields)
    $height = 48 + ($Fields.Count * 28) + 10
    $graphics.FillRectangle($cardBrush, $X, $Y, $Width, $height)
    $graphics.DrawRectangle($borderPen, $X, $Y, $Width, $height)
    $graphics.FillRectangle($headerBrush, $X, $Y, $Width, 38)
    $graphics.DrawString($Name, $headerFont, $whiteBrush, $X + 12, $Y + 6)
    for ($i = 0; $i -lt $Fields.Count; $i++) {
        $graphics.DrawString($Fields[$i], $bodyFont, $bodyBrush, $X + 12, $Y + 46 + ($i * 28))
    }
    return $height
}

function Draw-Relation {
    param([int]$X1, [int]$Y1, [int]$X2, [int]$Y2, [string]$Label, [int]$LabelX, [int]$LabelY)
    $graphics.DrawLine($relationPen, $X1, $Y1, $X2, $Y2)
    $graphics.DrawString($Label, $smallFont, $bodyBrush, $LabelX, $LabelY)
}

function Draw-Path {
    param([Drawing.Point[]]$Points, [string]$Label, [int]$LabelX, [int]$LabelY)
    $graphics.DrawLines($relationPen, $Points)
    $graphics.DrawString($Label, $smallFont, $bodyBrush, $LabelX, $LabelY)
}

# Draw links before cards so the entity boxes stay legible.
Draw-Relation 478 510 650 510 '1 : many' 510 488
Draw-Relation 900 288 900 372 '1 : many' 915 320
Draw-Relation 1350 510 1150 510 '1 : many' 1190 488
Draw-Path @(
    [Drawing.Point]::new(478, 180),
    [Drawing.Point]::new(610, 180),
    [Drawing.Point]::new(610, 88),
    [Drawing.Point]::new(1400, 88),
    [Drawing.Point]::new(1400, 108)
) 'many : 1' 1010 90
Draw-Path @(
    [Drawing.Point]::new(45, 255),
    [Drawing.Point]::new(20, 255),
    [Drawing.Point]::new(20, 820),
    [Drawing.Point]::new(45, 820)
) 'many : 1' 25 640

Draw-Entity 45 390 433 'DIM_BOOK' @('PK  isbn', 'title', 'author', 'publication_year', 'publisher') | Out-Null
Draw-Entity 650 372 500 'FACT_RATING' @('PK  rating_id', 'FK  isbn', 'FK  user_key', 'FK  date_key', 'FK  time_key', 'rating (1-5)', 'rated_at') | Out-Null
Draw-Entity 1320 390 433 'DIM_TIME' @('PK  time_key', 'full_time', 'hour_number', 'minute_number') | Out-Null
Draw-Entity 650 108 500 'DIM_DATE' @('PK  date_key', 'full_date', 'day_name, day_of_week', 'month_name, month_number', 'quarter_number, year_number') | Out-Null
Draw-Entity 45 108 433 'DIM_USER (SCD2)' @('PK  user_key (snapshot version)', 'user_id, name, age, gender', 'FK  occupation_id', 'FK  education_id', 'valid_from, valid_to, is_current') | Out-Null
Draw-Entity 1320 108 433 'DIM_EDUCATION' @('PK  education_id', 'education_name') | Out-Null
Draw-Entity 45 790 433 'DIM_OCCUPATION' @('PK  occupation_id', 'occupation_name') | Out-Null

$legendFont = New-Object Drawing.Font('Segoe UI', 10, [Drawing.FontStyle]::Regular)
$graphics.DrawString('PK = primary key   FK = foreign key   |   Reporting marts aggregate gold.fact_rating.', $legendFont, $bodyBrush, 45, 1045)
$bitmap.Save($outputPath, [Drawing.Imaging.ImageFormat]::Png)

$graphics.Dispose()
$bitmap.Dispose()
$titleFont.Dispose()
$subtitleFont.Dispose()
$headerFont.Dispose()
$bodyFont.Dispose()
$smallFont.Dispose()
$legendFont.Dispose()
$titleBrush.Dispose()
$whiteBrush.Dispose()
$bodyBrush.Dispose()
$headerBrush.Dispose()
$cardBrush.Dispose()
$borderPen.Dispose()
$relationPen.Dispose()
Get-Item -LiteralPath $outputPath | Select-Object Name, Length
