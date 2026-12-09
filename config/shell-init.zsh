# Terminal Kit — Zsh Runtime Config
# Sourced at the end of ~/.zshrc (preserves your existing PATH / Conda / env)

case ":$PATH:" in
  *":$HOME/.local/bin:"*) ;;
  *) export PATH="$HOME/.local/bin:$PATH" ;;
esac

# Ensure VS Code Shell Integration stays active even when Zsh is launched via exec from Bash
if [[ "${TERM_PROGRAM:-}" == "vscode" && -z "${VSCODE_SHELL_INTEGRATION:-}" ]]; then
  if command -v code >/dev/null 2>&1; then
    _tk_vsc_si="$(code --locate-shell-integration-path zsh 2>/dev/null || true)"
    [[ -n "$_tk_vsc_si" && -f "$_tk_vsc_si" ]] && source "$_tk_vsc_si"
    unset _tk_vsc_si
  fi
fi

# Prevent duplicate Conda / Python .venv prefixes (Starship displays them cleanly)
export CONDA_CHANGEPS1=false
export VIRTUAL_ENV_DISABLE_PROMPT=1

# Ergonomic history defaults
HISTFILE="${HISTFILE:-$HOME/.zsh_history}"
HISTSIZE=50000
SAVEHIST=50000
setopt HIST_IGNORE_DUPS HIST_IGNORE_ALL_DUPS HIST_FIND_NO_DUPS HIST_REDUCE_BLANKS SHARE_HISTORY INTERACTIVE_COMMENTS

# Prefix history search on Up/Down arrows (keeps Atuin on Ctrl+R)
autoload -U up-line-or-beginning-search down-line-or-beginning-search
zle -N up-line-or-beginning-search
zle -N down-line-or-beginning-search
bindkey '^[[A' up-line-or-beginning-search
bindkey '^[[B' down-line-or-beginning-search
bindkey '^[OA' up-line-or-beginning-search
bindkey '^[OB' down-line-or-beginning-search

# Fast completion init (avoids slow scans on NFS/GPFS/Lustre)
autoload -Uz compinit
if [[ ! -f "$HOME/.zcompdump" ]]; then
  compinit
else
  compinit -C
fi
zstyle ':completion:*' menu no
zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}'
zstyle ':completion:*:descriptions' format '[%d]'

# Interactive plugins (strict order: fzf-tab -> autosuggestions -> syntax highlighting)
_tk_plugins="$HOME/.local/share/terminal-kit/plugins"

if [[ -f "$_tk_plugins/fzf-tab/fzf-tab.plugin.zsh" ]] && command -v fzf >/dev/null 2>&1; then
  source "$_tk_plugins/fzf-tab/fzf-tab.plugin.zsh"
  if command -v eza >/dev/null 2>&1; then
    zstyle ':fzf-tab:complete:cd:*' fzf-preview 'eza -1 --color=always --icons=auto $realpath'
    zstyle ':fzf-tab:complete:__zoxide_z:*' fzf-preview 'eza -1 --color=always --icons=auto $realpath'
  fi
  if command -v bat >/dev/null 2>&1; then
    zstyle ':fzf-tab:complete:*:*' fzf-preview '[[ -f $realpath ]] && bat --color=always --style=numbers --line-range=:80 $realpath 2>/dev/null || ls -la $realpath 2>/dev/null'
  fi
  zstyle ':fzf-tab:*' switch-group '<' '>'
fi

if [[ -f "$_tk_plugins/zsh-autosuggestions/zsh-autosuggestions.zsh" ]]; then
  ZSH_AUTOSUGGEST_STRATEGY=(history completion)
  ZSH_AUTOSUGGEST_BUFFER_MAX_SIZE=30
  source "$_tk_plugins/zsh-autosuggestions/zsh-autosuggestions.zsh"
fi

if [[ -f "$_tk_plugins/fast-syntax-highlighting/fast-syntax-highlighting.plugin.zsh" ]]; then
  source "$_tk_plugins/fast-syntax-highlighting/fast-syntax-highlighting.plugin.zsh"
elif [[ -f "$_tk_plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh" ]]; then
  source "$_tk_plugins/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh"
fi

# Day/Night Theme Sync (configurable via TERMINAL_KIT_TZ / DAY_START / NIGHT_START)
zmodload zsh/datetime 2>/dev/null || true
_tk_cfg_dir="$HOME/.config/terminal-kit"
_tk_theme_state_file="$_tk_cfg_dir/theme-mode"

