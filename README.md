# Claude Code Session Checker

A statusline script for [Claude Code](https://claude.ai/code) that displays a live context window progress bar at the bottom of every session.

```
[████████░░░░░░░░░░░░] 42%  Claude Sonnet 4.6  my-project
```

### Color coding

| Bar color | Meaning |
|-----------|---------|
| 🟢 Green | Below 50% context used — plenty of room |
| 🟡 Yellow | 50–89% used — consider wrapping up long tasks |
| 🔴 Red | 90%+ used — start a new session soon |

The bar updates after every message exchange.

---

## Prerequisites

| Tool | Notes |
|------|-------|
| [Claude Code CLI](https://docs.anthropic.com/claude-code) | Any version |
| [Git for Windows](https://git-scm.com/download/win) | Provides Git Bash — the shell Claude Code uses on Windows |
| Python 3.x | Used to parse JSON from Claude Code. No other dependencies needed. |
| [Oh My Posh](https://ohmyposh.dev/) | Optional — for a themed shell prompt inside Claude Code's terminal |

---

## Installation

### Step 1 — Find your Python path

Claude Code runs on Git Bash. Open Git Bash and find Python:

```bash
which python3 || which python
# or scan common locations:
ls /c/Python3*/python.exe 2>/dev/null
```

Note the full path (e.g. `/c/Python314/python.exe`). You'll set this in the next step.

---

### Step 2 — Copy the script

Copy `statusline-command.sh` to your Claude Code config directory:

```bash
# Create the directory if it doesn't exist
mkdir -p ~/.claude

# Copy the script
cp statusline-command.sh ~/.claude/statusline-command.sh
```

Open `~/.claude/statusline-command.sh` and update the `PYTHON` variable at the top to match your Python path:

```bash
PYTHON="/c/Python314/python.exe"   # <-- change this
```

---

### Step 3 — Register in Claude Code settings

Edit `~/.claude/settings.json` (create it if it doesn't exist).

Add the `statusLine` block, merging with any settings you already have:

```json
{
  "statusLine": {
    "type": "command",
    "command": "bash C:/Users/<YOUR_USERNAME>/.claude/statusline-command.sh"
  }
}
```

> Use forward slashes in the path, even on Windows.

A template is provided in `settings.json` in this repo.

---

### Step 4 — Oh My Posh in Git Bash (optional)

If you use Oh My Posh, your PowerShell profile **does not apply** to Claude Code's terminal — Claude Code uses Git Bash. You need to initialize Oh My Posh for bash separately.

Create `~/.bashrc` (`C:\Users\<you>\.bashrc`):

```bash
OMP_CONFIG="/c/Users/<YOUR_USERNAME>/path/to/your-theme.omp.json"

if command -v oh-my-posh &>/dev/null && [[ -f "$OMP_CONFIG" ]]; then
  eval "$(oh-my-posh init bash --config "$OMP_CONFIG")"
fi
```

Create `~/.bash_profile` (`C:\Users\<you>\.bash_profile`):

```bash
# Load .bashrc for login shells too
[[ -f ~/.bashrc ]] && source ~/.bashrc
```

A template is provided in `.bashrc.example` in this repo.

---

### Step 5 — Verify

Test the script with mock data before opening Claude Code:

```bash
echo '{"context_window":{"used_percentage":42,"remaining_percentage":58},"model":{"display_name":"Claude Sonnet 4.6"},"workspace":{"current_dir":"/c/homelab"}}' \
  | bash ~/.claude/statusline-command.sh
```

Expected output (colors will render in a real terminal):

```
[████████░░░░░░░░░░░░] 42%  Claude Sonnet 4.6  homelab
```

Then open Claude Code. The bar shows `--` until you send your first message — that's normal.

---

## Troubleshooting

### Bar always shows `--`

The script can't parse the context data. Check:

1. **Wrong Python path** — run `ls /c/Python3*/python.exe` in Git Bash and update `PYTHON=` in the script
2. **Fresh session** — `[░░░░░░░░░░░░░░░░░░░░] --` is correct until the first API call; it populates after your first message

### Oh My Posh not showing

Claude Code uses Git Bash, not PowerShell. Your `Microsoft.PowerShell_profile.ps1` won't load here. Follow Step 4 to create `~/.bashrc` with the Oh My Posh init.

### Garbled output / `\r` in variables

Python on Windows outputs `\r\n` line endings. The script strips these with `tr -d '\r'`. If you're seeing issues, verify that line is present in your copy of the script.

---

## Files

| File | Purpose |
|------|---------|
| `statusline-command.sh` | The progress bar script — copy to `~/.claude/` |
| `settings.json` | Template Claude Code settings — merge into `~/.claude/settings.json` |
| `.bashrc.example` | Template bash profile for Oh My Posh — copy to `~/.bashrc` |

---

## How it works

Claude Code calls the statusline command before each prompt, piping a JSON blob via stdin that includes:

```json
{
  "context_window": {
    "used_percentage": 42,
    "remaining_percentage": 58
  },
  "model": { "display_name": "Claude Sonnet 4.6" },
  "workspace": { "current_dir": "/c/Users/you/project" }
}
```

The script parses this with Python, builds a 20-character block bar, applies ANSI color codes, and prints the result. Claude Code renders it in the statusline area at the bottom of the interface.
