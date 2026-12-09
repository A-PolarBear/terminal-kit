#!/usr/bin/env bash
# ==============================================================================
# Terminal Kit — Universal Zero-Root Server Installer (Linux x86_64 & aarch64)
#
# Usage:
#   ./install.sh [options]
#   curl -fsSL https://raw.githubusercontent.com/A-PolarBear/terminal-kit/main/install.sh | bash
#   curl -fsSL https://raw.githubusercontent.com/A-PolarBear/terminal-kit/main/install.sh | bash -s -- --lite --proxy http://127.0.0.1:7890
#
# Options:
#   --lite              Fast install (Starship + Zsh plugins + configs only)
#   --proxy <url>       HTTP/HTTPS proxy URL for downloads
#   --mirror <prefix>   GitHub download mirror prefix (e.g. https://gh-proxy.com/)
#   --repo <owner/repo> GitHub repo when run via curl|bash (default: $TK_REPO)
#   --ref <branch/tag>  Git branch or tag (default: main)
#   --uninstall         Remove all terminal-kit config blocks and files
#   -h, --help          Show this help
# ==============================================================================
set -euo pipefail

TK_REPO="${TK_REPO:-A-PolarBear/terminal-kit}"
TK_REF="${TK_REF:-main}"
TK_MIRROR="${GH_MIRROR:-}"
TK_LITE=0
TK_UNINSTALL=0

while [ "$#" -gt 0 ]; do
  case "$1" in
    --lite)      TK_LITE=1; shift ;;
    --uninstall) TK_UNINSTALL=1; shift ;;
    --proxy)
      export HTTP_PROXY="$2" HTTPS_PROXY="$2" http_proxy="$2" https_proxy="$2"
      shift 2 ;;
    --mirror)
      TK_MIRROR="${2%/}/"
      shift 2 ;;
    --repo)
      TK_REPO="$2"; shift 2 ;;
    --ref)
      TK_REF="$2"; shift 2 ;;
    -h|--help)
      sed -n '2,18p' "$0" 2>/dev/null || echo "Usage: install.sh [--lite] [--proxy URL] [--mirror PREFIX] [--repo OWNER/REPO] [--uninstall]"
      exit 0 ;;
    *)
      echo "Unknown option: $1" >&2; exit 1 ;;
  esac
done

BIN_DIR="$HOME/.local/bin"
CFG_DIR="$HOME/.config/terminal-kit"
TMUX_CFG_DIR="$HOME/.config/tmux"
PLUGIN_DIR="$HOME/.local/share/terminal-kit/plugins"

log()  { printf '\033[1;34m[terminal-kit]\033[0m %s\n' "$*"; }
ok()   { printf '\033[1;32m[     ok     ]\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33m[    warn    ]\033[0m %s\n' "$*"; }

# Pure-POSIX fenced block helpers (zero python3 dependency)
remove_block() {
  local file="$1" marker="$2"
  [ -f "$file" ] || return 0
  local start="# >>> ${marker} >>>" end="# <<< ${marker} <<<"
  local tmp="${file}.tk-tmp.$$"
  awk -v s="$start" -v e="$end" '
    $0 == s { skip = 1; next }
    $0 == e { skip = 0; next }
    !skip { print }
  ' "$file" > "$tmp" && mv "$tmp" "$file"
}

upsert_block() {
  local file="$1" marker="$2" body="$3"
  touch "$file"
  [ -f "${file}.bak.terminal-kit" ] || cp "$file" "${file}.bak.terminal-kit"
  remove_block "$file" "$marker"
  {
    [ -s "$file" ] && printf '\n'
    printf '# >>> %s >>>\n' "$marker"
    printf '%s\n' "$body"
    printf '# <<< %s <<<\n' "$marker"
  } >> "$file"
}

# ------------------------------------------------------------------------------
# Uninstall mode
# ------------------------------------------------------------------------------
if [ "$TK_UNINSTALL" -eq 1 ]; then
  remove_block "$HOME/.zshrc" "terminal-kit"
  remove_block "$HOME/.bashrc" "terminal-kit"
  remove_block "$HOME/.tmux.conf" "terminal-kit"
  rm -rf "$CFG_DIR"
  rm -f "$TMUX_CFG_DIR/pills-day.conf" "$TMUX_CFG_DIR/pills-night.conf" "$TMUX_CFG_DIR/pills-compat.conf"
  ok "Uninstalled terminal-kit configs cleanly. Re-open your terminal to restore defaults."
  echo "  (Binaries in ~/.local/bin and plugins in ~/.local/share/terminal-kit/plugins were kept.)"
  exit 0
