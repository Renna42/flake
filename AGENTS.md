# Renna's System Flake

## 文档范围

本文件仅记录项目通用规则、目录结构、模块分层和开发流程。禁止添加或恢复具体
应用、服务或模块的配置细节、选项说明、实现细节及主机部署记录；此类内容应放
在对应代码或专属文档中，不得因功能新增或变更而补充到本文件。

## 项目概述

这是一个基于 Nix Flakes（`flake-parts`）的多端系统配置仓库，统一管理
NixOS（桌面与服务器）和 macOS（`nix-darwin`）主机，集成 `home-manager`、
`sops-nix`、`stylix`、`catppuccin/nix` 与 `deploy-rs`。

支持平台：`x86_64-linux`、`aarch64-linux`、`aarch64-darwin`。

## 目录结构

```text
.
├── .agents/               # agy 项目级配置（hooks）
├── .github/               # GitHub Actions 工作流
├── flake.nix              # Flake 入口、inputs、overlays、主机定义与 deploy-rs
├── flake.lock             # Flake 锁文件
├── Justfile               # 构建、部署、格式化与密钥管理命令
├── nvfetcher.toml         # 外部包源码版本配置
├── _sources/              # nvfetcher 生成的源元数据（勿手改）
├── assets/                # 静态资源文件
├── configurations/        # 各 NixOS 主机入口与硬件配置
├── darwin/                # macOS（nix-darwin）系统配置
├── flake-modules/         # devShell、treefmt 与 git-hooks（prek）模块
├── home/                  # Home Manager 用户级配置
├── lib/                   # 仓库内部辅助函数
├── nixos/                 # NixOS 专属模块
├── overlays/              # Nixpkgs 覆盖层（按数字前缀排序）
├── patches/               # 软件补丁
├── pkgs/                  # 自定义包（自动扫描）
├── secrets/               # sops-nix 加密密钥（禁止明文写入）
└── shared/                # NixOS 与 nix-darwin 共享的系统级配置
```

## 关键文件说明

### flake.nix

- **nixConfig**：额外 binary cache 配置。
- **inputs**：默认跟踪 `nixpkgs`（`nixos-26.11`）和 `nixpkgs-unstable`，
  通过 `flat-flake` 控制重复依赖。
- **outputs**：基于 `flake-parts` 组织系统配置、`deploy`、`packages`、
  `overlays`、`checks` 与 `devShells`。

### flake.lock

根 Flake 的 `nixpkgs` 输入在 `nodes` 中未必名为 `nixpkgs`（可能映射为
`nixpkgs_2` 等）。查阅 nixpkgs 源码或模块定义前必须先确认实际生效的
revision：

1. 读取 `flake.lock` 中 `nodes[root].inputs.nixpkgs` 对应的节点名。
2. 若存在 `follows` 链，持续解引用直到得到包含 `locked.rev` 的节点。
3. 使用该 `rev` 查阅对应源码，不假设节点名或凭记忆推断选项。

### Justfile

封装常用构建、部署、格式化与密钥维护命令。顶部启用 `bash -euo pipefail`，
`default` 按 `[linux]` / `[macos]` 自动分流。

### nvfetcher.toml 与 `_sources/`

用于管理部分非 nixpkgs 外部源码，更新时通过 `nvfetcher` 生成，不手工编辑
`_sources/`。

## 主机与模块分层

### 主机清单

| 主机名 | 平台 | 类型 | 入口 |
| :--- | :--- | :--- | :--- |
| `Mizuka` | `x86_64-linux` | NixOS 桌面 | `configurations/Mizuka/` |
| `Quebec` | `aarch64-linux` | NixOS 服务器 | `configurations/Quebec/` |
| `Shirobako` | `x86_64-linux` | NixOS 服务器 | `configurations/Shirobako/` |
| `Schwarzschild` | `aarch64-darwin` | macOS（nix-darwin） | `darwin/` |

NixOS 主机在 `flake.nix` 的 `nixosMachines` 中登记，自动生成
`nixosConfigurations.<name>` 与 `deploy.nodes.<name>`；macOS 主机在
`darwinMachines` 中登记，统一复用 `darwin/`。

### 分层原则

- **`shared/`（跨 OS 系统层）**：NixOS 与 `nix-darwin` 均自动导入。能跨平
  台复用的系统配置优先放这里，避免在 `darwin/` 与 `nixos/` 之间重复定义。
- **`nixos/` 与 `darwin/`（OS 专属层）**：按职责拆分子目录（`nixos/` 下分
  `common/`、`roles/`、`services/`、`hardware/`、`programs/`、`gui/`、
  `disk-layouts/`），其中 `nixos/common/` 会自动导入到所有 NixOS 主机。
- **`configurations/`（主机层）**：仅放主机级入口、硬件配置与单机差异。
- **`home/`（用户层）**：按平台/角色提供入口（`base.nix`、`darwin-desktop`、
  `linux-desktop`、`server`），应用配置放在 `home/apps/`；模块膨胀时按职责
  拆成目录并在 `default.nix` 中统一 `imports`。
- **主题分层**：系统级 Stylix 作为默认配色与字体来源并自动下发到 Home
  Manager；`catppuccin/nix` 保持 `autoEnable = false`，仅对需要官方专属端口
  的应用单独启用并关闭对应 Stylix target。

## 自定义包与覆盖层

- **`pkgs/`**：由 `pkgs/default.nix` 通过 `lib.packagesFromDirectoryRecursive`
  自动发现，新增 `<name>.nix` 或 `<name>/package.nix` 无需手动注册；特殊覆写
  放在 `pkgs/default.nix` 的 `overrides` 中。`lib/make-packages.nix` 会自动
  过滤 `broken` 或不支持当前平台的包，最终暴露于 `pkgs.renna.*`。
