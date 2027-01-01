Add-Type -AssemblyName System.IO.Compression.FileSystem
$docxPath = "C:\Users\X1Carbon_G9\Documents\CSM3114 Framework\project\EcoDrop_Proposal_CSM3114_SDG11-v3.docx"
$tempDir = "C:\flutterdev\ecodrop\.artifacts\docx_temp"
if (Test-Path $tempDir) { Remove-Item $tempDir -Recurse -Force }
[System.IO.Compression.ZipFile]::ExtractToDirectory($docxPath, $tempDir)
$xmlPath = Join-Path $tempDir "word\document.xml"
$xml = [xml](Get-Content $xmlPath -Encoding utf8)
$ns = @{w = "http://schemas.openxmlformats.org/wordprocessingml/2006/main"}
$texts = Select-Xml -Xml $xml -Namespace $ns -XPath "//w:t"
$outPath = "C:\flutterdev\ecodrop\.artifacts\proposal_text.txt"
$texts | ForEach-Object { $_.Node.InnerText } | Out-File $outPath -Encoding utf8
Write-Host "Extracted text to $outPath"
Get-Content $outPath -TotalCount 100
