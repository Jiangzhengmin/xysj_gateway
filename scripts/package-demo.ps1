<#
打包 Windows 演示包
用法：
  pwsh -File scripts/package-demo.ps1 -Source "C:\Users\admin\Desktop\gateway" -Version 0.1.0
输出：
  dist\xysj-gateway-demo-0.1.0-windows-x64.zip
#>
param(
  [string]$Source = "C:\Users\admin\Desktop\gateway",
  [string]$Version = "0.1.0",
  [string]$OutDir = "dist"
)

$ErrorActionPreference = "Stop"
if (-not (Test-Path -LiteralPath $Source)) { throw "源目录不存在：$Source" }

$stage = Join-Path $env:TEMP ("xysj-stage-win-" + [guid]::NewGuid().ToString("N").Substring(0,8))
$pkg   = Join-Path $stage "gateway"
New-Item -ItemType Directory -Path $pkg -Force | Out-Null

Write-Host "复制文件（排除 logs / ai-cap-test / *.pdb）…"
# 运行残留：日志、测试抓拍、调试符号不进包
$excludeDirs = @("logs", "ai-cap-test")
Get-ChildItem -LiteralPath $Source -Recurse -File |
  Where-Object {
    $rel = $_.FullName.Substring($Source.Length).TrimStart('\')
    ($excludeDirs | Where-Object { $rel -like "$_*" }).Count -eq 0 -and
    $_.Extension -ne ".pdb"
  } |
  ForEach-Object {
    $rel = $_.FullName.Substring($Source.Length).TrimStart('\')
    $dst = Join-Path $pkg $rel
    $dir = Split-Path $dst -Parent
    if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }
    Copy-Item -LiteralPath $_.FullName -Destination $dst -Force
  }

# 清空演示包里的日志目录，保留空壳
foreach ($d in @("logs","data","media","uploads","AI_Inference","Vision_Inspect","zutai-upload")) {
  $p = Join-Path $pkg $d
  if (-not (Test-Path -LiteralPath $p)) { New-Item -ItemType Directory -Path $p -Force | Out-Null }
}

Write-Host "清理配置中的本机私有信息…"
$cfgPath = Join-Path $pkg "appsettings.json"
$cfg = Get-Content -LiteralPath $cfgPath -Raw
# 节点名 / 助手 key / 外网映射 / FRP 服务端 —— 不进演示包
$cfg = $cfg -replace '"NodeName":\s*"[^"]*"', '"NodeName": "信优演示网关"'
$cfg = $cfg -replace '"NodeID":\s*"[^"]*"', '"NodeID": "XYSJ_DEMO"'
$cfg = $cfg -replace '("ApiKey":\s*)"[^"]*"', '$1""'
$cfg = $cfg -replace '("ExternalUrl":\s*)"[^"]*"', '$1""'
$cfg = $cfg -replace '("ServerAddr":\s*)"[^"]*"', '$1""'
$cfg = $cfg -replace '("AuthToken":\s*)"[^"]*"', '$1""'
$cfg = $cfg -replace '("ServerUrl":\s*)"[^"]*"', '$1"http://127.0.0.1:8086/"'
$cfg = $cfg -replace '("Token":\s*)"[^"]*"', '$1""'
Set-Content -LiteralPath $cfgPath -Value $cfg -Encoding UTF8
Remove-Item -LiteralPath (Join-Path $pkg "appsettings.json.bak") -ErrorAction SilentlyContinue

# 启动脚本
Set-Content -LiteralPath (Join-Path $pkg "start.cmd") -Encoding OEM -Value @"
@echo off
cd /d %~dp0
start "" XYSJ_Task_Center.exe
echo 网关已启动，浏览器打开 http://127.0.0.1:8090
"@

New-Item -ItemType Directory -Path $OutDir -Force | Out-Null
$zip = Join-Path (Resolve-Path $OutDir) "xysj-gateway-demo-$Version-windows-x64.zip"
if (Test-Path -LiteralPath $zip) { Remove-Item -LiteralPath $zip -Force }

Write-Host "压缩到 $zip …"
# 用 bsdtar 生成 zip：比 Compress-Archive 快一个数量级
& "$env:SystemRoot\System32\tar.exe" -a -c -f $zip -C $stage gateway
if ($LASTEXITCODE -ne 0) { throw "tar 打包失败" }
Remove-Item -LiteralPath $stage -Recurse -Force

$mb = [math]::Round((Get-Item -LiteralPath $zip).Length / 1MB, 1)
Write-Host "完成：$zip（$mb MB）"
