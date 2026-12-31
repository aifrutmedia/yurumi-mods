$ErrorActionPreference='Continue'
function say($m){ Write-Host "RES win $m" }
function shot($n){ Add-Type -AssemblyName System.Windows.Forms,System.Drawing; $b=[System.Windows.Forms.Screen]::PrimaryScreen.Bounds; $i=New-Object Drawing.Bitmap $b.Width,$b.Height; $g=[Drawing.Graphics]::FromImage($i); $g.CopyFromScreen(0,0,0,0,$i.Size); $c=[Drawing.Imaging.ImageCodecInfo]::GetImageEncoders()|?{$_.MimeType -eq 'image/jpeg'}; $p=New-Object Drawing.Imaging.EncoderParameters 1; $p.Param[0]=New-Object Drawing.Imaging.EncoderParameter ([Drawing.Imaging.Encoder]::Quality),([long]70); $i.Save("$pwd\$n.jpg",$c,$p); $s=[Convert]::ToBase64String([IO.File]::ReadAllBytes("$pwd\$n.jpg")); for($k=0;$k -lt $s.Length;$k+=4000){ Write-Host ("IMG $n "+$s.Substring($k,[Math]::Min(4000,$s.Length-$k))) } }
function procs(){ (Get-Process | ?{$_.Name -match 'chrome|edge|yurumi'} | group Name | %{"$($_.Name)=$($_.Count)"}) -join ' ' }
$d="$env:LOCALAPPDATA\YurumiCut"
Start-Process t\old.exe; Start-Sleep 6; Get-Process chrome -EA 0 | Stop-Process -Force; Start-Sleep 1
$c="$env:ProgramFiles\Google\Chrome\Application\chrome.exe"
Start-Process $c -ArgumentList '--app=http://127.0.0.1:47321/',"--user-data-dir=$d\profile",'--remote-debugging-port=9222','--no-first-run','--enable-unsafe-swiftshader','--remote-allow-origins=*'
node t\cdp.js seed 9222; Start-Sleep 3; Get-Process chrome,old -EA 0 | Stop-Process -Force; Start-Sleep 2
say "old profile $(Test-Path "$d\profile\Default\IndexedDB") $(procs)"
$env:YURUMI_CUT_DEBUG='1'; $env:YURUMI_CUT_ARGS='--remote-debugging-port=9333 --remote-allow-origins=* --enable-unsafe-swiftshader --use-fake-ui-for-media-stream --auto-select-desktop-capture-source=Screen'
Start-Process t\new.exe -ArgumentList '--install'
node t\cdp.js run 9333 full 'pwsh -File t\min.ps1'
shot 'edit'
Get-CimInstance Win32_Process -Filter "Name='msedgewebview2.exe'" | select -First 1 | %{ say "cmd $($_.CommandLine)" }
say "ports $((Get-NetTCPConnection -State Listen | ?{$_.LocalPort -in 9333,9222,47321} | %{"$($_.LocalAddress):$($_.LocalPort)"}) -join ' ')"
say "procs $(procs)"
Get-Process | ?{$_.MainWindowTitle} | %{ say "window '$($_.MainWindowTitle)' of $($_.Name)" }
say "links $(Test-Path "$([Environment]::GetFolderPath('Desktop'))\Yurumi Cut.lnk") $(Test-Path "$([Environment]::GetFolderPath('Programs'))\Yurumi Cut.lnk") reg $((Get-ItemProperty HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall\YurumiCut).DisplayVersion)"
Get-ChildItem "$([Environment]::GetFolderPath('MyVideos'))\Yurumi Cut" | %{ say "file $($_.Name) $($_.Length)" }
say "downloads $((Get-ChildItem "$env:USERPROFILE\Downloads" -EA 0).Count)"
$exe="$env:LOCALAPPDATA\Programs\Yurumi Cut\Yurumi Cut.exe"
Start-Process $exe; Start-Sleep 3; say "second start: $((Get-Process 'Yurumi Cut').Count) process"
(Get-Process 'Yurumi Cut').CloseMainWindow() | Out-Null; Start-Sleep 10; say "after close: $(procs) place $(Test-Path "$d\window.dat")"
say "log: $(Get-Content "$d\log.txt" -Raw)"
Start-Process $exe; node t\cdp.js again 9333 short; shot 'again'
Start-Process t\new.exe -ArgumentList '--install'; Start-Sleep 14; say "reinstall over open: $((Get-Process 'Yurumi Cut' -EA 0).Count) process, $(procs)"
& .\t\upd.ps1
