Add-Type -AssemblyName System.Drawing
Add-Type -AssemblyName System.IO.Compression.FileSystem
$zip = [IO.Compression.ZipFile]::OpenRead((Join-Path (Get-Location) '.godot/kenney_open.zip'))
$entries = @($zip.Entries | Where-Object {$_.FullName -like 'PNG/Default size/*.png'})
$sheet = [Drawing.Bitmap]::new(960, [int][Math]::Ceiling($entries.Count / 12) * 77)
$graphics = [Drawing.Graphics]::FromImage($sheet)
$graphics.Clear([Drawing.Color]::FromArgb(25,37,53))
$font = [Drawing.Font]::new('Arial', 9)
for ($i=0; $i -lt $entries.Count; $i++) {
 $entry = $entries[$i]
 $stream = $entry.Open()
 $img = [Drawing.Image]::FromStream($stream)
 $x = ($i % 12) * 80
 $y = [int][Math]::Floor($i / 12) * 77
 $ratio = [Math]::Min(56/$img.Width,48/$img.Height)
 $graphics.DrawImage($img, $x+12, $y+3, [int]($img.Width*$ratio), [int]($img.Height*$ratio))
 $graphics.DrawString(($entry.Name -replace 'scifi|\.png','' -replace 'Environment','Env' -replace 'Structure','Str'),$font,[Drawing.Brushes]::White,$x+1,$y+51)
 $img.Dispose()
 $stream.Dispose()
}
$sheet.Save((Join-Path (Get-Location) '.godot/kenney_preview.png'))
$graphics.Dispose()
$sheet.Dispose()
$zip.Dispose()
