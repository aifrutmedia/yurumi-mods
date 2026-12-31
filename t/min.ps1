Add-Type '[System.Runtime.InteropServices.DllImport("user32.dll")] public static extern bool ShowWindow(System.IntPtr h,int n);' -Name U -Namespace W
$h=(Get-Process 'Yurumi Cut').MainWindowHandle; [W.U]::ShowWindow($h,6) | Out-Null; Start-Process notepad; Start-Sleep 5; [W.U]::ShowWindow($h,9) | Out-Null
