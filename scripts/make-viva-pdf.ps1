$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$source = Join-Path $root 'Viva_Guide.md'
$output = Join-Path $root 'Viva_Guide.pdf'

function Escape-PdfText([string]$Text) {
    $ascii = [Text.StringBuilder]::new()
    foreach ($ch in $Text.ToCharArray()) {
        $n = [int]$ch
        if ($n -ge 32 -and $n -le 126) { [void]$ascii.Append($ch) }
        elseif ($n -eq 0x2019 -or $n -eq 0x2018) { [void]$ascii.Append("'") }
        elseif ($n -eq 0x2014 -or $n -eq 0x2013) { [void]$ascii.Append('-') }
        elseif ($n -eq 0x2192) { [void]$ascii.Append('->') }
        elseif ($n -eq 0x2265) { [void]$ascii.Append('>=') }
        elseif ($n -eq 0x2011) { [void]$ascii.Append('-') }
        elseif ($n -eq 0x2022) { [void]$ascii.Append('*') }
        else { [void]$ascii.Append('?') }
    }
    return $ascii.ToString().Replace('\','\\').Replace('(','\(').Replace(')','\)')
}

$pages = [Collections.Generic.List[Collections.Generic.List[string]]]::new()
$page = [Collections.Generic.List[string]]::new()
$y = 790
function New-Page {
    $script:page = [Collections.Generic.List[string]]::new()
    $script:y = 790
    $script:pages.Add($script:page)
}
function Add-Line([string]$Text,[string]$Font='F1',[int]$Size=10,[int]$Gap=14) {
    if ($script:y -lt 58) { New-Page }
    $escaped = Escape-PdfText $Text
    $script:page.Add("BT /$Font $Size Tf 48 $script:y Td ($escaped) Tj ET")
    $script:y -= $Gap
}
function Add-Text([string]$Text,[int]$Size=10,[string]$Font='F1',[int]$Gap=14) {
    $width = if ($Size -ge 18) { 54 } elseif ($Size -ge 14) { 72 } else { 96 }
    $words = $Text -split '\s+'
    $line = ''
    foreach ($word in $words) {
        if (!$word) { continue }
        $candidate = if ($line) { "$line $word" } else { $word }
        if ($candidate.Length -gt $width -and $line) { Add-Line $line $Font $Size $Gap; $line = $word }
        else { $line = $candidate }
    }
    if ($line) { Add-Line $line $Font $Size $Gap }
}

New-Page
foreach ($raw in Get-Content $source -Encoding UTF8) {
    $line = $raw.Trim()
    if (!$line) { $y -= 5; continue }
    $line = $line -replace '\*\*','' -replace '`',''
    if ($line -match '^# (.+)$') { Add-Text $Matches[1] 20 'F2' 27; $y -= 4; continue }
    if ($line -match '^## (.+)$') { Add-Text $Matches[1] 15 'F2' 21; $y -= 2; continue }
    if ($line -match '^### (.+)$') { Add-Text $Matches[1] 11 'F2' 16; continue }
    if ($line -match '^- (.+)$') { Add-Text "- $($Matches[1])" 9 'F1' 12; continue }
    if ($line -match '^\d+\. (.+)$') { Add-Text $line 9 'F1' 12; continue }
    if ($line -match '^Browser \(') { Add-Text $line 9 'F2' 13; continue }
    Add-Text $line 9 'F1' 12
}

# Build a small PDF directly with the standard Helvetica fonts; no package download is needed.
$objects = [Collections.Generic.List[byte[]]]::new()
function Add-Object([string]$Value) { $objects.Add([Text.Encoding]::ASCII.GetBytes($Value)); return $objects.Count }
$catalogId = 1; $pagesId = 2; $fontNormalId = 3; $fontBoldId = 4
$pageIds = [Collections.Generic.List[int]]::new()
$contentIds = [Collections.Generic.List[int]]::new()
$objects.Add([byte[]]::new(0)) | Out-Null
$objects.Add([byte[]]::new(0)) | Out-Null
$objects.Add([byte[]]::new(0)) | Out-Null
$objects.Add([byte[]]::new(0)) | Out-Null
foreach ($p in $pages) {
    $content = [Collections.Generic.List[string]]::new()
    $content.Add('0.12 0.22 0.32 rg')
    $content.Add('0.12 0.22 0.32 RG 48 816 m 547 816 l S')
    foreach ($op in $p) { $content.Add($op) }
    $content.Add('0.35 0.40 0.46 rg')
    $content.Add("BT /F1 8 Tf 48 28 Td (Student Feedback Platform - Viva Guide | Page $($pageIds.Count + 1)) Tj ET")
    $stream = [Text.Encoding]::ASCII.GetBytes(($content -join "`n"))
    $streamObj = "<< /Length $($stream.Length) >>`nstream`n" + [Text.Encoding]::ASCII.GetString($stream) + "`nendstream"
    $objects.Add([Text.Encoding]::ASCII.GetBytes($streamObj)); $contentIds.Add($objects.Count)
    $pageObj = "<< /Type /Page /Parent 2 0 R /MediaBox [0 0 595 842] /Resources << /Font << /F1 3 0 R /F2 4 0 R >> >> /Contents $($objects.Count) 0 R >>"
    $objects.Add([Text.Encoding]::ASCII.GetBytes($pageObj)); $pageIds.Add($objects.Count)
}
$objects[0] = [Text.Encoding]::ASCII.GetBytes('<< /Type /Catalog /Pages 2 0 R >>')
$kids = ($pageIds | ForEach-Object { "$_ 0 R" }) -join ' '
$objects[1] = [Text.Encoding]::ASCII.GetBytes("<< /Type /Pages /Kids [$kids] /Count $($pageIds.Count) >>")
$objects[2] = [Text.Encoding]::ASCII.GetBytes('<< /Type /Font /Subtype /Type1 /BaseFont /Helvetica /Encoding /WinAnsiEncoding >>')
$objects[3] = [Text.Encoding]::ASCII.GetBytes('<< /Type /Font /Subtype /Type1 /BaseFont /Helvetica-Bold /Encoding /WinAnsiEncoding >>')

$buffer = [IO.MemoryStream]::new()
$writer = [IO.BinaryWriter]::new($buffer)
$writer.Write([Text.Encoding]::ASCII.GetBytes("%PDF-1.4`n%Viva guide`n"))
$offsets = [Collections.Generic.List[long]]::new(); $offsets.Add(0)
for ($i=0; $i -lt $objects.Count; $i++) {
    $offsets.Add($buffer.Position)
    $writer.Write([Text.Encoding]::ASCII.GetBytes("$($i+1) 0 obj`n"))
    $writer.Write($objects[$i]); $writer.Write([Text.Encoding]::ASCII.GetBytes("`nendobj`n"))
}
$xref = $buffer.Position
$writer.Write([Text.Encoding]::ASCII.GetBytes("xref`n0 $($objects.Count+1)`n0000000000 65535 f `n"))
for ($i=1; $i -lt $offsets.Count; $i++) { $writer.Write([Text.Encoding]::ASCII.GetBytes(('{0:D10} 00000 n ' -f $offsets[$i]) + "`n")) }
$writer.Write([Text.Encoding]::ASCII.GetBytes("trailer`n<< /Size $($objects.Count+1) /Root 1 0 R >>`nstartxref`n$xref`n%%EOF`n"))
$writer.Flush()
[IO.File]::WriteAllBytes($output,$buffer.ToArray())
$writer.Dispose(); $buffer.Dispose()
Write-Host "Created $output with $($pages.Count) pages."
