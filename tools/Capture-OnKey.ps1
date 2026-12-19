# Saves a screenshot of the primary screen each time Page Down is pressed (only that key is watched).
# Stops after $MaxShots screenshots or $Minutes minutes.
param(
    [string] $OutDir   = "$PSScriptRoot\..\workshop\screenshots",
    [int]    $MaxShots = 5,
    [int]    $Minutes  = 20
)
Add-Type -AssemblyName System.Drawing, System.Windows.Forms
Add-Type @'
using System; using System.Runtime.InteropServices;
public static class Key { [DllImport("user32.dll")] public static extern short GetAsyncKeyState(int vk); }
'@
New-Item -ItemType Directory -Force $OutDir | Out-Null
$VK_KEY = 0x22   # Page Down (F11 is used by GD3D11)
$deadline = (Get-Date).AddMinutes($Minutes)
$shots = 0
$wasDown = $false
Write-Host "Waiting for Page Down (max $MaxShots shots, $Minutes min)..."
while ($shots -lt $MaxShots -and (Get-Date) -lt $deadline) {
    $down = ([Key]::GetAsyncKeyState($VK_KEY) -band 0x8000) -ne 0
    if ($down -and -not $wasDown) {
        $b = [System.Windows.Forms.Screen]::PrimaryScreen.Bounds
        $bmp = New-Object Drawing.Bitmap $b.Width, $b.Height
        $g = [Drawing.Graphics]::FromImage($bmp)
        $g.CopyFromScreen($b.Location, [Drawing.Point]::Empty, $b.Size)
        $g.Dispose()
        $shots++
        $file = Join-Path $OutDir ("gothic_{0:yyyyMMdd_HHmmss}.png" -f (Get-Date))
        $bmp.Save($file, [Drawing.Imaging.ImageFormat]::Png)
        $bmp.Dispose()
        [Console]::Beep(880, 120)
        Write-Host "Saved $file"
    }
    $wasDown = $down
    Start-Sleep -Milliseconds 40
}
Write-Host "Done: $shots screenshot(s)."


