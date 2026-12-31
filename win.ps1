$ErrorActionPreference='Continue'
$out="$PWD\out"; New-Item -ItemType Directory -Force $out | Out-Null
function L($m){ "$m" | Out-File -Append -Encoding utf8 "$out\log.txt" }
Add-Type -AssemblyName System.Drawing,System.Windows.Forms
Add-Type @'
using System;using System.Text;using System.Runtime.InteropServices;
public class U{
[DllImport("user32.dll")]public static extern bool SetProcessDPIAware();
[DllImport("user32.dll",CharSet=CharSet.Unicode)]public static extern IntPtr FindWindow(string c,string t);
[DllImport("user32.dll")]public static extern bool SetWindowPos(IntPtr h,IntPtr a,int x,int y,int w,int t,uint f);
[DllImport("user32.dll")]public static extern int GetWindowLong(IntPtr h,int i);
[DllImport("user32.dll")]public static extern bool IsWindowVisible(IntPtr h);
[DllImport("user32.dll")]public static extern bool GetWindowRect(IntPtr h,out R r);
[DllImport("user32.dll")]public static extern bool SetCursorPos(int x,int y);
[DllImport("user32.dll")]public static extern void mouse_event(uint f,int x,int y,int d,IntPtr e);
[DllImport("user32.dll")]public static extern void keybd_event(byte v,byte s,uint f,IntPtr e);
[DllImport("user32.dll")]public static extern IntPtr GetForegroundWindow();
[DllImport("user32.dll",CharSet=CharSet.Unicode)]public static extern int GetWindowText(IntPtr h,StringBuilder s,int n);
[DllImport("user32.dll",CharSet=CharSet.Unicode)]public static extern int GetClassName(IntPtr h,StringBuilder s,int n);
[DllImport("user32.dll")]public static extern bool ShowWindow(IntPtr h,int c);
[DllImport("user32.dll")]public static extern bool SystemParametersInfo(uint a,uint b,ref R r,uint f);
public struct R{public int L,T,Rt,B;}
public static string Fg(){var h=GetForegroundWindow();var a=new StringBuilder(200);var b=new StringBuilder(200);GetWindowText(h,a,200);GetClassName(h,b,200);return b+" | "+a;}
public static void Click(int x,int y){SetCursorPos(x,y);System.Threading.Thread.Sleep(150);mouse_event(2,0,0,0,IntPtr.Zero);mouse_event(4,0,0,0,IntPtr.Zero);}
public static void Key(byte v){keybd_event(v,0,0,IntPtr.Zero);System.Threading.Thread.Sleep(60);keybd_event(v,0,2,IntPtr.Zero);}
}
'@
[U]::SetProcessDPIAware() | Out-Null
$sc=[Windows.Forms.Screen]::PrimaryScreen.Bounds
L "SCREEN $($sc.Width)x$($sc.Height) build $([Environment]::OSVersion.Version)"
function Shot($n){ $b=New-Object Drawing.Bitmap $sc.Width,$sc.Height; $g=[Drawing.Graphics]::FromImage($b)
  try{ $g.CopyFromScreen(0,0,0,0,$b.Size) }catch{ L "SHOT FAIL $n $_" }
  $b.Save("$out\$n.png"); $g.Dispose(); $b.Dispose() }
function Win($t){ $h=[U]::FindWindow('YurumiShell',$t); $r=New-Object U+R; [U]::GetWindowRect($h,[ref]$r)|Out-Null; "$t vis=$([U]::IsWindowVisible($h)) $($r.L),$($r.T),$($r.Rt),$($r.B)" }
function Tray { [U]::IsWindowVisible([U]::FindWindow('Shell_TrayWnd',$null)) }
function Area { $r=New-Object U+R; [U]::SystemParametersInfo(0x30,0,[ref]$r,0)|Out-Null; "$($r.L),$($r.T),$($r.Rt),$($r.B)" }
function Ps1 { (Get-Process YurumiShell -EA 0 | % { "$($_.Id):$([int]($_.WorkingSet64/1MB))MB/$([int]($_.PrivateMemorySize64/1MB))MBpriv" }) -join ' ' }
$errf="$env:APPDATA\YurumiOS\error.txt"