fi

# ------------------------------------------------------------------------------
# Platform & Architecture check
# ------------------------------------------------------------------------------
OS_NAME="$(uname -s)"
if [ "$OS_NAME" = "Darwin" ]; then
  warn "macOS detected. This installer targets Linux servers."
  echo "  For macOS local setup (font + VS Code settings), see local-vscode/install-macos.sh"
  exit 1
fi
if [ "$OS_NAME" != "Linux" ]; then
  warn "Unsupported OS: $OS_NAME"; exit 1
fi

RAW_ARCH="$(uname -m)"
case "$RAW_ARCH" in
  x86_64|amd64)  ARCH_KEY="X86_64" ;;
  aarch64|arm64) ARCH_KEY="ARM64" ;;
  *) warn "Unsupported architecture: $RAW_ARCH"; exit 1 ;;
esac

TMP_DIR="$(mktemp -d)"
trap 'rm -rf "$TMP_DIR"' EXIT
mkdir -p "$BIN_DIR" "$CFG_DIR" "$TMUX_CFG_DIR" "$PLUGIN_DIR"
export PATH="$BIN_DIR:$PATH"

log "Host: $(hostname) | OS: $OS_NAME | Arch: $RAW_ARCH | Mode: $([ "$TK_LITE" -eq 1 ] && echo lite || echo full)"

# ------------------------------------------------------------------------------
# Locate config source (local clone vs remote raw.githubusercontent.com)
# ------------------------------------------------------------------------------
SCRIPT_DIR=""
if [ -n "${BASH_SOURCE[0]:-}" ] && [ -f "${BASH_SOURCE[0]}" ]; then
  SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
fi

SRC_DIR=""
if [ -n "$SCRIPT_DIR" ] && [ -f "$SCRIPT_DIR/versions.env" ] && [ -d "$SCRIPT_DIR/config" ]; then
  SRC_DIR="$SCRIPT_DIR"
  ok "Using local repository files from $SRC_DIR"
else
  if [ -z "$TK_REPO" ]; then
    warn "Running remotely without local config/ directory. Set --repo <owner/repo> or TK_REPO."
    exit 1
  fi
  SRC_DIR="$TMP_DIR/repo"
  mkdir -p "$SRC_DIR/config"
  RAW_BASE="${TK_MIRROR}https://raw.githubusercontent.com/${TK_REPO}/${TK_REF}"
  log "Fetching config files from $RAW_BASE ..."
  for rel in versions.env config/starship-day.toml config/starship-night.toml \
             config/tmux-day.conf config/tmux-night.conf config/tmux-compat.conf \
             config/shell-init.zsh config/shell-init.bash; do
    curl -fsSL --retry 2 --connect-timeout 15 "${RAW_BASE}/${rel}" -o "${SRC_DIR}/${rel}"
  done
  ok "Fetched config files."
fi

# shellcheck disable=SC1090
. "$SRC_DIR/versions.env"

