#Requires -Version 7.0
<#
.SYNOPSIS
    一键打包 Android APK，自动规避中文路径导致的 Gradle 报错。

.DESCRIPTION
    Gradle 不允许项目路径包含非 ASCII 字符（Your project path contains non-ASCII
    characters）。本脚本会在项目路径含中文时，自动把源码同步到一个纯英文临时
    目录再构建，构建完成后把 APK 拷回 dist\android。

.PARAMETER Mode
    split     - 按 CPU 架构拆包（默认）。产出 arm64 / arm32 两个包，体积约为通用包的 1/3。
    universal - 通用包，单个 APK 兼容所有架构，体积约 47MB。

.PARAMETER IncludeEmulator
    额外保留 x86_64 包（仅 Android 模拟器需要，真机用不到）。

.PARAMETER KeepTemp
    构建结束后保留临时工作目录，便于排查问题。

.EXAMPLE
    .\build_android.ps1

.EXAMPLE
    .\build_android.ps1 -Mode universal
#>
[CmdletBinding()]
param(
    [ValidateSet('split', 'universal')]
    [string]$Mode = 'split',

    [switch]$IncludeEmulator,

    [switch]$KeepTemp
)

$ErrorActionPreference = 'Stop'

$root = $PSScriptRoot
$distDir = Join-Path $root 'dist\android'
$workRoot = Join-Path ([System.IO.Path]::GetTempPath()) 'spt_ascii_build'

# ---------- 输出目录 ----------
if (-not (Test-Path -LiteralPath $distDir)) {
    New-Item -ItemType Directory -Path $distDir -Force | Out-Null
}

# ---------- 判断路径是否可用于 Gradle ----------
$isAscii = $root -match '^[\x20-\x7E]+$'
$buildDir = $root
$needCleanup = $false

if (-not $isAscii) {
    Write-Host "项目路径含非 ASCII 字符，切换到英文临时目录构建：" -ForegroundColor Yellow
    Write-Host "  $workRoot"
    Write-Host ""

    if (Test-Path -LiteralPath $workRoot) {
        try {
            Remove-Item -LiteralPath $workRoot -Recurse -Force
        }
        catch {
            # 临时目录被占用（比如上次构建的预览程序还在跑），换一个目录继续
            $workRoot = Join-Path ([System.IO.Path]::GetTempPath()) `
                ('spt_ascii_build_{0}' -f (Get-Date -Format 'yyyyMMddHHmmss'))
            Write-Host "临时目录被占用，改用 $workRoot" -ForegroundColor Yellow
        }
    }
    New-Item -ItemType Directory -Path $workRoot -Force | Out-Null

    # 只同步构建需要的部分，跳过 .git / 产物目录，避免无谓开销
    robocopy $root $workRoot /E /NFL /NDL /NJH /NJS `
        /XD .git build dist .dart_tool .idea .screenshots `
        /XF debug.log | Out-Null

    if ($LASTEXITCODE -ge 8) {
        throw "复制源码到临时目录失败（robocopy 退出码 $LASTEXITCODE）"
    }

    $buildDir = $workRoot
    $needCleanup = $true
}

# ---------- 构建 ----------
Write-Host "开始构建（$Mode）…" -ForegroundColor Cyan

Push-Location $buildDir
try {
    if ($Mode -eq 'split') {
        & flutter build apk --release --split-per-abi
    }
    else {
        & flutter build apk --release
    }
    $buildCode = $LASTEXITCODE
}
finally {
    Pop-Location
}

if ($buildCode -ne 0) {
    Write-Host "构建失败（exit $buildCode）。" -ForegroundColor Red
    if ($needCleanup) {
        Write-Host "临时目录已保留，便于排查：$buildDir" -ForegroundColor Yellow
    }
    exit $buildCode
}

# ---------- 收集产物 ----------
$apkDir = Join-Path $buildDir 'build\app\outputs\flutter-apk'
$targets = if ($Mode -eq 'split') {
    @(
        @{ Src = 'app-arm64-v8a-release.apk'; Dst = '卫戍协议小工具-arm64.apk' }
        @{ Src = 'app-armeabi-v7a-release.apk'; Dst = '卫戍协议小工具-arm32.apk' }
    )
    if ($IncludeEmulator) { , @{ Src = 'app-x86_64-release.apk'; Dst = '卫戍协议小工具-x86_64.apk' } }
}
else {
    @(@{ Src = 'app-release.apk'; Dst = '卫戍协议小工具.apk' })
}

Write-Host ""
Write-Host "构建完成，产物已输出到 dist\android：" -ForegroundColor Green

$copied = @()
foreach ($t in $targets) {
    $srcPath = Join-Path $apkDir $t.Src
    if (-not (Test-Path -LiteralPath $srcPath)) {
        Write-Host ("  跳过 {0}（未生成）" -f $t.Src) -ForegroundColor Yellow
        continue
    }
    $dstPath = Join-Path $distDir $t.Dst
    Copy-Item -LiteralPath $srcPath -Destination $dstPath -Force
    $sizeMb = (Get-Item -LiteralPath $dstPath).Length / 1MB
    $copied += $dstPath
    Write-Host ("  {0}  {1:N1} MB" -f $t.Dst, $sizeMb)
}

# ---------- 清理 ----------
if ($needCleanup -and -not $KeepTemp) {
    Remove-Item -LiteralPath $workRoot -Recurse -Force
    Write-Host ""
    Write-Host "已清理临时目录。" -ForegroundColor DarkGray
}
elseif ($needCleanup) {
    Write-Host ""
    Write-Host "临时目录保留在：$workRoot" -ForegroundColor Yellow
}

if ($copied.Count -eq 0) {
    throw "没有找到任何 APK 产物，请检查上面的构建输出。"
}
