$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Drawing

$projectRoot = Split-Path -Parent $PSScriptRoot
$dataRoot = Join-Path $projectRoot 'data\raw\amazonbooks'
$outputRoot = Join-Path $PSScriptRoot 'charts'
New-Item -ItemType Directory -Force -Path $outputRoot | Out-Null

$invariant = [Globalization.CultureInfo]::InvariantCulture
$users = @{}
$educationById = @{}
foreach ($row in (Import-Csv -LiteralPath (Join-Path $dataRoot 'education_levels.csv') -Encoding UTF8)) {
    $educationById[$row.educationId] = $row.name
}
foreach ($row in (Import-Csv -LiteralPath (Join-Path $dataRoot 'users.csv') -Encoding UTF8)) {
    $users[$row.UserID] = $row.educationId
}

$books = @{}
foreach ($row in (Import-Csv -LiteralPath (Join-Path $dataRoot 'books.csv') -Encoding UTF8)) {
    if (-not $books.ContainsKey($row.ISBN)) {
        $books[$row.ISBN] = $row.Title
    }
}

$byYear = @{}
$byBook = @{}
$byEducation = @{}
foreach ($row in (Import-Csv -LiteralPath (Join-Path $dataRoot 'ratings.csv') -Encoding UTF8)) {
    $rating = [double]::Parse($row.rating, $invariant)
    $year = ([datetime]::ParseExact($row.datetime, 'yyyy-MM-dd HH:mm:ss', $invariant)).Year
    if (-not $byYear.ContainsKey($year)) {
        $byYear[$year] = @{ Sum = 0.0; Count = 0 }
    }
    $byYear[$year].Sum += $rating
    $byYear[$year].Count++

    if (-not $byBook.ContainsKey($row.ISBN)) {
        $byBook[$row.ISBN] = @{ Sum = 0.0; Count = 0 }
    }
    $byBook[$row.ISBN].Sum += $rating
    $byBook[$row.ISBN].Count++

    $educationId = $users[$row.UserID]
    $educationName = $educationById[$educationId]
    if (-not $byEducation.ContainsKey($educationName)) {
        $byEducation[$educationName] = @{ Sum = 0.0; Count = 0 }
    }
    $byEducation[$educationName].Sum += $rating
    $byEducation[$educationName].Count++
}

$yearItems = @(
    foreach ($year in ($byYear.Keys | Sort-Object)) {
        $group = $byYear[$year]
        [pscustomobject]@{
            Label = [string]$year
            Value = $group.Sum / $group.Count
            Detail = ('{0:N2} avg | {1:N0} ratings' -f ($group.Sum / $group.Count), $group.Count)
        }
    }
)

$topBooks = @(
    $byBook.Keys | ForEach-Object {
        [pscustomobject]@{
            Isbn = $_
            Count = $byBook[$_].Count
            Title = $books[$_]
        }
    } | Sort-Object -Property @{ Expression = 'Count'; Descending = $true }, @{ Expression = 'Title'; Ascending = $true } | Select-Object -First 10
)
$topBookItems = @(
    foreach ($book in $topBooks) {
        $isbn = $book.Isbn
        $group = $byBook[$isbn]
        $title = $books[$isbn]
        if ([string]::IsNullOrWhiteSpace($title)) { $title = $isbn }
        if ($title.Length -gt 48) { $title = $title.Substring(0, 45) + '...' }
        [pscustomobject]@{
            Label = $title
            Value = [double]$group.Count
            Detail = ('{0:N0} ratings | {1:N2} avg' -f $group.Count, ($group.Sum / $group.Count))
        }
    }
)

$educationItems = @(
    foreach ($name in ($byEducation.Keys | Sort-Object)) {
        $group = $byEducation[$name]
        [pscustomobject]@{
            Label = $name
            Value = $group.Sum / $group.Count
            Detail = ('{0:N2} avg | {1:N0} ratings' -f ($group.Sum / $group.Count), $group.Count)
        }
    }
)

