# How it works

## Building blocks

uwh is a set of PowerShell scripts for Windows PowerShell 5.1. It needs no extra modules and no other programs –
apart from winget for installing, and git for own repos from a server.

```text
apps\cli-uwh\
├── uwh.cmd           start file: calls uwh.ps1 with "ExecutionPolicy Bypass"
├── uwh.ps1           main program: switches, start sequence, menu, profile, run
├── VERSION           version number
├── classes\
│   ├── core.ps1      output, logs, administrator rights, paths, input checks, encryption
│   ├── yaml.ps1      reading and writing the YAML files
│   ├── lang.ps1      languages and texts
│   ├── repos.ps1     own repos: repo.yaml, git
│   ├── catalog.ps1   reading, checking and merging catalogs
│   ├── providers.ps1 the install ways: winget, features, downloads …
│   ├── menu.ps1      menu, questions, summary
│   ├── execute.ps1   plan, run, restart, report
│   ├── profiles.ps1  reading and saving profiles
│   └── update.ps1    self-update
├── lang\             the texts: de.yaml, en.yaml, fr.yaml, it.yaml, es.yaml
├── assets\           catalog.yaml and the built-in scripts
├── templates\        templates for your own files
├── config\           *.example from uwh; your repo.yaml and settings.yaml
├── data\             yours: profiles, own programs, keys, logs, interim states
└── tests\            automatic checks
```

## Start sequence

1. `uwh.cmd` starts `powershell.exe -NoProfile -ExecutionPolicy Bypass -File uwh.ps1` with the switches you gave.
   The execution policy is only bypassed for this one process; nothing changes in Windows.
2. The console is switched to UTF-8, the window title becomes "uwh - unknown windows helper", and TLS 1.2 is turned on
   for downloads.
