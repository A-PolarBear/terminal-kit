<div align="center">

# terminal-kit

**Zero-root, rollback-safe terminal stack for Linux servers & VS Code Remote-SSH.**

Auto day/night color sync · Floating tmux pills · Starship capsules · 10 pinned static CLI tools

[![Platform](https://img.shields.io/badge/Linux-x86__64%20%7C%20arm64-89b4fa?style=flat-square&logo=linux&logoColor=11111b)](install.sh)
[![Zero Root](https://img.shields.io/badge/Root-Not%20Required-a6e3a1?style=flat-square)](install.sh)
[![Themes](https://img.shields.io/badge/Theme-Soft%20Pastel%20%E2%86%94%20Catppuccin%20Mocha-cba6f7?style=flat-square)](config/starship-day.toml)
[![Versions](https://img.shields.io/badge/Releases-Pinned%20(Zero%20API%20Limit)-f9e2af?style=flat-square)](versions.env)

**English** · [简体中文](README.zh-CN.md)

<br/>

<img src="assets/hero-day-night.png" alt="terminal-kit Daytime Soft Pastel and Nighttime Catppuccin Mocha showcase" width="100%" />

</div>

## Highlights

- **Automatic Day / Night Visual Sync**: Uses low-saturation **Soft Pastel** capsules during the day (designed for Catppuccin Latte light backgrounds without glare) and switches automatically to **Catppuccin Mocha** at night (`07:00–22:00`, customizable via environment variables). Starship, `tmux`, `delta`, `bat`, and `fzf` all switch together.
- **Zero Root, Zero API Rate Limits, Zero Python Dependency**: Installs pinned static binaries directly into `~/.local/bin` via direct release URLs in [versions.env](versions.env) (zero `api.github.com` calls, so shared-IP clusters never hit 403 rate limits). Config management uses pure POSIX `bash` + `awk` with fenced markers for idempotent upgrades and clean rollback.
- **Graceful Degradation Everywhere**: Automatically detects `x86_64` and `arm64`, falls back to [config/tmux-compat.conf](config/tmux-compat.conf) on legacy `tmux < 3.2`, guards `allow-passthrough` on `tmux < 3.3`, and falls back to [config/shell-init.bash](config/shell-init.bash) if Zsh is unavailable.
- **Native-Feeling Remote-SSH UX**: 24-bit TrueColor (`RGB`/`Tc` + `COLORTERM=truecolor`), OSC 52 clipboard passthrough back to your local OS, clickable floating tmux window pills, and smart `tm <name>` session switching that never throws nesting errors inside tmux.

---

## Quick Install (Remote Linux Server)

<p align="center">
  <img src="assets/install-carbon.png" alt="One-line install command" width="96%" />
</p>

### 1. Direct install via `curl` (Recommended)

```bash
curl -fsSL https://raw.githubusercontent.com/A-PolarBear/terminal-kit/main/install.sh | bash
```

Common flags (passed through `bash -s --`):

```bash
# Lite mode: Starship + Zsh plugins + tmux/Shell configs only (fast setup for ephemeral containers)
curl -fsSL https://raw.githubusercontent.com/A-PolarBear/terminal-kit/main/install.sh | bash -s -- --lite

# Install through an HTTP/HTTPS proxy
curl -fsSL https://raw.githubusercontent.com/A-PolarBear/terminal-kit/main/install.sh | bash -s -- --proxy http://127.0.0.1:7890

# Install through a GitHub download mirror prefix
curl -fsSL https://raw.githubusercontent.com/A-PolarBear/terminal-kit/main/install.sh | bash -s -- --mirror https://your-mirror.example/

# Pin a specific fork or branch/tag
curl -fsSL https://raw.githubusercontent.com/A-PolarBear/terminal-kit/main/install.sh | bash -s -- --repo owner/terminal-kit --ref main
```

### 2. Clone and run locally

```bash
git clone https://github.com/A-PolarBear/terminal-kit.git ~/.local/src/terminal-kit
bash ~/.local/src/terminal-kit/install.sh
```

### 3. Clean rollback & uninstall

The installer backs up existing `~/.zshrc`, `~/.bashrc`, and `~/.tmux.conf` to `*.bak.terminal-kit` before adding fenced `# >>> terminal-kit >>>` blocks. Remove all managed blocks and configs anytime:

```bash
bash install.sh --uninstall
# or remotely:
curl -fsSL https://raw.githubusercontent.com/A-PolarBear/terminal-kit/main/install.sh | bash -s -- --uninstall
```

---

## Modern CLI Toolkit

<p align="center">
  <img src="assets/showcase-cli.png" alt="Atuin Ctrl+R history search and delta side-by-side git diff showcase" width="96%" />
</p>

All binary versions are pinned in [versions.env](versions.env) for reproducible `x86_64` and `arm64` installs:

| Tool | Pinned Version | Role |
| :--- | :--- | :--- |
| [starship](https://starship.rs) | `v1.28.0` | Cross-shell capsule prompt (separate day/night TOML presets) |
| [zoxide](https://github.com/ajeetdsouza/zoxide) | `v0.11.0` | Smart directory jumper (`z <query>`, `zi`) |
| [atuin](https://github.com/atuinsh/atuin) | `v18.27.0` | SQLite-backed `Ctrl+R` history search with exit code, duration & directory scope |
| [fzf](https://github.com/junegunn/fzf) | `v0.75.0` | Fuzzy finder driving `fzf-tab` interactive preview completion |
| [eza](https://github.com/eza-community/eza) | `v0.23.5` | Modern `ls` with Nerd Font icons & Git status (`ll`, `lt`) |
| [bat](https://github.com/sharkdp/bat) | `v0.27.0` | Syntax-highlighted file viewer with auto light/dark themes (`cat`, `bcat`) |
| [ripgrep](https://github.com/BurntSushi/ripgrep) | `16.0.0` | Fast recursive regex search (`rg`) |
| [fd](https://github.com/sharkdp/fd) | `v10.5.2` | Fast, user-friendly `find` replacement (`fd`) |
| [delta](https://github.com/dandavison/delta) | `0.23.0` | Side-by-side `git diff` pager with word-level highlights & auto day/night theme |
| [yazi](https://github.com/sxyazi/yazi) | `v26.9.1` | Terminal file manager (`y` changes cwd on exit) |

Plus **Zsh plugins** (`zsh-autosuggestions`, `fzf-tab`, `fast-syntax-highlighting`) installed to `~/.local/share/terminal-kit/plugins`, and automatic `nvitop` installation on NVIDIA GPU nodes when `nvidia-smi` is detected.

---

## Local macOS & VS Code Setup

Glyphs, CJK alignment, and light-mode font rendering happen on your local machine. Run two steps on any new Mac for an identical look:

1. **Install `Maple Mono NF CN`** (2:1 CJK-to-Latin width ratio with built-in Nerd Font glyphs):
   ```bash
   bash local-vscode/install-macos.sh
   ```
2. **Merge [local-vscode/terminal-settings.json](local-vscode/terminal-settings.json)** into your local VS Code `settings.json`, then run `Developer: Reload Window`.
   - Recommended extensions: `Catppuccin for VSCode`, `One Dark Pro`, `Auto Day Night Theme Switcher`.
   - **Why `terminal.integrated.gpuAcceleration: "off"`?** On macOS with light backgrounds, VS Code's WebGL terminal renderer introduces white-halo / jagged subpixel edges around dark text. Switching to the DOM/Canvas renderer restores crisp macOS font smoothing.
   - **Why `drawBoldTextInBrightColors: false` + distinct `ansi*` / `ansiBright*` palettes?** Prevents bold CLI output from collapsing into washed-out shades, preserving highlight contrast inside interactive TUI and AI CLI tools.
   - **Auto switcher persistence**: Day/night palettes are stored under `autoDayNightThemeSwitcher.dayThemeCustomizations` and `nightThemeCustomizations` so scheduled switches never wipe your terminal colors.

---

## Interactive Cheatsheet

### tmux Floating Pills (Prefix: `Ctrl-b`)

| Action / Command | Behavior |
| :--- | :--- |
| `tm <name>` | Outside tmux: attach or create session. Inside tmux: create detached session and `switch-client` cleanly (zero nesting errors). |
| Left-click `❖ session` pill | Open interactive `choose-tree -Zs` session & window switcher. |
| Left-click window pill / Scroll top bar | Switch active window tab directly with mouse or scroll wheel. |
| Double-click empty top bar | Open a new window tab immediately (`new-window -a`). |
| Right-click window pill → `Rename` | Rename the current pill (or run `tmux rename-window <new-name>`). |
| Left-click top-right clock (or `Ctrl-b` + `T`) | Toggle tmux top bar between Daytime Soft Pastel and Nighttime Mocha. |
| `Ctrl-b %` / `Ctrl-b "` / `Ctrl-b z` | Vertical split / horizontal split / temporary pane zoom. |
| `Option` + mouse drag | Native VS Code text selection & copy (in addition to OSC 52 copy). |

### Daily Shell Commands & Keybindings

| Command / Key | Description |
| :--- | :--- |
| `term-theme day \| night \| auto` | Sync Starship, `delta`, `bat`, `fzf`, and active tmux theme manually or back to time-based auto mode. |
| `z <part>` / `zi` | Jump to frecent directories via `zoxide` (`zi` opens interactive fuzzy picker). |
| `Ctrl+R` | Atuin fuzzy history search (press `Ctrl+R` again to cycle `DIRECTORY` / `SESSION` / `GLOBAL` scope). |
| `↑` / `↓` · `→` · `Tab` | Prefix history search · Accept inline gray autosuggestion · `fzf-tab` fuzzy completion with preview. |
| `ll` / `lt` | `eza --icons --git` detailed list and 2-level directory tree. |
| `cat` / `bcat` | `bat` syntax-highlighted viewer (`bcat` includes header & line numbers). |
| `y` | Launch `yazi` file manager; pressing `q` exits into the browsed directory. |

---

## Per-Machine Overrides (Never Committed)

Keep server-specific proxies, CUDA paths, or shortcuts outside the repository by placing them in:

- `~/.config/terminal-kit/local.zsh` (or `local.bash`)

They are sourced automatically on shell startup and untouched by future `install.sh` updates.

Optional environment variables (set in `local.zsh`):

| Variable | Default | Description |
| :--- | :--- | :--- |
| `TERMINAL_KIT_TZ` | `Asia/Shanghai` | Timezone used for automatic day/night switching |
| `TERMINAL_KIT_DAY_START` | `7` | Hour (0–23) to switch to Daytime Soft Pastel |
| `TERMINAL_KIT_NIGHT_START` | `22` | Hour (0–23) to switch to Nighttime Catppuccin Mocha |
| `TK_STAY_BASH` | unset | Set `TK_STAY_BASH=1` to temporarily stay in Bash instead of exec'ing Zsh |

---

## Repository Layout

```text
terminal-kit/
├── install.sh                       # Universal zero-root Linux installer (--lite, --proxy, --mirror, --uninstall)
├── versions.env                     # Pinned release tags & asset names for x86_64 and arm64
├── config/
│   ├── starship-day.toml            # Daytime Soft Pastel capsule prompt
│   ├── starship-night.toml          # Nighttime Catppuccin Mocha capsule prompt
│   ├── tmux-day.conf                # Daytime floating pills top bar + TrueColor + mouse gestures
│   ├── tmux-night.conf              # Nighttime Mocha floating pills top bar
│   ├── tmux-compat.conf             # Fallback config for tmux < 3.2
│   ├── shell-init.zsh               # Zsh plugins, keybindings, tm(), term-theme(), CLI integrations
│   └── shell-init.bash              # Bash fallback & automatic interactive Zsh handoff
├── local-vscode/
│   ├── install-macos.sh             # Installs Maple Mono NF CN font on macOS
│   └── terminal-settings.json       # VS Code day/night palettes + crisp macOS light-mode rendering
└── assets/
    ├── hero-day-night.png           # Day/Night showcase
    ├── install-carbon.png           # One-line install card
    └── showcase-cli.png             # Atuin & delta showcase
```
