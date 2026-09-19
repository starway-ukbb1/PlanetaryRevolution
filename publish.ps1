# 行星革命 · 一键发布到 GitHub
#
# 用法：
#   $env:GH_TOKEN = "ghp_xxxx"      # 或写到同目录的 .gh-token 文件里（已 gitignore）
#   powershell -ExecutionPolicy Bypass -File .\publish.ps1
#
# 做什么：
#   1. 用 GitHub REST API 创建缺失的仓库（已存在的跳过，不会动它）
#   2. 给每个本地仓库配上 origin 并 push
# 安全性：
#   token 只用于本次 push 的临时 URL，**不写入 .git/config**；除创建仓库外不改任何远端内容。

$ErrorActionPreference = "Stop"
$Owner = "starway-ukbb1"

# ── 取 token ──────────────────────────────────────────────
$Token = $env:GH_TOKEN
if (-not $Token) {
    $f = Join-Path $PSScriptRoot ".gh-token"
    if (Test-Path $f) { $Token = (Get-Content $f -Raw).Trim() }
}
if (-not $Token) {
    Write-Host "缺少 token。请设置环境变量 GH_TOKEN，或把 token 写进 $PSScriptRoot\.gh-token" -ForegroundColor Red
    exit 1
}

$Headers = @{ Authorization = "Bearer $Token"; Accept = "application/vnd.github+json" }
$Api = "https://api.github.com"

# ── 要发布的仓库：本地路径 / 仓库名 / 简介 ─────────────────
$Repos = @(
    @{ Path = $PSScriptRoot
       Name = "PlanetaryRevolution"
       Desc = "行星革命 · Planetary Revolution —— Spaceflight Simulator 模组系列总览" },
    @{ Path = "C:\Users\123\CodeBuddy\20260911191222\MultiWeatherEngine"
       Name = "MultiWeatherEngine"
       Desc = "SFS 多天气系统引擎：17 类天气系统自然生成/演化/合并，真实风场 + 龙卷 + 下击暴流 + 天气音效" },
    @{ Path = "C:\Users\123\workspace\2026-09-19-08-20-02\OceanWaves"
       Name = "OceanWaves"
       Desc = "SFS 海洋波浪：接管原生水面几何做真实波形，波速走深水色散关系，可与 MultiWeatherEngine 双向联动" },
    @{ Path = "C:\Users\123\workspace\2026-08-17-17-21-22\SFSCave"
       Name = "SFSCave"
       Desc = "SFS 地下洞穴：视觉网格与物理碰撞体同步挖空，可进入、可撞壁" },
    @{ Path = "C:\Users\123\CodeBuddy\20260830230741\SFSTriangleOrbit"
       Name = "SFSTriangleOrbit"
       Desc = "SFS 三角形混沌轨道：让星球沿自定义几何运行（三角形/停驻/跟随鼠标/画环/三体）" }
)

function Invoke-Gh($Method, $Uri, $Body) {
    $p = @{ Method = $Method; Uri = $Uri; Headers = $Headers; UseBasicParsing = $true }
    if ($Body) { $p.Body = ($Body | ConvertTo-Json); $p.ContentType = "application/json" }
    try { return Invoke-RestMethod @p }
    catch {
        $code = $_.Exception.Response.StatusCode.value__
        if ($code -eq 404) { return $null }
        throw
    }
}

Write-Host "== 1/2 创建仓库 ==" -ForegroundColor Cyan
foreach ($r in $Repos) {
    $exist = Invoke-Gh "GET" "$Api/repos/$Owner/$($r.Name)" $null
    if ($exist) {
        Write-Host ("  已存在，跳过：{0}" -f $r.Name) -ForegroundColor DarkGray
    } else {
        $body = @{ name = $r.Name; description = $r.Desc; private = $false; has_issues = $true; has_wiki = $false }
        $null = Invoke-Gh "POST" "$Api/user/repos" $body
        Write-Host ("  已创建：{0}" -f $r.Name) -ForegroundColor Green
    }
}

Write-Host "`n== 2/2 推送 ==" -ForegroundColor Cyan
foreach ($r in $Repos) {
    if (-not (Test-Path (Join-Path $r.Path ".git"))) { Write-Host ("  跳过（不是 git 仓库）：{0}" -f $r.Path) -ForegroundColor Yellow; continue }
    Push-Location $r.Path
    try {
        $branch = (git rev-parse --abbrev-ref HEAD).Trim()
        # token 只出现在这一条命令里，不落盘
        $url = "https://x-access-token:$Token@github.com/$Owner/$($r.Name).git"
        git push --quiet $url "HEAD:refs/heads/$branch" 2>&1 | Out-Null
        git remote remove origin 2>$null
        git remote add origin "https://github.com/$Owner/$($r.Name).git"
        Write-Host ("  已推送 {0}  ({1})" -f $r.Name, $branch) -ForegroundColor Green
        Write-Host ("     https://github.com/{0}/{1}" -f $Owner, $r.Name) -ForegroundColor DarkGray
    } catch {
        Write-Host ("  推送失败 {0}: {1}" -f $r.Name, $_.Exception.Message) -ForegroundColor Red
    } finally { Pop-Location }
}

Write-Host "`n完成。注意：MWE 的旧提交历史里仍含已移除的第三方音频；要彻底清除需 rewrite history + force push。" -ForegroundColor Yellow
