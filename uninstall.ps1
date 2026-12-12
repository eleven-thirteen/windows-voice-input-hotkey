$ErrorActionPreference = "SilentlyContinue"
Write-Host ""
Write-Host "===== 语音输入快捷键 · 卸载 =====" -ForegroundColor Cyan

# 1. 结束进程
Get-Process -Name AutoHotkey64 | Stop-Process -Force
Start-Sleep -Milliseconds 600

# 2. 删除开机自启项
$startup = [Environment]::GetFolderPath("Startup")
Get-ChildItem $startup -Filter "语音输入快捷键*.lnk" | Remove-Item -Force

# 3. 删除安装目录
foreach ($d in @("D:\Software\语音输入快捷键", (Join-Path $env:LOCALAPPDATA "Programs\语音输入快捷键"))) {
    if (Test-Path $d) { Remove-Item $d -Recurse -Force }
}

Write-Host ""
Write-Host "已卸载完成，快捷键不再生效。" -ForegroundColor Green
Write-Host ""
