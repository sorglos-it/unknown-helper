# Usage

## Starting uwh

- Double-click the shortcut **uwh** on the desktop (made by the installer), or
- double-click `uwh.cmd` in the folder `apps\cli-uwh`, or
- in PowerShell or the command prompt, in the folder `apps\cli-uwh`: `.\uwh.cmd`, followed by switches if you like
  (see [Command-line switches](#command-line-switches)).

`uwh.cmd` starts Windows PowerShell with "ExecutionPolicy Bypass". So Windows does not block uwh's scripts, and nothing
has to be changed in Windows for this.

At the start uwh

1. updates your own repos and itself, if there is something new (see [installation.md](installation.md#updates)),
2. shows "One moment - looking for installed programs..." while it asks winget what is installed,
3. opens the menu.

## The menu

```text
+============================================================================+
|  uwh - unknown windows helper                                    v0.3.0.0  |
+============================================================================+
|  What should be installed?                                                 |
+============================================================================+
|                                                                            |
|  ESSENTIALS                                                                |
|    [x] 7-Zip                    Packs and unpacks archives                 |
|  > [ ] Everything               Finds files instantly                      |
|    [x] Notepad++                Text editor                     installed  |
|                                                                            |
+============================================================================+
|  Arrows Move   SPACE On/Off   ENTER Next   / Search   ESC Quit             |
|  A all on/off   P Load profile   M Mode: Install   L Language: English     |
|                                                                2 selected  |
+============================================================================+
```

From top to bottom:

- **Header:** name and version of uwh.
- **Question:** what the current mode does – "What should be installed?", "What should be updated?" or "What should be
  removed?". During a search, it shows "Search: …" with the search word instead.
- **List:** the entries, grouped by category (category names in capitals), sorted by name. In each line:
  - `>` marks the cursor,
  - `[x]` means ticked, `[ ]` not ticked,
  - name and short description,
  - **installed** if the program is already there. This only works for programs from winget and the Microsoft
    Store, and only in a window that is wide enough (about 73 characters).
- **Keys** at the bottom, the current mode, the language and how many entries are ticked ("2 selected").

The frame is at most 78 characters wide and gets narrower with narrow windows (down to 46 characters). Names and
descriptions that do not fit end with a dot. If the list is longer than the window, it scrolls with the cursor.

When the menu opens, uwh has already ticked the recommended entries that are not installed yet. In version 0.3.0.0
these are 7-Zip, Notepad++, Windows Terminal, Mozilla Firefox and VLC media player.

### Keys

| Key | What it does |
|---|---|
| Arrow up / arrow down | Move the cursor one entry. |
| Page up / page down | Move the cursor five entries. |
| Home / End | Jump to the first / last entry. |
| Space | Tick or untick the entry under the cursor. |
| Enter | Continue with the ticked entries. While nothing is ticked, Enter does nothing. |
| `/` | Search: type a word at the bottom ("Search for:") and press Enter. Enter without a word ends the search. |
| `A` | Tick all entries in the list. If all of them are ticked already, untick them all. During a search, this only affects the hits. |
| `P` | Load a saved profile (see [below](#loading-a-profile-in-the-menu)). |
| `M` | Switch the mode: Install → Update → Remove → Install … Switching clears all ticks. |
| `L` | Switch the language: Deutsch → English → Français → Italiano → Español → Deutsch … The ticks stay. uwh remembers the language for the next start (in `config\settings.yaml`). |
| Esc | During a search: end the search. Otherwise: quit uwh. |

Letters work in small and capital letters.

### Search

The search finds every entry whose name, key, description or category contains the word – in the language you see
and in the English base text. Small and capital letters do not matter. Example: press `/`, type `pdf`, press Enter.

If nothing matches, the list shows "Nothing found. ESC clears the search."

### Modes

| Mode | What it shows |
|---|---|
| Install | every entry that can be installed |
| Update | only entries that can be updated: programs from winget and the Microsoft Store, PowerShell modules |
| Remove | only entries that can be removed |

Entries that cannot do what the mode does are not shown in that mode. Examples: ".NET Frameworks" and
"C++ Runtimes" cannot be removed through uwh, because other programs need them. "Tidy up Explorer" and "Power plan"
are settings – they only exist in the mode Install.

### Loading a profile in the menu

`P` opens "Load profile" with a numbered list of the saved profiles and the line "Number (or ENTER to go back):".
Type the number and press Enter. Enter without a number, or a number that is not in the list, goes back.

The profile replaces all ticks. Its answers are used as presets for the questions (see below). The options of a
profile (`unattended`, `continue_on_error`, `reboot`) do not count in the menu – they only apply when a profile is
started with `-Profile`.

If there is no profile yet, uwh shows "No profiles yet." and how to make one: "A profile is created in the menu:
select, then confirm "Save the selection as a profile first?" with y." Then "Press any key to continue...".

## Questions

Some entries need details. "Tidy up Explorer", for example, asks whether file extensions should be shown. All
questions come **before** anything is installed, under the title "A few details are needed" with the line "After
that, everything runs without interruption." The name of each entry stands above its questions.

There are three kinds of questions:

| Kind | How to answer |
|---|---|
| yes / no | `[Y/n]` means: Enter = yes. `[y/N]` means: Enter = no. Yes is y, yes, j, ja, o, oui, s, si, sí, sì or true; no is n, no, nein, non or false – in every interface language. Anything else: "Please enter y or n." |
| text | A suggestion in square brackets, such as `[15]`, is taken with Enter. Without a suggestion an answer is needed: "An answer is needed to continue." and "Cancel with Ctrl+C." |
| secret | For passwords. What you type is not shown. Secret answers are never saved in a profile. |

If a profile already has an answer, it is shown as the suggestion.

## Summary and start

Next comes "This will be done now": every entry with what will happen to it (install, update or remove), the number
of steps ("1 step", "4 steps") and, if it applies:

- "Windows will ask for administrator rights in a moment."
- "A restart may be needed - uwh then carries on by itself."

Then "Start now?". Enter means yes – unless something will be removed: then Enter means no, so that nothing is
removed by accident.

- **No:** uwh asks "Save selection as a profile?" (Enter = no) and ends with "Cancelled."
- **Yes:** uwh asks "Save the selection as a profile first?" (Enter = no) and then starts the run.

### Saving a profile

After a yes to one of the two questions, uwh asks "Name for the profile:".

- Allowed: letters (also with accents, such as Büro or Oficina), digits, spaces, `-` and `_`, up to 64 characters,
  starting with a letter or digit. Not allowed are the names Windows reserves for devices: CON, PRN, AUX, NUL,
  COM0 to COM9, LPT0 to LPT9.
- A wrong name gives "Profile name '…' is not allowed." and "Allowed: letters, digits, spaces, - and _ (up to 64
  characters)." – then type another one.
- Enter without a name: no profile is saved.
- A profile with the same name is replaced.

uwh shows "Saved: …" with the path of the file. What a profile contains: [settings.md](settings.md#profiles).

## The run

### Administrator rights

Most programs need administrator rights. If uwh does not have them, it shows "Administrator rights are needed for the
installation." and Windows asks for permission.

- **Yes:** a second uwh window opens with administrator rights and does the run. The first window waits until it is
  finished.
- **No:** "Cannot continue without administrator rights." Nothing was changed. Press any key to close.

If you give the rights with a **different** account (an administrator name and password), read
[troubleshooting.md](troubleshooting.md#administrator-rights-from-another-account) first.

### Steps

The window shows "Installation in progress". For each step:

```text
> [2/5] Mozilla Firefox
  Working - this can take a few minutes...
  OK   Mozilla Firefox
```

- the number of the step and the name,
- the note of the entry in grey, if it has one (for example "Trial version, paid after 40 days." for WinRAR),
- "Working - this can take a few minutes..." – nothing moves while a program is being installed. Do not close the
  window.
- the result:

| Badge | Meaning | Text after the name |
|---|---|---|
| **OK** (green) | done | nothing, or "Restart needed" |
| **INFO** (blue) | nothing to do | "Already installed", "Already up to date", "Not installed", "Already active", "Not active", "Already present" or "Not present" |
| **FAIL** (red) | did not work | the reason, for example the last line winget wrote and its code |
| **WARN** (yellow) | a warning, for example about a restart | the warning |

In other languages the badges have other words, but the same colours.

Scripts show their own output in grey when they are finished.

A failed step does not stop the run; the next step follows. A profile can change that (`continue_on_error: false`).

### Restart

Some steps need a restart of Windows before the next one – Windows features, for example. Then uwh shows "Windows has
to restart for the next step." and asks "Restart now and carry on automatically afterwards?" (Enter = yes).

- **Yes:** "Windows restarts in 10 seconds..." – then Windows restarts. **Programs that are still open are closed
  without asking. Save your work first.** After you sign in again with the same account, uwh starts by itself and
  carries on with the next step, in the same language.
- **No:** "OK - uwh carries on by itself after the next restart." The run stops here. When you restart Windows
  yourself later, uwh carries on after you sign in.

If uwh cannot set up the automatic continuation, it shows "Cannot continue automatically. After the restart:  uwh.cmd
-Resume …" with a run ID. After the restart, start this command yourself in the folder `apps\cli-uwh`.

A profile can decide in advance: never restart, always ask, or restart without asking (`reboot`, see
[settings.md](settings.md#profiles)). Without a question – in an unattended run, for example – uwh restarts without
asking unless the profile says `reboot: never`.

### End

```text
+============================================================================+
|  Done: 3 completed, 1 unchanged, 1 failed                                  |
+============================================================================+

  Did not work:
    - Bitdefender Antivirus: …

  Log: C:\Users\Anna\AppData\Local\Programs\uwh\apps\cli-uwh\data\logs\uwh-20261202-140311.log
```

- **completed:** done (OK),
- **unchanged:** nothing to do (INFO),
- **failed:** did not work, listed below "Did not work:" with the reason,
- "… still open" appears if steps were not reached – after "No" to the restart question, for example, or when a
  profile with `continue_on_error: false` stopped at an error.

"Log:" shows where the log of this run is (see [how-it-works.md](how-it-works.md#logs)).
Then "Press any key to exit...".

## Profiles

A profile is a saved selection with its answers – for example "Office" for every office PC. To run it on another PC,
type in the folder `apps\cli-uwh`:

```powershell
.\uwh.cmd -Profile Office
```

There is no menu. uwh asks the questions the profile does not answer, shows the summary, asks "Start now?" and runs.

Completely without questions:

```powershell
.\uwh.cmd -Profile Office -Unattended
```

Or with `unattended: true` in the profile. Then there is no question, no summary and no "Press any key". Questions
without an answer in the profile get their suggestion from the catalog. A step that still has no answer is skipped
and reported (see [troubleshooting.md](troubleshooting.md#questions-and-profiles)).

**To another PC:** copy the profile file from `apps\cli-uwh\data\profiles\` to the same folder on the other PC. Secret
answers are not in the file – uwh asks for them again, or skips the step in an unattended run.

**The example profile:** at the first start uwh makes the profile `beispiel` ("example"): 7-Zip, Firefox, Notepad++,
VLC and "Tidy up Explorer". Try it with `.\uwh.cmd -Profile beispiel`.

Writing profiles yourself: [settings.md](settings.md#profiles). The keys of all entries: `.\uwh.cmd -List`.

## Your own programs

Programs that are missing in uwh's catalog can be added in `apps\cli-uwh\data\eigene\config.yaml`. They then appear in
the menu like all others. How: [settings.md](settings.md#own-programs). For several PCs or a team there are own repos
([settings.md](settings.md#own-repos)).

## Command-line switches

For `uwh.cmd` in the folder `apps\cli-uwh`. Small and capital letters do not matter.

| Switch | What it does |
|---|---|
| `-Profile <name>` | Run the profile `data\profiles\<name>.yaml` without the menu. |
| `-Unattended` | Together with `-Profile`: no questions, no summary, no waiting for a key. Without `-Profile` it does not change the menu or the run. |
| `-Language <code>` | Use this language for this start only: `de`, `en`, `fr`, `it` or `es`. It is not saved. |
| `-List` | Print all entries by category, each with its key and description. Then end. |
| `-Doctor` | Run the system check (see below). Then end. |
| `-Version` | Print the version, for example `uwh 0.3.0.0`. Then end. |
| `-NoUpdate` | Start without the update check and without updating your own repos. |
| `-NoScan` | Do not look for installed programs. The start is faster, but the menu shows no "installed", and all recommended entries are ticked. |
| `-Resume <id>` | Carry on with an interrupted run. uwh uses this itself – for the administrator window and after a restart. |
| `-StateDir <folder>` | Keep the interim states and logs of runs in this folder instead of `data\`. uwh uses this itself, together with `-Resume`. |

Examples:

```powershell
.\uwh.cmd -Language fr
```

```powershell
.\uwh.cmd -Profile Office -Unattended
```

```powershell
.\uwh.cmd -List
```

What uwh gives back when it ends (exit code): [troubleshooting.md](troubleshooting.md#exit-codes).

## System check (-Doctor)

```powershell
.\uwh.cmd -Doctor
```

shows under the title "System check":

| Line | What it shows |
|---|---|
| Windows | edition, build number and processor type, for example `Microsoft Windows 11 Pro (Build 26100, AMD64)` |
| PowerShell | version of Windows PowerShell |
| Administrator | "yes" if uwh runs with administrator rights, otherwise "no" |
| winget | where winget is, or "MISSING" |
| Language | the language and where it comes from: "(like Windows)", "(set)" in `config\settings.yaml`, or "(on the command line)" |
| Data folder | where interim states and logs are kept |
| Folder | where uwh is |
| Network drive | only if uwh lies on a network drive: "yes -> elevated runs use \\\\server\\…" (the network path that administrator windows use) |
| git | where git is, or "missing - own repos only as a local folder" |
| Catalog | for example "94 entries, 16 categories" – or "ERROR: …" if the catalog cannot be read |
| Own repos | one line per own repo: name, "git" or "local", and its state: "off", "folder missing", "no config.yaml" or "3 entries" (with ", 1 replace uwh entries" if some of its entries replace uwh's) |
| Faulty entries: | every entry that has a mistake, with the reason. These entries are left out of the menu. |

At the end, if winget is missing: "winget is missing. Install "App Installer" from the Microsoft Store."

## What is in the catalog

16 categories, in this order: Essentials, Browsers, Office, Development, Runtimes, 3D printing and CAD, Media,
ArtCraft, Games, Devices, Remote access and network, Virtualization, Communication, Security, Windows features,
Windows settings. Your own categories follow at the end.

The current list with all keys:

```powershell
.\uwh.cmd -List
```

### Entries with a note

These entries show a note in grey before they run (version 0.3.0.0):

| Entry | Note |
|---|---|
| WinRAR | Trial version, paid after 40 days. |
| WindowGrid | Works only in administrator accounts. Turn off its unsecured auto-update. |
| DeepL | A free DeepL account is needed to sign in. |
| PhraseExpress | Free for private use only. Business use needs a paid license. |
| AusweisApp | Needs a card reader or an NFC smartphone. |
| Docker Desktop | Needs WSL2. Please select it as well. |
| C++ Runtimes | Also installs versions 2005-2013, which no longer get security updates. |
| .NET Frameworks | Also installs .NET 8, which no longer gets security updates. |
| Autodesk Fusion | Needs an Autodesk account. Free for private use only, business use is paid. |
| EasyEDA Pro | Needs a free EasyEDA account to activate. |
| Steam | A free Steam account is needed to play. |
| Epic Games Launcher | A free Epic Games account is needed. |
| GOG Galaxy | A free GOG account is needed. |
| EA app | A free EA account is needed. |
| Ubisoft Connect | A free Ubisoft account is needed. |
| Battle.net | A free Battle.net account is needed. |
| Razer Synapse 4 | Opens Razer's installer. Please click Install there. |
| VMware Workstation Pro | Download the installer from support.broadcom.com (free account) to Downloads first. |
| Bitdefender Antivirus | Needs clicks during setup and a Bitdefender account. |
| Hyper-V | Only available in Windows Pro and Enterprise. |

"C++ Runtimes" and ".NET Frameworks" bring further packages with them: the C++ runtimes 2005 to 2013 and the 2015+
runtime for 32-bit programs, and .NET 8 and .NET 11. IrfanView comes with its plugins.

## The built-in scripts

Five entries are not packages but small scripts that come with uwh (in `apps\cli-uwh\assets\`).

### Tidy up Explorer (`explorer`)

Category Windows settings. Mode Install only ("Apply settings"). No administrator rights; it changes the settings of
the signed-in user only.

| Question | Suggestion |
|---|---|
| Always show file extensions? | yes |
| Show hidden files? | no |

It shows what it set ("File extensions: shown", "Hidden files: not shown" …) and "Takes effect after the next sign-in
or a restart of Explorer."

### Power plan (`energie`)

Category Windows settings. Mode Install only ("Set power plan"). Needs administrator rights.

| Question | Suggestion |
|---|---|
| Plan: 1 = Balanced, 2 = High performance, 3 = Power saver | 1 |
| Turn off the screen after how many minutes? (0 = never) | 15 |

The screen time applies on mains power and on battery. Without a valid number the screen time stays as it is
("Screen timeout unchanged (no valid number given)."). Old profiles with the answers `ausgewogen`, `hoechstleistung`
or `energiesparen` still work.

### WindowGrid (`windowgrid`)

Category Essentials. Install and Remove. Needs administrator rights. WindowGrid arranges windows on a grid with the
mouse. It works only in administrator accounts.

- Downloads WindowGrid 1.3.1.1 (the last version, from May 2016) from the maker's storage at Bitbucket, checks the
  download against a fixed checksum and puts `WindowGrid.exe` into `C:\Program Files\WindowGrid`, with a Start menu
  shortcut for all users.
- Question "Start WindowGrid with Windows?" (suggestion: yes). Yes: a scheduled task "WindowGrid" starts it at every
  sign-in of an administrator, with full rights. No: this task is removed.
- When WindowGrid starts for the first time, it asks about its own setup. Answer **No** – uwh reminds you: "At first
  start, answer the setup question with No."
- WindowGrid fetches its own updates over an unsecured connection (http). Turn that off in WindowGrid.
- Remove: ends WindowGrid, removes the task, the shortcut and the folder.

### Autodesk Fusion (`fusion`)

Category 3D printing and CAD. Install and Remove; no Update – Fusion updates itself at every start. No administrator
rights: Fusion is installed for the signed-in user only, like the download from autodesk.com.

- Downloads the "Fusion Client Downloader" from Autodesk, checks that it is validly signed by Autodesk, Inc., and runs
  it without windows. It counts as done only if Fusion is registered as installed afterwards.
- Already installed: "Autodesk Fusion … is already installed. It updates itself on every start."
- Remove: runs Fusion's own uninstaller without windows.
- You need an Autodesk account. Free for private use only.

### VMware Workstation Pro (`vmwareworkstation`)

Category Virtualization. Install and Remove. Needs administrator rights; a restart may follow.

Broadcom only hands out the installer after you sign in, so uwh cannot download it:

1. Sign in at support.broadcom.com (a free account) and download VMware Workstation Pro for Windows into your
   **Downloads** folder. The file is called like `VMware-Workstation-Full-26H1-25388281.exe`.
2. Run uwh and tick VMware Workstation Pro.

uwh takes the file with the highest build number (the number at the end), starts it only if it is validly signed by
VMware or Broadcom, and installs without windows. It thereby **accepts VMware's licence terms** for you, and turns
off VMware's automatic software updates and its data collection. The installer does not restart Windows by itself;
if a restart is needed, uwh takes care of it.

Already installed with the same or a newer build: "VMware Workstation is already installed (build …)." Remove: with
Windows Installer, without windows.
