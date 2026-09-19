# 行星革命 · 创建 GitHub Release（带编译好的 DLL 附件）
#
# 前提：先跑过 publish.ps1（仓库已存在、代码已推送、tag 已推）
# 用法：
#   $env:GH_TOKEN = "ghp_xxxx"       # 或写到同目录 .gh-token
#   powershell -ExecutionPolicy Bypass -File .\release.ps1
#
# 脚本会为每个仓库的"最新 tag"建一个 Release，并把 dist\<模块>.zip 作为附件上传。
# token 只用于本次请求，不落盘。

$ErrorActionPreference = "Stop"
$Owner = "starway-ukbb1"
$Root  = $PSScriptRoot

$Token = $env:GH_TOKEN
if (-not $Token) {
    $f = Join-Path $Root ".gh-token"
    if (Test-Path $f) { $Token = (Get-Content $f -Raw).Trim() }
}
if (-not $Token) { Write-Host "缺少 token（GH_TOKEN 或 .gh-token）" -ForegroundColor Red; exit 1 }

$Headers = @{ Authorization = "Bearer $Token"; Accept = "application/vnd.github+json" }
$Api     = "https://api.github.com"

# 仓库 / tag / 附件 / Release 说明
$Items = @(
    @{ Repo = "PlanetaryRevolution"; Tag = ""; Asset = ""; Body = "行星革命（Planetary Revolution）系列总览。四个模组的介绍、安装与构建约定见 README。" },
    @{ Repo = "MultiWeatherEngine"; Tag = "v2.3.1"; Asset = "MultiWeatherEngine.zip"; Body = @"
SFS 多天气系统引擎 v2.3.1。

**本版新增**
- 与 OceanWaves 的跨 mod 双向 API：两个模组运行期自动握手（零编译期依赖），风暴风场可直接驱动海浪
- 超级飓风 Hypercane 峰值锚定 **970 km/h**（原写法实际只到 ≈800）
- 底部活跃系统面板从 F9 挪到 **F10** —— F9 是游戏本体的快速读档，原来会误触

**附件**
- `MultiWeatherEngine.zip`：解压到 `Mods/` 即得 `Mods/MultiWeatherEngine/`（含 `mwe_shaders`，云渲染必需）
- 本仓库**不自带**龙卷预警曲（版权原因），需自行放置 `storm_chase.wav`；缺文件时该功能静音，不影响其他功能

最低游戏版本 1.6。
"@ },
    @{ Repo = "OceanWaves"; Tag = "v0.9.0"; Asset = "OceanWaves.zip"; Body = @"
SFS 海洋波浪 v0.9.0。

- 接管原生水面几何，按 (角度, 时间) 解析求波高；浮力 patch 同一个波函数，视觉物理同源
- 波速走**深水重力波色散关系** \`c = gT/2π ≈ 1.56·T\`（长波更快 = 涌浪跑赢风暴）
- 幅度按**风应力 ∝ U²** + 渐近软饱和标定，取逐点局地风：弱系统不起浪、风眼自动平息
- 与 **MultiWeatherEngine** 双向联动（按 F2）：风暴自动造浪，海况回传气象

**已知限制**（详见 README）：贴图随浪轻微扭；波谷外侧可能有一条细缝（2D 圆盘表示下海面=外缘弧）。

**附件**：`OceanWaves.zip` → 解压进 `Mods/`。最低游戏版本 1.5.10。
"@ },
    @{ Repo = "SFSCave"; Tag = "v0.2.0"; Asset = "SFSCave.zip"; Body = @"
SFS 地下洞穴 v0.2.0。

- 视觉网格（\`DynamicTerrain+DynamicChunk\`）与物理碰撞体（\`TerrainColliderManager+Chunk\`）**同步挖空** —— 能走进去、能撞到壁
- 不改高度场：洞穴是独立碰撞层，所以依赖高度场的系统不会漏进洞里
- **F8** 开挖掘模式，左键拖拽沿轨迹开挖

**附件**：`SFSCave.zip` → 解压进 `Mods/`。SFS 1.5 / 1.6 通用。
"@ },
    @{ Repo = "SFSTriangleOrbit"; Tag = "v0.2.0"; Asset = "SFSTriangleOrbit.zip"; Body = @"
SFS 三角形混沌轨道 v0.2.0。

- 让指定星球沿**任意几何**运行：三角形 / 停驻 / 单向前进 / 跟随鼠标 / 画环回放 / 三体
- \`PrecessionRate > 0\` 时三角形缓慢进动，每圈路径都不重合 —— 名字里"混沌"的来源
- 全程反射取类型与成员，SFS 1.5 / 1.6 通用

**注意**：会改变该星球的引力环境（天体相对位置变了），建议先自定义存档里试验。

**附件**：`SFSTriangleOrbit.zip` → 解压进 `Mods/`。
"@ }
)

function Invoke-Gh($Method, $Uri, $Body) {
    $p = @{ Method = $Method; Uri = $Uri; Headers = $Headers; UseBasicParsing = $true }
    if ($Body) { $p.Body = ($Body | ConvertTo-Json -Depth 5); $p.ContentType = "application/json" }
    return Invoke-RestMethod @p
}

foreach ($it in $Items) {
    $repo = $it.Repo
    Write-Host ("── {0} ──" -f $repo) -ForegroundColor Cyan
    try {
        # 已存在同名 Release 就跳过（幂等，可重复跑）
        $exists = $null
        try { $exists = Invoke-RestMethod -Method GET -Uri "$Api/repos/$Owner/$repo/releases" -Headers $Headers -UseBasicParsing |
                       Where-Object { $_.tag_name -eq $it.Tag } | Select-Object -First 1 } catch { }
        if ($exists) { Write-Host ("  已存在 Release {0}，跳过" -f $it.Tag) -ForegroundColor DarkGray; continue }

        $body = @{ tag_name = $it.Tag; name = $it.Tag; body = $it.Body; draft = $false; prerelease = $false }
        $rel = Invoke-Gh "POST" "$Api/repos/$Owner/$repo/releases" $body
        Write-Host ("  已创建 Release {0}" -f $it.Tag) -ForegroundColor Green

        if ($it.Asset) {
            $file = Join-Path $Root ("dist\" + $it.Asset)
            if (-not (Test-Path $file)) { Write-Host ("  ⚠ 缺少附件 {0}（跳过上传）" -f $file) -ForegroundColor Yellow; continue }
            $up = "https://uploads.github.com/repos/$Owner/$repo/releases/$($rel.id)/assets?name=$($it.Asset)"
            $null = Invoke-RestMethod -Method POST -Uri $up -Headers @{ Authorization = "Bearer $Token"; Content-Type = "application/zip" } `
                                       -InFile $file -UseBasicParsing
            Write-Host ("  已上传附件 {0}" -f $it.Asset) -ForegroundColor Green
        }
    } catch {
        Write-Host ("  失败：{0}" -f $_.Exception.Message) -ForegroundColor Red
    }
}
Write-Host "`n完成。" -ForegroundColor Cyan
