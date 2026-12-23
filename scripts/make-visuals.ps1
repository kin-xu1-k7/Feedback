$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Drawing
$root = Split-Path -Parent $PSScriptRoot
$out = Join-Path $root 'docs\feedback-visualization.png'
$bmp = [Drawing.Bitmap]::new(1500, 690)
$g = [Drawing.Graphics]::FromImage($bmp)
$g.SmoothingMode = [Drawing.Drawing2D.SmoothingMode]::AntiAlias
$g.TextRenderingHint = [Drawing.Text.TextRenderingHint]::AntiAliasGridFit
function roundedPath([float]$x, [float]$y, [float]$w, [float]$h, [float]$r) {
  $path = [Drawing.Drawing2D.GraphicsPath]::new()
  $d = $r * 2
  $path.AddArc($x, $y, $d, $d, 180, 90)
  $path.AddArc($x + $w - $d, $y, $d, $d, 270, 90)
  $path.AddArc($x + $w - $d, $y + $h - $d, $d, $d, 0, 90)
  $path.AddArc($x, $y + $h - $d, $d, $d, 90, 90)
  $path.CloseFigure()
  return $path
}
function FillRoundedRect($graphics, $brush, [float]$x, [float]$y, [float]$w, [float]$h, [float]$r) {
  $path = roundedPath $x $y $w $h $r
  $graphics.FillPath($brush, $path)
  $path.Dispose()
}
function DrawRoundedRect($graphics, $pen, [float]$x, [float]$y, [float]$w, [float]$h, [float]$r) {
  $path = roundedPath $x $y $w $h $r
  $graphics.DrawPath($pen, $path)
  $path.Dispose()
}
$bg = [Drawing.SolidBrush]::new([Drawing.Color]::FromArgb(246, 250, 247))
$g.FillRectangle($bg, 0, 0, 1500, 690)
$ink = [Drawing.Color]::FromArgb(28, 54, 41)
$muted = [Drawing.Color]::FromArgb(99, 119, 106)
$green = [Drawing.Color]::FromArgb(33, 126, 80)
$amber = [Drawing.Color]::FromArgb(190, 137, 45)
$fontTitle = [Drawing.Font]::new('Segoe UI', 23, [Drawing.FontStyle]::Bold)
$fontHead = [Drawing.Font]::new('Segoe UI', 15, [Drawing.FontStyle]::Bold)
$font = [Drawing.Font]::new('Segoe UI', 13)
$fontSmall = [Drawing.Font]::new('Segoe UI', 11)
$brushInk = [Drawing.SolidBrush]::new($ink)
$brushMuted = [Drawing.SolidBrush]::new($muted)
$g.DrawString('Seeded feedback at a glance', $fontTitle, $brushInk, 48, 32)
$g.DrawString('MySQL-derived demonstration output · response threshold: 5', $font, $brushMuted, 50, 72)
$panel = [Drawing.SolidBrush]::new([Drawing.Color]::White)
$panelBorder = [Drawing.Pen]::new([Drawing.Color]::FromArgb(221, 232, 224), 1)
FillRoundedRect $g $panel 40 125 700 515 20
DrawRoundedRect $g $panelBorder 40 125 700 515 20
FillRoundedRect $g $panel 760 125 700 515 20
DrawRoundedRect $g $panelBorder 760 125 700 515 20
$g.DrawString('Responses by teaching assignment', $fontHead, $brushInk, 68, 153)
$g.DrawString('Criterion averages · CSE201 · threshold met', $fontHead, $brushInk, 788, 153)
# response count chart: scale 0 to 6, threshold marker at 5
$labels = @('Dr. Meera Rao · CSE201', 'Prof. Kabir Sen · CSE201', 'Dr. Meera Rao · CSE205')
$counts = @(6, 3, 0)
$barX = 330; $barW = 330; $thresholdX = $barX + [int](5 / 6 * $barW)
$dash = [Drawing.Pen]::new([Drawing.Color]::FromArgb(190, 137, 45), 2); $dash.DashStyle = [Drawing.Drawing2D.DashStyle]::Dash
$g.DrawLine($dash, $thresholdX, 225, $thresholdX, 510)
for ($i=0; $i -lt 3; $i++) {
  $y = 252 + $i * 105
  $g.DrawString($labels[$i], $font, $brushInk, 68, $y)
  FillRoundedRect $g ([Drawing.SolidBrush]::new([Drawing.Color]::FromArgb(232, 239, 234))) $barX ($y + 31) $barW 19 9
  if ($counts[$i] -gt 0) {
    $color = if ($counts[$i] -ge 5) { $green } else { $amber }
    FillRoundedRect $g ([Drawing.SolidBrush]::new($color)) $barX ($y + 31) ([int]($counts[$i] / 6 * $barW)) 19 9
  }
  $g.DrawString("$($counts[$i]) responses", $fontSmall, $brushMuted, $barX, $y + 59)
}
$g.DrawString('5-response minimum', $fontSmall, [Drawing.SolidBrush]::new($amber), $thresholdX - 58, 520)
$g.DrawString('Below threshold: average is suppressed', $fontSmall, $brushMuted, 68, 580)
# criterion averages: CSE201 / assignment with six responses
$criteria = @(@('Clarity',4.0), @('Engagement',5.0), @('Preparedness',4.0), @('Helpfulness',5.0))
$cx = 925; $cw = 390
for ($i=0; $i -lt $criteria.Count; $i++) {
  $y = 238 + $i * 83
  $g.DrawString($criteria[$i][0], $font, $brushInk, 788, $y)
  FillRoundedRect $g ([Drawing.SolidBrush]::new([Drawing.Color]::FromArgb(232, 239, 234))) $cx ($y + 4) $cw 18 9
  FillRoundedRect $g ([Drawing.SolidBrush]::new($green)) $cx ($y + 4) ([int]($criteria[$i][1] / 5 * $cw)) 18 9
  $g.DrawString(('{0:N2} / 5' -f $criteria[$i][1]), $font, $brushInk, 1330, $y - 2)
}
$g.DrawString('Overall mean: 4.50 / 5 · 6 responses', $fontHead, [Drawing.SolidBrush]::new($green), 788, 580)
$bmp.Save($out, [Drawing.Imaging.ImageFormat]::Png)
$g.Dispose(); $bmp.Dispose()
Write-Host "Created $out"
# Render a second report figure: the implemented three-layer architecture.
$arch = [Drawing.Bitmap]::new(1500, 430)
$ag = [Drawing.Graphics]::FromImage($arch)
$ag.SmoothingMode = [Drawing.Drawing2D.SmoothingMode]::AntiAlias
$ag.TextRenderingHint = [Drawing.Text.TextRenderingHint]::AntiAliasGridFit
$ag.Clear([Drawing.Color]::FromArgb(246, 250, 247))
$ag.DrawString('Three-layer system architecture', $fontTitle, $brushInk, 48, 27)
$nodeBrush = [Drawing.SolidBrush]::new([Drawing.Color]::White)
$nodePen = [Drawing.Pen]::new([Drawing.Color]::FromArgb(205, 224, 211), 2)
$nodes = @(@(48, 130, 405, 218), @(548, 130, 405, 218), @(1048, 130, 405, 218))
foreach ($node in $nodes) { FillRoundedRect $ag $nodeBrush $node[0] $node[1] $node[2] $node[3] 22; DrawRoundedRect $ag $nodePen $node[0] $node[1] $node[2] $node[3] 22 }
$ag.DrawString('01  PRESENTATION', $fontSmall, [Drawing.SolidBrush]::new($green), 76, 155)
$ag.DrawString('Browser interface', $fontHead, $brushInk, 76, 190)
$ag.DrawString('Responsive HTML · CSS · JavaScript', $font, $brushMuted, 76, 229)
$ag.DrawString('Role-specific pages and live charts', $fontSmall, $brushMuted, 76, 263)
$ag.DrawString('02  APPLICATION', $fontSmall, [Drawing.SolidBrush]::new($green), 576, 155)
$ag.DrawString('Node.js API', $fontHead, $brushInk, 576, 190)
$ag.DrawString('Authentication · authorization', $font, $brushMuted, 576, 229)
$ag.DrawString('Validation · session · analytics', $fontSmall, $brushMuted, 576, 263)
$ag.DrawString('03  DATA', $fontSmall, [Drawing.SolidBrush]::new($green), 1076, 155)
$ag.DrawString('MySQL 8.0', $fontHead, $brushInk, 1076, 190)
$ag.DrawString('Normalized relational schema', $font, $brushMuted, 1076, 229)
$ag.DrawString('Constraints · views · stored programs', $fontSmall, $brushMuted, 1076, 263)
$arrow = [Drawing.Pen]::new([Drawing.Color]::FromArgb(73, 137, 98), 4)
$arrow.EndCap = [Drawing.Drawing2D.LineCap]::ArrowAnchor
$ag.DrawLine($arrow, 465, 237, 525, 237)
$ag.DrawLine($arrow, 965, 237, 1025, 237)
$ag.DrawString('requests', $fontSmall, $brushMuted, 468, 205)
$ag.DrawString('queries', $fontSmall, $brushMuted, 971, 205)
$arch.Save((Join-Path $root 'docs\system-architecture.png'), [Drawing.Imaging.ImageFormat]::Png)
$ag.Dispose(); $arch.Dispose()
Write-Host "Created $(Join-Path $root 'docs\system-architecture.png')"
# Render a current API snapshot of faculty performance without displaying suppressed means.
$performance = Get-Content (Join-Path $root 'evidence\faculty-performance.json') -Raw | ConvertFrom-Json
$perf = [Drawing.Bitmap]::new(1500, 560)
$pg = [Drawing.Graphics]::FromImage($perf)
$pg.SmoothingMode = [Drawing.Drawing2D.SmoothingMode]::AntiAlias
$pg.TextRenderingHint = [Drawing.Text.TextRenderingHint]::AntiAliasGridFit
$pg.Clear([Drawing.Color]::FromArgb(246, 250, 247))
$pg.DrawString('Faculty performance · current API snapshot', $fontTitle, $brushInk, 48, 32)
$captured = ([DateTime]::Parse($performance.capturedAt)).ToLocalTime().ToString('dd MMM yyyy HH:mm')
$pg.DrawString("Captured from authorized aggregate analytics · $captured · assignment minimum: 5 responses", $font, $brushMuted, 50, 74)
FillRoundedRect $pg $panel 40 125 1420 380 20
DrawRoundedRect $pg $panelBorder 40 125 1420 380 20
$pg.DrawString('Response-weighted average across qualifying assignments · scale 0–5', $fontHead, $brushInk, 72, 155)
$facultyRows = @($performance.groups | Group-Object faculty | Sort-Object Name)
$barX=515; $barW=610; $rowStart=225; $rowGap=115
for($i=0;$i -lt $facultyRows.Count;$i++){
  $row=$facultyRows[$i];$eligible=@($row.Group | Where-Object { !$_.suppressed -and $null -ne $_.average });$y=$rowStart+$i*$rowGap
  $pg.DrawString($row.Name,$fontHead,$brushInk,74,$y)
  if($eligible.Count -gt 0){
    $responses=($eligible|Measure-Object -Property responses -Sum).Sum
    $weighted=0.0;foreach($item in $eligible){$weighted += [double]$item.average * [double]$item.responses};$average=$weighted/[double]$responses
    $pg.DrawString("$($eligible.Count) qualifying assignment(s) · $responses responses",$fontSmall,$brushMuted,74,$y+30)
    FillRoundedRect $pg ([Drawing.SolidBrush]::new([Drawing.Color]::FromArgb(232,239,234))) $barX ($y+4) $barW 24 12
    FillRoundedRect $pg ([Drawing.SolidBrush]::new($green)) $barX ($y+4) ([float]($average/5*$barW)) 24 12
    $pg.DrawString((('{0:N2} / 5' -f $average)), $fontHead, [Drawing.SolidBrush]::new($green), 1170, $y)
  }else{
    $pg.DrawString('No assignment currently meets the response minimum', $fontSmall, $brushMuted, 74, $y+30)
    FillRoundedRect $pg ([Drawing.SolidBrush]::new([Drawing.Color]::FromArgb(232,239,234))) $barX ($y+4) $barW 24 12
    $pg.DrawString('AVERAGE SUPPRESSED', $fontSmall, [Drawing.SolidBrush]::new($amber), 1170, $y+6)
  }
}
$pg.DrawString('Only qualifying assignment averages are included; low-response averages are never inferred or exposed.', $fontSmall, $brushMuted, 74, 450)
$perf.Save((Join-Path $root 'docs\faculty-performance.png'), [Drawing.Imaging.ImageFormat]::Png)
$pg.Dispose();$perf.Dispose()
Write-Host "Created $(Join-Path $root 'docs\faculty-performance.png')"
# Render the captured cumulative trend with the response-volume counts used by the website chart.
$trendData = Get-Content (Join-Path $root 'evidence\performance-trend.json') -Raw | ConvertFrom-Json
$trendImage = [Drawing.Bitmap]::new(1500, 590)
$tg = [Drawing.Graphics]::FromImage($trendImage)
$tg.SmoothingMode = [Drawing.Drawing2D.SmoothingMode]::AntiAlias
$tg.TextRenderingHint = [Drawing.Text.TextRenderingHint]::AntiAliasGridFit
$tg.Clear([Drawing.Color]::FromArgb(246, 250, 247))
$tg.DrawString('Faculty feedback trend · actual aggregate data', $fontTitle, $brushInk, 48, 28)
$trendCaptured = ([DateTime]::Parse($trendData.capturedAt)).ToLocalTime().ToString('dd MMM yyyy HH:mm')
$tg.DrawString("Authorized API snapshot · captured $trendCaptured · points hidden below 5 responses", $font, $brushMuted, 50, 69)
FillRoundedRect $tg $panel 40 112 1420 430 20
DrawRoundedRect $tg $panelBorder 40 112 1420 430 20
$left=130;$right=1385;$top=155;$bottom=390;$volTop=424;$volBottom=482
for($v=0;$v -le 5;$v++){
  $y=$bottom-($v/5)*($bottom-$top)
  $tg.DrawLine([Drawing.Pen]::new([Drawing.Color]::FromArgb(230,237,232),1),$left,$y,$right,$y)
  $tg.DrawString([string]$v,$fontSmall,$brushMuted,84,$y-8)
}
$points=@($trendData.points | Sort-Object date)
$dates=@($points | ForEach-Object {[DateTime]::Parse($_.date).Date} | Select-Object -Unique)
$minDate=$dates[0];$maxDate=$dates[-1]
$coords=[Collections.Generic.List[Drawing.PointF]]::new()
foreach($point in $points){
  $date=[DateTime]::Parse($point.date).Date
  $x=if($maxDate -eq $minDate){($left+$right)/2}else{$left+(($date-$minDate).TotalDays/(($maxDate-$minDate).TotalDays))*($right-$left)}
  $y=$bottom-([double]$point.average/5)*($bottom-$top)
  $coords.Add([Drawing.PointF]::new([float]$x,[float]$y))
  $barHeight=([double]$point.responses/[Math]::Max(5,($points|Measure-Object responses -Maximum).Maximum))*($volBottom-$volTop)
  $tg.FillRectangle([Drawing.SolidBrush]::new([Drawing.Color]::FromArgb(190,220,199)),[float]($x-17),[float]($volBottom-$barHeight),34,[float]$barHeight)
  $tg.DrawString([string]$point.responses,$fontSmall,$brushMuted,[float]($x-9),[float]($volBottom-$barHeight-20))
  $tg.DrawString(([DateTime]::Parse($point.date)).ToString('dd MMM'),$fontSmall,$brushMuted,[float]($x-25),500)
  $tg.DrawString(('{0:N2}' -f [double]$point.average),$fontSmall,[Drawing.SolidBrush]::new($green),[float]($x-17),[float]($y-25))
}
if($coords.Count -gt 1){$trendPen=[Drawing.Pen]::new($green,4);$trendPen.StartCap=[Drawing.Drawing2D.LineCap]::Round;$trendPen.EndCap=[Drawing.Drawing2D.LineCap]::Round;$tg.DrawLines($trendPen,$coords.ToArray())}
for($i=0;$i -lt $coords.Count;$i++){$pt=$coords[$i];$tg.FillEllipse([Drawing.SolidBrush]::new($green),$pt.X-7,$pt.Y-7,14,14);$tg.DrawEllipse([Drawing.Pen]::new([Drawing.Color]::White,3),$pt.X-7,$pt.Y-7,14,14)}
$tg.DrawString('Cumulative mean rating · scale 0–5',$fontSmall,$brushMuted,82,145)
$tg.DrawString('Cumulative responses',$fontSmall,$brushMuted,610,442)
$tg.DrawString('Only threshold-qualified aggregate values are shown; this is a descriptive teaching-feedback measure, not a stock price or faculty ranking.',$fontSmall,$brushMuted,74,520)
$trendImage.Save((Join-Path $root 'docs\performance-trend.png'),[Drawing.Imaging.ImageFormat]::Png)
$tg.Dispose();$trendImage.Dispose()
Write-Host "Created $(Join-Path $root 'docs\performance-trend.png')"
