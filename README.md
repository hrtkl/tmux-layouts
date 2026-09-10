# tmux-layouts

Versioned tmux layouts for SQLite backup maintenance. The entrypoint is `bin/tmux-up`; it reads a YAML config and creates a detached tmux session with one window per layout entry.

## Quick start

```sh
cp config/layouts.yml ~/.config/tmux-layouts.yml
bin/tmux-up -c ~/.config/tmux-layouts.yml -n backups -l backups
```

List layouts without starting tmux:

```sh
bin/tmux-up -c config/layouts.yml -L
```

## Flags

| Flag | Default | Purpose |
| --- | --- | --- |
| `-c PATH` | `config/layouts.yml` | Config file path |
| `-n NAME` | `work` | Session name |
| `-l NAME` | `defaults.layout` | Layout to build |
| `-L` | off | List layout names and exit |
| `-d` | off | Print tmux commands without running them |
| `-h` | off | Show usage |

Environment:

| Variable | Purpose |
| --- | --- |
| `TMUX_LAYOUT_CONFIG` | Overrides the default config path |

Exit codes:

| Code | Meaning |
| --- | --- |
| `0` | Session built, or listing printed |
| `2` | Bad flag, missing config, or unknown layout |

## Sample output

```sh
$ bin/tmux-up -d -l review
tmux new-session -d -s work
tmux rename-window -t work:0 shell
tmux new-window -t work -n diff
tmux send-keys -t work:diff "git diff --stat" C-m
tmux new-window -t work -n verify
tmux send-keys -t work:verify "sqlite3 ~/sqlite-backups/latest.db 'pragma integrity_check;'" C-m
```

The config keeps layout names and window commands together so a session definition can be reviewed like any other versioned file.

## Tests

```sh
tests/run.sh
```

The test script parses the config, checks layout discovery, and verifies dry-run output without requiring a live tmux server.
