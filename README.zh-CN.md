<div align="center">

# terminal-kit

**面向 Linux 远端服务器与 VS Code Remote-SSH 的零 root、可回滚终端与效率套装。**

日夜配色自动联动 · tmux 浮岛胶囊顶栏 · Starship 胶囊提示符 · 10 款锁定版本静态 CLI 工具

[![Platform](https://img.shields.io/badge/Linux-x86__64%20%7C%20arm64-89b4fa?style=flat-square&logo=linux&logoColor=11111b)](install.sh)
[![Zero Root](https://img.shields.io/badge/Root-免%20Root%20安装-a6e3a1?style=flat-square)](install.sh)
[![Themes](https://img.shields.io/badge/配色-柔雾马卡龙%20%E2%86%94%20Catppuccin%20Mocha-cba6f7?style=flat-square)](config/starship-day.toml)
[![Versions](https://img.shields.io/badge/依赖-版本锁定（零%20API%20限流）-f9e2af?style=flat-square)](versions.env)

[English](README.md) · **简体中文**

<br/>

<img src="assets/hero-day-night.png" alt="terminal-kit 白天柔雾马卡龙与夜晚 Catppuccin Mocha 效果对比" width="100%" />

</div>

## 核心特性

- **日夜视觉自动联动**：白天使用低饱和**柔雾马卡龙**胶囊（适配 Catppuccin Latte 浅色背景，不刺眼），夜晚自动切至 **Catppuccin Mocha** 深色系（默认按 `Asia/Shanghai` 的 `07:00-22:00` 切换，可通过环境变量自定义）。Starship、`tmux`、`delta`、`bat` 与 `fzf` 同步联动。
- **零 root、零 GitHub API 限流、零 Python 依赖**：全部二进制工具通过 [versions.env](versions.env) 锁定版本与直链下载到 `~/.local/bin`，不调用 `api.github.com`，共享出口 IP 集群也不会遇到 403 限流。配置写入基于纯 POSIX `bash` + `awk` 围栏块，重复执行幂等且支持一键回滚。
- **全环境自动降级兼容**：自动识别 `x86_64` 与 `arm64`；老版本 `tmux < 3.2` 自动启用 [config/tmux-compat.conf](config/tmux-compat.conf)，`tmux < 3.3` 自动跳过 `allow-passthrough`；无 Zsh 的裸容器自动降级到 [config/shell-init.bash](config/shell-init.bash)。
- **贴近原生体验的 Remote-SSH 交互**：完整 24-bit TrueColor（`RGB`/`Tc` 与 `COLORTERM=truecolor`）、OSC 52 剪贴板回传、可点击可滚轮的 tmux 浮岛胶囊顶栏，以及在 tmux 内外都能无缝切换的 `tm <名称>` 命令。

---

## 一、远端 Linux 服务器一键安装

<p align="center">
  <img src="assets/install-carbon.png" alt="一键安装命令卡片" width="96%" />
</p>

### 1. 通过 `curl` 直接安装（推荐）

```bash
curl -fsSL https://raw.githubusercontent.com/A-PolarBear/terminal-kit/main/install.sh | bash
```

常用参数（通过 `bash -s --` 传递）：

```bash
# 极速轻量模式（仅装 Starship + Zsh 插件 + tmux/Shell 配置，适合临时容器）
curl -fsSL https://raw.githubusercontent.com/A-PolarBear/terminal-kit/main/install.sh | bash -s -- --lite

# 通过 HTTP/HTTPS 代理下载
curl -fsSL https://raw.githubusercontent.com/A-PolarBear/terminal-kit/main/install.sh | bash -s -- --proxy http://127.0.0.1:7890

# 通过 GitHub 加速镜像前缀下载
curl -fsSL https://raw.githubusercontent.com/A-PolarBear/terminal-kit/main/install.sh | bash -s -- --mirror https://your-mirror.example/

# 指定自有 fork 或分支/标签
curl -fsSL https://raw.githubusercontent.com/A-PolarBear/terminal-kit/main/install.sh | bash -s -- --repo owner/terminal-kit --ref main
```

### 2. 克隆仓库后本地安装

```bash
git clone https://github.com/A-PolarBear/terminal-kit.git ~/.local/src/terminal-kit
bash ~/.local/src/terminal-kit/install.sh
```

### 3. 一键卸载与回滚

安装时会自动将原有 `~/.zshrc`、`~/.bashrc`、`~/.tmux.conf` 备份为 `*.bak.terminal-kit`，并仅在 `# >>> terminal-kit >>>` 围栏块内写入配置。需要撤销时直接执行：

```bash
bash install.sh --uninstall
# 或远程执行：
curl -fsSL https://raw.githubusercontent.com/A-PolarBear/terminal-kit/main/install.sh | bash -s -- --uninstall
```

---

## 二、内置现代 CLI 工具链

<p align="center">
  <img src="assets/showcase-cli.png" alt="Atuin Ctrl+R 历史检索与 delta 双栏 git diff 展示" width="96%" />
</p>

全部静态二进制均在 [versions.env](versions.env) 锁定版本，同时支持 `x86_64` 与 `arm64`：

| 工具 | 锁定版本 | 作用 |
| :--- | :--- | :--- |
| [starship](https://starship.rs) | `v1.28.0` | 跨 Shell 胶囊提示符（内置日夜两套 TOML 配色） |
| [zoxide](https://github.com/ajeetdsouza/zoxide) | `v0.11.0` | 智能目录瞬移（`z <片段>`、`zi` 模糊选择） |
| [atuin](https://github.com/atuinsh/atuin) | `v18.27.0` | SQLite 驱动的 `Ctrl+R` 历史检索（支持目录作用域、退出码与耗时） |
| [fzf](https://github.com/junegunn/fzf) | `v0.75.0` | 通用模糊选择器，同时驱动 `fzf-tab` 补全预览 |
| [eza](https://github.com/eza-community/eza) | `v0.23.5` | 带 Nerd Font 图标与 Git 状态的现代 `ls`（`ll`、`lt`） |
| [bat](https://github.com/sharkdp/bat) | `v0.27.0` | 自动切换日夜主题的语法高亮查看器（`cat`、`bcat`） |
| [ripgrep](https://github.com/BurntSushi/ripgrep) | `16.0.0` | 极速正则内容检索（`rg`） |
| [fd](https://github.com/sharkdp/fd) | `v10.5.2` | 直观高速的文件查找（`fd`） |
| [delta](https://github.com/dandavison/delta) | `0.23.0` | 双栏 `git diff` 对比与词级高亮，自动联动浅色/深色主题 |
| [yazi](https://github.com/sxyazi/yazi) | `v26.9.1` | 终端文件管理器（用 `y` 启动，按 `q` 退出时自动切到目标目录） |

同时内置 **Zsh 三件套插件**（`zsh-autosuggestions`、`fzf-tab`、`fast-syntax-highlighting`，安装于 `~/.local/share/terminal-kit/plugins`）；若节点检测到 `nvidia-smi`，还会自动安装 `nvitop` 显卡监控面板。

---

## 三、本机（macOS / VS Code）配置

图标显示、中英文 2:1 对齐以及浅色抗锯齿效果由本地终端负责渲染。换新电脑后两步即可还原一致体验：

1. **安装 `Maple Mono NF CN` 字体**（中英文 2:1 严格对齐且内置 Nerd Font 图标）：
   ```bash
   bash local-vscode/install-macos.sh
   ```
2. **合并 [local-vscode/terminal-settings.json](local-vscode/terminal-settings.json)** 到本地 VS Code `settings.json`，然后执行 `Developer: Reload Window`。
   - 推荐扩展：`Catppuccin for VSCode`、`One Dark Pro`、`Auto Day Night Theme Switcher`。
   - **为什么设置 `terminal.integrated.gpuAcceleration: "off"`**：macOS 浅色背景下，VS Code 默认 WebGL 终端渲染容易出现字体纹理白边与边缘锯齿，关闭后恢复原生平滑抗锯齿。
   - **为什么设置 `drawBoldTextInBrightColors: false` 并区分 `ansi*` 与 `ansiBright*`**：避免粗体文本把高亮色阶压平，完整保留终端 TUI 与 CLI 工具的输出层级。
   - **日夜切换防重置**：终端配色已写入 `autoDayNightThemeSwitcher.dayThemeCustomizations` 与 `nightThemeCustomizations`，定时换肤时不会被插件清空。

---

## 四、常用操作速查

### tmux 浮岛胶囊顶栏（前缀 `Ctrl-b`）

| 操作 / 命令 | 效果 |
| :--- | :--- |
| `tm <名称>` | 在 tmux 外自动创建或 attach；在 tmux 内自动后台创建并无缝 `switch-client`，不会触发嵌套报错。 |
| 左键点击左上角 `❖ 会话名` 胶囊 | 弹出 `choose-tree -Zs` 会话与窗口选择树，直接点击切换。 |
| 左键点击彩色窗口胶囊 / 顶栏滚轮 | 直接点击或滚轮切换窗口标签。 |
| 双击顶栏空白区域 | 立即新建窗口标签（`new-window -a`）。 |
| 右键窗口胶囊 → `Rename` | 给当前胶囊改名（也可执行 `tmux rename-window 新名`）。 |
| 左键点击右上角时间（或 `Ctrl-b` 后按大写 `T`） | 手动切换顶栏白天柔雾马卡龙 / 夜晚 Mocha 配色。 |
| `Ctrl-b %` / `Ctrl-b "` / `Ctrl-b z` | 左右分屏 / 上下分屏 / 临时全屏放大当前窗格。 |
| 按住 `Option` + 鼠标拖选 | 走 VS Code 原生选区复制（同时支持 tmux OSC 52 回传）。 |

### 日常提效命令与快捷键

| 命令 / 快捷键 | 说明 |
| :--- | :--- |
| `term-theme day \| night \| auto` | 手动或自动同步 Starship、`delta`、`bat`、`fzf` 与当前 tmux 的日夜主题。 |
| `z <片段>` / `zi` | `zoxide` 常用目录瞬移（`zi` 打开交互模糊选择）。 |
| `Ctrl+R` | Atuin 模糊历史检索（连续按 `Ctrl+R` 循环切换当前目录 / 会话 / 全局作用域）。 |
| `↑` / `↓` · `→` · `Tab` | 前缀历史检索 · 采纳右侧灰字自动建议 · `fzf-tab` 带预览补全。 |
| `ll` / `lt` | `eza --icons --git` 图标列表与两层目录树。 |
| `cat` / `bcat` | `bat` 语法高亮查看（`bcat` 显示文件名头与行号）。 |
| `y` | 打开 `yazi` 文件浏览，按 `q` 退出并停留在浏览目录。 |

---

## 五、单机私有扩展（不入库）

每台服务器专属的代理、CUDA 环境变量或工作目录别名，直接写入：

- `~/.config/terminal-kit/local.zsh`（或 `local.bash`）

Shell 启动时会自动加载，后续拉取更新仓库不会覆盖这些私有配置。

可在 `local.zsh` 中配置的可选环境变量：

| 变量名 | 默认值 | 说明 |
| :--- | :--- | :--- |
| `TERMINAL_KIT_TZ` | `Asia/Shanghai` | 自动判断白天/夜晚所用的时区 |
| `TERMINAL_KIT_DAY_START` | `7` | 切换为白天配色的小时（0-23） |
| `TERMINAL_KIT_NIGHT_START` | `22` | 切换为夜晚配色的小时（0-23） |
| `TK_STAY_BASH` | 未设置 | 设为 `1` 可临时停留在 Bash，不自动切入 Zsh |

---

## 六、仓库目录结构

```text
terminal-kit/
├── install.sh                       # Linux 通用零 root 安装脚本（支持 --lite / --proxy / --mirror / --uninstall）
├── versions.env                     # x86_64 与 arm64 工具锁定版本与直链清单
├── config/
│   ├── starship-day.toml            # 白天柔雾马卡龙胶囊提示符配置
│   ├── starship-night.toml          # 夜晚 Catppuccin Mocha 胶囊提示符配置
│   ├── tmux-day.conf                # 白天浮岛胶囊顶栏 + TrueColor + 鼠标交互配置
│   ├── tmux-night.conf              # 夜晚 Mocha 浮岛胶囊顶栏配置
│   ├── tmux-compat.conf             # tmux < 3.2 降级兼容配置
│   ├── shell-init.zsh               # Zsh 插件、快捷键、tm()、term-theme() 与 CLI 集成
│   └── shell-init.bash              # Bash 降级配置与交互式自动切入 Zsh 逻辑
├── local-vscode/
│   ├── install-macos.sh             # macOS 一键安装 Maple Mono NF CN 字体
│   └── terminal-settings.json       # VS Code 日夜终端配色与浅色清晰渲染配置
└── assets/
    ├── hero-day-night.png           # 白天与夜晚效果对比图
    ├── install-carbon.png           # 一键安装 Carbon 卡片图
    └── showcase-cli.png             # Atuin 与 delta 效果展示图
```
