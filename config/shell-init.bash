# Terminal Kit — Bash Fallback Config (used when Zsh is unavailable)

case $- in
  *i*) ;;
  *) return ;;
esac

case ":$PATH:" in
  *":$HOME/.local/bin:"*) ;;
  *) export PATH="$HOME/.local/bin:$PATH" ;;
esac

export CONDA_CHANGEPS1=false
export VIRTUAL_ENV_DISABLE_PROMPT=1

_tk_cfg_dir="$HOME/.config/terminal-kit"
_tk_theme_state_file="$_tk_cfg_dir/theme-mode"

_tk_apply_theme_bash() {
  local mode="auto"
  [ -r "$_tk_theme_state_file" ] && mode="$(command cat "$_tk_theme_state_file")"
  local tz="${TERMINAL_KIT_TZ:-Asia/Shanghai}"
  local day_start="${TERMINAL_KIT_DAY_START:-7}"
  local night_start="${TERMINAL_KIT_NIGHT_START:-22}"
  local target="day"

  if [ "$mode" = "day" ] || [ "$mode" = "night" ]; then
    target="$mode"
  else
    local hour
    hour="$(TZ="$tz" date +%H)"
    if [ "$((10#$hour))" -ge "$day_start" ] && [ "$((10#$hour))" -lt "$night_start" ]; then
      target="day"
    else
      target="night"
    fi
  fi

  export STARSHIP_CONFIG="$_tk_cfg_dir/starship-${target}.toml"
  export TERMINAL_KIT_ACTIVE_THEME="$target"
  if [ "$target" = "day" ]; then
    export BAT_THEME="OneHalfLight"
    export DELTA_FEATURES="+light"
  else
    export BAT_THEME="OneHalfDark"
    export DELTA_FEATURES="+dark"
  fi
}

term-theme() {
  local arg="${1:-status}"
  mkdir -p "$_tk_cfg_dir"
  case "$arg" in
    day|night|auto)
      printf '%s\n' "$arg" > "$_tk_theme_state_file"
      _tk_apply_theme_bash
      if [ -n "${TMUX:-}" ] && [ -f "$HOME/.config/tmux/pills-${TERMINAL_KIT_ACTIVE_THEME}.conf" ]; then
        tmux source-file "$HOME/.config/tmux/pills-${TERMINAL_KIT_ACTIVE_THEME}.conf" 2>/dev/null || true
      fi
      echo "Terminal theme mode: $arg (active: $TERMINAL_KIT_ACTIVE_THEME)"
      ;;
    *)
      echo "Usage: term-theme [day|night|auto]  (active=${TERMINAL_KIT_ACTIVE_THEME:-unknown})"
      ;;
  esac
}

_tk_apply_theme_bash

command -v zoxide >/dev/null 2>&1 && eval "$(zoxide init bash)"
if command -v atuin >/dev/null 2>&1; then
  eval "$(atuin init bash --disable-up-arrow)"
elif command -v fzf >/dev/null 2>&1; then
  eval "$(fzf --bash)" 2>/dev/null || true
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
fi

if command -v yazi >/dev/null 2>&1; then
  y() {
    local tmp="$(mktemp -t "yazi-cwd.XXXXXX")" cwd
    yazi "$@" --cwd-file="$tmp"
    if cwd="$(command cat -- "$tmp")" && [ -n "$cwd" ] && [ "$cwd" != "$PWD" ]; then
      builtin cd -- "$cwd"
    fi
    rm -f -- "$tmp"
  }
fi

tm() {
  local name="${1:-main}"
  _tk_apply_theme_bash
  local theme_conf="$HOME/.config/tmux/pills-${TERMINAL_KIT_ACTIVE_THEME}.conf"
  [ -f "$theme_conf" ] || theme_conf="$HOME/.config/tmux/pills-compat.conf"
  if [ -n "${TMUX:-}" ]; then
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

[ -f "$_tk_cfg_dir/local.bash" ] && source "$_tk_cfg_dir/local.bash"

if command -v starship >/dev/null 2>&1; then
  eval "$(starship init bash)"
fi
