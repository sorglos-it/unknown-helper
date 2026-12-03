# Development

## Folders

uwh shares the repository `unknown-helper` with ulh, its counterpart for Linux. The parts of uwh:

```text
unknown-helper\
├── apps\cli-uwh\        the program (structure: how-it-works.md)
│   └── tests\           automatic checks
├── tools\uwh\
│   ├── install.ps1      the installer (also the one-liner irm … | iex)
│   └── build.ps1        checks and release archive
├── docs\uwh\            README in five languages, CHANGELOG, this documentation
└── dist\                built archives – not in git
```

Not in git (see `.gitignore`): `apps\cli-uwh\data\` and everything in `apps\cli-uwh\config\` except the `*.example`
files. They belong to the user.

## Requirements

- Windows with Windows PowerShell 5.1. uwh must run in 5.1 – the checks run there too.
- git.
- 7-Zip in `C:\Program Files\7-Zip` for the smallest archive. Without it, `build.ps1` uses `Compress-Archive`.
- Internet only for the online check.

## Tests

Every test file runs on its own, from the folder `apps\cli-uwh`:

```powershell
powershell -ExecutionPolicy Bypass -File tests\ablauf.tests.ps1
```

Each file ends with "… bestanden, … fehlgeschlagen" ("passed", "failed") and the exit code 0 or 1.

| File | What it checks | Checks in 0.3.0.0 |
|---|---|---|
| `ablauf.tests.ps1` | the whole flow: catalog, plan, questions, run, report, profiles, menu keys, version comparison, the rules for catalog texts. The install way is replaced by a stand-in. | 71 |
| `eigene.tests.ps1` | own programs and own repos: `repo.yaml`, switches, fetching and updating with real git against a local repo (`file:///`), protection of credentials. Without git, the git parts are skipped. | 26 |
| `einrichtung.tests.ps1` | installer and self-update: an archive that looks like GitHub's is built and served locally. Nothing is downloaded, installed or linked. | 20 |
| `fortsetzen.tests.ps1` | interim state, encryption, administrator window and continuation after a restart. The restart is replaced by a stand-in. | 22 |
| `provider.tests.ps1` | Windows features, Windows components and PowerShell modules, with the Windows commands replaced by stand-ins. | 27 |
| `sprache.tests.ps1` | the five languages: same keys and placeholders everywhere, texts fit into the frame, catalog translated, language detection, saving and passing on. | 20 |
| `yaml.tests.ps1` | reading and writing the YAML subset. | 15 |
| `online.tests.ps1` | needs internet, takes one to two minutes: does every package ID of the catalog exist, and does every direct download keep its checksum? | – |

Run `online.tests.ps1` every time something is added to the catalog. Package IDs change; when the catalog was first
built, 5 of 46 were wrong.

**git hooks:** if your git installs hooks into new repositories (a template folder, `init.templateDir`),
`eigene.tests.ps1` can fail, because its test repos get those hooks too. Run it with an empty template folder:

```powershell
$env:GIT_TEMPLATE_DIR = 'C:\Temp\empty-git-template'
```

(the folder must exist and be empty).

## Build

```powershell
powershell -ExecutionPolicy Bypass -File tools\uwh\build.ps1
```

1. Runs every test file except the online one in Windows PowerShell 5.1 and shows one line per file. If one fails, it
   shows the failed checks and stops: no archive.
2. Warns if there are changes that are not committed – the archive only contains the last commit.
3. Takes the last commit with `git archive`, but only the parts of uwh: `apps/cli-uwh`, `tools/uwh`, `docs/uwh`,
   `README.md`, `CHANGELOG.md`, `LICENSE`. (With ulh and its yq programs, the archive would be 20.7 MB instead of
   about 160 KB.)
