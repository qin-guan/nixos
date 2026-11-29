# screen-capture: GNOME-style screenshots and screen recordings for the extra
# sessions (modules/core/screen-capture.nix binds GNOME's keys to it). Files
# go where GNOME puts them; screenshots are also copied to the clipboard.
#
#   screen-capture screenshot region   Print: select an area
#   screen-capture screenshot screen   Shift+Print: every monitor
#   screen-capture screenshot window   Alt+Print: the focused window
#   screen-capture record              Ctrl+Shift+Alt+R: click a monitor to
#                                      start recording it, press again to stop

notify() {
  notify-send --app-name="Screen capture" "$@" 2>/dev/null || true
}

# A free name in GNOME's format: "<what> From <date> <time>.<ext>", with
# " (2)", " (3)", ... for captures within the same second.
new_file() {
  local dir=$1 what=$2 ext=$3 base file n=1
  base="$what From $(date '+%Y-%m-%d %H-%M-%S')"
  file="$dir/$base.$ext"
  while [ -e "$file" ]; do
    n=$((n + 1))
    file="$dir/$base ($n).$ext"
  done
  printf '%s' "$file"
}

user_dir() {
  local dir
  dir=$(xdg-user-dir "$1" 2>/dev/null) || dir=""
  if [ -z "$dir" ] || [ "$dir" = "$HOME" ]; then
    dir="$HOME/$2"
  fi
  printf '%s' "$dir"
}

# Geometry ("x,y wxh") of the focused window, from the compositor's IPC where
# it has one.
focused_window() {
  if [ -n "${HYPRLAND_INSTANCE_SIGNATURE:-}" ]; then
    hyprctl -j activewindow 2>/dev/null |
      jq -er 'select(.at != null) | "\(.at[0]),\(.at[1]) \(.size[0])x\(.size[1])"'
  elif [ -n "${SWAYSOCK:-}" ]; then
    swaymsg -t get_tree 2>/dev/null |
      jq -er 'first(.. | objects | select(.focused? == true) | .rect | "\(.x),\(.y) \(.width)x\(.height)")'
  else
    return 1
  fi
}

screenshot() {
  local dir file geometry
  dir="$(user_dir PICTURES Pictures)/Screenshots"
  mkdir -p "$dir"
  file=$(new_file "$dir" Screenshot png)

  case "${1:-}" in
    region)
      geometry=$(slurp) || exit 0 # Escape cancels
      grim -g "$geometry" "$file"
      ;;
    screen)
      grim "$file"
      ;;
    window)
      # Without compositor IPC (Mango, Umbriel), pick the area instead.
      geometry=$(focused_window) || geometry=$(slurp) || exit 0
      grim -g "$geometry" "$file"
      ;;
    *)
      echo "usage: screen-capture screenshot region|screen|window" >&2
      exit 2
      ;;
  esac

  wl-copy --type image/png <"$file" || true
  notify --icon="$file" "Screenshot captured" "You can paste the image from the clipboard."
}

record() {
  local pidfile pid dir file output
  pidfile="${XDG_RUNTIME_DIR:-/tmp}/screen-capture-record.pid"

  # A recording is running: stop it and let wf-recorder finish the file.
  if [ -r "$pidfile" ]; then
    pid=$(cat "$pidfile")
    if [ -n "$pid" ] && [ "$(cat "/proc/$pid/comm" 2>/dev/null)" = "wf-recorder" ]; then
      file=$(cat "$pidfile.file" 2>/dev/null || true)
      kill -INT "$pid"
      for _ in $(seq 100); do
        kill -0 "$pid" 2>/dev/null || break
        sleep 0.1
      done
      rm -f "$pidfile" "$pidfile.file"
      notify "Screencast recorded" "Saved to ${file:-$(user_dir VIDEOS Videos)/Screencasts}"
      exit 0
    fi
    rm -f "$pidfile" "$pidfile.file"
  fi

  output=$(slurp -o -r -f '%o') || exit 0 # click the monitor; Escape cancels
  dir="$(user_dir VIDEOS Videos)/Screencasts"
  mkdir -p "$dir"
  file=$(new_file "$dir" Screencast mp4)

  setsid wf-recorder --output "$output" --file "$file" </dev/null >/dev/null 2>&1 &
  echo $! >"$pidfile"
  printf '%s' "$file" >"$pidfile.file"
  notify "Recording $output" "Press Ctrl+Shift+Alt+R again to stop."
}

case "${1:-}" in
  screenshot) screenshot "${2:-}" ;;
  record) record ;;
  *)
    echo "usage: screen-capture screenshot region|screen|window | record" >&2
    exit 2
    ;;
esac
