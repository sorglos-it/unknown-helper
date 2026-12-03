# Troubleshooting

## First steps

1. Run the system check in the folder `apps\cli-uwh`:
   ```powershell
   .\uwh.cmd -Doctor
   ```
   It shows whether winget is there, which language is set, and every faulty entry ([usage.md](usage.md#system-check--doctor)).
2. Read the log of the run. Its path is shown at the end of the run ("Log: …"); all logs are in
   `apps\cli-uwh\data\logs\`. The lines with `[CMD]` and `[OUT]` show what winget or a script really did
   ([how-it-works.md](how-it-works.md#logs)).
3. Start the run again. Steps that are done show INFO ("Already installed") and cost no time.

In the tables below, `{0}`, `{1}` and `{2}` stand for names, numbers or texts that uwh fills in.

## Common problems

### "winget is missing"

winget comes with the app "App Installer". Open the Microsoft Store, search for "App Installer", install or update it.
Then check with `winget --version`. On Windows 10 without the Microsoft Store (some company or LTSC editions), winget
has to be installed by other means – uwh cannot do this.

### The window closes at once, or Windows refuses to run the script

Start uwh with `uwh.cmd` or the desktop shortcut, not by double-clicking `uwh.ps1`. Both start PowerShell with
"ExecutionPolicy Bypass". uwh waits for a key after an error, so the message stays readable.

### Enter does nothing

Nothing is ticked. Tick at least one entry with Space.

### An entry is missing in the menu

- The mode: in Update and Remove only entries are shown that can do that ([usage.md](usage.md#modes)). Press `M`.
- A search is active: the second line shows "Search: …". Press Esc.
- The entry has a mistake: `-Doctor` lists it under "Faulty entries".
- An own entry: is its repo switched on (`enabled:`) in `config\repo.yaml`, and is there a `config.yaml` in its folder?
  `-Doctor` shows the state of every repo.

### "installed" is not shown

- The window is too narrow: make it at least about 73 characters wide.
- uwh was started with `-NoScan`.
- The entry is not a winget or Microsoft Store program. For Windows features, components, scripts and the like, uwh
  only checks during the run.

### uwh does not update itself

See [installation.md](installation.md#updates): no internet, `-NoUpdate`, a git working copy, or `apps\cli-uwh` was
copied out of its project folder. The version is shown in the menu header and with `-Version`.

### A program fails to install

- Read the reason after FAIL and the `[OUT]` lines in the log.
- Try the same with winget by hand, in PowerShell as administrator, for example:
  `winget install --id Mozilla.Firefox --exact --source winget`
- Some installers want clicks even when told to run silently (Razer Synapse, Bitdefender). The note of the entry
  says so. Watch for windows behind the uwh window.
- Package IDs change: makers rename or withdraw packages. Then the entry in the catalog needs an update.

### Update says "Already up to date", but there is a newer version

uwh cannot tell "nothing to update" from "the update failed": when `winget upgrade` does not end with success, uwh
shows "Already up to date" for an installed program. The log shows what winget really said.

### The PC restarted without asking

The run was unattended (`-Unattended` or `unattended: true`) and the profile had `reboot: ask` or `reboot: auto`. In an
unattended run, `ask` cannot ask and restarts. Use `reboot: never` if the PC must not restart
([settings.md](settings.md#reboot)).

### After the restart uwh did not carry on

- Sign in with the **same** account that started the run. The continuation only starts at the sign-in of that account.
- Look in the Task Scheduler for a task `uwh-weiter-<id>`. The part after `uwh-weiter-` is the run ID.
- Start the continuation by hand in the folder `apps\cli-uwh`:
  ```powershell
  .\uwh.cmd -Resume <id>
  ```
- Interim states are kept for 30 days. After that the run cannot be continued – start it again.

### Administrator rights from another account

If Windows asks for an administrator **name and password** and you enter another account, the run happens under that
other account. Then:

- Answers cannot be read: steps with answers fail with "Answers could not be read - administrator rights came from a
  different account." The answers are encrypted for the account that started uwh.
- Settings for "the signed-in user" (Tidy up Explorer, Autodesk Fusion, programs with `scope: user`) go to the other
  account. This follows from how Windows works and has **not been tested** with uwh.
- After a restart, the continuation waits for the other account to sign in (also **not tested**).

Better: work in an account that is an administrator itself, and answer "Yes" to the question of Windows.

### uwh lies on a network drive

That works. Windows does not give administrator windows the network drives of the user, so uwh uses the network path
(`\\server\share\…`) there. `-Doctor` shows it under "Network drive". The account with administrator rights must be
allowed to read and write that share.

### Questions and profiles

- An unattended run skips a step whose question has no answer and no suggestion: "{0} is skipped - No answer for: {1}"
  in the warning, and the step counts as failed. Add the answer to the profile (`answers`), or run without
  `-Unattended`.
- Secret answers are never in profiles. In an unattended run, such a step is always skipped – unless the catalog has a
  suggestion for it.

## Messages

### At the start

| Message | Cause | What to do |
|---|---|---|
| "Unknown language '{0}'. Possible: {1}" | `-Language` with a value other than de, en, fr, it, es. | Use one of the five codes. |
| "Invalid run ID." | `-Resume` with characters a run ID never has. | Copy the ID exactly from the message or the task name. |
| "No run with the ID '{0}' found." | The interim state of this run does not exist (any more): finished, older than 30 days, or another data folder. | Start the run again. |
| "Catalog: {0}" | An entry or a file of a catalog has a mistake; {0} names it. The entry is left out. | See [Messages about catalog files](#messages-about-catalog-files). |
| "Nothing selected." | None of the selected entries can be run (all unknown, for example). | Tick entries that exist. |
| "The profile contains nothing that can be run." | All entries of the profile are unknown or cannot do the action. | Check the keys with `-List`. |
| "Cancelled." | You answered "No" to "Start now?". Nothing was changed. | – |

### Menu and input

| Message | Cause | What to do |
|---|---|---|
| "Nothing found. ESC clears the search." | No entry matches the search word in this mode. | Esc, then search again, or switch the mode. |
| "Please enter y or n." | A yes/no question got another answer. | Type y or n (or the word of your language). |
| "An answer is needed to continue." / "Cancel with Ctrl+C." | A text question without a suggestion got an empty answer. | Type an answer. Ctrl+C ends uwh; nothing has been installed yet. |

### Profiles

| Message | Cause | What to do |
|---|---|---|
| "Profile '{0}' does not exist." | There is no file `data\profiles\{0}.yaml`. Below it, uwh lists the "Available profiles:", or says "No profiles yet." | Check the name. Upper and lower case do not matter. |
| "Profile '{0}' is empty." | The file is empty or has only comments. | Add `select:` with entries. |
| "Profile name '{0}' is not allowed." | The name has characters that are not allowed, or is a reserved name like CON. | "Allowed: letters, digits, spaces, - and _ (up to 64 characters)." |
| "Profile '{0}' refers back to itself." | `extends` leads in a circle. | Remove one `extends`. |
| "Too many nested profiles." | More than five profiles extend each other. | Flatten the chain. |
| "Entry in 'select' without 'key'." | A block in `select` has no line `key:`. | Add `key:` or write the key alone. |
| "Unknown entry '{0}' is skipped." | A key in the profile is not in the catalog. | Check with `-List`. Is the own repo with this entry switched on? |
| "'{0}' does not know the action '{1}'." | The entry {0} cannot do {1} (for example `uninstall` for ".NET Frameworks"). | Change `action`. |

### Questions

| Message | Cause | What to do |
|---|---|---|
| "{0} is skipped - {1}" with {1} = "No answer for: {0}" | Unattended run, a question without answer and without suggestion. The step counts as failed. | See [Questions and profiles](#questions-and-profiles). |

### The run

| Message | Cause | What to do |
|---|---|---|
| "Administrator rights are needed for the installation." | Information before Windows asks. | Answer "Yes" in the window of Windows. |
| "Cannot continue without administrator rights." | The question of Windows was answered with "No" or closed. Nothing was changed. Exit code 2. | Start again and answer "Yes". Or select only entries that need no rights. |
| "Answers could not be read - administrator rights came from a different account." | See [Administrator rights from another account](#administrator-rights-from-another-account). | Start again in an administrator account. |
| "No longer in the catalog" | An interrupted run carries on, but the entry is gone from the catalog (an update removed it, or its repo is switched off). | Shown in the final report. Install it another way, or switch the repo on again. |

### Restart

| Message | Cause | What to do |
|---|---|---|
| "Windows has to restart for the next step." / "Restart now and carry on automatically afterwards?" | A step needs a restart. | Save your work, then Enter. Or "n" to restart later yourself. |
| "Windows restarts in 10 seconds..." | The restart follows. | Save your work now. |
| "OK - uwh carries on by itself after the next restart." | You chose to restart later. | Restart when it suits you, and sign in with the same account. |
| "Restart needed - skipped. Please restart later yourself." | The profile says `reboot: never`. The run goes on. | Restart Windows when the run is done. |
| "Cannot continue automatically. After the restart:  uwh.cmd -Resume {0}" | The scheduled task could not be created. | After the restart, run the command shown in `apps\cli-uwh`. |

### Results of a step

| Message | Badge | Meaning |
|---|---|---|
| "Restart needed" | OK | Done; Windows must restart. |
| "Already installed" | INFO | winget reported a problem, but the package is installed. |
| "Already up to date" | INFO | Nothing to update – or the update failed, see [above](#update-says-already-up-to-date-but-there-is-a-newer-version). |
| "Not installed" | INFO | Update or Remove of something that is not installed. |
| "Already active" / "Not active" | INFO | The Windows feature is already on / already off. |
| "Already present" / "Not present" | INFO | The Windows component or the PowerShell module is already there / not there. |

| Message | Cause | What to do |
|---|---|---|
| "winget is missing. Please install "App Installer" from the Microsoft Store." | winget was not found, neither in the search path nor in the Windows apps folder. | See ["winget is missing"](#winget-is-missing). |
| "Action '{0}' is not available here." | The install way cannot do this action (for example Update for a Windows feature). | Use another action. |
| "{text} (Code {0})" or "winget reports code {0}" | winget failed. The text is the last line winget wrote; without one, only the code. | See [A program fails to install](#a-program-fails-to-install). |
| "Not a valid https link." | Direct download with an address that is not https. | Fix `url` in the entry. |
| "Checksum does not match. Download discarded." | The downloaded file is not the one the entry describes. Nothing was started. | Changed download at the maker: the entry needs a new `sha256`. If you did not expect a change, do not trust the file. |
| "Setup program reports code {0}" | The downloaded setup ended with this code. | Look up the code of that setup; check `args`. |
| "NuGet provider missing: {0}" | PowerShell modules need the NuGet provider, and it could not be installed. | Check the internet connection; try `Install-PackageProvider -Name NuGet` by hand. |
| "Script not found: {0}" | The script file is neither next to the catalog nor in its folder `scripts\`. | Put the file there, or fix `file`. |
| "Script reports code {0}" | The script failed without an error text. | Look at the `[OUT]` lines in the log. |
| "{text} (Code {0})" | A script failed; the text is the first meaningful line of its error output. | Read the text; the full output is in the log. |

### Messages about catalog files

They appear as "Catalog: …" at the start and under "Faulty entries" in `-Doctor`. Most of them begin with the key of
the entry, and for own repos with the name of the repo.

| Message | Cause | What to do |
|---|---|---|
| "Catalog not found: {0}" | `assets\catalog.yaml` is missing – the installation is broken. | Set up uwh again ([installation.md](installation.md#setting-up-again)). |
| "Catalog has no 'scripts' section." | uwh's catalog has no `scripts:`. | Set up uwh again. |
| "Entry is empty." | An entry has no fields. | Add the fields or remove the key. |
| "ID '{0}' contains characters that are not allowed." | A key, `id` or package in `with` has characters outside letters, digits and `. _ ~ + -` (keys: letters, digits, spaces, `-`, `_`). | Fix the name. |
| "Field 'provider' is missing." | The entry has no `provider`. | Add one ([settings.md](settings.md#fields-of-an-entry)). |
| "Unknown provider '{0}'." | `provider` has a value uwh does not know. | winget, msstore, feature, capability, url, psmodule or script. |
| "Field 'id' is missing for provider '{0}'." | winget, msstore, feature, capability and psmodule need an `id`. | Add `id`. |
| "Field 'url' is missing or not an https link." | Provider url without a valid https address. | Fix `url`. |
| "Field 'sha256' is missing or invalid - nothing is downloaded without a checksum." | Provider url without a valid checksum (64 characters 0–9, A–F). | Add the checksum: `Get-FileHash <file>` in PowerShell. |
| "Field 'file' is missing for provider 'script'." | Provider script without `file`. | Add `file: name.ps1`. |
| "File name '{0}' must not contain a path." | `file` contains `\`, `/` or `..`. | Only the file name. |
| "File name '{0}' must end with .ps1." | `file` is not a PowerShell script. | Rename. |
| "Field 'scope' must be 'machine' or 'user'." | Another value in `scope`. | Fix it. |
| "Action without 'name'." | A block in `actions` has no `name:`. | Add `name: install` (or update, uninstall). |
| "Question without 'variable'." | A question in `prompts` has no `variable:`. | Add it. |
| "Variable name '{0}' is not allowed." | The variable name has characters other than letters, digits and `_`, or starts with a digit. | Rename it. |
| "Unknown question type '{0}'." | `type` is not text, yesno or secret. | Fix it. |
| "Field 'with' only works with provider winget or msstore." | `with` in an entry of another provider. | Remove `with`, or make separate entries. |
| "File '{0}' is faulty: {1}" | A YAML file cannot be read; {1} says why. An own catalog or `repo.yaml` is then left out; a profile does not run; if it is uwh's own catalog, uwh stops (exit code 1). | Fix the line named in {1}. |
| "Line {0} contains a tab. YAML allows spaces only." | A tab character in the file. | Replace tabs by spaces. |
| "Line {0}: '{1}' is not a valid entry." | A line without `name: value` where one is expected. | Check the colon and the indentation ([settings.md](settings.md#editing-the-files)). |

### Own repos

| Message | Cause | What to do |
|---|---|---|
| "ID contains characters that are not allowed." | The key of a repo in `repo.yaml` has characters other than letters, digits, spaces, `-`, `_`. | Rename it. |
| "path '{0}' must be a plain folder name." | `path` contains a folder separator or other characters. | Only a folder name: the repo always lives in `data\`. |
| "path '{0}' is reserved for uwh itself." | `path` is `profiles`, `keys`, `state` or `logs`. | Choose another name. |
| "url '{0}' is not an allowed address (https, ssh, git@... or file:///)." | For example `http://`. | Use https or ssh. |
| "auth_method '{0}' does not exist." | Another value than none, ssh, https_token, https_basic. | Fix it. |
| "git is missing - own repos from the network are not fetched. Local repos still work." | A repo has a `url`, but git is not installed. | Install git (for example with uwh: Development category), or fill the folder by hand. |
| "Fetching own repo '{0}'..." / "Updating own repo '{0}'..." | Information at the start. | – |
| "Own repo '{0}' could not be fetched. Check the address and access in config\repo.yaml." | `git clone` failed after all attempts. | Check `url`, the access rights, the key or the token. Try `git clone <url>` by hand. |
| "Own repo '{0}' could not be updated - carrying on with the existing copy." | `git pull` failed – no network, or local changes in the repo folder. | Nothing urgent. To clean up, delete the folder; it is fetched again at the next start. |

In `-Doctor`, a repo can show: "off" (not switched on), "folder missing" (not fetched yet, or a local repo without its
folder), "no config.yaml" (the folder has no catalog file), "{0} entries", ", {0} replace uwh entries".

### Self-update

| Message | Cause | What to do |
|---|---|---|
| "Loading new version {0} (current {1})..." | A newer version is on GitHub. | Wait. |
| "Updated to version {0}." | Done; uwh starts again. | – |
| "Update failed - carrying on with the current version." | Download or copying failed (no network, the folder is locked, no disk space). | Nothing urgent – uwh tries again at the next start. If it keeps failing: set it up again. |

### System check

| Message | Cause | What to do |
|---|---|---|
| "MISSING" next to winget, and "winget is missing. Install "App Installer" from the Microsoft Store." | No winget. Exit code 1. | See ["winget is missing"](#winget-is-missing). |
| "missing - own repos only as a local folder" next to git | git is not installed. | Only needed for own repos from a server. |
| "ERROR: {0}" next to Catalog | The catalog cannot be read at all. | Read {0}; if it is uwh's catalog, set up uwh again. |

### Messages of the installer

The installer (`tools\uwh\install.ps1`) shows "Setup failed." and then one of these, plus "Technical details: …":

| Message | Cause | What to do |
|---|---|---|
| "Windows PowerShell 5.1 or newer is needed." | A very old Windows PowerShell. | Update Windows. |
| "uwh was not found at the given address." – "Possible causes:" – "the repository is not public (yet)" – "the address in the script is out of date" | The download address gives "not found" (404). | Check the address, or use the release ZIP. |
| "Access was denied. The repository is probably not public." | The server refuses (401/403). | Use the release ZIP. |
| "No connection to the internet, or the server cannot be reached." | No name resolution – no network. | Check the connection; or use `-Quelle` with a ZIP. |
| "The secure connection could not be established." – "This is usually caused by a firewall or an antivirus program that inspects the connection." | TLS failed. | Ask whoever runs the firewall or virus scanner. |
| "Writing to the target folder was not allowed." – "Is uwh running right now? Then please close it first." | Files in the target folder are locked or protected. | Close uwh, try again. |
| "The archive did not contain a folder." | The ZIP file is not a uwh archive. | Use a ZIP from GitHub or the releases. |
| "Please check the internet connection and try again." | Any other problem. | Read the technical details. |

Other lines of the installer: "Downloading uwh...", "Getting uwh from {0} ...", "Installed in: {0}", "Shortcut created on
the desktop.", "The shortcut could not be created." (uwh still works; start it with `uwh.cmd`), "Starting uwh...",
"Start with:  {0}" (with `-KeinStart`). The description of the shortcut is "uwh - pick and install software".

### Messages of the built-in scripts

They appear after FAIL, or in grey after OK.

**Tidy up Explorer**

| Message | Meaning |
|---|---|
| "File extensions: shown" / "File extensions: hidden" | what was set |
| "Hidden files: shown" / "Hidden files: not shown" | what was set |
| "Takes effect after the next sign-in or a restart of Explorer." | sign out and in again |
| "Unknown action '{0}'." | the script was called with another action than install – only possible by hand |

**Power plan**

| Message | Meaning / what to do |
|---|---|
| "Power plan: {0}" | the plan that is now active: Balanced, High performance or Power saver |
| "Screen: stays on" / "Screen off after: {0} minutes" | the screen time that was set |
| "Screen timeout unchanged (no valid number given)." | the answer was not a whole number of 0 or more |
| "Unknown plan '{0}'. Possible: 1, 2 or 3." | wrong answer to the plan question – answer 1, 2 or 3 |
| "The power plan could not be set. It may be locked on this device." | `powercfg` refused, often because a company policy sets the plan |
| "Unknown action '{0}'." | only possible by hand |

The two errors about the plan appear with "Invoke-Install :" in front, for example "Invoke-Install : Unknown plan
'9'. Possible: 1, 2 or 3. (Code 1)".

**WindowGrid**

| Message | Meaning / what to do |
|---|---|
| "WindowGrid 1.3.1.1 is already installed." | nothing downloaded; shortcut and autostart are set again |
| "Downloading WindowGrid 1.3.1.1..." / "Installed to: {0}" | progress |
| "Starts with Windows (in administrator accounts)." / "Does not start with Windows." | the autostart answer |
| "At first start, answer the setup question with No." | WindowGrid's own setup would give all users write access to its folder |
| "Download failed: {0}" | three attempts failed – check the connection |
| "The download checksum does not match. Aborted." | the file at Bitbucket changed – do not use it; nothing was installed |
| "WindowGrid removed." | done |
| "Files are still in use. Restart Windows and uninstall again." | WindowGrid could not be closed completely |
| "Unknown action '{0}'." | only possible by hand |

**Autodesk Fusion**

| Message | Meaning / what to do |
|---|---|
| "Autodesk Fusion {0} is already installed. It updates itself on every start." | nothing to do |
| "Autodesk Fusion {0} is installed." | done |
| "Download from Autodesk failed: {0}" | check the connection |
| "The downloader is not validly signed by Autodesk. Cancelled." | the downloaded file is not trustworthy; nothing was started |
| "Fusion was not installed. Log in %LOCALAPPDATA%\Autodesk" | the downloader ran, but Fusion is not registered afterwards – see Autodesk's log there |
| "Autodesk Fusion is not installed." | Remove: nothing to do |
| "Autodesk Fusion has been removed." | done |
| "Fusion could not be removed. Is it still open?" | close Fusion and try again |
| "Fusion's uninstaller (streamer.exe) is missing." | remove Fusion via Windows Settings → Apps |
| "Unknown action '{0}'." | only possible by hand |

**VMware Workstation Pro**

| Message | Meaning / what to do |
|---|---|
| "No VMware installer found in Downloads." | download the installer first ([usage.md](usage.md#vmware-workstation-pro-vmwareworkstation)) |
| "Installer lacks a valid VMware signature - not started." | the file is not from VMware or Broadcom, or damaged – download it again |
| "VMware setup ended with code {0}." | the setup failed; the code is from VMware's installer |
| "VMware Workstation installed (build {0})." | done |
| "VMware Workstation is already installed (build {0})." | same or newer build already there |
| "VMware Workstation removed." / "VMware Workstation is not installed." | Remove: done / nothing to do |
| "Unknown action '{0}'." | only possible by hand |

## Exit codes

What uwh gives back when it ends – useful for scripts that call uwh:

| Code | Meaning |
|---|---|
| 0 | Everything worked, or there was nothing to do; also after "Cancelled.", after quitting the menu, and after `-Version`, `-List` and `-Doctor` with winget. |
| 1 | At least one step failed; or an unexpected error; or `-Doctor` without winget. |
| 2 | Wrong use: unknown language, invalid or unknown run ID, a problem with the profile, nothing to run, administrator rights refused. |

When a second window with administrator rights did the run, uwh ends with that window's code. After a self-update,
with the code of the restarted uwh.

An unexpected error shows its message after FAIL. The technical details go to the log as `TRAP` – if the run already
has a log.

## Known limits

- In Update mode, a failed update looks like "Already up to date" (see above).
- The log of a run starts with the plan; problems with the update or own repos before that are only on the screen.
- An interrupted run can be continued for 30 days.
- Questions are only useful for scripts; answers are not passed to winget.
- The installer and the self-update download the whole project (about 20 MB, including ulh for Linux) and also copy
  ulh's files.
