# speech-to-text

Push-to-talk dictation for Linux (X11). Press a shortcut, speak, press it again: the text is pasted into the window you are working in.

![The recording window over a text editor, with a sound level bar, the microphone name and the live text](docs/recording-window.png)

- Speech becomes text on your own GPU with [faster-whisper](https://github.com/SYSTRAN/faster-whisper). Audio never leaves the machine.
- Claude Haiku fixes grammar, spelling and filler words through the Claude Code CLI, so it runs on your Claude subscription. Only text is sent. It never translates, so mixed-language text stays mixed.
- A small window shows a sound level bar and the live text while you speak.

## Requirements

- Linux with X11 and PulseAudio or PipeWire (`parec`)
- NVIDIA GPU with about 1.5 GB free memory
- Python 3.10+, `python3-gi` (GTK 3), `uv` or `python3-venv`
- [Claude Code](https://claude.com/claude-code), logged in with `claude auth login`

## Install

```bash
git clone https://github.com/jazithedev/speech-to-text.git ~/speech-to-text && ~/speech-to-text/install.sh
```

The installer creates `venv/`, downloads the models (about 2 GB), starts the service at login and, on XFCE, binds the shortcuts.

It records from the system default microphone. If that is the wrong one, for example when you use a headset, pick yours:

```bash
~/speech-to-text/dictation mic
```

The window shows which microphone it is recording from.

## Use

| Action | Shortcut or command |
|---|---|
| Start, then finish and paste | `Ctrl+Alt+Space` |
| Cancel the recording | `Ctrl+Shift+Alt+Space` |
| Paste the last dictation again | `Ctrl+Alt+V` |
| Pick the microphone | `~/speech-to-text/dictation mic` |
| Use the system default microphone | `~/speech-to-text/dictation mic default` |

The models load on the first press, which takes about 7 seconds, and unload after 10 idle minutes. Recording starts at once, so no words are lost. If Claude fails or takes over 10 seconds, the raw text is pasted.

The text goes into the window that was active when you started recording, even if you moved to another window since. Focus moves to that window and stays there. Your clipboard text is put back after the paste.

If the paste fails, click where you want the text and press `Ctrl+Alt+V`. Only the last dictation is kept, in `$XDG_RUNTIME_DIR/dictation-last.txt`. The system deletes it when you log out or shut down.

Add your own terms to `vocabulary.txt`, one per line, so Whisper spells them right.

## Settings

Set these environment variables in the `dictation` launcher:

| Variable | Default |
|---|---|
| `DICTATION_MODEL` | `large-v3-turbo` |
| `DICTATION_PREVIEW_MODEL` | `small` |
| `DICTATION_CLAUDE` | `1` (`0` turns the fix off) |
| `DICTATION_CLAUDE_MODEL` | `haiku` |
| `DICTATION_CLAUDE_TIMEOUT` | `10` seconds |
| `DICTATION_IDLE_UNLOAD_S` | `600` seconds |

Timings are logged to `dictation.log`. The log never contains your text.
