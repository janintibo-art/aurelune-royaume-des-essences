param([string]$sortie,[int]$l,[int]$h,[int]$col,[string[]]$noms)
Add-Type -AssemblyName System.Drawing; $n=$noms.Count; $w=New-Object Drawing.Bitmap ($l*$col),($h*[int][math]::Ceiling($n/$col)); $g=[Drawing.Graphics]::FromImage($w); $g.InterpolationMode='HighQualityBicubic'; $i=0
foreach($q in $noms){ $m=[Drawing.Image]::FromFile((Resolve-Path "captures/$q.jpg")); $g.DrawImage($m,($i%$col)*$l,[int][math]::Floor($i/$col)*$h,$l,$h); $m.Dispose(); $i++ }
$w.Save((Join-Path (Get-Location) "captures/$sortie.jpg"),[Drawing.Imaging.ImageFormat]::Jpeg)
