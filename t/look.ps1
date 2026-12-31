@'
Add-Type -AssemblyName System.Windows.Forms,System.Drawing
$f=New-Object Windows.Forms.Form; $f.TopMost=$true; $f.Text='YurumiModelTest'; $f.StartPosition='Manual'; $f.Left=560; $f.Top=300; $f.Width=460; $f.Height=420; $f.BackColor=[Drawing.Color]::FromArgb(0,255,0)
$script:n=0; $f.Add_Paint({ param($s,$e) $script:n=($script:n+4)%40; $e.Graphics.FillEllipse([Drawing.Brushes]::MediumPurple,140,(60+$script:n),160,160); $e.Graphics.FillRectangle([Drawing.Brushes]::White,150,(210+$script:n),140,300) })
$t=New-Object Windows.Forms.Timer; $t.Interval=60; $t.Add_Tick({ $f.Invalidate() }); $t.Start(); [Windows.Forms.Application]::Run($f)
'@ | Set-Content form.ps1
Start-Process powershell -ArgumentList '-ExecutionPolicy','Bypass','-File',"$pwd\form.ps1"; Start-Sleep 5
foreach($r in 'HKCU:','HKLM:'){ foreach($k in '','\NonPackaged'){ $q="$r\Software\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\graphicsCaptureWithoutBorder$k"; New-Item $q -Force | Out-Null; Set-ItemProperty $q Value Allow } }
Start-Process notepad; Start-Process node -ArgumentList 't\srv.js' -WindowStyle Hidden; Start-Sleep 2
$env:YURUMI_CUT_DEBUG='1'; $env:YURUMI_CUT_ARGS='--remote-debugging-port=9333 --remote-allow-origins=* --enable-unsafe-swiftshader'
Start-Process t\new.exe -ArgumentList '--install'; Start-Sleep 12
node t\nat.js; node t\cdp.js run 9333 full; .\t\shot.ps1 edit
Add-Type 'using System;using System.Runtime.InteropServices;public class W{[DllImport("user32.dll",CharSet=CharSet.Unicode)]public static extern IntPtr FindWindowW(string c,string t);[DllImport("user32.dll")]public static extern bool PostMessageW(IntPtr h,uint m,IntPtr a,IntPtr b);}'; [W]::PostMessageW([W]::FindWindowW('YurumiCutWindow',[NullString]::Value),16,[IntPtr]::Zero,[IntPtr]::Zero) | Out-Null; Start-Sleep 2; .\t\shot.ps1 closing; Start-Sleep 9
Get-Content "$env:LOCALAPPDATA\YurumiCut\log.txt" | % { Write-Host "RES log $_" }
Write-Host "RES left $((Get-Process 'Yurumi Cut' -ErrorAction SilentlyContinue | Measure-Object).Count)"
Start-Process "$env:LOCALAPPDATA\Programs\Yurumi Cut\Yurumi Cut.exe"; Start-Sleep 9; node t\nat.js again
Get-Content "$env:LOCALAPPDATA\YurumiCut\log.txt" | % { Write-Host "RES log2 $_" }
exit 0
