# terminal-kit

一套面向 **Linux 远端服务器 + VS Code Remote-SSH** 的零 root、可回滚、高颜值终端与效率工具套装。

- **日夜视觉自动联动**：白天采用低饱和柔雾马卡龙（适配 Catppuccin Latte 浅色背景，不刺眼），夜晚自动切至 Catppuccin Mocha 深色系（默认 `07:00-22:00` 按 `Asia/Shanghai` 切换，可通过环境变量自定义）。
- **零 root、零 Python/API 限流依赖**：全部工具使用锁定版本的静态二进制安装至 `~/.local/bin`，不请求 `api.github.com`，共享出口 IP 集群也不会触发限流；无 root 权限、裸容器、老版本 tmux (`< 3.2`) 均自动降级兼容。
- **完整交互与现代 CLI 工具链**：Starship 胶囊提示符、tmux 浮岛胶囊顶栏（支持左键/双击/滚轮交互、OSC 52 剪贴板回传、24-bit TrueColor）、`zsh-autosuggestions`、`fzf-tab`、`fast-syntax-highlighting`、`zoxide`、`atuin`、`fzf`、`eza`、`bat`、`rg`、`fd`、`delta`、`yazi`、GPU 节点自动装 `nvitop`。

---

## 一、远端 Linux 服务器一键安装

### 方式 1：通过 `curl` 直接安装（推荐）

```bash
curl -fsSL https://raw.githubusercontent.com/A-PolarBear/terminal-kit/main/install.sh | bash
```

常用参数（通过 `bash -s --` 传递）：

```bash
# 极速轻量模式（仅装 Starship + Zsh 插件 + tmux/Shell 配置，适合临时容器）
curl -fsSL https://raw.githubusercontent.com/A-PolarBear/terminal-kit/main/install.sh | bash -s -- --lite

# 通过代理下载
curl -fsSL https://raw.githubusercontent.com/A-PolarBear/terminal-kit/main/install.sh | bash -s -- --proxy http://127.0.0.1:7890

# 通过 GitHub 加速镜像下载
curl -fsSL https://raw.githubusercontent.com/A-PolarBear/terminal-kit/main/install.sh | bash -s -- --mirror https://your-mirror.example/
```

### 方式 2：克隆后本地安装

```bash
git clone https://github.com/A-PolarBear/terminal-kit.git ~/.local/src/terminal-kit
bash ~/.local/src/terminal-kit/install.sh
```

### 一键卸载与回滚

安装时会自动把原有 `~/.zshrc`、`~/.bashrc`、`~/.tmux.conf` 备份为 `*.bak.terminal-kit`。如需撤销：

```bash
bash install.sh --uninstall
```

---

## 二、本机（macOS / VS Code）配置

图标与浅色抗锯齿效果由本地终端渲染，新电脑执行两步即可完全一致：

1. 安装中英文 2:1 对齐且内置 Nerd Font 的字体：
   ```bash
   bash local-vscode/install-macos.sh
   ```
2. 将 [local-vscode/terminal-settings.json](local-vscode/terminal-settings.json) 合并进本地 VS Code `settings.json`，并执行 `Developer: Reload Window`。
   - 推荐扩展：`Catppuccin for VSCode`、`One Dark Pro`、`Auto Day Night Theme Switcher`。
   - 内置 `terminal.integrated.gpuAcceleration: "off"`，解决 macOS 浅色主题下 WebGL 字体纹理白边锯齿问题；内置 `drawBoldTextInBrightColors: false`，保留 CLI 工具的明暗高亮层级。

---

## 三、常用操作速查

### 1. tmux 浮岛胶囊顶栏（前缀 `Ctrl-b`）
- **`tm <名称>`**：在 tmux 外自动创建或 attach；在 tmux 内自动创建并无缝 `switch-client`，不会报嵌套错误。
- **左键点左上角 `❖ 会话名` 胶囊**：弹出所有会话/窗口选择树，直接点击切换。
- **左键点彩色窗口胶囊 / 顶栏滚轮**：切换窗口标签；**双击顶栏空白处**新建标签；**右键胶囊 → `Rename`** 或 `tmux rename-window 新名` 改名。
- **左键点右上角时间**（或 `Ctrl-b` 后按大写 `T`）：手动切换顶栏白天/夜晚配色。
- **分屏与复制**：`Ctrl-b %` 左右分屏、`Ctrl-b "` 上下分屏、`Ctrl-b z` 临时全屏窗格；按住 `Option` + 鼠标拖选走 VS Code 原生复制。

### 2. 日常提效指令
- **`term-theme day | night | auto`**：手动或自动切换 Starship、`delta`、`bat`、`fzf` 与运行中 tmux 的日夜主题。
- **`z <片段>` / `zi`**：目录瞬移（zoxide）。
- **`Ctrl+R`**：Atuin 模糊历史检索（按目录/退出码/耗时过滤）；`↑`/`↓` 为前缀历史检索；`→` 采纳灰字自动建议；`Tab` 触发 `fzf-tab` 预览补全。
- **`ll` / `lt`**：`eza` 图标列表与两层目录树；**`cat` / `bcat`**：`bat` 语法高亮查看；**`rg` / `fd`**：极速搜索；**`y`**：`yazi` 文件浏览（按 `q` 退出并进入该目录）；**`nvitop`**：GPU 监控。

### 3. 单机私有扩展（不入库）
如果某台服务器需要专属环境变量、代理或路径缩写，直接写入 `~/.config/terminal-kit/local.zsh`（或 `local.bash`），Shell 启动时会自动加载且不影响仓库同步。

可选环境变量（可写入 `local.zsh`）：
- `TERMINAL_KIT_TZ`：日夜判断时区（默认 `Asia/Shanghai`）
- `TERMINAL_KIT_DAY_START` / `TERMINAL_KIT_NIGHT_START`：白天/夜晚切换小时（默认 `7` / `22`）
- `TK_STAY_BASH=1`：临时阻止自动切入 Zsh
