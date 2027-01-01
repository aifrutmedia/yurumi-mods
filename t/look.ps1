foreach($r in 'HKCU:','HKLM:'){ foreach($k in '','\NonPackaged'){ $q="$r\Software\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\graphicsCaptureWithoutBorder$k"; New-Item $q -Force | Out-Null; Set-ItemProperty $q Value Allow } }
Start-Process node -ArgumentList 't\srv.js' -WindowStyle Hidden; Start-Sleep 2
Start-Process msedge -ArgumentList '--app=http://127.0.0.1:8123/','--user-data-dir=C:\em','--no-first-run','--window-size=620,460','--window-position=200,150'; Start-Sleep 6
$env:YURUMI_CUT_DEBUG='1'; $env:YURUMI_CUT_ARGS='--remote-debugging-port=9333 --remote-allow-origins=* --enable-unsafe-swiftshader'
Start-Process t\new.exe -ArgumentList '--install'; Start-Sleep 12
node t\awake.js
node t\cdp.js run 9333 full
Get-Content "$env:LOCALAPPDATA\YurumiCut\log.txt" -ErrorAction SilentlyContinue | % { Write-Host "RES log $_" }
exit 0
