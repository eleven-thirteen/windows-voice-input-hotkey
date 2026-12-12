$ErrorActionPreference = "Stop"
$src = $PSScriptRoot

# ---- 安装位置：优先 D 盘；没有 D 盘就装到用户目录 ----
$dst = "D:\Software\语音输入快捷键"
if (-not (Test-Path "D:\")) { $dst = Join-Path $env:LOCALAPPDATA "Programs\语音输入快捷键" }

Write-Host ""
Write-Host "===== 语音输入快捷键 · 安装 =====" -ForegroundColor Cyan

# 0. 运行环境检查（GitHub 仓库里不含 exe）
$exe = Join-Path $src "AutoHotkey64.exe"
if (-not (Test-Path $exe)) {
    Write-Host "找不到 AutoHotkey64.exe（运行环境）。" -ForegroundColor Yellow
    Write-Host "请从 https://www.autohotkey.com/download/ahk-v2.zip 下载解压，"
    Write-Host "把 AutoHotkey64.exe 放到本文件夹根目录，再重新运行安装。"
    Write-Host "或者：装好官方 AutoHotkey v2 后，直接双击 scripts\语音输入快捷键.ahk"
    return
}

Write-Host "安装目录：$dst"

# 1. 关掉正在运行的旧实例（含之前手动测试启动的）
Get-Process -Name AutoHotkey64 -ErrorAction SilentlyContinue | Stop-Process -Force
Start-Sleep -Milliseconds 600

# 2. 复制程序与脚本
New-Item -ItemType Directory -Force -Path $dst | Out-Null
New-Item -ItemType Directory -Force -Path (Join-Path $dst "scripts") | Out-Null
Copy-Item $exe $dst -Force
Copy-Item (Join-Path $src "scripts\语音输入快捷键.ahk") (Join-Path $dst "scripts") -Force

# 3. 清掉旧的开机自启项，写入新的
$startup = [Environment]::GetFolderPath("Startup")
Get-ChildItem $startup -Filter "语音输入快捷键*.lnk" -ErrorAction SilentlyContinue | Remove-Item -Force
$lnk = Join-Path $startup "语音输入快捷键.lnk"
$ws = New-Object -ComObject WScript.Shell
$sc = $ws.CreateShortcut($lnk)
$sc.TargetPath = Join-Path $dst "AutoHotkey64.exe"
$sc.Arguments = '"' + (Join-Path $dst "scripts\语音输入快捷键.ahk") + '"'
$sc.WorkingDirectory = $dst
$sc.WindowStyle = 7
$sc.Description = "短按 CapsLock 开始/停止语音输入"
$sc.Save()

# 4. 马上启动
Start-Process -FilePath (Join-Path $dst "AutoHotkey64.exe") -ArgumentList ('"' + (Join-Path $dst "scripts\语音输入快捷键.ahk") + '"')
Start-Sleep -Seconds 2

$proc = Get-Process -Name AutoHotkey64 -ErrorAction SilentlyContinue
Write-Host ""
if ($proc) {
    Write-Host "安装成功，已在后台运行（PID $($proc[0].Id)），并已加入开机自启。" -ForegroundColor Green
} else {
    Write-Host "文件已安装，但启动失败。请手动双击：$dst\AutoHotkey64.exe" -ForegroundColor Yellow
}
Write-Host ""
Write-Host "用法：光标点进任意输入框 -> 短按 CapsLock 开始说话 -> 再短按一次停止"
Write-Host "      长按 CapsLock = 大小写锁定；F9 = 备用键；Esc 可彻底收起面板"
Write-Host ""