- **`overlays/`**：由 `overlays/default.nix` 自动加载目录下所有非
  `default.nix` 的 `.nix` 文件，按数字前缀顺序执行；来自 Flake 输入的
  overlay 集中在 `flake.nix` 的 `flake.overlays` 中定义。

## 操作指南

### 新增 Flake 输入

1. 在 `flake.nix` 的 `inputs` 排序块中按字母序添加输入，尽量补全 `follows`。
2. 无法完全 flat 的依赖在 `flatFlake.config.allowed` 中按需登记。
3. 运行 `nix flake lock --update-input <name>` 更新锁文件。

### 新增自定义包

1. 在 `pkgs/` 下新增 `<name>.nix`（或 `<name>/package.nix`）。
2. 如需额外覆写，在 `pkgs/default.nix` 的 `overrides` 中处理。
3. 在模块中直接引用 `pkgs.renna.<name>`。

### 添加新 NixOS 主机

1. 在 `configurations/<hostname>/` 下创建 `default.nix` 与
   `hardware-configuration.nix`（可用 `just generate-hardware-config` 生成）。
2. 在 `flake.nix` 的 `nixosMachines` 中登记主机名与 `system`。
3. 如需加密密钥，在 `.sops.yaml` 中添加主机 age 公钥（`just scan-age-key`）
   并执行 `just updatekeys`。

## 开发指南

### 常用命令与权限边界

```bash
# 快速语法与静态诊断
nixf-diagnose <file.nix>

# 格式化与 lint（调用 treefmt）
just fmt

# 纯构建验证
just darwin-build
just build
just dryrun
```

**未经用户明确授权禁止执行**：系统切换（`just`、`just deploy`、
`just darwin-deploy`、`nh * switch`、`nixos-rebuild switch`、
`darwin-rebuild switch`、`home-manager switch`）、远程部署（`deploy`、
`just rdeploy*`）、垃圾回收（`just gc`）或破坏性装机命令（`just install`、
`just bootstrap`）。

### 提交信息约定

提交标题使用简洁英文，格式为 `<scope>: <summary>`：

- `scope` 使用小写的模块、应用或目录名（如 `shared`、`firefox`、
  `shell-utils`、`justfile`、`refactor`）。
- `summary` 以小写祈使动词开头，不加句号；不同目的的改动拆成独立提交。
- 提交、推送与部署需分别取得用户授权。

### 代码风格与 Git Hooks

提交时由 `flake-modules/git-hooks.nix` 驱动 `prek` 自动校验：

- **排序块**：带 `keep-sorted` 起止注释的列表或 attrset 必须保持排序一致。
- **平台判断**：单文件内出现 2 次及以上 `stdenv.hostPlatform.is*` 时，在
  `let` 中用 `inherit (pkgs.stdenv) hostPlatform;`（或
  `inherit (stdenv) hostPlatform;`）抽出，再写 `hostPlatform.is*`。
- **Nix 检查**：遵循 `alejandra` 格式，不留未使用的函数参数
  （`nixf-diagnose` / `deadnix`）与 `statix` 警告。
- **Shell 与 Markdown**：脚本需通过 `shfmt` 和 `shellcheck -S error`；非脚
  本文件不得带可执行权限位（`check-executables-have-shebangs`）；Markdown
  需通过 `markdownlint`（行宽 <= 80 字符）。
- **密钥与生成文件**：`secrets/` 下均为 `sops` 加密文件，禁止明文写入密钥
  或提交解密临时文件；**严格禁止读取、打印或检索任何 `.decrypted*` 文件**
  （含 `cat`、`grep`、读文件工具与 glob 展开）；采用可变合并的用户配置文件
  删除声明不会自动清理旧键，
  必要时提醒用户或同步清理目标文件。

### 代码注释

- 默认不加注释，只在意图无法从代码看出时添加（如 workaround、非直观取值）。
- 注释必须使用英文，尽量一行写完，不复述代码。

## 架构图

```mermaid
graph TB
    subgraph FlakeInputs["Flake Inputs"]
        nixpkgs["nixpkgs (26.11 + unstable)"]
        hm["home-manager"]
        darwinIn["nix-darwin"]
        stylix["stylix"]
        catppuccin["catppuccin/nix"]
        sops["sops-nix"]
        deploy["deploy-rs"]
    end

    subgraph RepoLayers["Repository Layers"]
        shared["shared/"]
        nixos["nixos/ + configurations/"]
        darwin["darwin/"]
        home["home/"]
        pkgs["pkgs/"]
        overlays["overlays/"]
    end

    nixpkgs --> overlays
    pkgs --> overlays
    overlays --> shared
    stylix --> shared
    sops --> shared

    shared --> nixos
    shared --> darwin
    darwinIn --> darwin
    deploy --> nixos

    hm --> home
    catppuccin --> home
    nixos --> home
    darwin --> home
```

## 依赖关系

```mermaid
graph LR
    flake["flake.nix"]
    fmod["flake-modules/"]
    lib["lib/"]
    overlays["overlays/"]
    pkgs["pkgs/"]
    shared["shared/"]
    nixos["nixos/"]
    configs["configurations/"]
    darwin["darwin/"]
    home["home/"]
    secrets["secrets/"]

    flake --> fmod
    flake --> lib
    flake --> overlays
    flake --> shared
    flake --> configs
    flake --> darwin

    lib --> pkgs
    pkgs --> overlays
    configs --> nixos
    nixos --> home
    darwin --> home
    secrets --> nixos
    secrets --> darwin
    secrets --> home
```
