param(
    [string]$OutputName = 'report_output\Student_Feedback_RDBMS_Lab_Report.docx',
    [string]$SourceName = 'Student_Feedback_RDBMS_Lab_Report.md'
)
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.IO.Compression
Add-Type -AssemblyName System.IO.Compression.FileSystem
Add-Type -AssemblyName System.Drawing
$root = Split-Path -Parent $PSScriptRoot
$tmp = Join-Path $root 'report_output\docx-build'
if (Test-Path $tmp) { Remove-Item $tmp -Recurse -Force }
New-Item -ItemType Directory -Force -Path (Join-Path $tmp 'word\_rels'), (Join-Path $tmp '_rels') | Out-Null
function Write-Part([string]$RelativePath, [string]$Text) {
    $path = Join-Path $tmp $RelativePath
    $parent = Split-Path -Parent $path
    New-Item -ItemType Directory -Force -Path $parent | Out-Null
    [IO.File]::WriteAllText($path, $Text, [Text.UTF8Encoding]::new($false))
}
function Escape-Xml([string]$Value) { [System.Security.SecurityElement]::Escape($Value) }
$body = [Text.StringBuilder]::new()
$titleLine = Get-Content (Join-Path $root $SourceName) -Encoding utf8 | Where-Object { $_ -match '^# ' } | Select-Object -First 1
$title = Escape-Xml (($titleLine -replace '^# ', '').Trim())
[void]$body.Append('<w:p><w:pPr><w:jc w:val="center"/><w:spacing w:before="1800" w:after="220"/></w:pPr><w:r><w:rPr><w:b/><w:sz w:val="34"/><w:color w:val="17304F"/></w:rPr><w:t>RDBMS PROJECT REPORT</w:t></w:r></w:p>')
[void]$body.Append('<w:p><w:pPr><w:jc w:val="center"/><w:spacing w:after="240"/></w:pPr><w:r><w:rPr><w:b/><w:sz w:val="30"/><w:color w:val="176B4A"/></w:rPr><w:t>'+ $title +'</w:t></w:r></w:p>')
[void]$body.Append('<w:p><w:pPr><w:jc w:val="center"/><w:spacing w:after="360"/></w:pPr><w:r><w:rPr><w:sz w:val="22"/></w:rPr><w:t>Manipal University Jaipur - B.Tech Computer Science and Engineering</w:t></w:r></w:p>')
[void]$body.Append('<w:tbl><w:tblPr><w:tblW w:w="0" w:type="auto"/><w:tblBorders><w:top w:val="single" w:sz="4" w:color="D9E2E8"/><w:left w:val="single" w:sz="4" w:color="D9E2E8"/><w:bottom w:val="single" w:sz="4" w:color="D9E2E8"/><w:right w:val="single" w:sz="4" w:color="D9E2E8"/><w:insideH w:val="single" w:sz="4" w:color="D9E2E8"/><w:insideV w:val="single" w:sz="4" w:color="D9E2E8"/></w:tblBorders></w:tblPr>')
foreach ($row in @(@('Student Name','[Enter Student Name]'),@('Roll / Registration Number','[Enter Roll / Registration Number]'),@('Course Code','[Enter Course Code]'),@('Faculty / Supervisor','[Enter Faculty Name]'),@('Department','Computer Science and Engineering'),@('Academic Session','[Enter Academic Session]'),@('Submission Date','[Enter Submission Date]'))) {
    $left = Escape-Xml $row[0]; $right = Escape-Xml $row[1]
    [void]$body.Append('<w:tr><w:tc><w:tcPr><w:shd w:fill="EAF0F4"/></w:tcPr><w:p><w:r><w:rPr><w:b/></w:rPr><w:t>'+ $left +'</w:t></w:r></w:p></w:tc><w:tc><w:p><w:r><w:t>'+ $right +'</w:t></w:r></w:p></w:tc></w:tr>')
}
[void]$body.Append('</w:tbl><w:p><w:pPr><w:jc w:val="center"/><w:spacing w:before="420"/></w:pPr><w:r><w:rPr><w:i/><w:color w:val="66776F"/></w:rPr><w:t>Editable academic submission template</w:t></w:r></w:p><w:p><w:r><w:br w:type="page"/></w:r></w:p>')

