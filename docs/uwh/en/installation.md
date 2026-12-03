# Installation

## Requirements

- **Windows 10 or Windows 11.**
- **Windows PowerShell 5.1.** It is part of Windows 10 and 11. PowerShell 7 is not needed: uwh always starts the
  Windows PowerShell that comes with Windows.
- **winget**, the Windows Package Manager. It comes with the app "App Installer". Windows 11 has it. On Windows 10,
  install "App Installer" from the Microsoft Store if it is missing.
  To check, type `winget --version` in PowerShell – or start uwh with `-Doctor` (see [usage.md](usage.md#system-check--doctor)).
- **Internet** for setting up, for updates and for most installations.
- **Administrator rights** for most programs. Windows asks for them once per run.
- **git** only if you want to fetch your own repos from a server (see [settings.md](settings.md#own-repos)).
  Without git everything else works.

## Set up with one line (recommended)

1. Open **PowerShell**: Start menu, type `PowerShell`, press Enter. Administrator rights are not needed.
2. Paste this line and press Enter:
   ```powershell
   irm https://raw.githubusercontent.com/sorglos-it/unknown-helper/main/tools/uwh/install.ps1 | iex
   ```
3. The installer
   - downloads the current state of the project from GitHub as a ZIP file (git is not needed),
   - unpacks it to `%LOCALAPPDATA%\Programs\uwh` – for example `C:\Users\Anna\AppData\Local\Programs\uwh`,
   - creates the shortcut **uwh** on the desktop,
   - starts uwh.

From then on, a double-click on **uwh** on the desktop is enough.

The installer speaks the language of Windows if it is German, English, French, Italian or Spanish, otherwise English.

Good to know: the ZIP file from GitHub holds the whole project, also ulh, the counterpart for Linux (about 20 MB in
total). uwh only uses the folder `apps\cli-uwh`.

## Set up from the release ZIP

For a fixed version, or for a PC without internet access during setup:

1. Download `uwh-<version>.zip` from the [releases](https://github.com/sorglos-it/unknown-helper/releases).
2. Unpack it, for example to `C:\Tools`.
3. Double-click `apps\cli-uwh\uwh.cmd` in the unpacked folder.

No shortcut is created this way. uwh runs from that folder and later updates itself from GitHub like any other
installation, as soon as it has internet access (see [Updates](#updates)).

With a shortcut and in the usual folder: run the installer from the unpacked ZIP and give it the ZIP as source. In
PowerShell, in the unpacked folder:

```powershell
powershell -ExecutionPolicy Bypass -File tools\uwh\install.ps1 -Quelle C:\Downloads\uwh-0.3.0.0.zip
```

## Installer options

These options only work when the installer runs as a file, as in the example above – not with `irm … | iex`.
The names are German: *Ziel* means target, *Quelle* means source.

| Option | What it does | Default |
|---|---|---|
| `-Ziel <folder>` | Install into this folder. | `%LOCALAPPDATA%\Programs\uwh` |
| `-Quelle <ZIP or address>` | Take uwh from this ZIP file instead of GitHub: a local file, a network path such as `\\server\share\uwh.zip`, or an https address. | the `main` branch on GitHub |
| `-KeineVerknuepfung` | Do not create the desktop shortcut ("no shortcut"). | shortcut is created |
| `-KeinStart` | Do not start uwh at the end; show the start command instead ("no start"). | uwh starts |

Example for setting up several PCs from a network share, without shortcut and without starting:

```powershell
powershell -ExecutionPolicy Bypass -File \\server\share\uwh-0.3.0.0\tools\uwh\install.ps1 -Quelle \\server\share\uwh-0.3.0.0.zip -KeineVerknuepfung -KeinStart
```

The shortcut starts `powershell.exe -NoProfile -ExecutionPolicy Bypass -File "<folder>\apps\cli-uwh\uwh.ps1"` in the
folder `apps\cli-uwh`.

### Setting up again

Running the installer again over an existing installation (to repair it, for example) replaces the program files,
but never touches what is yours:

- `apps\cli-uwh\data\` – profiles, your own programs, keys, logs
- `apps\cli-uwh\config\repo.yaml` – your own repos
- `apps\cli-uwh\config\settings.yaml` – the language you chose

If something goes wrong, the installer shows a message in plain words and the technical details below it. The
messages are listed in [troubleshooting.md](troubleshooting.md#messages-of-the-installer).

## First start

At the very first start uwh creates your own files from templates. Existing files are never overwritten.
All paths are inside `apps\cli-uwh`:

| File | Made from | What for |
|---|---|---|
| `config\repo.yaml` | `config\repo.yaml.example` | your own repos ([settings.md](settings.md#own-repos)) |
| `config\settings.yaml` | `config\settings.yaml.example` | the language ([settings.md](settings.md#language)) |
| `data\eigene\config.yaml` | `templates\eigene.yaml` | your own programs ([settings.md](settings.md#own-programs)) |
| `data\profiles\beispiel.yaml` | `templates\beispiel-profil.yaml` | an example profile – only made if the folder `data\profiles\` does not exist yet. If you delete it, it does not come back. |

The comments in these files are in German. ("eigene" means "own", "beispiel" means "example".)

Then uwh looks for programs that are already installed and opens the menu: [usage.md](usage.md).

## Updates

uwh keeps itself up to date. At every start it

1. reads the version number on GitHub (file `apps/cli-uwh/VERSION` on the branch `main`, waiting at most 8 seconds),
2. compares it with its own. Only if the one on GitHub is higher, it shows "Loading new version …", downloads the
   project as a ZIP file and copies it over the installation – again without touching `data\`,
   `config\repo.yaml` and `config\settings.yaml`,
3. shows "Updated to version …" and starts itself again, with the same switches.

Without internet, or when GitHub cannot be reached, uwh simply starts with the version it has. If the update fails
on the way, uwh says so and carries on with the current version.

There is no update check

- with the switch `-NoUpdate`,
- when a run carries on (`-Resume`, for example after a restart),
- with `-Version`, `-Doctor` and `-List` – they answer before the check,
- in a git working copy (the project folder contains `.git`) – there, git does the updating,
- when only the folder `apps\cli-uwh` was copied somewhere else, without the project folder around it – uwh would
  not know where to put the new files.

Files that a new version no longer contains are not deleted by the update.

Which version is installed? Top right in the menu header, or:

```powershell
.\uwh.cmd -Version
```

## Removing uwh

There is no uninstaller. To remove uwh:

1. Close uwh.
2. Want to keep your profiles? Copy `apps\cli-uwh\data\profiles\` somewhere else first.
3. Delete the folder `%LOCALAPPDATA%\Programs\uwh` – or the folder where you unpacked uwh.
4. Delete the shortcut **uwh** on the desktop.
5. Only if a run was interrupted by a restart and never finished: open the Task Scheduler and delete the tasks whose
   name starts with `uwh-weiter-` ("weiter" means "continue").

Programs that uwh installed stay installed. To remove them, use uwh's mode **Remove** before you delete uwh, or
Windows Settings → Apps.
