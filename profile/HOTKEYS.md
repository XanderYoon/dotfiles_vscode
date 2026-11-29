# Agent Workbench hotkeys

This sheet matches `profile/keybindings.json`. Windows and Linux use Ctrl. macOS uses Cmd, except the secondary sidebar: Cmd+H is reserved by macOS, so that shortcut stays Ctrl+H.

The window is the secondary sidebar on the left (agents and the terminal), the editor in the middle, and the primary sidebar on the right. The panel is the bottom strip. H is left and L is right.

Custom shortcuts are the ones this profile changes. Defaults are listed when they sit next to those chords.

## Layout

| Action | Windows / Linux | macOS | Source |
| --- | --- | --- | --- |
| Toggle the secondary sidebar | Ctrl+H | Ctrl+H | Custom |
| Toggle the primary sidebar | Ctrl+L | Cmd+L | Custom |
| Toggle the panel | Ctrl+J | Cmd+J | Default |
| Maximize the panel | Ctrl+Shift+J | Cmd+Shift+J | Default |
| Split the editor left | Ctrl+Shift+H | Cmd+Shift+H | Custom |
| Split the editor right | Ctrl+Shift+L | Cmd+Shift+L | Custom |
| Focus the 1st, 2nd, or 3rd editor group | Ctrl+1, Ctrl+2, Ctrl+3 | Cmd+1, Cmd+2, Cmd+3 | Default |
| Split the editor to the right | Ctrl+\ | Cmd+\ | Default |

Ctrl+H and Ctrl+L do nothing while the terminal is focused. In the shell, Ctrl+H stays backspace and Ctrl+L still clears the screen.

Ctrl+B no longer toggles the primary sidebar.

## Terminal

| Action | Windows / Linux | macOS | Source |
| --- | --- | --- | --- |
| Toggle the terminal | Ctrl+` | Ctrl+` | Default |
| New terminal | Ctrl+Shift+` | Ctrl+Shift+` | Default |
| Split the terminal | Ctrl+Alt+J | Cmd+Alt+J | Custom |
| Kill the focused terminal | Ctrl+Alt+W | Cmd+Alt+W | Custom |
| Focus the previous terminal pane | Ctrl+Alt+H | Cmd+Alt+H | Custom |
| Focus the next terminal pane | Ctrl+Alt+L | Cmd+Alt+L | Custom |
| Switch terminal tabs | Ctrl+PageUp, Ctrl+PageDown | Cmd+Shift+[, Cmd+Shift+] | Default |

VS Code has one Split Terminal command, bound here to Ctrl+Alt+J. Ctrl+Shift+5 still splits as well. Ctrl+Alt+W kills the terminal that has focus and leaves the shell's Ctrl+W (delete the previous word) in place. The split follows the shape of the terminal's container, and this profile keeps the terminal in the left sidebar. Ctrl+Alt+H and Ctrl+Alt+L move between panes in that split. They apply while a terminal is open.

## Find and replace

| Action | Windows / Linux | macOS | Source |
| --- | --- | --- | --- |
| Find in the file | Ctrl+F | Cmd+F | Default |
| Quick search across files | Ctrl+Shift+F | Cmd+Shift+F | Custom |
| Replace in the file | Ctrl+Alt+F | Cmd+Alt+F | Custom on Windows. macOS default |
| Replace across files | Ctrl+Alt+Shift+F | Cmd+Alt+Shift+F | Custom |
| Format the document | Shift+Alt+F | Shift+Alt+F | Default |

Quick search opens centered. From Quick Open, prefix `%` for text search.

## Selection

| Action | Windows / Linux | macOS | Source |
| --- | --- | --- | --- |
| Add the next occurrence | Ctrl+D | Cmd+D | Default |
| Select every occurrence | Ctrl+Shift+D | Cmd+Shift+D | Custom |
| Select the line, then grow that selection | Ctrl+E | Cmd+E | Custom |
| Change every occurrence of the word | Ctrl+F2 | Cmd+F2 | Default |

Ctrl+E selects the line only while the editor has focus, so the terminal keeps Ctrl+E as end of line. Ctrl+Shift+D no longer opens Run and Debug. F5 still starts debugging, and the view remains on the top activity bar.

## Navigation

| Action | Windows / Linux | macOS | Source |
| --- | --- | --- | --- |
| Quick Open, centered | Ctrl+P | Cmd+P | Custom |
| Command Palette, centered | Ctrl+Shift+P | Cmd+Shift+P | Custom |
| Symbols in the workspace, centered | Ctrl+T | Cmd+T | Custom |
| Go to line | Ctrl+G | Ctrl+G | Default |
| Focus Explorer | Ctrl+Shift+E | Cmd+Shift+E | Default |

Ctrl+P, then `:42`, still jumps to a line. Ctrl+E no longer opens Quick Open.

## Agents

Press Ctrl+K, release, then the letter. On macOS, use Cmd+K.

| Action | Chord |
| --- | --- |
| Open Codex on the left | K, then A |
| Open Claude Code on the left | K, then C |
| Launch Factory Droid and move its terminal into the panel | K, then D |
| Run the build task | K, then B |

Ctrl+Shift+B no longer runs the build task. Factory requires `droid` on `PATH`. If an agent webview has keyboard focus, use the sidebar tabs to switch views.

Codex queues follow-up messages during a run. Ctrl+Shift+Enter sends one follow-up into the current run.
