function say($m){ Write-Host "RES upd $m" }
function ver(){ try { (Invoke-RestMethod http://127.0.0.1:47321/update).version } catch { 'off' } }
New-Item -ItemType Directory feed\files -Force | Out-Null
Copy-Item t\next.exe feed\files\Yurumi-Cut-Windows.exe
$env:YURUMI_CUT_DEBUG='1'; $env:YURUMI_CUT_ARGS='--remote-debugging-port=9333 --remote-allow-origins=* --enable-unsafe-swiftshader'; $env:YURUMI_CUT_FEED='http://127.0.0.1:8123/cut.json'
$srv=Start-Process node -ArgumentList '-e',"`"require('http').createServer((q,r)=>{try{r.end(require('fs').readFileSync('feed'+q.url.split('?')[0]))}catch{r.statusCode=404;r.end()}}).listen(8123)`"" -PassThru
$exe="$env:LOCALAPPDATA\Programs\Yurumi Cut\Yurumi Cut.exe"
Get-Process 'Yurumi Cut' -EA 0 | %{ $_.CloseMainWindow() } | Out-Null; Start-Sleep 9
'{"version":"9.9.9","hash":{"win":"'+('0'*64)+'"}}' | Set-Content feed\cut.json
Start-Process t\new.exe -ArgumentList '--install'; Start-Sleep 15
say "wrong hash: running $(ver) log $(Get-Content "$env:LOCALAPPDATA\YurumiCut\log.txt" -Raw)"
(Get-Process 'Yurumi Cut').CloseMainWindow() | Out-Null; Start-Sleep 9
'{"version":"9.9.9","hash":{"win":"'+(Get-FileHash feed\files\Yurumi-Cut-Windows.exe).Hash.ToLower()+'"}}' | Set-Content feed\cut.json
Start-Process $exe; node t\upd.js; Start-Sleep 14
say "after restart: running $(ver), processes $((Get-Process 'Yurumi Cut' -EA 0).Count), reg $((Get-ItemProperty HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall\YurumiCut).DisplayVersion)"
say "file same $((Get-FileHash $exe).Hash -eq (Get-FileHash t\next.exe).Hash)"
exit 0
