function say($m){ Write-Host "RES win $m" }
$env:INGEST='1'; .\t\ingest.exe '-test.run' Ingest '-test.v' | Select-String 'RES' | %{ Write-Host ($_ -replace '^.*RES','RES') }
choco install ffmpeg -y --no-progress | Out-Null
$env:YURUMI_CUT_DEBUG='1'; $env:YURUMI_CUT_ARGS='--remote-debugging-port=9333 --remote-allow-origins=* --enable-unsafe-swiftshader --use-fake-ui-for-media-stream --auto-select-desktop-capture-source=Screen'
foreach($p in 19351,19352){ Start-Process ffmpeg -ArgumentList '-v','error','-y','-listen','1','-i',"rtmp://127.0.0.1:$p/app/key",'-c','copy',"l$p.mkv" }
Start-Process t\new.exe -ArgumentList '--install'
node t\live.js; Start-Sleep 3
foreach($p in 19351,19352){ say "$p $((ffprobe -v error -count_frames -show_entries stream=codec_name,width,height,nb_read_frames:format=duration -of csv=p=0 "l$p.mkv") -join ' ')"; say "decode $((ffmpeg -v error -i "l$p.mkv" -f null - 2>&1 | Select -First 3) -join ' ')" }
$c=[IO.File]::ReadAllBytes("$env:LOCALAPPDATA\YurumiCut\channels.dat"); say "sealed $($c.Length) plain $([Text.Encoding]::UTF8.GetString($c).Contains('rtmp'))"
say "log $(Get-Content "$env:LOCALAPPDATA\YurumiCut\log.txt" -Raw)"
exit 0
