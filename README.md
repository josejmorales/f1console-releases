# F1 Console

<img src="f1console.png" alt="F1 Console icon: a chequered flag over a command prompt" width="96">

Formula 1 standings, races, pace and predictions in your terminal. This repo holds the installers and downloads.

F1 Console is an unofficial project, not affiliated with or endorsed by Formula 1, the FIA or any team.
Data comes from [OpenF1](https://openf1.org) and [Jolpica-F1](https://github.com/jolpica/jolpica-f1).

## Install

### macOS (Apple Silicon)

In Terminal:

```bash
curl -fsSL https://raw.githubusercontent.com/josejmorales/f1console-releases/main/install.sh | bash
```

Then open a new Terminal window and type `f1console`.

### Windows (64-bit)

In PowerShell:

```powershell
irm https://raw.githubusercontent.com/josejmorales/f1console-releases/main/install.ps1 | iex
```

Then open a new PowerShell window and type `f1console`.

Both installers download the [latest release](https://github.com/josejmorales/f1console-releases/releases/latest),
stop if it doesn't match the release's `SHA256SUMS`, and put the program on your PATH. Neither needs administrator
rights, and you don't need Python.

The app isn't code-signed, so Windows SmartScreen or antivirus software may question it.

## First steps

| Command | What it shows |
|---|---|
| `gp` | This weekend's schedule and results, or the last race |
| `standings` | Drivers' and constructors' standings |
| `predict` | Each driver's chances in the next race |
| `teammates` | Team-mates head to head |
| `help` | Every command; `help <command>` shows examples |
| `about` | The version you have |

Historical data is free and needs no account. Live timing during a session needs an OpenF1 Sponsor subscription;
run `login` once to save it. The first `predict` downloads past race weekends and takes a while.

`predict model=lgbm` isn't available in the downloaded app.

## Update

Type `update` in F1 Console (`update check` only looks). It tells you at startup when a new version is out, and
checks every download against the release's `SHA256SUMS`. Your settings are kept.

## Uninstall

Type `uninstall`. It shows what it will remove and asks before deleting anything: the program, the race data it
downloaded and its PATH entry, and, only if you say yes, your settings (including a saved OpenF1 login).

To do it by hand instead:

macOS:

```bash
rm -rf ~/.local/share/f1console ~/.local/bin/f1console
rm -rf ~/.config/f1console     # optional: your settings, saved login, history and cached data
```

Windows (PowerShell):

```powershell
Remove-Item -Recurse "$env:LOCALAPPDATA\f1console"
Remove-Item -Recurse "$HOME\.config\f1console"      # optional: your settings, saved login, history and cached data
```