_tk_apply_theme() {
  local mode="auto"
  [[ -r "$_tk_theme_state_file" ]] && mode=$(<"$_tk_theme_state_file")

  local tz="${TERMINAL_KIT_TZ:-Asia/Shanghai}"
  local day_start="${TERMINAL_KIT_DAY_START:-7}"
  local night_start="${TERMINAL_KIT_NIGHT_START:-22}"
  local target="day"

  if [[ "$mode" == "day" || "$mode" == "night" ]]; then
    target="$mode"
  else
    local hour
    if (( $+builtins[strftime] )); then
      TZ="$tz" strftime -s hour '%H' "$EPOCHSECONDS"
    else
      hour=$(TZ="$tz" date +%H)
    fi
    if (( 10#$hour >= day_start && 10#$hour < night_start )); then
      target="day"
    else
      target="night"
    fi
  fi

  if [[ "$target" == "day" ]]; then
    export STARSHIP_CONFIG="$_tk_cfg_dir/starship-day.toml"
    export BAT_THEME="OneHalfLight"
    export DELTA_FEATURES="+light"
    export FZF_DEFAULT_OPTS="--color=bg+:#dce7f5,bg:#eff1f5,spinner:#2c6f68,hl:#b55464,fg:#43465d,header:#b55464,info:#6b4c9a,pointer:#34588a,marker:#3b7a4a,fg+:#2c334a,prompt:#6b4c9a,hl+:#b55464,border:#cdd2de --height=55% --layout=reverse --border=rounded"
  else
    export STARSHIP_CONFIG="$_tk_cfg_dir/starship-night.toml"
    export BAT_THEME="OneHalfDark"
    export DELTA_FEATURES="+dark"
    export FZF_DEFAULT_OPTS="--color=bg+:#313244,bg:#1e1e2e,spinner:#f5e0dc,hl:#f38ba8,fg:#cdd6f4,header:#f38ba8,info:#cba6f7,pointer:#89b4fa,marker:#a6e3a1,fg+:#cdd6f4,prompt:#cba6f7,hl+:#f38ba8,border:#45475a --height=55% --layout=reverse --border=rounded"
  fi
  export TERMINAL_KIT_ACTIVE_THEME="$target"
}

term-theme() {
  local arg="${1:-status}"
  mkdir -p "$_tk_cfg_dir"
  case "$arg" in
    day|night|auto)
      printf '%s\n' "$arg" > "$_tk_theme_state_file"
      _tk_apply_theme
      if [[ -n "${TMUX:-}" ]] && [[ -f "$HOME/.config/tmux/pills-${TERMINAL_KIT_ACTIVE_THEME}.conf" ]]; then
        tmux source-file "$HOME/.config/tmux/pills-${TERMINAL_KIT_ACTIVE_THEME}.conf" 2>/dev/null || true
      fi
      echo "Terminal theme mode: $arg (active: $TERMINAL_KIT_ACTIVE_THEME)"
      ;;
    *)
      local cur="auto"
      [[ -r "$_tk_theme_state_file" ]] && cur=$(<"$_tk_theme_state_file")
      echo "Usage: term-theme [day|night|auto]  (mode=$cur, active=${TERMINAL_KIT_ACTIVE_THEME:-unknown})"
      ;;
  esac
}

autoload -Uz add-zsh-hook
add-zsh-hook precmd _tk_apply_theme
_tk_apply_theme

# Modern CLI tool integrations
if command -v zoxide >/dev/null 2>&1; then
  eval "$(zoxide init zsh)"
fi

if command -v atuin >/dev/null 2>&1; then
  eval "$(atuin init zsh --disable-up-arrow)"
elif command -v fzf >/dev/null 2>&1; then
  source <(fzf --zsh) 2>/dev/null || true
fi

if command -v eza >/dev/null 2>&1; then
  alias ls='eza --icons=auto --group-directories-first'
  alias ll='eza -lh --icons=auto --git --group-directories-first'
  alias la='eza -lah --icons=auto --git --group-directories-first'
  alias lt='eza --tree --level=2 --icons=auto --git-ignore'
fi

if command -v bat >/dev/null 2>&1; then
  alias cat='bat --paging=never --style=plain'
  alias bcat='bat --style=numbers,changes'
elif command -v batcat >/dev/null 2>&1; then
  alias bat='batcat'
  alias cat='batcat --paging=never --style=plain'
fi

# Yazi wrapper: exit directly into the browsed directory
if command -v yazi >/dev/null 2>&1; then
  y() {
    local tmp="$(mktemp -t "yazi-cwd.XXXXXX")" cwd
    yazi "$@" --cwd-file="$tmp"
    if cwd="$(command cat -- "$tmp")" && [[ -n "$cwd" && "$cwd" != "$PWD" ]]; then
      builtin cd -- "$cwd"
    fi
    rm -f -- "$tmp"
  }
fi

# Smart tmux launcher: attach/create outside tmux, create + switch-client inside tmux
tm() {
  local name="${1:-main}"
  _tk_apply_theme
  local theme_conf="$HOME/.config/tmux/pills-${TERMINAL_KIT_ACTIVE_THEME}.conf"
  [[ -f "$theme_conf" ]] || theme_conf="$HOME/.config/tmux/pills-compat.conf"
  if [[ -n "${TMUX:-}" ]]; then
    if ! tmux has-session -t "=$name" 2>/dev/null; then
      tmux new-session -d -s "$name"
    fi
    tmux source-file "$theme_conf" 2>/dev/null || true
    tmux switch-client -t "=$name"
  else
    if tmux has-session -t "=$name" 2>/dev/null; then
      tmux source-file "$theme_conf" 2>/dev/null || true
      tmux attach-session -t "=$name"
    else
      tmux new-session -s "$name" \; source-file "$theme_conf"
    fi
  fi
}

# Optional per-machine overrides (kept local, never committed to git)
[[ -f "$_tk_cfg_dir/local.zsh" ]] && source "$_tk_cfg_dir/local.zsh"

# Starship prompt (always initialized last)
if command -v starship >/dev/null 2>&1; then
  eval "$(starship init zsh)"
fi