L "EXPLORER $((Get-Process explorer -EA 0).Count) tray=$(Tray) area=$(Area)"
Shot '00-before'
$env:YURUMI_TEST='1'
Start-Process .\YurumiShell.exe; Start-Sleep 7
L "START procs=$(Ps1) tray=$(Tray) area=$(Area)"; L (Win 'beam'); Shot '01-panel'
$cx=[int]($sc.Width/2); $cy=$sc.Height-31; L "CLOCK $(Win 'clock')"
[U]::keybd_event(0x5B,0,0,[IntPtr]::Zero);[U]::Key(68);[U]::keybd_event(0x5B,0,2,[IntPtr]::Zero); Start-Sleep 3; Shot '01b-desktop'; [U]::keybd_event(0x5B,0,0,[IntPtr]::Zero);[U]::Key(68);[U]::keybd_event(0x5B,0,2,[IntPtr]::Zero); Start-Sleep 2
$okc=0; foreach($n in 1..8){ if($n%2){[U]::keybd_event(0x5B,0,0,[IntPtr]::Zero);[U]::Key(68);[U]::keybd_event(0x5B,0,2,[IntPtr]::Zero)}; Start-Sleep -m 900; [U]::Click($cx,$cy); Start-Sleep -m 900; $v=[U]::IsWindowVisible([U]::FindWindow('YurumiShell','start')); $f=[U]::Fg(); [U]::Key(27); Start-Sleep -m 700; $c=[U]::IsWindowVisible([U]::FindWindow('YurumiShell','start')); if($v -and -not $c){$okc++}else{L "SUNLOOP $n open=$v closed=$(-not $c) fg=$f"} }
L "SUNLOOP ok $okc of 8"
[U]::Click($cx,$cy); Start-Sleep 3; L "SUN $(Win 'start') fg=$([U]::Fg())"; Shot '02-start'
foreach($k in [byte[]](78,79,84,69,80)){[U]::Key($k);Start-Sleep -m 120}; Start-Sleep 1; Shot '03-search'
[U]::Key(13); Start-Sleep 5; L "ENTER $(Win 'start') fg=$([U]::Fg())"; Shot '04-app'
Start-Process notepad; Start-Sleep 3; $h=[U]::GetForegroundWindow(); [U]::ShowWindow($h,3)|Out-Null; Start-Sleep 2; $r=New-Object U+R;[U]::GetWindowRect($h,[ref]$r)|Out-Null
L "MAX fg=$([U]::Fg()) $($r.L),$($r.T),$($r.Rt),$($r.B)"; Shot '05-maximized'
L "AREA $(Area)"
$b=[U]::FindWindow('YurumiShell','beam'); [U]::SetWindowPos($b,[IntPtr]1,0,0,0,0,0x13)|Out-Null; Start-Sleep 1; Shot '05b-ontop'
L "TOPMOST $([bool]([U]::GetWindowLong($b,-20) -band 8))"
foreach($n in 1,2){ [U]::SetCursorPos(35+50*$n,$cy)|Out-Null; Start-Sleep 3; L "PEEK$n $(Win 'peek')"; Shot "05c-peek$n" }
$p=New-Object U+R;[U]::GetWindowRect([U]::FindWindow('YurumiShell','peek'),[ref]$p)|Out-Null
$n0=(Get-Process notepad -EA 0).Count; [U]::SetCursorPos($p.Rt-60,$p.T+70)|Out-Null; Start-Sleep 1; L "PEEKSTAY $(Win 'peek')"
[U]::Click($p.Rt-18-84,$p.T+39); Start-Sleep 2; L "PEEKMIN $(Win 'peek') fg=$([U]::Fg())"; Shot '05d-min'
[U]::SetCursorPos(500,200)|Out-Null; Start-Sleep 2; L "PEEKGONE $(Win 'peek')"
Shot 'desk'; Copy-Item "$out\desk.png" ([Environment]::GetFolderPath('Desktop')+'\Картинка.png')
[U]::Click(35,$cy); Start-Sleep 3; L "FILES $(Win 'files' ) $(Win 'Файлы') fg=$([U]::Fg())"; Shot '06-files'
$r=New-Object U+R;[U]::GetWindowRect([U]::FindWindow('YurumiShell','Файлы'),[ref]$r)|Out-Null
[U]::Click($r.Rt-18-70,$r.T+18+70); Start-Sleep 1; Shot '06b-list'; [U]::Click($r.Rt-18-32,$r.T+18+70); Start-Sleep 1
[U]::Click($r.L+18+300,$r.T+18+94+18); Start-Sleep 3; Shot '06c-cols'
[U]::Click($r.Rt-18-70,$r.T+18+22); Start-Sleep 2; L "FILESMAX $(Win 'Файлы')"; Shot '06d-max'
[U]::Click($sc.Width-70,22); Start-Sleep 1; L "FILESBACK $(Win 'Файлы')"
[U]::Key(0x5B); Start-Sleep 2; L "WINKEY $(Win 'start') fg=$([U]::Fg())"; Shot '07-winkey'
$r=New-Object U+R;[U]::GetWindowRect([U]::FindWindow('YurumiShell','start'),[ref]$r)|Out-Null
[U]::Click($r.L+18+25+212+53,$r.T+18+122+45); Start-Sleep 2; L "SETTINGS $(Win 'Параметры')"; Shot '08-settings'
$q=New-Object U+R;[U]::GetWindowRect([U]::FindWindow('YurumiShell','Параметры'),[ref]$q)|Out-Null; $sx=$q.L+18;$sy=$q.T+18
[U]::Click($sx+200+230,$sy+226); Start-Sleep 1; Shot '08b-mono'; [U]::Click($sx+200+50,$sy+226)
[U]::Click($sx+90,$sy+116); Start-Sleep 1; [U]::Click($sx+580,$sy+114); Start-Sleep 1; L "SHORT $(Win 'beam')"; [U]::Click($sx+630,$sy+206); Start-Sleep 1; L "BIG $(Win 'beam') area=$(Area)"; Shot '08c-short'
[U]::Click($sx+300,$sy+114); Start-Sleep 1; [U]::Click($sx+460,$sy+206); Start-Sleep 1; L "WIDE $(Win 'beam') area=$(Area)"
[U]::Key(0x5B); Start-Sleep 2; [U]::Click($r.L+18+25+318+53,$r.T+18+122+45); Start-Sleep 4; L "MONITOR $(Win 'Монитор')"; Shot '09-monitor'
Stop-Process -Name notepad -Force -EA 0
$c0=(Get-Process YurumiShell|Measure-Object CPU -Sum).Sum; Start-Sleep 20; $c1=(Get-Process YurumiShell|Measure-Object CPU -Sum).Sum
L "CPU20s $([math]::Round($c1-$c0,3)) mem=$(Ps1)"
$child=(Get-CimInstance Win32_Process -Filter "Name='YurumiShell.exe'"|? CommandLine -match '--run').ProcessId
L "CRASH kill $child"; Stop-Process -Id $child -Force; Start-Sleep 1; L "AFTERKILL tray=$(Tray)"; Start-Sleep 5; L "RESPAWN procs=$(Ps1) tray=$(Tray) $(Win 'beam')"; Shot '10-respawn'
Start-Process .\YurumiShell.exe -ArgumentList '--quit' -Wait; Start-Sleep 3
L "QUIT procs=$(Ps1) tray=$(Tray) area=$(Area)"; Shot '11-after-quit'
if(Test-Path $errf){ L "ERRFILE"; Copy-Item $errf "$out\error.txt" }