3. At the first start, your own files are made from the templates ([installation.md](installation.md#first-start)).
4. The language is chosen ([settings.md](settings.md#language)).
5. `-Version`, `-Doctor` and `-List` answer and end here.
6. Unless `-NoUpdate` or `-Resume` is given: own repos are fetched or updated, then uwh checks for a new version of
   itself. After an update, uwh starts again with the same switches plus `-NoUpdate`, and the old process ends with
   the exit code of the new one.
7. With `-Resume`: the saved run carries on ([Restart and continuation](#restart-and-continuation)).
8. Clean-up: of the logs, only the newest 20 are kept; interim states older than 30 days are deleted.
9. The catalog is loaded. Faulty entries are reported ("Catalog: …") and left out.
10. With `-Profile`: the profile runs. Otherwise uwh asks winget once what is installed (`winget export`) and opens
    the menu.

## The catalog

uwh reads `assets\catalog.yaml` and then the `config.yaml` of every own repo that is switched on, in the order of
`config\repo.yaml`.

- An entry with the same key as an earlier one replaces it. So your entries win over uwh's.
- Every entry is checked: allowed characters in keys and IDs, a known provider, the fields the provider needs, an
  https address with a checksum for downloads, a plain `.ps1` file name for scripts, valid questions. A faulty entry
  is left out with a message; the others still work.
- Categories: first uwh's list in its order, then new categories of own repos, then categories that only appear in
  entries. A category name in any language means the same category.
- In the menu, entries are sorted by name within their category, in the language shown.

## The plan

After Enter in the menu, or with `-Profile`, uwh makes a plan:

- the steps in order – entry, action and answers,
- an ID of 12 characters,
- the language,
- whether administrator rights are needed – if any entry needs them,
- whether a restart may come – if an entry says `reboot: required` or is a Windows feature or component,
- the log file.

Then the questions are collected ([usage.md](usage.md#questions)). In an unattended run, uwh takes the answers from the
profile, then the suggestions from the catalog. A step whose text or secret question still has no answer is marked as
failed right away ("No answer for: …") and will not run. Yes/no answers always become `ja` or `nein`.

## Administrator rights

uwh starts without administrator rights. If the plan needs them, uwh

1. saves the plan as an interim state,
2. starts a second uwh with "Run as administrator", and Windows asks for permission,
3. passes `-Resume <id> -StateDir <folder> -NoUpdate -Language <code>`,
4. waits and ends with the exit code of the second window.

If permission is refused, the interim state is deleted again.

A process with administrator rights does not see the network drives (like `Z:`) of the signed-in user. That is why
uwh uses the network path (`\\server\share\…`) for itself and its data when it lies on a network drive. `-Doctor`
shows it.

## The run

For each step, uwh

1. shows the step and the note of the entry,
2. runs the install way of the entry (see below),
3. shows the result: OK (done), INFO (nothing to do) or FAIL (did not work),
4. saves the interim state,
5. handles a restart if the step reported one.

An unexpected error inside a step counts as FAIL for this step; the run goes on. With `continue_on_error: false` the
run stops after the first failure; the steps after it stay open.

If a step's entry is no longer in the catalog when the run carries on (after a restart, for example), the step fails
with "No longer in the catalog".

## Install ways

The field `provider` of an entry decides the way.

### winget and Microsoft Store (`winget`, `msstore`)

Install:

```text
winget install --id <id> --exact --source winget --accept-source-agreements --disable-interactivity --silent --accept-package-agreements --scope machine
```

`msstore` uses `--source msstore`. With `scope: user` there is no `--scope`. If the install with `--scope machine`
fails, uwh tries once more without it, because some packages only exist for the signed-in user.

| winget ends with | Result |
|---|---|
| code 0 | OK |
| code 3010 or 1641 | OK, "Restart needed" – the restart follows |
| another code, but the package is installed | INFO "Already installed" |
| another code | FAIL with the last line winget wrote and the code, for example "… (Code -1978335212)" |

Update uses `winget upgrade` with the same options. If it does not end with 0 or a restart code, the result is
INFO: "Already up to date" if the package was installed when uwh started, otherwise "Not installed". Remove uses
`winget uninstall`; if it fails and the package is not there, the result is INFO "Not installed", otherwise FAIL.

uwh accepts the agreements of the package sources and the licences of the packages for you
(`--accept-source-agreements`, `--accept-package-agreements`).

**Language versions:** if an entry has an `id` per language, Install takes the one of the current language. Update
and Remove look for the one that is installed.

**What is installed** is asked once per start with `winget export` into a temporary file. It is used for the
"installed" column, for the preselection, and for the language versions.

**`with`:** the further packages come after the main package and go before it:

| Action | Order | Note |
|---|---|---|
| Install | main package, then the others | if the main package fails, the others are not tried |
| Update | main package, then the others | the others are *installed* again, because `winget upgrade` does not see all of them (IrfanView plugins, for example) |
| Remove | the others, then the main package | every package is tried |

If one of the further packages fails, the step fails with a message that starts with its package ID.

### Windows features (`feature`)

Install: if the feature is already on, INFO "Already active". Otherwise `Enable-WindowsOptionalFeature -Online -All
-NoRestart` (with everything it depends on). Remove: if it is off, INFO "Not active"; otherwise
`Disable-WindowsOptionalFeature -Online -NoRestart`. If Windows reports that a restart is needed, the restart follows.

### Optional Windows components (`capability`)

Install: if present, INFO "Already present"; otherwise `Add-WindowsCapability -Online`. Remove: if missing, INFO "Not
present"; otherwise `Remove-WindowsCapability -Online`. A restart follows if Windows asks for one.

### Direct download (`url`)

Install only. uwh downloads the file from the https address into the temporary folder and compares its SHA-256
checksum with `sha256`. If they differ: FAIL "Checksum does not match. Download discarded." – nothing is started.

- An address ending in `.msi` is started with `msiexec.exe /i <file>` and `args` (default `/qn /norestart`).
- Everything else is treated as an `.exe` and started with `args` (default `/S`).
- Code 0: OK. Code 3010 or 1641: OK, restart follows. Other codes: FAIL "Setup program reports code …".
- The downloaded file is deleted afterwards.

No entry in uwh's own catalog uses this way (version 0.3.0.0).

### PowerShell modules (`psmodule`)

First uwh makes sure the NuGet package provider is there (for the signed-in user with `scope: user`, otherwise for all
users).

- Install: if the module is there, INFO "Already present". Otherwise `Install-Module -Force -AllowClobber`, plus
  `-AcceptLicense` if the installed PowerShellGet knows it – this accepts the module's licence for you.
- Update: `Update-Module -Force`.
- Remove: `Uninstall-Module -AllVersions -Force`.

No entry in uwh's own catalog uses this way (version 0.3.0.0).

### Scripts (`script`)

uwh looks for the file next to the catalog file, then in its folder `scripts\`. It runs it in a process of its own:
`powershell.exe -NoProfile -ExecutionPolicy Bypass -File <script> -Action <action>`. The answers arrive as
environment variables – only those the entry asks for in this action – plus `UWH_LANG`. Code 0 is OK, 3010 is OK with
restart, everything else is FAIL. Rules for writing scripts: [settings.md](settings.md#writing-a-script).

## Restart and continuation

1. After every step, the plan is saved as an interim state.
2. A step reports that Windows must restart. Then it depends on `reboot` ([settings.md](settings.md#reboot)):
   - `never`: a warning, and the run goes on.
   - `ask` with someone at the PC: uwh asks. On "No" it sets up the continuation (below) and stops the run.
   - `auto`, or `ask` in an unattended run: no question.
3. uwh creates a scheduled task `uwh-weiter-<id>`: when the same user signs in, run with highest rights
   `powershell.exe -NoProfile -ExecutionPolicy Bypass -File "<uwh.ps1>" -Resume <id> -StateDir "<folder>" -Language <code>`.
   It also runs on battery and is stopped after 4 hours at the latest.
4. "Windows restarts in 10 seconds..." – then Windows restarts by force: open programs are closed without asking.
5. After the sign-in, the task starts uwh. uwh deletes the task, loads the interim state and carries on with the next
   step, in the language of the run.
6. When no step is open any more, the interim state is deleted.

## Interim state

`data\state\<id>.json` holds the plan: the steps with their state (`offen` = open, `ok`, `nichts` = nothing to do,
`fehler` = failed) and message, the options, the language, the log file – and the answers.

The answers are **encrypted** with the data protection of Windows (DPAPI). Only the same user on the same PC can read
them. If encrypting fails, the answer is not saved at all rather than saved readable. If another account gave the
administrator rights, that account cannot read them (see
[troubleshooting.md](troubleshooting.md#administrator-rights-from-another-account)).

Interim states of finished runs are deleted. Those of runs that never finished are deleted after 30 days.

## Logs

Every run writes a log: `data\logs\uwh-<date>-<time>.log`, for example `uwh-20261202-140311.log`. The run with
administrator rights and the continuation after a restart write into the same file. The log starts when the plan is
made; what happens before (update, own repos, warnings about the catalog) is not in it.

Each line has the time, a kind and the text:

```text
2026-12-02 14:03:15 [STEP] [2/5] Mozilla Firefox
2026-12-02 14:03:15 [CMD] C:\…\winget.exe install --id Mozilla.Firefox --exact …
```

| Kind | What |
|---|---|
| `RUN` | start of the run: ID, number of steps, where it starts |
| `STEP` | a step begins |
| `CMD` | a command that uwh runs. User name and password in addresses are replaced by `***`. |
| `OUT` | what that command wrote |
| `OK`, `INFO`, `WARN`, `ERROR` | the messages that were also on the screen |
| `TRAP` | an unexpected error, with technical details |

uwh keeps the newest 20 logs and deletes older ones at the start.

## Self-update

1. Read `https://raw.githubusercontent.com/sorglos-it/unknown-helper/main/apps/cli-uwh/VERSION` (at most 8 seconds).
2. Compare it as a version number with the local `VERSION`. Only a higher number counts.
3. Download `https://codeload.github.com/sorglos-it/unknown-helper/zip/refs/heads/main`, unpack it in the temporary
   folder.
4. Copy it file by file over the project folder, skipping `apps\cli-uwh\data`, `apps\cli-uwh\config\repo.yaml` and
   `apps\cli-uwh\config\settings.yaml`. Nothing is deleted.
5. Start again.

When it is skipped: [installation.md](installation.md#updates).

## Security

- Keys, package IDs, file names and variable names are checked for allowed characters. So data from a catalog or
  profile cannot sneak extra options onto a command line.
- Direct downloads only over https, and only with a checksum. A download with a wrong checksum is never started.
- Scripts run in a process of their own and only get the variables their entry asks for. A profile from somewhere else
  cannot set, for example, `PATH` for a script with administrator rights.
- Secret answers never go into profiles. Answers in interim states are encrypted.
- Credentials for own repos come only from environment variables and go to git through the environment – not in the
  address, not on the command line. In logs, credentials in addresses are hidden.
- Own repos can only live in folders under `data\`.
- The update never touches `data\` and your two settings files.
- Built-in scripts: the Fusion downloader and the VMware installer only run with a valid signature from Autodesk or
  VMware/Broadcom; WindowGrid only with the expected checksums.
- **uwh accepts licences for you:** the agreements of winget packages and sources, the licences of PowerShell modules,
  and VMware's licence terms. Only select what you are allowed to install.
- SSH for own repos accepts the key of a new server automatically at the first contact.
- For `git pull` in own repos, uwh allows folders owned by another account (`safe.directory`), for this one command
  only – for repos on a NAS.