$navy = [Drawing.Color]::FromArgb(20, 33, 61)
$blue = [Drawing.Color]::FromArgb(52, 120, 246)
$teal = [Drawing.Color]::FromArgb(21, 156, 142)
$orange = [Drawing.Color]::FromArgb(239, 145, 55)
$muted = [Drawing.Color]::FromArgb(95, 107, 126)
$panel = [Drawing.Color]::FromArgb(248, 250, 253)
$grid = [Drawing.Color]::FromArgb(225, 231, 240)

function Draw-PanelChart {
    param(
        [Drawing.Graphics]$Graphics,
        [int]$X,
        [int]$Y,
        [int]$Width,
        [int]$Height,
        [string]$Title,
        [string]$Subtitle,
        [object[]]$Items,
        [Drawing.Color]$BarColor,
        [int]$LabelWidth,
        [double]$ScaleMaximum = 0
    )

    $panelBrush = New-Object Drawing.SolidBrush($panel)
    $borderPen = New-Object Drawing.Pen($grid, 1)
    $titleFont = New-Object Drawing.Font('Segoe UI', 19, [Drawing.FontStyle]::Bold)
    $subtitleFont = New-Object Drawing.Font('Segoe UI', 10, [Drawing.FontStyle]::Regular)
    $labelFont = New-Object Drawing.Font('Segoe UI', 10, [Drawing.FontStyle]::Regular)
    $valueFont = New-Object Drawing.Font('Segoe UI', 9, [Drawing.FontStyle]::Bold)
    $titleBrush = New-Object Drawing.SolidBrush($navy)
    $mutedBrush = New-Object Drawing.SolidBrush($muted)
    $barBrush = New-Object Drawing.SolidBrush($BarColor)
    $Graphics.FillRectangle($panelBrush, $X, $Y, $Width, $Height)
    $Graphics.DrawRectangle($borderPen, $X, $Y, $Width, $Height)
    $Graphics.DrawString($Title, $titleFont, $titleBrush, $X + 24, $Y + 18)
    $Graphics.DrawString($Subtitle, $subtitleFont, $mutedBrush, $X + 25, $Y + 53)

    $maxValue = 0.0
    foreach ($item in $Items) {
        if ([double]$item.Value -gt $maxValue) { $maxValue = [double]$item.Value }
    }
    if ($ScaleMaximum -gt 0) {
        $maxValue = $ScaleMaximum
    } elseif ($maxValue -le 0) {
        $maxValue = 1
    }
    $rowAreaTop = $Y + 91
    $rowAreaHeight = $Height - 108
    $rowHeight = [math]::Max(25, [int]($rowAreaHeight / [math]::Max(1, $Items.Count)))
    $barHeight = [math]::Max(12, [int]($rowHeight * 0.48))
    $barX = $X + $LabelWidth
    $detailWidth = 205
    $barWidth = [math]::Max(40, $Width - $LabelWidth - $detailWidth - 54)

    for ($i = 0; $i -lt $Items.Count; $i++) {
        $item = $Items[$i]
        $rowY = $rowAreaTop + ($i * $rowHeight)
        $label = [string]$item.Label
        $labelArea = [Drawing.RectangleF]::new([single]($X + 24), [single]$rowY, [single]($LabelWidth - 32), [single]$rowHeight)
        $format = New-Object Drawing.StringFormat
        $format.Alignment = [Drawing.StringAlignment]::Far
        $format.LineAlignment = [Drawing.StringAlignment]::Center
        $Graphics.DrawString($label, $labelFont, $titleBrush, $labelArea, $format)

        $trackY = $rowY + [int](($rowHeight - $barHeight) / 2)
        $trackBrush = New-Object Drawing.SolidBrush([Drawing.Color]::FromArgb(232, 237, 245))
        $Graphics.FillRectangle($trackBrush, $barX, $trackY, $barWidth, $barHeight)
        $drawWidth = [math]::Max(2, [int]($barWidth * ([double]$item.Value / $maxValue)))
        $Graphics.FillRectangle($barBrush, $barX, $trackY, $drawWidth, $barHeight)
        $Graphics.DrawString([string]$item.Detail, $valueFont, $mutedBrush, $barX + $barWidth + 10, $rowY + 2)
        $trackBrush.Dispose()
        $format.Dispose()
    }

    $panelBrush.Dispose()
    $borderPen.Dispose()
    $titleFont.Dispose()
    $subtitleFont.Dispose()
    $labelFont.Dispose()
    $valueFont.Dispose()
    $titleBrush.Dispose()
    $mutedBrush.Dispose()
    $barBrush.Dispose()
}