# ------------------------------------------------------------------------------
# Download & extract locked release binary (zero GitHub API calls!)
# ------------------------------------------------------------------------------
install_locked_bin() {
  local bin_name="$1"
  local var_prefix="$2"

  if [ -x "$BIN_DIR/$bin_name" ] || command -v "$bin_name" >/dev/null 2>&1; then
    ok "$bin_name already installed ($(command -v "$bin_name" || echo "$BIN_DIR/$bin_name"))"
    return 0
  fi

  local repo_var="${var_prefix}_REPO"
  local tag_var="${var_prefix}_TAG"
  local asset_var="${var_prefix}_ASSET_${ARCH_KEY}"
  local repo="${!repo_var}" tag="${!tag_var}" asset="${!asset_var}"
  local url="${TK_MIRROR}https://github.com/${repo}/releases/download/${tag}/${asset}"

  log "Installing $bin_name ($tag) ..."
  local fname="$TMP_DIR/$asset"
  local extdir="$TMP_DIR/ext_${bin_name}"
  mkdir -p "$extdir"

  if ! curl -fsSL --retry 2 --connect-timeout 20 -L "$url" -o "$fname"; then
    warn "Download failed for $bin_name ($url); skipping."
    return 0
  fi

  case "$fname" in
    *.tar.gz|*.tgz) tar -xzf "$fname" -C "$extdir" ;;
    *.zip)
      if command -v unzip >/dev/null 2>&1; then
        unzip -qo "$fname" -d "$extdir"
      elif command -v python3 >/dev/null 2>&1; then
        python3 -c "import zipfile,sys; zipfile.ZipFile(sys.argv[1]).extractall(sys.argv[2])" "$fname" "$extdir"
      else
        warn "Neither unzip nor python3 available to extract $asset; skipping $bin_name."
        return 0
      fi
      ;;
    *) cp "$fname" "$extdir/$bin_name" ;;
  esac

  local found
  found="$(find "$extdir" -type f -name "$bin_name" | head -n 1 || true)"
  if [ -n "$found" ]; then
    cp "$found" "$BIN_DIR/$bin_name"
    chmod +x "$BIN_DIR/$bin_name"
    if [ "$bin_name" = "yazi" ]; then
      local ya_found
      ya_found="$(find "$extdir" -type f -name "ya" | head -n 1 || true)"
      [ -n "$ya_found" ] && cp "$ya_found" "$BIN_DIR/ya" && chmod +x "$BIN_DIR/ya"
    fi
    ok "Installed $bin_name -> $BIN_DIR/$bin_name"
  else
    warn "Binary '$bin_name' not found in archive; skipping."
  fi
}

# Always install Starship
install_locked_bin "starship" "STARSHIP"

if [ "$TK_LITE" -eq 0 ]; then
  install_locked_bin "zoxide" "ZOXIDE"
  install_locked_bin "atuin"  "ATUIN"
  install_locked_bin "fzf"    "FZF"
  install_locked_bin "eza"    "EZA"
  install_locked_bin "bat"    "BAT"
  install_locked_bin "rg"     "RG"
  install_locked_bin "fd"     "FD"
  install_locked_bin "delta"  "DELTA"
  install_locked_bin "yazi"   "YAZI"

  # Install nvitop only when NVIDIA GPU driver or nvidia-smi is present (best-effort)
  if command -v nvitop >/dev/null 2>&1; then
    ok "nvitop already installed ($(command -v nvitop))"
  elif command -v nvidia-smi >/dev/null 2>&1; then
    if command -v uv >/dev/null 2>&1; then
      log "GPU detected; installing nvitop via uv tool ..."
      uv tool install nvitop >/dev/null 2>&1 && ok "Installed nvitop via uv" || warn "uv tool install nvitop skipped."
    elif command -v python3 >/dev/null 2>&1; then
      log "GPU detected; installing nvitop via pip --user ..."
      python3 -m pip install --user -q nvitop 2>/dev/null && ok "Installed nvitop via pip --user" || warn "pip install nvitop skipped."
    fi
  fi
fi

# ------------------------------------------------------------------------------
# Install Zsh plugins (uses git if available, else tarball via curl!)
# ------------------------------------------------------------------------------
install_plugin() {
  local name="$1" repo="$2" branch="$3"
  if [ -d "$PLUGIN_DIR/$name" ] && [ -n "$(ls -A "$PLUGIN_DIR/$name" 2>/dev/null)" ]; then
    ok "Plugin $name already present"
    return 0
  fi
  log "Installing plugin $name ..."
  if command -v git >/dev/null 2>&1; then
    git clone --depth=1 "${TK_MIRROR}https://github.com/${repo}.git" "$PLUGIN_DIR/$name" >/dev/null 2>&1 \
      && ok "Cloned $name" && return 0
  fi
  local tgz="$TMP_DIR/${name}.tar.gz"
  local url="${TK_MIRROR}https://github.com/${repo}/archive/refs/heads/${branch}.tar.gz"
  if curl -fsSL --retry 2 --connect-timeout 20 -L "$url" -o "$tgz"; then
    mkdir -p "$PLUGIN_DIR/$name"
    tar -xzf "$tgz" --strip-components=1 -C "$PLUGIN_DIR/$name"
    ok "Fetched $name tarball"
  else
    warn "Failed to fetch plugin $name; skipping."
  fi
}

