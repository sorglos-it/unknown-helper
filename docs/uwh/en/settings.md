# Settings

All paths in this file are inside `apps\cli-uwh`. Your settings are in `config\` and `data\`. An update of uwh never
touches them.

| File | What is in it |
|---|---|
| `config\settings.yaml` | the [language](#language) |
| `data\profiles\<name>.yaml` | [profiles](#profiles) |
| `data\eigene\config.yaml` | [your own programs](#own-programs) |
| `config\repo.yaml` | [your own repos](#own-repos) |
| `data\keys\` | SSH keys for your own repos |

uwh makes the first three files from templates at the first start ([installation.md](installation.md#first-start)).
The comments in them are in German.

## Editing the files

The files are plain text in a simple form of YAML. Notepad is enough. Save them as UTF-8. The rules:

- One setting per line: `name: value` – with a space after the colon.
- Indent with **spaces**, never with the Tab key. A tab gives "Line … contains a tab. YAML allows spaces only."
- Lines that belong to a setting are indented further than the setting.
- Lists: each item on its own line, starting with `- `. Short lists also fit on one line: `[install, update]`.
- `#` starts a comment – at the beginning of a line or after a space.
- Put a text in quotes if it contains `: ` or ` #`, or if it starts with `[`, `"` or `'`:
  `question: "Plan: 1 = Balanced"`. Inside double quotes, `\"` is a quote and `\\` a backslash; inside single
  quotes, `''` is a single quote.
- `true` and `false` are yes and no. Numbers are numbers. Nothing, `~` or `null` means "empty".
- Not understood: text over several lines (`|`, `>`), `{key: value}` on one line, anchors (`&`, `*`).

After a change, check the files with:

```powershell
.\uwh.cmd -Doctor
```

