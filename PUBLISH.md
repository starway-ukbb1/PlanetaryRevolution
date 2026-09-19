# 发布到 GitHub —— 现状与步骤

## 一句话现状

**五个仓库的本地内容全部准备好了，只差一步"授权 + 推送"。**
推送本身是 `publish.ps1` 里的一条命令，但它需要你的 GitHub 凭据 —— 我这边**没有任何凭据**
（`git credential fill` 报 `could not read Username`，环境里也没有 `GH_TOKEN`）。

---

## 已完成（本地，可复查）

| 仓库 | 本地路径 | 提交 | 文件数 |
|---|---|---|---|
| **PlanetaryRevolution**（系列总览，新建） | `C:\Users\123\workspace\PlanetaryRevolution\` | `36dcceb` | 3 |
| **MultiWeatherEngine**（已有远端，本地领先 2 个提交） | `C:\Users\123\CodeBuddy\20260911191222\MultiWeatherEngine\` | `6dd26aa` | 21 |
| **OceanWaves**（新建） | `C:\Users\123\workspace\2026-09-19-08-20-02\OceanWaves\` | `481a52e` | 54 |
| **SFSCave**（新建） | `C:\Users\123\workspace\2026-08-17-17-21-22\SFSCave\` | `16998ee` | 16 |
| **SFSTriangleOrbit**（新建） | `C:\Users\123\CodeBuddy\20260830230741\SFSTriangleOrbit\` | `d4579f2` | 6 |

每个仓库都已具备：`README.md`（中文、含原理与已知限制）、`LICENSE`（MIT © 2026 ukbb1）、
`.gitignore`（排除 `bin/ obj/ lib/` 与 Unity 工程缓存、备份文件）、`main` 分支、一次完整的首次提交。

**已做的安全与合规检查**：

- ✅ **泄密扫描**：四个工程全量 grep 常见凭据模式（api key / secret / token / 私钥 / `.env` / `.pem`）—— **无命中**
- ✅ **第三方二进制**：游戏本体与第三方 DLL（`lib/`）全部在 `.gitignore` 中，**不入库**
- ✅ **版权音频**：MWE 的 `storm_chase.wav`（7.8 MB 第三方音乐）已 `git rm --cached` 并加入 `.gitignore`，
  README 对应章节改写为"本仓库不自带、需自行放置"
- ✅ **体积**：单仓最大 0.6 MB（OceanWaves，含 UnitySrc 源码）；无大文件（最大 85 KB）

---

## 你需要做的（二选一）

### 方式 A：给我一个 PAT，我一次做完

1. 打开 https://github.com/settings/tokens （**Fine-grained** 或 **Classic** 都行）
2. 勾选权限：**`repo`**（Classic）／ **Administration: Read and write + Contents: Read and write**（Fine-grained，
   需要能创建仓库）
3. 把 token 发我。我会用它建仓 + 推送，**用完即弃**。
4. ⚠️ **推完请到同一页面把该 token 作废（Revoke）** —— 它经过对话记录，属于已暴露凭据。
   如果选择把它写成文件，放在 `PlanetaryRevolution\.gh-token`（已在 `.gitignore` 里）。

### 方式 B：你自己跑（推荐用于长期）

```powershell
# 1. 装 GitHub CLI（可选，但最省事）
winget install --id GitHub.cli
gh auth login                      # 交互式登录一次

# 2. 或者不用 gh，直接给环境变量
$env:GH_TOKEN = "你的 PAT"
cd C:\Users\123\workspace\PlanetaryRevolution
powershell -ExecutionPolicy Bypass -File .\publish.ps1
```

脚本会：用 REST API 创建缺失的仓库（**已存在的跳过，不动远端内容**）→ 给每个本地仓库配好 `origin` → 推送 `main`。
**token 只用于本次 push 的临时 URL，不写入 `.git/config`。**

> 网络前提：`github.com` 必须可达。本机此前一度完全连不通（DNS 能解析、443 拒绝），现已恢复。

---

## 两个待你决定的遗留项

1. **MWE 历史里的旧音频**：`storm_chase.wav` 已从当前版本移除，但**旧提交里仍在**
   （仓库 `.git` 因此有 36 MB）。彻底清除需要 `git filter-repo` 重写历史 + `--force` 推送 ——
   对一个**已公开**的仓库做 force push 会改变已有提交哈希（已 clone 的人需要重新拉）。
   **没有你的明确同意我不会执行。**
2. **GitHub Release**：MWE 此前有 tag/release（如 v2.1.0）。要不要给这一版（v2.3.1）和三个新模组
   也打 tag 并把编译好的 DLL 作为 Release 附件？Release 附件比"把 DLL 提交进仓库"更规范。