install_plugin "zsh-autosuggestions"      "zsh-users/zsh-autosuggestions"              "master"
install_plugin "fzf-tab"                  "Aloxaf/fzf-tab"                             "master"
install_plugin "fast-syntax-highlighting" "zdharma-continuum/fast-syntax-highlighting" "master"

# ------------------------------------------------------------------------------
# Install Zsh if missing and we have root/passwordless sudo
# ------------------------------------------------------------------------------
try_install_zsh() {
  command -v zsh >/dev/null 2>&1 && return 0
  local elev=""
  if [ "$(id -u)" -eq 0 ]; then
    elev=""
  elif command -v sudo >/dev/null 2>&1 && sudo -n true 2>/dev/null; then
    elev="sudo"
  else
    return 1
  fi

  log "zsh not found; attempting package install ..."
  if command -v apt-get >/dev/null 2>&1; then
    $elev env DEBIAN_FRONTEND=noninteractive apt-get update -qq && $elev env DEBIAN_FRONTEND=noninteractive apt-get install -y -qq zsh >/dev/null 2>&1
  elif command -v dnf >/dev/null 2>&1; then
    $elev dnf install -y -q zsh >/dev/null 2>&1
  elif command -v yum >/dev/null 2>&1; then
    $elev yum install -y -q zsh >/dev/null 2>&1
  elif command -v apk >/dev/null 2>&1; then
    $elev apk add --no-cache -q zsh >/dev/null 2>&1
  elif command -v pacman >/dev/null 2>&1; then
    $elev pacman -Sy --noconfirm zsh >/dev/null 2>&1
  else
    return 1
  fi
}
try_install_zsh && ok "zsh available ($(command -v zsh))" || warn "zsh unavailable (no root/package manager); using Bash fallback."

# ------------------------------------------------------------------------------
# Deploy configs & wire dotfiles idempotently
# ------------------------------------------------------------------------------
cp "$SRC_DIR/config/starship-day.toml"   "$CFG_DIR/starship-day.toml"
cp "$SRC_DIR/config/starship-night.toml" "$CFG_DIR/starship-night.toml"
cp "$SRC_DIR/config/shell-init.zsh"      "$CFG_DIR/shell-init.zsh"
cp "$SRC_DIR/config/shell-init.bash"     "$CFG_DIR/shell-init.bash"
cp "$SRC_DIR/config/tmux-day.conf"       "$TMUX_CFG_DIR/pills-day.conf"
cp "$SRC_DIR/config/tmux-night.conf"     "$TMUX_CFG_DIR/pills-night.conf"
cp "$SRC_DIR/config/tmux-compat.conf"    "$TMUX_CFG_DIR/pills-compat.conf"
[ -f "$CFG_DIR/theme-mode" ] || printf 'auto\n' > "$CFG_DIR/theme-mode"
ok "Deployed Starship, tmux, and shell configs."

# Initialize Conda for Zsh if Conda is present
if command -v zsh >/dev/null 2>&1 && command -v conda >/dev/null 2>&1; then
  if ! grep -q "conda initialize" "$HOME/.zshrc" 2>/dev/null; then
    conda init zsh >/dev/null 2>&1 && ok "Initialized Conda for Zsh" || true
  fi
fi

upsert_block "$HOME/.zshrc" "terminal-kit" \
  '[ -f "$HOME/.config/terminal-kit/shell-init.zsh" ] && source "$HOME/.config/terminal-kit/shell-init.zsh"'
ok "Wired ~/.zshrc"

if command -v zsh >/dev/null 2>&1; then
  ZSH_PATH="$(command -v zsh)"
  upsert_block "$HOME/.bashrc" "terminal-kit" \
