# VS Code dotfiles

**Agent Workbench** puts Codex, Claude Code, and the integrated Terminal on the left and Explorer on the right. The editor uses Catppuccin Mocha and JetBrainsMono Nerd Font. The terminal matches Kitty’s 16 ANSI colors, cursor, and selection. [Source Neovim and Kitty dotfiles](https://github.com/XanderYoon/dotfiles_sway/tree/ac94cec26797c5c377287f4bcc99d871f8c487bd/config)

The top bar uses a hamburger for the VS Code menus and keeps the Command Center in the middle.

## Set up

`scripts/Install.ps1` is the setup script for Windows, macOS, and Linux. It rebuilds the profile, merges settings, keybindings, application settings, and layout into the default VS Code profile, installs the extensions, and installs the PowerShell profile. Open VS Code once before the first run so its user directory exists.

Windows, from this folder:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\Install.ps1
```

macOS and Linux, with PowerShell 7:

```bash
pwsh -NoProfile -File ./scripts/Install.ps1
```

The script keeps keys already in your user `settings.json`, such as a Python interpreter path, and overwrites keys that this repo defines. The first run saves `settings.json.before-dotfiles` and `keybindings.json.before-dotfiles` next to those files. Reload the window when it finishes.

`profile/Agent Workbench.code-profile` is rebuilt every run. Importing it from **Preferences: Open Profiles (UI)** is optional. [VS Code profiles documentation](https://code.visualstudio.com/docs/configure/profiles)

Install the JetBrainsMono Nerd Font and restart VS Code so the editor picks it up. The profile falls back to JetBrains Mono or the system monospace font. [Nerd Fonts releases](https://github.com/ryanoasis/nerd-fonts/releases)

macOS shortcuts use Cmd where `profile/keybindings.json` sets `mac`. The secondary sidebar stays Ctrl+H because Cmd+H hides the app. Linux uses the same Ctrl chords as Windows. The list is [profile/HOTKEYS.md](profile/HOTKEYS.md).

`scripts/Install-PowerShellProfile.ps1` writes `~/.config/powershell/Microsoft.PowerShell_profile.ps1` on macOS and Linux, or `$XDG_CONFIG_HOME/powershell` when that variable is set. On Windows it writes both Windows PowerShell and PowerShell 7 profile paths under Documents. Latte PSReadLine colors apply on every platform. The Windows console-background workaround stays on Windows.
## Switch between agents

| Windows shortcut | Action |
| --- | --- |
| `Ctrl+K`, then `A` | Open Codex on the left |
| `Ctrl+K`, then `C` | Open Claude Code on the left |
| `Ctrl+K`, then `D` | Launch Factory Droid and move its terminal into the left sidebar |
| `Ctrl+Shift+E` | Focus Explorer on the right |

Use the sidebar tabs to switch when an agent's webview has keyboard focus. If a project already has a saved layout, use **View: Toggle Secondary Side Bar Visibility** to reveal the left side and `Ctrl+Shift+E` to reopen Explorer.

Codex queues follow-up messages while a run is in progress. Press `Ctrl+Shift+Enter` to steer the current run with a single follow-up.

Factory requires `droid` on your `PATH`. Install the CLI and restart VS Code before launching it. The Factory toolbar opens an editor terminal. To dock that session manually, focus the Factory tab and run **Terminal: Move Terminal into Panel**. The profile places the Terminal view on the left, including regular integrated shells. [Factory CLI installation](https://github.com/Factory-AI/factory/blob/main/docs/reference/cli-reference.mdx) · [Factory VS Code extension](https://marketplace.visualstudio.com/items?itemName=Factory.factory-vscode-extension)

## Edit the dotfiles

- `profile/` holds the VS Code profile: `settings.json`, `keybindings.json`, `layout.json`, `application-settings.json`, and `Agent Workbench.code-profile`.
- `profile/settings.json` contains theme, font, editor, and formatter settings. Prettier handles the listed web and markup languages.
- `profile/layout.json` controls view placement. `profile/keybindings.json` defines shortcuts. [profile/HOTKEYS.md](profile/HOTKEYS.md) is the cheat sheet and should be updated in the same change.
- `extensions/extensions.txt` contains the list for the installer, including GitHub Pull Requests, GitLab for VS Code, Microsoft's PostgreSQL extension, DBCode, and both Container Tools and Docker DX. `extensions/factory-sidebar/` is the local sidebar extension.
- `scripts/` builds the profile and the extension, and installs extensions and the PowerShell profile.
- `powershell/` is the shell profile source. `samples/test.py` is a syntax-highlighting sample.

The installer also builds and installs the local `factory-sidebar` extension. Its robot icon opens a left-side view with an **Open Factory Droid** action that launches the official Factory terminal integration. Code text defaults to 15 pixels.

After changing settings, layout, or shortcuts, rebuild the profile for the next import.

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\Build-Profile.ps1
```
