@'
Add-Type -AssemblyName System.Windows.Forms,System.Drawing
$f=New-Object Windows.Forms.Form; $f.Text='My Test Game'; $f.FormBorderStyle='None'; $f.StartPosition='Manual'; $f.Left=0; $f.Top=0; $b=[Windows.Forms.Screen]::PrimaryScreen.Bounds; $f.Width=$b.Width; $f.Height=$b.Height; $f.BackColor=[Drawing.Color]::SteelBlue
$script:n=0; $f.Add_Paint({ param($s,$e) $script:n=($script:n+9)%600; $e.Graphics.FillRectangle([Drawing.Brushes]::Orange,$script:n,300,160,160) })
$t=New-Object Windows.Forms.Timer; $t.Interval=40; $t.Add_Tick({ $f.Invalidate() }); $t.Start(); [Windows.Forms.Application]::Run($f)
'@ | Set-Content form.ps1
Start-Process powershell -ArgumentList '-ExecutionPolicy','Bypass','-File',"$pwd\form.ps1"; Start-Process notepad; Start-Sleep 6
$env:YURUMI_CUT_DEBUG='1'; $env:YURUMI_CUT_ARGS='--remote-debugging-port=9333 --remote-allow-origins=* --enable-unsafe-swiftshader'
Start-Process t\new.exe -ArgumentList '--install'; Start-Sleep 12
node t\game.js
Get-Content "$env:LOCALAPPDATA\YurumiCut\log.txt" -ErrorAction SilentlyContinue | % { Write-Host "RES log $_" }
exit 0
