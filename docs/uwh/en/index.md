# uwh – documentation

uwh (unknown windows helper) is a menu for Windows. You tick the programs you want, answer a few questions at the
start, and uwh installs everything in one go – even across a restart of Windows. The selection can be saved as a
profile and repeated on the next PC.

This documentation describes version **0.3.0.0**.

## Contents

| File | What is in it |
|---|---|
| [installation.md](installation.md) | Requirements, setting up, first start, updates, removal |
| [usage.md](usage.md) | The menu and every key, questions, the run, restarts, profiles, command-line switches, the built-in scripts |
| [settings.md](settings.md) | Every setting: language, profiles, your own programs, your own repos, writing scripts |
| [how-it-works.md](how-it-works.md) | What happens inside: start, plan, administrator rights, install ways, restart, logs, security |
| [troubleshooting.md](troubleshooting.md) | Common problems, every message with cause and remedy, exit codes |
| [development.md](development.md) | Folders, tests, build, version numbers, release, decisions and their reasons |

## At a glance

| | |
|---|---|
| Runs on | Windows 10 and Windows 11, in Windows PowerShell 5.1 (part of Windows) |
| Needs | winget, the Windows Package Manager (app "App Installer"). git only for your own repos from a server. |
| Catalog | 94 entries in 16 categories (version 0.3.0.0) |
| Install ways | winget, Microsoft Store, Windows features, optional Windows components, direct download, PowerShell modules, scripts |
| Interface languages | German, English, French, Italian, Spanish |
| Installed to | `%LOCALAPPDATA%\Programs\uwh` (with the one-line installer) |
| Licence | MIT, see [LICENSE](../../../LICENSE) |
| Author | Sorglos Thomas Weirich |

## Test status

- **Automatic checks:** 201 checks in 7 test files pass in Windows PowerShell 5.1 (version 0.3.0.0). They replace
  winget, Windows features, restarts and the administrator prompt with stand-ins. So they check what uwh decides,
  not what Windows does. Details: [development.md](development.md#tests).
- **Online check:** every package ID in the catalog was found in winget and the Microsoft Store (version 0.3.0.0).
- **Setup:** installing from the release ZIP into an empty folder was tried (version 0.3.0.0).
- **Not covered by the automatic checks:** real installations with winget, the real administrator prompt, a real
  restart with automatic continuation, own repos over the network with SSH or a token.
- **Not tried yet:** the 42 programs added in 0.3.0.0 have not been installed or removed with uwh yet.

## Words used in this documentation

| Word | Meaning |
|---|---|
| Catalog | The list of everything uwh can install: uwh's own list plus your own entries. |
| Entry | One program or one setting in the catalog. Every entry has a short **key**, for example `7zip`. |
| Profile | A saved selection, with answers. A file in `apps\cli-uwh\data\profiles\`. |
| Run | One pass through everything that was selected. |
| Administrator rights | Rights to change Windows for all users. Windows asks "Do you want to allow this app to make changes to your device?". |
| winget | The Windows Package Manager. uwh uses it to install most programs. |
| Repo | Short for repository: a folder, often fetched with git, with your own entries. |

## See also

- [README](../README.md) – short entry page
- [CHANGELOG](../CHANGELOG.md) – what changed in which version (in German)
- [ulh](../../ulh/README.md) – the counterpart for Linux
