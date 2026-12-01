# haunt — personal notes



## Quick start

```bash
chmod +x haunt.sh modules/*/module.sh modules/zsh-gate/games/*.sh modules/zsh-gate/reward.sh

sudo ./haunt.sh list                 # catalog + chaos level + staged?
sudo ./haunt.sh stage zsh-gate       # arm modules
sudo ./haunt.sh stage dns-redirect
sudo ./haunt.sh apply                # install+enable staged, remove un-staged
sudo ./haunt.sh status
sudo haunt panic                     # <-- nuke everything, restore (works even if repo is gone)
```

After `apply`, the manager is installed to `/usr/local/sbin/haunt`, so I can run
`sudo haunt ...` from anywhere — even after deleting this folder.

## Commands

| cmd | does |
|-----|------|
| `list` | show all modules, chaos rating, staged state |
| `stage <m>` / `unstage <m>` | arm / disarm a module (edits `state/staged.list`) |
| `apply` | make reality match the staged set (install+enable staged, uninstall the rest) |
| `status` | per-module running/installed state |
| `panic` | uninstall **everything**, restore DNS/trust/services, clear staging |

## Persistence model (survives reboot + repo deletion)

- `apply` copies `modules/` → `/usr/local/lib/haunt/modules/` and installs
  `haunt` → `/usr/local/sbin/`. Nothing live depends on this repo afterward.
- **service** modules (`TYPE=service`) write a `haunt-*.service` unit and
  `systemctl enable --now` it → comes back every boot, tears down on shutdown.
- **hook** modules (`TYPE=hook`) edit a system file (e.g. `/etc/zsh/zshrc`) inside
  marker fences `# >>> haunt ... >>>` so uninstall removes exactly its block.
- To fully remove: `sudo haunt panic` (or `unstage` + `apply`).

## Reward system

Beating any login game drops a flag into `~/ctfFlag.txt`
(`flag{box_bested_via_<game>_<rand>}`). Wired in `zsh-gate/gate.sh` on win via
`reward.sh` — so surviving the haunt is actually worth something.

## zsh-gate = the chaos engine

One hook in `/etc/zsh/zshrc` sources `gate.sh`, which rolls dice and, on a hit,
fires **one random item** from the pool (`games/` + `effects/`).

- **Triggers:** `1/HAUNT_START_ODDS` on shell startup (default **1/250**) and
  `1/HAUNT_CMD_ODDS` after every command via a `precmd` hook (default **1/400**).
  Tune live: `export HAUNT_START_ODDS=10 HAUNT_CMD_ODDS=10`.
- **Fail-open:** the hook line is `[[ -o interactive ]] && [[ -r gate.sh ]] && source`.
  Broken/missing engine = normal shell. Effects run in an isolated subshell, so a
  buggy effect can't harm your shell. Only *losing a game* ends the shell (reopen re-rolls).
- **Pool:**
  - `games/*.sh` — gate you. exit `0` = pass (+ `reward.sh` drops a flag), exit `1` = shell exits.
  - `effects/*.sh` — one-shot gags. Run in a subshell, exit code ignored, never block.
- **Add one:** drop a `.sh` in `games/` or `effects/`, re-`apply`. That's it.
- **Fire log:** every trigger appends to `/tmp/haunt-fired.log` (name + timestamp).
- **Test:** `zsh modules/zsh-gate/effects/fake-panic.sh`, or force constant chaos:
  `export HAUNT_SKIP= HAUNT_START_ODDS=1 HAUNT_CMD_ODDS=1 && zsh`.
- `HAUNT_SKIP=1` → bypass entirely (used internally so effects/games can't recurse).

Effects run in a **non-interactive subshell** (no access to your live shell), so
"session-persistent" ideas (rainbow-prompt, backwards-day) are implemented as
**one-shot** theatrical versions. System-level ideas (hosts-prank, captive-portal,
lag-gremlin) are **theatrical only** — they print the gag but touch nothing. Say
the word if you want a "real" persistent version of any of those as its own service module.

## Writing a module

```
modules/<name>/
├── meta         # NAME= DESC= CHAOS=1..10 TYPE=service|hook
└── module.sh    # subcommands: install, uninstall, status  (+ start/stop if service)
```
`module.sh install` sets up + enables; `uninstall` tears down + restores. The
manager just dispatches to these for staged/un-staged modules.