"# Safe interactive handoff to Zsh (skips non-interactive SSH/SCP & explicit bash subshells)
if [[ \$- == *i* && -t 1 && -z \"\${ZSH_VERSION:-}\" && -z \"\${TK_STAY_BASH:-}\" && -x \"${ZSH_PATH}\" ]]; then
  _tk_parent=\"\$(ps -o comm= -p \$PPID 2>/dev/null | tr -d ' ')\"
  if [[ \"\$_tk_parent\" != \"zsh\" && \"\$_tk_parent\" != \"-zsh\" ]]; then
    export SHELL=\"${ZSH_PATH}\"
    exec \"${ZSH_PATH}\" -l
  fi
  unset _tk_parent
fi
[ -f \"\$HOME/.config/terminal-kit/shell-init.bash\" ] && source \"\$HOME/.config/terminal-kit/shell-init.bash\""
  ok "Wired ~/.bashrc with safe interactive Zsh handoff ($ZSH_PATH)"
else
  upsert_block "$HOME/.bashrc" "terminal-kit" \
    '[ -f "$HOME/.config/terminal-kit/shell-init.bash" ] && source "$HOME/.config/terminal-kit/shell-init.bash"'
  ok "Wired ~/.bashrc (Bash fallback)"
fi

# Detect tmux version for >= 3.2 floating pills vs compat fallback
TMUX_MODERN=1
if command -v tmux >/dev/null 2>&1; then
  TMUX_VER="$(tmux -V 2>/dev/null | awk '{print $2}' | sed 's/[^0-9.].*//')"
  TMUX_MAJOR="$(printf '%s' "$TMUX_VER" | awk -F. '{print $1+0}')"
  TMUX_MINOR="$(printf '%s' "$TMUX_VER" | awk -F. '{print $2+0}')"
  if [ "$TMUX_MAJOR" -lt 3 ] || { [ "$TMUX_MAJOR" -eq 3 ] && [ "$TMUX_MINOR" -lt 2 ]; }; then
    TMUX_MODERN=0
    warn "Detected older tmux $TMUX_VER (< 3.2); using compatible top-bar theme."
  fi
fi

if [ "$TMUX_MODERN" -eq 1 ]; then
  upsert_block "$HOME/.tmux.conf" "terminal-kit" \
    'if-shell '\''h=$(TZ=${TERMINAL_KIT_TZ:-Asia/Shanghai} date +%H); [ "$((10#$h))" -ge "${TERMINAL_KIT_DAY_START:-7}" ] && [ "$((10#$h))" -lt "${TERMINAL_KIT_NIGHT_START:-22}" ]'\'' "source-file ~/.config/tmux/pills-day.conf" "source-file ~/.config/tmux/pills-night.conf"'
else
  upsert_block "$HOME/.tmux.conf" "terminal-kit" \
    'source-file ~/.config/tmux/pills-compat.conf'
fi
ok "Wired ~/.tmux.conf"

# Hot-reload running tmux server safely if present
if command -v tmux >/dev/null 2>&1 && tmux list-sessions >/dev/null 2>&1; then
  if [ "$TMUX_MODERN" -eq 0 ]; then
    tmux source-file "$TMUX_CFG_DIR/pills-compat.conf" && ok "Hot-reloaded running tmux (compat)" || true
  else
    _h_now="$(TZ="${TERMINAL_KIT_TZ:-Asia/Shanghai}" date +%H)"
    if [ "$((10#$_h_now))" -ge "${TERMINAL_KIT_DAY_START:-7}" ] && [ "$((10#$_h_now))" -lt "${TERMINAL_KIT_NIGHT_START:-22}" ]; then
      tmux source-file "$TMUX_CFG_DIR/pills-day.conf" && ok "Hot-reloaded running tmux -> Day Soft Pastel" || true
    else
      tmux source-file "$TMUX_CFG_DIR/pills-night.conf" && ok "Hot-reloaded running tmux -> Night Mocha" || true
    fi
  fi
fi

# Configure git diff -> delta
if command -v delta >/dev/null 2>&1 && command -v git >/dev/null 2>&1; then
  git config --global core.pager delta
  git config --global interactive.diffFilter "delta --color-only"
  git config --global delta.navigate true
  git config --global delta.side-by-side true
  git config --global delta.line-numbers true
  git config --global merge.conflictstyle diff3
  ok "Configured git diff to use delta (side-by-side + auto light/dark)."
fi

echo ""
ok "Terminal Kit installation complete!"
echo "  Open a new terminal tab (or run: exec zsh -l) to start using it."
echo "  Quick commands: tm <session> | term-theme day|night|auto | z <dir> | Ctrl+R (Atuin) | y (yazi) | ll / lt"