L "=== OS ==="
function Dump($f){ $(foreach($k in 'HKCU\Software','HKCU\Control Panel','HKCU\AppEvents','HKLM\SOFTWARE\Policies','HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\PersonalizationCSP','HKLM\SYSTEM\CurrentControlSet\Services\DiagTrack'){ reg query $k /s 2>$null }) | Out-File $f }
Dump "$out\reg0.txt"
Start-Process '.\YurumiOS.exe'; Start-Sleep 12; Shot '20-os'
$u=(Get-CimInstance Win32_Process -Filter "Name='msedge.exe'"|% CommandLine|? {$_ -match '--app=(http://127[^ "]+)'}|select -First 1)
if($u -match '--app=(http://([^/]+)/\?t=([0-9a-f]+))'){ $base="http://$($matches[2])";$t=$matches[3];$hd=@{'X-Token'=$t}
  L "URL ok"; try{ $i=irm "$base/api/items" -Headers $hd }catch{ L "ITEMS FAIL $_" }
  L "ITEMS $($i.items.Count): $(($i.items|% id) -join ' ')"
  $ids=@($i.items|? {$_.on -and -not $_.done}|% id); L "DEFAULT $($ids -join ' ')"
  $job=Start-Job { param($b,$t) $c=[Net.WebRequest]::Create("$b/api/events?t=$t");$c.Timeout=600000;$c.ReadWriteTimeout=600000;$s=New-Object IO.StreamReader($c.GetResponse().GetResponseStream(),[Text.Encoding]::UTF8);while($l=$s.ReadLine(),$true){ if($l[0]){$l[0]} } } -ArgumentList $base,$t
  Start-Sleep 3
  function Go($path,$body){ iwr "$base/api/$path" -Method Post -Headers $hd -Body $body -ContentType 'application/json' -UseBasicParsing|Out-Null
    for($n=0;$n -lt 200;$n++){ Start-Sleep 2; $r=Receive-Job $job -EA 0; foreach($x in $r){ L $x }; if("$r" -match '"done"'){break} } }
  Go 'apply' (@{ids=$ids;skipPoint=$false}|ConvertTo-Json)
  Go 'apply' (@{ids=$ids;skipPoint=$true}|ConvertTo-Json); Shot '21-applied'
  $i=irm "$base/api/items" -Headers $hd; L "NOTDONE $(($i.items|? {-not $_.done -and $_.group -notin 'soft'}|% id) -join ' ') undo=$($i.undo)"
  Get-ChildItem 'C:\Program Files\YurumiOS' | % { L "FILE $($_.Name) $($_.Length)" }
  L "SHELL procs=$(Ps1) tray=$(Tray) $(Win 'beam') $(Win 'start')"
  iwr "$base/api/autostart" -Method Post -Headers $hd -Body '{"on":true}' -UseBasicParsing|Out-Null; L "AUTO $((Get-ItemProperty HKCU:\Software\Microsoft\Windows\CurrentVersion\Run).YurumiShell)"
  Go 'undo' '{}'; Start-Sleep 3; L "UNDONE procs=$(Ps1) tray=$(Tray) auto=$((irm "$base/api/items" -Headers $hd).auto)"; Shot '22-undone'
  Dump "$out\reg1.txt"
  $j='Edge|IdentityCRL|IdentityStore|SessionInfo|Token|CloudStore|Notepad|WebView|UserAssist|MuiCache|Shell\\Bags|FeatureUsage|CryptNet'; $d=@(Compare-Object (gc "$out\reg0.txt") (gc "$out\reg1.txt")|? {$_.InputObject.Length -lt 200 -and $_.InputObject -notmatch $j -and $_.InputObject.Trim()}); L "REGDIFF $($d.Count)"; $d|select -First 90|% { L "$($_.SideIndicator) $($_.InputObject)" }
  L "BACKUP left=$(Test-Path 'C:\Program Files\YurumiOS\backup.json')"
  Stop-Process -Name msedge -Force -EA 0; Start-Sleep 15; L "OSEXIT $((Get-Process YurumiOS -EA 0).Count)"
}else{ L "NO URL"; Get-CimInstance Win32_Process|? Name -match 'edge|Yurumi'|% { L "$($_.Name) $($_.CommandLine)" } }
Remove-Item "$out\reg*.txt" -EA 0
exit 0
