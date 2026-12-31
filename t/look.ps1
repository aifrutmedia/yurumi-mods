function shot($n){ Add-Type -AssemblyName System.Windows.Forms,System.Drawing; $b=[System.Windows.Forms.Screen]::PrimaryScreen.Bounds; $i=New-Object Drawing.Bitmap $b.Width,$b.Height; $g=[Drawing.Graphics]::FromImage($i); $g.CopyFromScreen(0,0,0,0,$i.Size); $c=[Drawing.Imaging.ImageCodecInfo]::GetImageEncoders()|?{$_.MimeType -eq 'image/jpeg'}; $p=New-Object Drawing.Imaging.EncoderParameters 1; $p.Param[0]=New-Object Drawing.Imaging.EncoderParameter ([Drawing.Imaging.Encoder]::Quality),([long]75); $i.Save("$pwd\$n.jpg",$c,$p); $s=[Convert]::ToBase64String([IO.File]::ReadAllBytes("$pwd\$n.jpg")); for($k=0;$k -lt $s.Length;$k+=4000){ Write-Host ("IMG $n "+$s.Substring($k,[Math]::Min(4000,$s.Length-$k))) } }
$env:YURUMI_CUT_DEBUG='1'; $env:YURUMI_CUT_ARGS='--remote-debugging-port=9333 --remote-allow-origins=* --enable-unsafe-swiftshader --use-fake-ui-for-media-stream --auto-select-desktop-capture-source=Screen'
Start-Process t\new.exe -ArgumentList '--install'; Start-Sleep 14; shot 'home'
node t\cdp.js run 9333 full; shot 'edit'
(Get-Process 'Yurumi Cut').CloseMainWindow() | Out-Null; Start-Sleep 9
curl.exe -sfL "https://github.com/aifrutmedia/yurumi-autoclicker-releases/releases/download/autoclicker-1.2.0/Yurumi-Auto-Clicker-1.2.0.exe" -o clicker.exe; Write-Host "RES clicker $((Get-Item clicker.exe).Length)"; Start-Process .\clicker.exe; Start-Sleep 12; shot 'clicker'
exit 0
