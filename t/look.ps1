function shot($n){ Add-Type -AssemblyName System.Windows.Forms,System.Drawing; $b=[System.Windows.Forms.Screen]::PrimaryScreen.Bounds; $i=New-Object Drawing.Bitmap $b.Width,$b.Height; $g=[Drawing.Graphics]::FromImage($i); $g.CopyFromScreen(0,0,0,0,$i.Size); $c=[Drawing.Imaging.ImageCodecInfo]::GetImageEncoders()|?{$_.MimeType -eq 'image/jpeg'}; $p=New-Object Drawing.Imaging.EncoderParameters 1; $p.Param[0]=New-Object Drawing.Imaging.EncoderParameter ([Drawing.Imaging.Encoder]::Quality),([long]75); $i.Save("$pwd\$n.jpg",$c,$p); $s=[Convert]::ToBase64String([IO.File]::ReadAllBytes("$pwd\$n.jpg")); for($k=0;$k -lt $s.Length;$k+=4000){ Write-Host ("IMG $n "+$s.Substring($k,[Math]::Min(4000,$s.Length-$k))) } }
@'
Add-Type -AssemblyName System.Windows.Forms,System.Drawing
$f=New-Object Windows.Forms.Form; $f.Text='YurumiModelTest'; $f.TopMost=$true; $f.StartPosition='Manual'; $f.Left=560; $f.Top=590; $f.Width=460; $f.Height=420; $f.BackColor=[Drawing.Color]::FromArgb(0,255,0)
$script:n=0; $f.Add_Paint({ param($s,$e) $script:n=($script:n+4)%40; $e.Graphics.FillEllipse([Drawing.Brushes]::MediumPurple,140,(60+$script:n),160,160); $e.Graphics.FillRectangle([Drawing.Brushes]::White,150,(210+$script:n),140,300) })
$t=New-Object Windows.Forms.Timer; $t.Interval=60; $t.Add_Tick({ $f.Invalidate() }); $t.Start(); [Windows.Forms.Application]::Run($f)
'@ | Set-Content form.ps1
Start-Process powershell -ArgumentList '-ExecutionPolicy','Bypass','-File',"$pwd\form.ps1"; Start-Sleep 5
$env:YURUMI_CUT_DEBUG='1'; $a='--remote-debugging-port=9333 --remote-allow-origins=* --enable-unsafe-swiftshader'
$env:YURUMI_CUT_ARGS=$a; Start-Process t\new.exe -ArgumentList '--install'; Start-Sleep 12; node t\key.js pick
Add-Type 'using System;using System.Runtime.InteropServices;public class M{[DllImport("user32.dll")]public static extern bool SetCursorPos(int x,int y);[DllImport("user32.dll")]public static extern void mouse_event(uint f,uint x,uint y,uint d,int e);}'
[M]::SetCursorPos(327,232); Start-Sleep 1; 1..2 | % { [M]::mouse_event(2,0,0,0,0); [M]::mouse_event(4,0,0,0,0); Start-Sleep -Milliseconds 90 }
Start-Sleep 2; shot 'pick'; Add-Type -AssemblyName System.Windows.Forms; [Windows.Forms.SendKeys]::SendWait('{ENTER}'); Start-Sleep 5
node t\key.js; shot 'key'
exit 0
