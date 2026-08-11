#Requires -Version 5.1
<#
.SYNOPSIS
  Windows 构建就绪脚本 — rollsmary-wpf (VS16 / .NET Framework WPF)
.DESCRIPTION
  安装 VS Build Tools 2019 (MSBuild 16) + NuGet + 可选 .NET SDK，
  还原并编译 RollsMary.sln，校验 Drill CLI 探针。
.NOTES
  需 PowerShell 管理员执行。Linux 容器上 pwsh 仅做语法校验，不执行 Windows 安装。
#>
Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

Write-Host "=== windows-setup.ps1 — rollsmary-wpf ===" -ForegroundColor Cyan

# 1. Chocolatey
if (-not (Get-Command choco -ErrorAction SilentlyContinue)) {
  Write-Host "Installing Chocolatey..." -ForegroundColor Yellow
  Set-ExecutionPolicy Bypass -Scope Process -Force
  [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
  Invoke-Expression ((New-Object Net.WebClient).DownloadString('https://community.chocolatey.org/install.ps1'))
} else {
  Write-Host "Chocolatey already installed: $(choco --version)" -ForegroundColor Green
}

# 2. 构建链
Write-Host "Installing VS Build Tools 2019 + NuGet..." -ForegroundColor Yellow
choco install visualstudio2019buildtools --package-parameters "--add Microsoft.VisualStudio.Workload.ManagedDesktopBuildTools --add Microsoft.VisualStudio.Workload.MSBuildTools --add Microsoft.VisualStudio.Component.Windows10SDK.18362" -y --no-progress
choco install nuget.commandline -y --no-progress
# 可选
if (-not (Get-Command dotnet -ErrorAction SilentlyContinue)) {
  choco install dotnet-sdk -y --no-progress
}

# 3. 环境
Write-Host "Refreshing env..." -ForegroundColor Yellow
if (Get-Command refreshenv -ErrorAction SilentlyContinue) { refreshenv }

$msbuild = "C:\Program Files (x86)\Microsoft Visual Studio\2019\BuildTools\MSBuild\Current\Bin\msbuild.exe"
if (Test-Path $msbuild) {
  & $msbuild -version
} else {
  Write-Warning "MSBuild not found at $msbuild"
}
if (Get-Command nuget -ErrorAction SilentlyContinue) { nuget help | Select-Object -First 5 }
if (Get-Command dotnet -ErrorAction SilentlyContinue) { dotnet --info | Select-Object -First 10 }

# 4. 编译
$root = $PSScriptRoot | Split-Path -Parent
if (-not $root) { $root = "C:\src\rollsmary-wpf" }
Set-Location $root
Write-Host "Restoring $root\RollsMary\RollsMary.sln" -ForegroundColor Cyan
nuget restore RollsMary/RollsMary.sln -NonInteractive
Write-Host "Building Release..." -ForegroundColor Cyan
& $msbuild RollsMary/RollsMary.sln /m /p:Configuration=Release /v:minimal
if ($LASTEXITCODE -ne 0) { throw "msbuild failed: $LASTEXITCODE" }
Get-ChildItem RollsMary\RollsMary.Core\bin\Release\*.exe | Format-Table Name, Length

# 5. Drill CLI 探针（若已编译）
$drill = "tools\RollsMary.Drill.Cli\bin\Release\RollsMary.Drill.Cli.exe"
if (Test-Path $drill) {
  & $drill login --user admin --comp 10
  & $drill pages --tier P0 --map docs\系统演练\清单\page-api-map.json --out C:\src\page-results
  Get-ChildItem C:\src\page-results\*.json | Select-Object Name, Length | Format-Table
} else {
  Write-Warning "Drill CLI not built: $drill"
}

Write-Host "=== windows-setup.ps1 DONE ===" -ForegroundColor Green