4. Checks that `VERSION` in the commit is the version being built.
5. Packs `dist\uwh-<version>.zip` with one folder `uwh-<version>\` at the top, like GitHub's archives – with 7-Zip at
   the highest setting, as a normal ZIP that every Windows can open.

The archive also works as a source for the installer: `.\tools\uwh\install.ps1 -Quelle dist\uwh-<version>.zip`.

## Version numbers

- Four numbers: `0.3.0.0`. The file `apps\cli-uwh\VERSION` holds it, without a line break at the end (LF).
- The menu header and `-Version` show it.
- The self-update compares it as a version number: every installed uwh updates itself as soon as `VERSION` on the
  branch `main` is higher. **Raising `VERSION` on `main` is the release for everybody.**
- Going back: there is no downgrade. Revert the change and publish a higher number (for example `0.3.0.1`).
- Tags: `uwh-v<version>`, for example `uwh-v0.3.0.0` – the repository holds more than one program.

## Release

1. Raise `apps\cli-uwh\VERSION`.
2. Write the changes into `docs\uwh\CHANGELOG.md` (in German).
3. Check this documentation against the code, then create the German, French, Italian and Spanish versions anew from
   the English one – completely, not by hand in parts. The same goes for the README (`docs\uwh\README.md` and
   `docs\uwh\<language>\README.md`).
4. Run `tools\uwh\build.ps1` and `tests\online.tests.ps1`.
5. Merge into `main`.
6. Tag `uwh-v<version>` and create a GitHub release with `dist\uwh-<version>.zip` as asset.

## Texts and translations

- All texts of uwh are in `apps\cli-uwh\lang\<code>.yaml`, one file per language, with the same keys. English is the
  fallback for missing texts.
- Placeholders `{0}`, `{1}` … must be in every translation. Values always in double quotes.
- Badges (OK, INFO …) have at most 6 characters, labels of the system check at most 17.
- Texts of the catalog are in the entries themselves (`descriptionDE` …, see [settings.md](settings.md#translations)).
  `sprache.tests.ps1` checks that every entry is translated and fits.
- The installer has its texts inside `install.ps1`. It must stay pure ASCII and without BOM, because `irm … | iex`
  breaks on a BOM and Windows PowerShell 5.1 would read a file without BOM as ANSI. So letters like ü are written as
  `\u00fc`.
- The built-in scripts carry their texts for all five languages themselves and pick them with `UWH_LANG`.

## Catalog rules

- `name` at most 24 characters, `description` at most 31 – in every language (checked by `ablauf.tests.ps1`).
- Category names at most 40 characters (checked by `sprache.tests.ps1`).
- Every `category` must be in the list `categories:` at the top.
- No direct download without `sha256`.
- After changes: `.\uwh.cmd -Doctor`, `tests\sprache.tests.ps1`, `tests\online.tests.ps1`.

## Code conventions

- Windows PowerShell 5.1, `Set-StrictMode -Version 2.0`, `$ErrorActionPreference = 'Stop'`.
- Function names `Verb-Uwh…`; inside the functions, names and comments are in German.
- Comments explain why, not what.
- Line endings: CRLF for `.ps1`, `.cmd`, the YAML and Markdown files of uwh; LF for `VERSION` (see `.gitattributes`).

## Decisions and their reasons

| Decision | Reason |
|---|---|
| Own files in `config\` and `data\` next to the program, not in AppData | uwh stays portable: copy the folder, and everything goes with it. The update leaves both alone. |
| Self-update with a ZIP, without git | git is often missing on Windows. |
| No self-update in a git working copy | Copying over it would overwrite uncommitted changes. |
| No self-update when `apps\cli-uwh` is not inside its project folder | Otherwise the whole project would be copied into a foreign folder. |
| Own YAML reader for a small subset | No extra module, nothing to download. |
| All questions before the first step | After that, the run needs nobody – also across a restart. |
| Answers in the interim state encrypted with DPAPI | A run that was interrupted leaves no readable password on the disk. |
| Scripts in a process of their own, only with the variables that were asked for | A script cannot break uwh, and a profile from elsewhere cannot set `PATH` or similar for a script with administrator rights. |
| Direct downloads only with checksum | Otherwise whatever the server delivers would run with administrator rights. |
| winget codes: only 0, 3010 and 1641 are interpreted; otherwise uwh asks what is installed | winget codes change between versions and mean different things per command. |
| Second attempt without `--scope machine` | Some packages only exist for the signed-in user. |
| `with` packages are installed again on update | `winget upgrade` does not see the IrfanView plugins, because they are not under "Installed apps". |
| No Remove for .NET and C++ runtimes | Removing them would break programs that need them. |
| Remove asks with "No" as default | An accidental Enter must not uninstall anything. |
| Restart only on a clear "yes" or `auto` | A typing mistake in a profile must never restart a PC without asking. |
| Own repos only under `data\` (ulh allows any path) | So they are exactly where the update never writes. |
| Switches by presence (`enabled:`), like ulh – but `false` turns off | Familiar for ulh users, no trap for everybody else. |
| Credentials to git through the environment (ulh puts them into the address) | In the address they would end up readable in `.git\config`. |
| Updating own repos is tried once, fetching three times | Without network, every start would otherwise wait 10 seconds per repo. |
| Progress bar off for downloads | In Windows PowerShell 5.1 it makes downloads up to a hundred times slower. |
| Package list once per start (`winget export`) | `winget list` per package costs about a second each. |
| Release archive only with uwh's parts | 159 KB instead of 20.7 MB. |
| Fusion without `--globalinstall` | Installed that way, Fusion has no entry under "Installed apps" and could not be removed again. |
| WindowGrid without its own installer | Its installer gives all users write access to the program folder; then anybody could swap the program that administrators start with full rights. |

## Open points

- `install.ps1` and the self-update download the whole project (about 20 MB with ulh) and copy ulh's files into a
  Windows installation.
- The comments at the top of `install.ps1` still name the old path `tools\install.ps1`.
- The GitHub workflow (`.github/workflows/linux.yml`) only checks ulh. uwh's checks run locally with `build.ps1`.
- The 42 programs added in 0.3.0.0 have not been installed or removed with uwh yet.