Mistakes are listed under "Faulty entries" (see [troubleshooting.md](troubleshooting.md#messages-about-catalog-files)).

## Language

File `config\settings.yaml`:

```yaml
language: fr
```

| Setting | Meaning | Default | Allowed values |
|---|---|---|---|
| `language` | language of uwh | empty = like Windows | `de`, `en`, `fr`, `it`, `es` |

How uwh picks the language, first match wins:

1. `-Language` on the command line (only for this start),
2. `language` in `config\settings.yaml`,
3. the display language of Windows,
4. English, if the Windows language is none of the five.

The key `L` in the menu writes the new language into this file. Only the line `language:` changes; comments and
other lines stay as they are. A wrong value in the file counts like an empty one.

The language also decides

- in which language programs are installed that exist in several languages (Firefox and Thunderbird, for example),
- which language uwh's scripts speak (they get it as `UWH_LANG`),
- the comments at the top of a saved profile.

A run that carries on after a restart keeps the language it started with.

If a text is missing in a language, uwh takes the English one.

## Profiles

A profile is a file `data\profiles\<name>.yaml`. The file name is the profile name: `Office.yaml` is started with
`-Profile Office`. Profile names: letters (also with accents), digits, spaces, `-` and `_`, up to 64 characters,
starting with a letter or digit; not CON, PRN, AUX, NUL, COM0–COM9, LPT0–LPT9.

Example – the profile `beispiel` that uwh makes at the first start:

```yaml
name: beispiel
description: Kleine Grundausstattung

select:
  - 7zip
  - firefox
  - notepadpp
  - vlc
  - key: explorer
    action: install
    answers:
      ENDUNGEN: ja
      VERSTECKT: nein

options:
  unattended: false
  continue_on_error: true
  reboot: ask
```

| Setting | Meaning | Default | Allowed values |
|---|---|---|---|
| `name` | name of the profile | – | text. Only for you: uwh goes by the file name. |
| `description` | what the profile is for | – | text. Only for you: uwh does not show it. |
| `extends` | first take everything from this other profile, then add this one | – | the name of another profile |
| `select` | the entries, in the order they should run | – | list, see below |
| `options` → `unattended` | run without any questions | `false` | yes or no |
| `options` → `continue_on_error` | carry on after a failed step | `true` | yes or no. `false` stops the run at the first failure. |
| `options` → `reboot` | what to do when Windows must restart | `ask` | `never`, `ask`, `auto` |

### select

Each item of `select` is either just a key, or a block with more:

```yaml
select:
  - vlc
  - key: explorer
    action: install
    answers:
      ENDUNGEN: ja
```

| Setting | Meaning | Default | Allowed values |
|---|---|---|---|
| `key` | which entry | – (required) | a key from `.\uwh.cmd -List` |
| `action` | what to do | `install` | `install`, `update`, `uninstall` |
| `answers` | answers to the questions of this entry | – | `VARIABLE: answer`, one per line |

- The names of the variables are in the catalog (`variable:`, see [Questions](#questions)). For the built-in scripts
  they are listed below.
- Answers to questions the entry does not ask are ignored.
- If the same key appears twice (also through `extends`), the later `action` counts, and the answers are merged.
- Unknown keys are skipped with a warning ("Unknown entry '…' is skipped."), and so are actions the entry does not
  have ("'…' does not know the action '…'.").

Variables of the built-in scripts:

| Entry | Variable | Question | Answer |
|---|---|---|---|
| `explorer` | `ENDUNGEN` | Always show file extensions? | yes or no |
| `explorer` | `VERSTECKT` | Show hidden files? | yes or no |
| `energie` | `PLAN` | Plan: 1 = Balanced, 2 = High performance, 3 = Power saver | `1`, `2` or `3` |
| `energie` | `BILDSCHIRM` | Turn off the screen after how many minutes? (0 = never) | a number |
| `windowgrid` | `AUTOSTART` | Start WindowGrid with Windows? | yes or no |

### Yes and no

Wherever yes or no is meant (`unattended`, `continue_on_error`, answers to yes/no questions), uwh understands:

- yes: `true`, `1`, `y`, `yes`, `j`, `ja`, `o`, `oui`, `s`, `si`, `sí`, `sì`
- no: `false`, `0`, `n`, `no`, `nein`, `non`

Saved profiles always use `ja` and `nein` for answers – that is how scripts receive them, whatever the language.
Something else in `unattended` counts as no, in `continue_on_error` as yes.

### reboot

| Value | What happens when a step needs a restart |
|---|---|
| `never` (also `0` and every "no") | uwh warns "Restart needed - skipped. Please restart later yourself." and carries on. |
| `ask` (also every other value) | uwh asks. In an unattended run nobody can answer, so uwh restarts without asking. |
| `auto` (also `1` and every "yes") | uwh restarts without asking. |

A typing mistake never leads to `auto`.

### extends

```yaml
name: Office-Accounting
extends: Office
select:
  - key: firefox
    action: uninstall
```

uwh first loads `Office`, then adds this profile: its entries come after those of `Office`; for the same key, this
profile wins. Options also come from `Office` first and can be overridden here. A profile may extend one that extends
another one, up to five levels. A profile must not lead back to itself ("Profile '…' refers back to itself.").

### What uwh writes when it saves a profile

When you save a profile in the menu, uwh writes

- comments at the top, in the language of uwh:
  ```yaml
  # uwh profile 'Office'
  # Created on 2026-12-02 14:03
  #
  # Run:  uwh.cmd -Profile Office
  # Passwords are deliberately not saved.
  ```
- `name`, `select` and `options` with `unattended: false`, `continue_on_error: true`, `reboot: ask`,
- each entry as a plain key, or as a block with `key`, `action` and `answers` if it has answers or another action.

Never saved:

- answers to questions of the kind `secret`,
- answers whose variable name contains `pass`, `pwd`, `kennwort`, `secret`, `token`, `credential`, `geheim` or
  `schluessel`, or ends in `key` or `pin` – in case a catalog entry forgot `type: secret`.

## Own programs

File `data\eigene\config.yaml`. It has the same form as uwh's catalog (`assets\catalog.yaml`). Example:

```yaml
scripts:
  treesize:
    name: TreeSize Free
    description: Shows what fills the disk
    descriptionDE: Zeigt, was den Speicher belegt
    category: Essentials
    provider: winget
    id: JAMSoftware.TreeSize.Free
```

- Everything below `scripts:` is one entry per key. Here the key is `treesize`: letters, digits, spaces, `-` and `_`,
  up to 64 characters, starting with a letter or digit. Profiles use the key.
- **Same key as an entry of uwh:** your entry replaces uwh's.
- `category` is optional here. Without it, the entry lands in a category named after the repo – for this file
  "My programs" (in German "Eigene Programme", see `config\repo.yaml`). uwh's category names work in every language:
  `Grundausstattung` is the same as `Essentials`. A new name makes a new category at the end of the list.
- Your own scripts go into `data\eigene\scripts\` (see [Writing a script](#writing-a-script)).
- Check with `.\uwh.cmd -Doctor`. A faulty entry is left out; all others still work.

To find a winget package ID: type `winget search treesize` in PowerShell and take the value in the column "Id".

Technically, `data\eigene\` is an own repo without an address (see [Own repos](#own-repos)). If you remove it from
`config\repo.yaml`, the file is no longer read.

### Fields of an entry

| Field | Meaning | Default | Allowed values |
|---|---|---|---|
| `provider` | how it is installed ([details](how-it-works.md#install-ways)) | – (required) | `winget`, `msstore`, `feature`, `capability`, `url`, `psmodule`, `script` |
| `id` | package ID (winget, msstore), name of the Windows feature (feature), of the component (capability) or of the module (psmodule) | – (required for these five) | letters, digits and `.` `_` `~` `+` `-`, starting with a letter or digit |
| `name` | name in the menu | the key | text. 24 characters fit in a full-width window. |
| `description` | short description in the menu | empty | text. 31 characters fit in a full-width window. |
| `category` | category | in uwh's catalog: required; in own files: the repo's name | text |
| `scope` | for all users, or only for the signed-in user | `machine` | `machine`, `user` |
| `admin` | needs administrator rights | `feature`, `capability`, `url`: yes; `winget`, `msstore`, `psmodule`: yes with `scope: machine`, no with `scope: user`; `script`: no | `true`, `false` |
| `reboot` | announce in the summary that a restart may be needed | – | `required` |
| `recommended` | tick in the menu if not installed | `false` | `true`, `false` |
| `note` | hint shown in grey before the step runs | – | text |
| `with` | further packages that are installed, updated and removed together with `id` | – | list of package IDs; only with `winget` and `msstore` |
| `url` | download address | – (required for `url`) | an `https://` address |
| `sha256` | checksum of the download | – (required for `url`) | 64 characters 0–9 and A–F |
| `args` | switches that make the downloaded setup run without windows | `/S` for an .exe, `/qn /norestart` for an .msi | text |
| `file` | file name of the script | – (required for `script`) | `name.ps1`, without a folder |
| `actions` | which actions the entry offers, with questions if needed | all actions of the provider | see [Actions](#actions) |

`reboot: required` only changes the summary. Whether Windows really restarts depends on what the step reports
([usage.md](usage.md#restart)).

### Translations

Texts without a language mark are used for every language that has no own text. A translation gets the language
code in capitals at the end of the field name:

```yaml
    description: Text editor
    descriptionDE: Texteditor
    descriptionFR: Éditeur de texte
```

This works for `name`, `description`, `category`, `note`, `id`, and for `description` and `question` in actions.
Codes: `DE`, `EN`, `FR`, `IT`, `ES`.

A separate `id` per language is only needed where the maker offers one package per language, like Mozilla:
`id: Mozilla.Firefox`, `idDE: Mozilla.Firefox.de`. Install takes the package of the current language; Update and
Remove find the one that is installed, whatever its language.

### Actions

Which actions a provider offers by itself:

| Provider | Install | Update | Remove |
|---|---|---|---|
| `winget`, `msstore`, `psmodule` | yes | yes | yes |
| `feature`, `capability` | yes | – | yes |
| `url` | yes | – | – |
| `script` | yes | – | – |

The internal names are `install`, `update` and `uninstall`. With `actions` an entry offers only the actions listed:

```yaml
    actions: [install, update]
```

A script can offer all three; uwh hands the name of the action to the script. The `description` of an action is
read, but not shown anywhere at the moment.

### Questions

Questions belong to an action:

```yaml
    actions:
      - name: install
        prompts:
          - question: What should the folder be called?
            variable: ORDNER
            type: text
            default: C:\Daten
      - name: uninstall
```

| Field | Meaning | Default | Allowed values |
|---|---|---|---|
| `question` | the question; can be translated (`questionDE` …) | – | text |
| `variable` | name under which the script gets the answer | – (required) | letters, digits and `_`, not starting with a digit |
| `type` | kind of question ([usage.md](usage.md#questions)) | `text` | `text`, `yesno`, `secret` |
| `default` | suggestion | – | text; for `yesno` yes or no |

Only scripts receive the answers. Questions in entries of other providers are asked, but have no effect.

### Writing a script

The template is `templates\script-template.ps1` (comments in German). Put your script into `data\eigene\scripts\`
(or next to the `config.yaml` of your repo) and add an entry with `provider: script` and `file: name.ps1`.

How uwh calls it:

```text
powershell.exe -NoProfile -ExecutionPolicy Bypass -File <script> -Action install
```

- `-Action` is `install`, `update` or `uninstall`.
- It runs in a process of its own – with administrator rights if the run has them.
- Answers arrive as environment variables: `$env:ORDNER`. Answers to yes/no questions are always `ja` or `nein`.
- `$env:UWH_LANG` holds the language of uwh: `de`, `en`, `fr`, `it` or `es`.
- The script gets only the variables its entry asks for in this action – nothing that a profile adds on top.
- Exit code `0`: done. `3010`: done, Windows must restart – uwh restarts and carries on. Anything else: failed.
- Everything the script writes is shown after it ends, in grey.
- On failure uwh shows the first meaningful line of the error output (at most 90 characters) and the code. A message
  written with `throw` appears without the function name in front; with `Write-Error` inside a function, the
  function name comes first ("Invoke-Install : …").
- Do not ask anything inside the script: its output only appears when it ends, so nobody would see the question.
  Questions belong into the catalog – then uwh asks them in advance and can save them in profiles.

## Own repos

For several PCs or a team: a folder with its own `config.yaml` (same form as the catalog) and a folder `scripts\`,
fetched with git or filled by hand. Every repo is a folder under `data\`. Its entries appear in the menu like uwh's.

File `config\repo.yaml`:

```yaml
repositories:

  eigene:
    name: My programs
    nameDE: Eigene Programme
    url: ""
    path: eigene
    enabled:

  firma:
    name: Firma
    url: git@github.com:meine-firma/uwh-firma.git
    path: firma
    auth_method: ssh
    ssh_key: id_ed25519
    enabled:
    auto_update:

update_settings:
  auto_update_on_start:
  retry_on_failure: 3
  retry_delay_seconds: 5
```

### Settings of a repo

| Setting | Meaning | Default | Allowed values |
|---|---|---|---|
| key (here `firma`) | ID of the repo | – | letters, digits, spaces, `-`, `_`, up to 64 characters |
| `name` | name; also the category for its entries without one. Can be translated (`nameDE` …). | the key | text |
| `url` | where git fetches the repo | empty: a local folder you fill yourself | `https://…`, `ssh://…`, `git@host:…`, `file:///…` – never `http://` |
| `path` | folder name under `data\` | the key | a plain folder name, not `profiles`, `keys`, `state` or `logs` |
| `enabled` | show its entries; if the folder is missing and `url` is set, fetch it | off | switch |
| `auto_update` | update it with git at every start | off | switch |
| `auth_method` | how to sign in | `none` | `none`, `ssh`, `https_token`, `https_basic` |
| `ssh_key` | key file for `ssh` | the usual SSH keys | a file name, looked up in `data\keys\` and then in `%USERPROFILE%\.ssh\`; or a full path |
| `token` | access token for `https_token` | – | write `${NAME}`, see below |
| `username`, `password` | for `https_basic` | – | write `${NAME}`, see below |

**Switches** work by being there: `enabled:` without a value is on. `false`, `no`, `nein`, `0`, `off` or `aus` turn it
off. Missing means off.

### update_settings

| Setting | Meaning | Default | Allowed values |
|---|---|---|---|
| `auto_update_on_start` | fetch and update repos at every start | on (also when missing) | switch |
| `retry_on_failure` | attempts for the first fetch | `3` | `1` to `10` |
| `retry_delay_seconds` | pause between attempts | `5` | `0` to `60` |

Values outside the range count as the default. Updating a repo that is already there is tried once; if it fails,
uwh carries on with the copy it has.

### When repos are fetched

At every normal start – not with `-NoUpdate`, `-Resume`, `-Doctor`, `-List` or `-Version`:

| Situation | What uwh does |
|---|---|
| folder there, it is a git copy, `auto_update` on, `url` set | `git pull` (fast-forward only) |
| folder there, otherwise | nothing |
| folder missing, `enabled` on, `url` set | `git clone` |
| folder missing, otherwise | nothing |

Without git, local repos still work. Repos with an address are then not fetched, and uwh warns once.

### Passwords and tokens

Never write a token or a password into `repo.yaml`. Write `${NAME}` instead and set an environment variable `NAME`:

```yaml
    auth_method: https_token
    token: ${UWH_TOKEN}
```

uwh replaces `${NAME}` with the value of the environment variable when it runs git. This works in `token`,
`username`, `password` and `ssh_key`.

- `https_token`: the token is sent as the user name, with an empty password (this is how GitHub accepts tokens).
- `https_basic`: user name and password.
- uwh hands them to git through the environment, not in the address. So they do not end up in `.git\config` of the
  fetched repo, nor in the list of running processes. This needs git 2.31 or newer.
- `ssh`: git never waits for input. The key of a server that was never contacted before is accepted automatically
  at the first contact.

SSH keys belong into `data\keys\`.
