# 行星革命 · Planetary Revolution

> **Spaceflight Simulator 模组系列** —— 把行星从"一块会转的石头"改造成一个有天气、有海、有洞穴、能偏离轨道的世界。

[Spaceflight Simulator](https://store.steampowered.com/app/1718870/) 是个 2D 航天沙盒，本体只做到"发射、入轨、着陆"。
这个系列从四个方向往里面加**本体没有的物理与世界细节**，四个模组各自独立、可单独安装，也可以叠在一起跑。

---

## 系列成员

| 模组 | 做什么 | 状态 |
|---|---|---|
| [**MultiWeatherEngine**](https://github.com/starway-ukbb1/MultiWeatherEngine) 多天气系统引擎 | 17 类天气系统（台风 / 超级单体 / 飑线 / MCS / 沙尘暴 / 温带气旋 / 冬季风暴 / 冰暴 / 浓雾 / 大气河 / 尘卷风 / 火焰风暴 / 德雷科 / 极地涡旋 …）自然生成、演化、移动、合并与类型转变；真实风场 + 降雨 / 降雪 / 冻雨 + 龙卷 + 下击暴流 + 天气音效。含理论风暴**超级飓风 Hypercane**（峰值锚定 970 km/h） | v2.3.0 |
| [**OceanWaves**](https://github.com/starway-ukbb1/OceanWaves) 海洋波浪 | 接管原生水面几何，做**真实波形**的海浪：常规浪 / 局部风暴隆起 / 逐点风驱浪；波速走深水重力波色散关系（`c = gT/2π ≈ 1.56·T`）。可与 MultiWeatherEngine **双向联动** —— 风暴自动造浪、海浪把海况回传给气象 | v0.9.0 |
| [**SFSCave**](https://github.com/starway-ukbb1/SFSCave) 地下洞穴 | 就地雕出**可进入的地下洞穴**：视觉网格与物理碰撞体同步挖空，能走进去、能撞到壁。不改写游戏的高度场（洞穴是独立碰撞层） | v0.2.0 |
| [**SFSTriangleOrbit**](https://github.com/starway-ukbb1/SFSTriangleOrbit) 三角形混沌轨道 | 让指定星球沿**三角形（非开普勒）轨道**运行，外加停驻 / 单向前进 / 跟随鼠标 / 手画环 / 三体等模式 —— 把"轨道"从一道圆锥曲线变成可编辑的几何 | v0.2.0 |

**推荐组合**：`MultiWeatherEngine` + `OceanWaves`。前者产生风暴，后者把风暴变成真浪 —— 两个模组会在运行期自动握手，
不需要任何额外配置（一方缺席时另一方的行为与单独安装时完全一致）。

---

## 安装

1. 每个模组一个文件夹，放进游戏的 `Mods/`：

```
Spaceflight Simulator Game/
└─ Mods/
   ├─ MultiWeatherEngine/
   │  └─ MultiWeatherEngine.dll      （+ mwe_shaders、typhoon_config.json）
   ├─ OceanWaves/
   │  └─ OceanWaves.dll              （+ config.txt）
   ├─ SFSCave/
   │  └─ SFSCave.dll
   └─ SFSTriangleOrbit/
      └─ SFSTriangleOrbit.dll
```

2. 各模组需要 `UITools` 之类的公共依赖时，README 里会写明（MultiWeatherEngine 依赖 [UITools](https://github.com/starway-ukbb1) 注册设置页，缺失时仅该页不可用，不影响功能）。
3. 游戏**版本要求各不相同**，见各模组 README（多为 SFS 1.6 / 1.5.10+）。

---

## 从源码构建

四个模组都是 **C# / netstandard2.1 / Harmony**，用 `dotnet build` 编译，`Assembly-CSharp.dll` 等引用直接指向游戏本体的
`Spaceflight Simulator_Data/Managed/`：

```bash
dotnet build -c Release                     # 各模组目录下执行
# 或覆盖游戏路径（部分模组的 csproj 支持 GameDir 属性）
dotnet build -c Release -p:GameDir="D:\...\Spaceflight Simulator Game"
```

**跨版本编译铁律**：SFS 1.5 与 1.6 分属 Unity 2021 与 Unity 6，部分 API 改过名
（例：`Rigidbody2D.velocity` → `linearVelocity`）。**按最老的受支持版本编译**，否则产出的 IL 里会写死新版成员名，
丢进旧版游戏会抛 `MissingMethodException`（而且是 JIT 整个方法级别的、`try/catch` 抓不住）。
编译器本身就是最可靠的兼容性探针 —— 把 `GameDir` 切到最老版本重编一次，它会把所有"新版才有"的引用一次报全。

---

## 设计取向

这个系列有一条共同的取舍原则：**宁可接受一点点视觉代价，也不伪造物理。**

- 海浪的波速不用手调的"动画速率"，而是从波长经**深水色散关系**算出真实相位速度；
- 波高与风暴强度的关系用**风应力 ∝ U²**（而不是线性），并看**逐点局地风**，所以风眼里自然平静、风暴外缘自动衰减；
- 风暴强度的驱动量（海温、能量）按现实尺度标定，超强台风与超级飓风能被区分开（而不是一起撞到上限）。

代价是有些地方必须做出取舍并被写进文档（例如 2D 圆盘表示下"海面就是行星外缘弧"带来的波谷与镂空问题）——
**这些限制都记录在各个模组的 README 里，不藏。**

---

## 许可

MIT © 2026 ukbb1 —— 见 [LICENSE](LICENSE)。

各模组 README 中引用的游戏本体代码、社区音乐等第三方内容**不属于**本系列，不随本系列分发。
