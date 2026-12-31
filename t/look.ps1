function shot($n){ Add-Type -AssemblyName System.Windows.Forms,System.Drawing; $b=[System.Windows.Forms.Screen]::PrimaryScreen.Bounds; $i=New-Object Drawing.Bitmap $b.Width,$b.Height; $g=[Drawing.Graphics]::FromImage($i); $g.CopyFromScreen(0,0,0,0,$i.Size); $c=[Drawing.Imaging.ImageCodecInfo]::GetImageEncoders()|?{$_.MimeType -eq 'image/jpeg'}; $p=New-Object Drawing.Imaging.EncoderParameters 1; $p.Param[0]=New-Object Drawing.Imaging.EncoderParameter ([Drawing.Imaging.Encoder]::Quality),([long]75); $i.Save("$pwd\$n.jpg",$c,$p); $s=[Convert]::ToBase64String([IO.File]::ReadAllBytes("$pwd\$n.jpg")); for($k=0;$k -lt $s.Length;$k+=4000){ Write-Host ("IMG $n "+$s.Substring($k,[Math]::Min(4000,$s.Length-$k))) } }
@'
Add-Type -AssemblyName System.Windows.Forms,System.Drawing
$f=New-Object Windows.Forms.Form; $f.Text='YurumiModelTest'; $f.Width=700; $f.Height=560; $f.BackColor=[Drawing.Color]::FromArgb(0,255,0)
$script:n=0; $f.Add_Paint({ param($s,$e) $script:n=($script:n+4)%40; $e.Graphics.FillEllipse([Drawing.Brushes]::MediumPurple,220,(80+$script:n),240,240); $e.Graphics.FillRectangle([Drawing.Brushes]::White,240,(300+$script:n),200,300) })
$t=New-Object Windows.Forms.Timer; $t.Interval=60; $t.Add_Tick({ $f.Invalidate() }); $t.Start(); [Windows.Forms.Application]::Run($f)
'@ | Set-Content form.ps1
Start-Process powershell -ArgumentList '-WindowStyle','Hidden','-ExecutionPolicy','Bypass','-File',"$pwd\form.ps1"; Start-Sleep 5
$env:YURUMI_CUT_DEBUG='1'; $env:YURUMI_CUT_ARGS='--remote-debugging-port=9333 --remote-allow-origins=* --enable-unsafe-swiftshader --use-fake-ui-for-media-stream --auto-select-desktop-capture-source=YurumiModelTest'
Start-Process t\new.exe -ArgumentList '--install'; Start-Sleep 12
node t\key.js; shot 'key'
exit 0
