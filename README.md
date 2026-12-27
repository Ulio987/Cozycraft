# Cozycraft (Minecraft 26.1.2 · Fabric)

**Cozycraft** 是一个面向 **Minecraft 26.1.2 (Fabric 0.20.1)** 打造的轻松治愈向综合整合包，采用 [Packwiz](https://packwiz.infra.link/) (`packwiz:1.1.0`) 进行 Git 版本管理——**不直接上传第三方模组整包**，而是通过 `.pw.toml` 元数据引用上游 Modrinth、CurseForge 与 GitHub Releases。

> **Cozycraft** is a cozy, atmospheric Fabric modpack for **Minecraft 26.1.2** (`Fabric Loader 0.20.1`), managed with [Packwiz](https://packwiz.infra.link/) so third-party mods, resource packs, and shaders are referenced cleanly by upstream project/version IDs and hashes instead of committing redistributable binaries.

---

## 核心特性 / Highlights

- **Minecraft / Loader**: `26.1.2` / `Fabric 0.20.1`
- **模组构成 / Mod Composition**:
  - `314` 个 Modrinth 上游引用 (`mods/*.pw.toml`)
  - `17` 个 CurseForge 上游引用 (`mode = "metadata:curseforge"`)
  - `2` 个官方 GitHub 上游直链 (`Reactive Music Cont`, `Enhanced Celestials 2: Datapack Editor`)
  - `8` 个 Cozycraft 26.1.2 移植模组引用（指向 `Ulio987` 的 6 个公开源码/Release 仓库）
  - `2` 个整合包专属整合 JAR（直接内置于 `mods/` 目录，见下方说明）
- **8 国语言完整本地化 / 8-Language Localization**:
  - 完整支持 **English (`en_us`)**、**简体中文 (`zh_cn`)**、**繁體中文 (`zh_tw`)**、**日本語 (`ja_jp`)**、**한국어 (`ko_kr`)**、**Русский (`ru_ru`)**、**Français (`fr_fr`)**、**Español (`es_es`)**。
  - 覆盖自制核心模组、整合补丁模组、全部 26.1.2 移植模组、Questlog 任务线、FancyMenu 界面、加载提示、整合包资源包、模组简介包与多语言翻译补丁包（BSL 光影翻译暂未包含）。
- **预设材质包顺序 / Pre-configured Resource Pack Order**:
  - `options.txt`、`config/cozy-welcome/pack-order.txt` 与 `Packed Packs` 预设已三方对齐；`Cozycraft Add-ons` 已合并进 `Cozycraft Patcher.zip`，`Mizuno Better Flowers Leaves 2.7.zip` 默认不启用。

---

## 直接随仓库附带的整合包专属模组 / Bundled Modpack-Specific JARs

根据整合包维护需要，以下 **2 个自制/补丁聚合 JAR** 直接存放在仓库的 `mods/` 目录中：

| 文件名 / File | Mod ID | 说明 / Description |
| --- | --- | --- |
| `mods/cozycraft-core-1.0.0+26.1.2.jar` | `cozycraft_core` | 合并了 Cozycraft 的 **13 个自制功能模组**：`ancient-tomes`、`cozy-furniture`（含 Adorn MIT / Furnish CC0-1.0 致谢）、`cozy-interface`、`cozy-persistent-mining`、`cozy-waystones`、`cozy-welcome`、`cozy-wool-concrete`、`cozycraft-font`、`cozycraft-season-cinematic`、`end-compass`、`falldrop_maps`、`true-ending-addon`、`waystone-atlas`。 |
| `mods/zzz-cozycraft-patches-1.0.0+26.1.2.jar` | `zzz_cozycraft_patches` | 合并了 Cozycraft 的 **61 项兼容与体验补丁**（含 46 个客户端补丁、8 个通用补丁、Exposure Unofficial Port 补丁及 6 个独立兼容修复模组，保留全部原 Mod ID 作为 `provides` 声明）。 |

---

## Cozycraft 26.1.2 移植模组仓库 / Ported Mod Repositories

以下移植模组均为 Cozycraft 26.1.2 维护并发布在独立 Public 仓库中（完整保留原作者信息、上游链接与开源许可证），本仓库通过 `mods/*.pw.toml` 引用其 GitHub Release 产物：

| 仓库 / Repository | 许可证 / License | 原作者 / Original Authors |
| --- | --- | --- |
| [Ulio987/emf-compat-26.1.2-port](https://github.com/Ulio987/emf-compat-26.1.2-port) | GPL-3.0-only | `str-m` (`EMF Compat`: Immersive Melodies, Supplementaries & Exposure) |
| [Ulio987/whitecap-26.1.2-port](https://github.com/Ulio987/whitecap-26.1.2-port) | MIT | `falling_colud` |
| [Ulio987/questlog-26.1.2-port](https://github.com/Ulio987/questlog-26.1.2-port) | Apache-2.0 | `Infernal Studios` (Nekomaster1000, SwanX1, Evanbones) |
| [Ulio987/loadingscreentips-26.1.2-port](https://github.com/Ulio987/loadingscreentips-26.1.2-port) | MIT | `UltrusBot` |
| [Ulio987/pet-home-26.1.2-port](https://github.com/Ulio987/pet-home-26.1.2-port) | GPL-3.0 | `Alexthe666` & `yzqdev` (Cozycraft trimmed edition) |
| [Ulio987/inventorio-26.1.2-port](https://github.com/Ulio987/inventorio-26.1.2-port) | MIT | Clean-room port inspired by `RubixDev` / `LizardOfOz` (referencing `falling_colud` & `Fix`) |

---

## 未包含在仓库中的项目 / Excluded Items

出于授权与版权尊重，以下内容**不包含**在本 Git 仓库中：

1. **Mizuno's 16 Craft 与 5 个 CIT 资源包（版权限制 / Copyrighted Resource Packs）**:
   - `Mizunos 16 Craft JE_1.20.4-1.0_230105.zip`
   - `Mizunos 16 Craft CIT.zip`
   - `Marcraft_CIT_v1.0.zip`
   - `Moondrop CIT v.1.0.2 [zip file fix].zip`
   - `heritage-cit-v1-2.zip`
   - `hananacraft-v1-3-4.zip`
   - 启动游戏后，内置的 **Cozy Welcome** 引导界面会自动提示玩家从官方渠道下载并放入 `resourcepacks/` 目录，之后自动应用预设排序。
2. **ImmersiveFX 裁剪版（暂未上传 / Not Included Yet）**:
   - `ImmersiveFX-1.9.0-trim-26.1.2.jar` 当前未随本仓库分发，也不影响整合包正常启动与游玩。

---

## 构建与使用方式 / Building & Installing with Packwiz

### 方式 1：本地使用 Packwiz 导出 `.mrpack`
```bash
# 安装 Packwiz (需要 Go 1.21+)
go install github.com/packwiz/packwiz@latest

# 克隆仓库
git clone https://github.com/Ulio987/Cozycraft.git
cd Cozycraft

# 导出 Modrinth 整合包 (.mrpack)，可直接导入 Prism Launcher / Modrinth App / PCL2
packwiz modrinth export -o Cozycraft-26.1.2.mrpack
```

> 注：本整合包包含少量 CurseForge 独占模组（通过 `mode = "metadata:curseforge"` 引用）；如使用 `packwiz cf export` 可生成 CurseForge 整合包，或在支持 Packwiz 的启动器（如 Prism Launcher + `packwiz-installer`）中直接同步安装。

### 方式 2：GitHub Actions 自动构建
仓库已配置 `.github/workflows/build.yml`，每次推送至 `main` 或手动触发工作流都会自动校验 Packwiz 索引并构建 `.mrpack` Artifact。

---

## 致谢与许可 / Credits & License

- 所有第三方模组、资源包、光影的版权均归其各自原作者所有。
- 本仓库中的配置、Packwiz 元数据与 Cozycraft 原创整合内容由 **Ulio987** 维护。