$imageLinks = [Collections.Generic.List[object]]::new()
$imageNumber = 0
$inCode = $false
$lines = Get-Content (Join-Path $root $SourceName) -Encoding utf8
$tableActive = $false
$tableRows = [Text.StringBuilder]::new()
foreach ($line in $lines) {
    if ($line -match '^# Certificate$') { $inReport = $true }
    if (!$inReport) { continue }
    if (!$inCode -and $line.TrimStart().StartsWith('|')) {
        $cells = @($line.Trim().Trim('|').Split('|') | ForEach-Object { $_.Trim() })
        if (($cells | Where-Object { $_ -notmatch '^:?-{3,}:?$' }).Count -gt 0) {
            if (!$tableActive) {
                $tableActive = $true
                [void]$tableRows.Append('<w:tbl><w:tblPr><w:tblW w:w="0" w:type="auto"/><w:tblBorders><w:top w:val="single" w:sz="4" w:color="C9D8D0"/><w:left w:val="single" w:sz="4" w:color="C9D8D0"/><w:bottom w:val="single" w:sz="4" w:color="C9D8D0"/><w:right w:val="single" w:sz="4" w:color="C9D8D0"/><w:insideH w:val="single" w:sz="4" w:color="C9D8D0"/><w:insideV w:val="single" w:sz="4" w:color="C9D8D0"/></w:tblBorders></w:tblPr>')
            }
            $isHeader = $tableRows.Length -eq ('<w:tbl><w:tblPr><w:tblW w:w="0" w:type="auto"/><w:tblBorders><w:top w:val="single" w:sz="4" w:color="C9D8D0"/><w:left w:val="single" w:sz="4" w:color="C9D8D0"/><w:bottom w:val="single" w:sz="4" w:color="C9D8D0"/><w:right w:val="single" w:sz="4" w:color="C9D8D0"/><w:insideH w:val="single" w:sz="4" w:color="C9D8D0"/><w:insideV w:val="single" w:sz="4" w:color="C9D8D0"/></w:tblBorders></w:tblPr>').Length
            $rowXml = [Text.StringBuilder]::new()
            if ($isHeader) { [void]$rowXml.Append('<w:tr><w:trPr><w:tblHeader/></w:trPr>') } else { [void]$rowXml.Append('<w:tr>') }
            foreach ($cell in $cells) {
                $cellText = Escape-Xml $cell
                $fill = if ($isHeader) { 'EAF0F4' } else { 'FFFFFF' }
                $bold = if ($isHeader) { '<w:b/>' } else { '' }
                [void]$rowXml.Append('<w:tc><w:tcPr><w:shd w:fill="'+$fill+'"/></w:tcPr><w:p><w:pPr><w:spacing w:after="40"/></w:pPr><w:r><w:rPr><w:rFonts w:ascii="Aptos" w:hAnsi="Aptos"/><w:sz w:val="16"/>'+$bold+'</w:rPr><w:t xml:space="preserve">'+$cellText+'</w:t></w:r></w:p></w:tc>')
            }
            [void]$rowXml.Append('</w:tr>')
            [void]$tableRows.Append($rowXml.ToString())
        }
        continue
    }
    if ($tableActive) {
        [void]$tableRows.Append('</w:tbl>')
        [void]$body.Append($tableRows.ToString())
        [void]$tableRows.Clear()
        $tableActive = $false
    }
    if ($line -match '^!\[(.*?)\]\(((?:docs|report_assets)/[^\)]+\.png)\)$') {
        $alt = Escape-Xml $Matches[1]
        $imageSource = $Matches[2]
        $imagePath = Join-Path $root ($imageSource -replace '/', '\')
        if (!(Test-Path $imagePath)) { throw "Missing report image: $imageSource" }
        $imageNumber++
        $mediaName = "image_$imageNumber.png"
        $relationshipId = "rIdImage$imageNumber"
        $mediaDirectory = Join-Path $tmp 'word\media'
        New-Item -ItemType Directory -Force -Path $mediaDirectory | Out-Null
        Copy-Item -LiteralPath $imagePath -Destination (Join-Path $mediaDirectory $mediaName) -Force
        $image = [Drawing.Image]::FromFile($imagePath)
        $ratio = $image.Width / [double]$image.Height
        $image.Dispose()
        $maxWidth = 5486400.0; $maxHeight = 5943600.0
        if ($ratio -gt ($maxWidth / $maxHeight)) { $cx = [int]$maxWidth; $cy = [int]($maxWidth / $ratio) }
        else { $cy = [int]$maxHeight; $cx = [int]($maxHeight * $ratio) }
        $imageLinks.Add([pscustomobject]@{ Id = $relationshipId; File = $mediaName })
        $altName = Escape-Xml ([IO.Path]::GetFileName($imageSource))
        $picture = '<w:p><w:pPr><w:jc w:val="center"/></w:pPr><w:r><w:drawing><wp:inline distT="0" distB="0" distL="0" distR="0"><wp:extent cx="'+$cx+'" cy="'+$cy+'"/><wp:docPr id="'+$imageNumber+'" name="'+$altName+'"/><wp:cNvGraphicFramePr><a:graphicFrameLocks noChangeAspect="1"/></wp:cNvGraphicFramePr><a:graphic><a:graphicData uri="http://schemas.openxmlformats.org/drawingml/2006/picture"><pic:pic><pic:nvPicPr><pic:cNvPr id="0" name="'+$altName+'" descr="'+$alt+'"/><pic:cNvPicPr/></pic:nvPicPr><pic:blipFill><a:blip r:embed="'+$relationshipId+'"/><a:stretch><a:fillRect/></a:stretch></pic:blipFill><pic:spPr><a:xfrm><a:off x="0" y="0"/><a:ext cx="'+$cx+'" cy="'+$cy+'"/></a:xfrm><a:prstGeom prst="rect"><a:avLst/></a:prstGeom></pic:spPr></pic:pic></a:graphicData></a:graphic></wp:inline></w:drawing></w:r></w:p>'
        [void]$body.Append($picture)
        continue
    }
    if ($line -match '^```+') { $inCode = !$inCode; continue }
    if ($line -match '^# Chapter ') { [void]$body.Append('<w:p><w:r><w:br w:type="page"/></w:r></w:p>') }
    if ($inCode) { $style = 'Code'; $value = $line }
    elseif ($line -match '^# (.+)$') { $style = 'Heading1'; $value = $Matches[1] }
    elseif ($line -match '^## (.+)$') { $style = 'Heading2'; $value = $Matches[1] }
    elseif ($line -match '^### (.+)$') { $style = 'Heading3'; $value = $Matches[1] }
    elseif ($line -match '^> Update this field in Word:') {
        [void]$body.Append('<w:p><w:fldSimple w:instr="TOC \o &quot;1-3&quot; \h \z \u"><w:r><w:t>Update this table in Word to display headings and page numbers.</w:t></w:r></w:fldSimple></w:p>')
        continue
    }
    elseif ($line -match '^```|^---+$') { continue }
    else { $style = 'Normal'; $value = $line -replace '^\*\*','' -replace '\*\*','' -replace '`','' }
    if (!$value.Trim()) { [void]$body.Append('<w:p/>'); continue }
    if ($value -match '^\s*[-*] ') { $value = '•  ' + ($value -replace '^\s*[-*] ','') }
    if ($value -match '^\d+\. ') { $value = '▪  ' + ($value -replace '^\d+\. ','') }
    $escaped = Escape-Xml $value
    [void]$body.Append('<w:p><w:pPr><w:pStyle w:val="'+$style+'"/></w:pPr><w:r><w:t xml:space="preserve">'+$escaped+'</w:t></w:r></w:p>')
}
if ($tableActive) { [void]$tableRows.Append('</w:tbl>'); [void]$body.Append($tableRows.ToString()) }
[void]$body.Append('<w:sectPr><w:footerReference w:type="default" r:id="rIdFooter"/><w:pgSz w:w="11906" w:h="16838"/><w:pgMar w:top="900" w:right="850" w:bottom="950" w:left="850" w:header="450" w:footer="450"/></w:sectPr>')
$document = '<?xml version="1.0" encoding="UTF-8" standalone="yes"?><w:document xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main" xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships" xmlns:wp="http://schemas.openxmlformats.org/drawingml/2006/wordprocessingDrawing" xmlns:a="http://schemas.openxmlformats.org/drawingml/2006/main" xmlns:pic="http://schemas.openxmlformats.org/drawingml/2006/picture" xmlns:xml="http://www.w3.org/XML/1998/namespace"><w:body>'+ $body.ToString() +'</w:body></w:document>'
Write-Part 'word/document.xml' $document
Write-Part 'word/styles.xml' '<?xml version="1.0" encoding="UTF-8"?><w:styles xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main"><w:style w:type="paragraph" w:default="1" w:styleId="Normal"><w:name w:val="Normal"/><w:rPr><w:rFonts w:ascii="Aptos" w:hAnsi="Aptos"/><w:sz w:val="20"/></w:rPr></w:style><w:style w:type="paragraph" w:styleId="Code"><w:name w:val="Code"/><w:basedOn w:val="Normal"/><w:pPr><w:spacing w:before="0" w:after="0" w:line="220" w:lineRule="auto"/></w:pPr><w:rPr><w:rFonts w:ascii="Consolas" w:hAnsi="Consolas"/><w:sz w:val="16"/></w:rPr></w:style><w:style w:type="paragraph" w:styleId="Heading1"><w:name w:val="heading 1"/><w:basedOn w:val="Normal"/><w:next w:val="Normal"/><w:qFormat/><w:pPr><w:keepNext/><w:spacing w:before="320" w:after="140"/></w:pPr><w:rPr><w:b/><w:color w:val="176B4A"/><w:sz w:val="32"/></w:rPr></w:style><w:style w:type="paragraph" w:styleId="Heading2"><w:name w:val="heading 2"/><w:basedOn w:val="Normal"/><w:next w:val="Normal"/><w:qFormat/><w:pPr><w:keepNext/><w:spacing w:before="240" w:after="100"/></w:pPr><w:rPr><w:b/><w:color w:val="176B4A"/><w:sz w:val="26"/></w:rPr></w:style><w:style w:type="paragraph" w:styleId="Heading3"><w:name w:val="heading 3"/><w:basedOn w:val="Normal"/><w:next w:val="Normal"/><w:qFormat/><w:rPr><w:b/><w:sz w:val="22"/></w:rPr></w:style></w:styles>'
Write-Part 'word/footer1.xml' '<?xml version="1.0" encoding="UTF-8"?><w:ftr xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main"><w:p><w:pPr><w:jc w:val="center"/></w:pPr><w:r><w:rPr><w:color w:val="66776F"/><w:sz w:val="16"/></w:rPr><w:t>Student Feedback RDBMS Lab Report | Page </w:t></w:r><w:r><w:fldChar w:fldCharType="begin"/></w:r><w:r><w:instrText xml:space="preserve"> PAGE </w:instrText></w:r><w:r><w:fldChar w:fldCharType="end"/></w:r></w:p></w:ftr>'
$relationships = [Text.StringBuilder]::new()
[void]$relationships.Append('<?xml version="1.0" encoding="UTF-8"?><Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships"><Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/styles" Target="styles.xml"/><Relationship Id="rIdFooter" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/footer" Target="footer1.xml"/>')
foreach ($image in $imageLinks) { [void]$relationships.Append('<Relationship Id="'+$image.Id+'" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/image" Target="media/'+$image.File+'"/>') }
[void]$relationships.Append('</Relationships>')
Write-Part 'word/_rels/document.xml.rels' $relationships.ToString()
Write-Part 'word/_rels/footer1.xml.rels' '<?xml version="1.0" encoding="UTF-8"?><Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships"/>'
Write-Part '[Content_Types].xml' '<?xml version="1.0" encoding="UTF-8"?><Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types"><Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/><Default Extension="xml" ContentType="application/xml"/><Default Extension="png" ContentType="image/png"/><Override PartName="/word/document.xml" ContentType="application/vnd.openxmlformats-officedocument.wordprocessingml.document.main+xml"/><Override PartName="/word/styles.xml" ContentType="application/vnd.openxmlformats-officedocument.wordprocessingml.styles+xml"/><Override PartName="/word/footer1.xml" ContentType="application/vnd.openxmlformats-officedocument.wordprocessingml.footer+xml"/></Types>'
Write-Part '_rels/.rels' '<?xml version="1.0" encoding="UTF-8"?><Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships"><Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument" Target="word/document.xml"/></Relationships>'
$outputPath = Join-Path $root $OutputName
$outputDirectory = Split-Path -Parent $outputPath
New-Item -ItemType Directory -Force -Path $outputDirectory | Out-Null
if (Test-Path $outputPath) { Remove-Item $outputPath -Force }
$fileStream = [IO.File]::Open($outputPath,[IO.FileMode]::CreateNew)
$zip = [IO.Compression.ZipArchive]::new($fileStream,[IO.Compression.ZipArchiveMode]::Create)
Get-ChildItem $tmp -Recurse -File | ForEach-Object {
    $relative = $_.FullName.Substring((Resolve-Path $tmp).Path.Length+1).Replace('\','/')
    $entry = $zip.CreateEntry($relative)
    $input = [IO.File]::OpenRead($_.FullName); $target = $entry.Open(); $input.CopyTo($target); $target.Dispose(); $input.Dispose()
}
$zip.Dispose(); $fileStream.Dispose(); Remove-Item $tmp -Recurse -Force
Write-Host "Created $outputPath with $imageNumber embedded images."
