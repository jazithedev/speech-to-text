#!/usr/bin/env bash
set -euo pipefail

DIR="$(cd "$(dirname "$(readlink -f "$0")")" && pwd)"
cd "$DIR"

need() { command -v "$1" >/dev/null || { echo "Missing: $1 ($2)" >&2; exit 1; }; }
need parec "sudo apt install pulseaudio-utils"
need python3 "sudo apt install python3"
need claude "install Claude Code and run: claude auth login"
python3 -c "import gi; gi.require_version('Gtk', '3.0')" 2>/dev/null \
  || { echo "Missing: GTK bindings (sudo apt install python3-gi gir1.2-gtk-3.0)" >&2; exit 1; }
command -v nvidia-smi >/dev/null || echo "Warning: no NVIDIA GPU found; the CUDA models will not load." >&2

echo "Creating the Python environment..."
if command -v uv >/dev/null; then
  [ -d venv ] || uv venv -q --system-site-packages --python /usr/bin/python3 venv
  VIRTUAL_ENV=venv uv pip install -q -r requirements.txt
else
  [ -d venv ] || python3 -m venv --system-site-packages venv
  venv/bin/pip install -q -r requirements.txt
fi

[ -f vocabulary.txt ] || cp vocabulary.example.txt vocabulary.txt

echo "Downloading the speech models (about 2 GB, first time only)..."
venv/bin/python -c "
from faster_whisper import download_model
for name in ('small', 'large-v3-turbo'):
    download_model(name)
"

mkdir -p "$HOME/.config/autostart"
cat > "$HOME/.config/autostart/dictation.desktop" <<EOF
[Desktop Entry]
Type=Application
Name=Dictation
Comment=Push-to-talk dictation service (Whisper + Claude)
Exec=$DIR/dictation daemon
X-GNOME-Autostart-enabled=true
NoDisplay=true
EOF

if command -v xfconf-query >/dev/null; then
  bind() {
    local key="/commands/custom/$1"
    local current
    current="$(xfconf-query -c xfce4-keyboard-shortcuts -p "$key" 2>/dev/null || true)"
    if [ -z "$current" ] || [[ "$current" == *dictation* ]]; then
      xfconf-query -c xfce4-keyboard-shortcuts -p "$key" -n -t string -s "$DIR/dictation $2"
    else
      echo "Shortcut $1 is taken by '$current'; bind '$DIR/dictation $2' yourself." >&2
    fi
  }
  bind "<Primary><Alt>space" toggle
  bind "<Primary><Shift><Alt>space" cancel
  bind "<Primary><Alt>v" again
else
  echo "Not XFCE: bind '$DIR/dictation toggle', '$DIR/dictation cancel' and '$DIR/dictation again' to shortcuts in your desktop settings."
fi

"$DIR/dictation" daemon >/dev/null 2>&1 &
disown || true
echo "Done. Press Ctrl+Alt+Space to dictate. Pick a microphone with: $DIR/dictation mic"
