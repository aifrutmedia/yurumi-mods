function say($m){ Write-Host "RES live $m" }
function ver(){ try { (Invoke-RestMethod http://127.0.0.1:47321/update).version } catch { 'off' } }
$env:YURUMI_CUT_DEBUG='1'; $env:YURUMI_CUT_ARGS='--remote-debugging-port=9333 --remote-allow-origins=* --enable-unsafe-swiftshader'
$exe="$env:LOCALAPPDATA\Programs\Yurumi Cut\Yurumi Cut.exe"
Start-Process t\prev.exe -ArgumentList '--install'; Start-Sleep 8; say "before $(ver)"
node t\upd.js; Start-Sleep 14
say "after $(ver) same file $((Get-FileHash $exe).Hash.ToLower().Substring(0,16))"
$j=Invoke-RestMethod https://yurumi.pages.dev/cut.json; say "site $($j.version) $($j.hash.win.Substring(0,16))"
foreach($k in @(@('macarm','Yurumi-Cut-macOS-M1.zip'),@('mac','Yurumi-Cut-macOS-Intel.zip'),@('linux','Yurumi-Cut-Linux.tar.gz'))){ curl.exe -sfL "https://yurumi.pages.dev/files/$($k[1])" -o x; say "$($k[1]) $((Get-FileHash x).Hash.ToLower() -eq $j.hash.($k[0]))" }
exit 0