function Save-Chart {
    param([string]$Path, [string]$Title, [string]$Subtitle, [object[]]$Items, [Drawing.Color]$Color, [int]$LabelWidth, [double]$ScaleMaximum = 0)
    $width = 1500
    $height = [math]::Max(650, 140 + ($Items.Count * 46))
    $bitmap = New-Object Drawing.Bitmap($width, $height)
    $graphics = [Drawing.Graphics]::FromImage($bitmap)
    $graphics.SmoothingMode = [Drawing.Drawing2D.SmoothingMode]::AntiAlias
    $graphics.TextRenderingHint = [Drawing.Text.TextRenderingHint]::ClearTypeGridFit
    $graphics.Clear([Drawing.Color]::White)
    Draw-PanelChart $graphics 28 24 ($width - 56) ($height - 48) $Title $Subtitle $Items $Color $LabelWidth $ScaleMaximum
    $bitmap.Save($Path, [Drawing.Imaging.ImageFormat]::Png)
    $graphics.Dispose()
    $bitmap.Dispose()
}

Save-Chart (Join-Path $outputRoot 'ratings_by_year.png') 'Average rating by year' 'Average rating on a 1-5 scale; labels also show the number of ratings.' $yearItems $blue 230 5
Save-Chart (Join-Path $outputRoot 'top_rated_books.png') 'Top 10 most-rated books' 'Books ranked by rating count; labels also show their average score.' $topBookItems $teal 520
Save-Chart (Join-Path $outputRoot 'rating_by_education.png') 'Average rating by education' 'Average rating on a 1-5 scale; labels also show the number of ratings.' $educationItems $orange 370 5

$dashboard = New-Object Drawing.Bitmap(1800, 1740)
$dashboardGraphics = [Drawing.Graphics]::FromImage($dashboard)
$dashboardGraphics.SmoothingMode = [Drawing.Drawing2D.SmoothingMode]::AntiAlias
$dashboardGraphics.TextRenderingHint = [Drawing.Text.TextRenderingHint]::ClearTypeGridFit
$dashboardGraphics.Clear([Drawing.Color]::White)
$headerFont = New-Object Drawing.Font('Segoe UI', 26, [Drawing.FontStyle]::Bold)
$headerBrush = New-Object Drawing.SolidBrush($navy)
$dashboardGraphics.DrawString('AmazonBooks | Rating dashboard', $headerFont, $headerBrush, 36, 20)
Draw-PanelChart $dashboardGraphics 30 82 1740 385 'Average rating by year' 'Average rating on a 1-5 scale; labels also show the number of ratings.' $yearItems $blue 300 5
Draw-PanelChart $dashboardGraphics 30 485 1740 760 'Top 10 most-rated books' 'Books ranked by rating count; labels also show their average score.' $topBookItems $teal 620
Draw-PanelChart $dashboardGraphics 30 1263 1740 445 'Average rating by education' 'Average rating on a 1-5 scale; labels also show the number of ratings.' $educationItems $orange 430 5
$dashboard.Save((Join-Path $outputRoot 'amazonbooks_dashboard.png'), [Drawing.Imaging.ImageFormat]::Png)
$headerFont.Dispose()
$headerBrush.Dispose()
$dashboardGraphics.Dispose()
$dashboard.Dispose()

Get-ChildItem -LiteralPath $outputRoot -Filter '*.png' | Select-Object Name, Length
