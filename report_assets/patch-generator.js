import fs from 'node:fs';

const path = 'scripts/make-report.ps1';
let source = fs.readFileSync(path, 'utf8');
source = source.replace(
  "if($line -match '^# Abstract and Objectives$'){$inReport=$true}",
  "if($line -match '^# Certificate$' -or $line -match '^# Abstract( and Objectives)?$'){$inReport=$true}"
);
source = source.replace(
  '$inReport=$false\r\n$inCode=$false',
  '$inReport=$false\r\n$imageLinks=[System.Collections.Generic.List[object]]::new();$imageCounter=0\r\n$inCode=$false'
);
const lines = source.split(/\r?\n/);
const start = lines.findIndex(line => line.startsWith(" if($line -match '^!\\["));
const end = lines.findIndex((line, index) => index > start && line.includes("if($line -match '^```+')"));
if (start < 0 || end < 0) throw new Error(`Image block bounds not found: ${start}, ${end}`);
const imageBlock = String.raw` if($line -match '^!\[(.*?)\]\(((?:docs|report_assets)/[^\)]+\.png)\)$'){
  $alt=esc $Matches[1];$imageSource=$Matches[2];$imageName=[IO.Path]::GetFileNameWithoutExtension($imageSource)
  $imagePath=Join-Path $root ($imageSource -replace '/', '\\');$mediaDir=Join-Path $tmp 'word\media';New-Item -ItemType Directory -Force -Path $mediaDir|Out-Null
  $imageCounter++;$mediaName="image_$imageCounter.png";$rid="rIdImage$imageCounter";$docId="$imageCounter";Copy-Item -LiteralPath $imagePath -Destination (Join-Path $mediaDir $mediaName) -Force
  $img=[System.Drawing.Image]::FromFile($imagePath);$ratio=$img.Width/[double]$img.Height;$img.Dispose();$maxCx=5486400.0;$maxCy=5943600.0
  if($ratio -gt ($maxCx/$maxCy)){$cx=[int]$maxCx;$cy=[int]($maxCx/$ratio)}else{$cy=[int]$maxCy;$cx=[int]($maxCy*$ratio)}
  $imageLinks.Add([pscustomobject]@{Id=$rid;File=$mediaName})
  $picture='<w:p><w:pPr><w:jc w:val="center"/></w:pPr><w:r><w:drawing><wp:inline distT="0" distB="0" distL="0" distR="0"><wp:extent cx="'+$cx+'" cy="'+$cy+'"/><wp:docPr id="'+$docId+'" name="'+$imageName+'"/><wp:cNvGraphicFramePr><a:graphicFrameLocks noChangeAspect="1"/></wp:cNvGraphicFramePr><a:graphic><a:graphicData uri="http://schemas.openxmlformats.org/drawingml/2006/picture"><pic:pic><pic:nvPicPr><pic:cNvPr id="0" name="'+$mediaName+'" descr="'+$alt+'"/><pic:cNvPicPr/></pic:nvPicPr><pic:blipFill><a:blip r:embed="'+$rid+'"/><a:stretch><a:fillRect/></a:stretch></pic:blipFill><pic:spPr><a:xfrm><a:off x="0" y="0"/><a:ext cx="'+$cx+'" cy="'+$cy+'"/></a:xfrm><a:prstGeom prst="rect"><a:avLst/></a:prstGeom></pic:spPr></pic:pic></a:graphicData></a:graphic></wp:inline></w:drawing></w:r></w:p>'
  [void]$body.Append($picture);continue
 }`;
lines.splice(start, end - start, ...imageBlock.split('\n'));
source = lines.join('\r\n');
const relLine = lines.find(line => line.startsWith("put 'word/_rels/document.xml.rels'"));
if (!relLine) throw new Error('Image relationship line not found.');
const relCode = String.raw`$rels=[Text.StringBuilder]::new();[void]$rels.Append('<?xml version="1.0" encoding="UTF-8"?><Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships"><Relationship Id="rId1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/styles" Target="styles.xml"/>');foreach($image in $imageLinks){[void]$rels.Append('<Relationship Id="'+$image.Id+'" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/image" Target="media/'+$image.File+'"/>')};[void]$rels.Append('</Relationships>');put 'word/_rels/document.xml.rels' $rels.ToString()`;
source = source.replace(relLine, relCode);
fs.writeFileSync(path, source, 'utf8');
console.log('Updated report generator for arbitrary report PNGs.');
