# uwh - Provider: der jeweilige Installationsweg
#
# Jeder Provider liefert ein Ergebnis mit Status, Meldung und Neustart-Bedarf.
# Status: ok | nichts | fehler

Set-StrictMode -Version 2.0

function New-UwhResult {
    param([string]$Status, [string]$Message, [switch]$Reboot)
    [pscustomobject]@{ Status = $Status; Message = $Message; Reboot = [bool]$Reboot }
}

function Invoke-UwhProvider {
    param([Parameter(Mandatory)]$Entry, [Parameter(Mandatory)][string]$Action, [hashtable]$Answers = @{})

    switch ($Entry.Provider) {
        'winget'     { return Invoke-UwhWinget     $Entry $Action }
        'msstore'    { return Invoke-UwhWinget     $Entry $Action -Source 'msstore' }
        'feature'    { return Invoke-UwhFeature    $Entry $Action }
        'capability' { return Invoke-UwhCapability $Entry $Action }
        'url'        { return Invoke-UwhUrl        $Entry $Action }
        'psmodule'   { return Invoke-UwhPsModule   $Entry $Action }
        'script'     { return Invoke-UwhScript     $Entry $Action $Answers }
    }
    return New-UwhResult 'fehler' (T 'catalog.badprovider' $Entry.Provider)
}

# ------------------------------------------------------------------
# Hilfsmittel: externes Programm ausfuehren
# ------------------------------------------------------------------


function Show-UwhFailure {
    param([string]$Output)
    if (-not $Output) { return }
    $lines = @($Output -split "`r?`n" | Where-Object { $_.Trim() }) | Select-Object -Last 8
    foreach ($l in $lines) { Write-Host "        $l" -ForegroundColor DarkGray }
}

# ------------------------------------------------------------------
# winget
# ------------------------------------------------------------------

$script:UwhWingetPath = $null

function Get-UwhWinget {
    if ($script:UwhWingetPath) { return $script:UwhWingetPath }

    $cmd = Get-Command winget.exe -ErrorAction SilentlyContinue
    if ($cmd) { $script:UwhWingetPath = $cmd.Source; return $script:UwhWingetPath }

    # In erhoehten Sitzungen liegt winget nicht immer im Suchpfad.
    try {
        $pattern = Join-Path $env:ProgramFiles 'WindowsApps\Microsoft.DesktopAppInstaller_*_*__8wekyb3d8bbwe\winget.exe'
        $found = Get-ChildItem -Path $pattern -ErrorAction SilentlyContinue |
                 Sort-Object LastWriteTime -Descending | Select-Object -First 1
        if ($found) { $script:UwhWingetPath = $found.FullName; return $script:UwhWingetPath }
    } catch { }

    return $null
}

function Test-UwhWinget { $null -ne (Get-UwhWinget) }

# Neustart-Codes von Windows-Installationsprogrammen. Alles andere wird
# NICHT geraten: winget-Codes aendern sich zwischen Versionen und bedeuten je
# nach Befehl etwas anderes. Deshalb fragen wir hinterher den echten Zustand ab.
$script:UwhRebootCodes = @(3010, 1641)

# Ist das Paket laut winget installiert?
function Test-UwhWingetPresent {
    param([string]$Id, [string]$Source = 'winget')
    $exe = Get-UwhWinget
    if (-not $exe) { return $false }
    $r = Invoke-UwhExe $exe @('list', '--id', $Id, '--exact', '--source', $Source,
                              '--accept-source-agreements', '--disable-interactivity')
    return ($r.Code -eq 0)
}

function Invoke-UwhWinget {
    param($Entry, [string]$Action, [string]$Source = 'winget')

    $exe = Get-UwhWinget
    if (-not $exe) {
        return New-UwhResult 'fehler' (T 'result.nowinget')
    }

    # Installiert wird die Fassung der eingestellten Sprache. Aktualisiert und
    # entfernt wird die, die wirklich da ist - auch wenn sie in einer anderen
    # Sprache installiert wurde.
    $id = $Entry.Id
    if ($Action -ne 'install') {
        $da = Get-UwhInstalledVariant $Entry
        if ($da) { $id = $da }
    }

    # Pakete aus 'with' (IrfanView-Plugins) kommen nach dem Hauptpaket und gehen vor ihm.
    $ids = @($id)
    if ($Entry.PSObject.Properties['With']) { $ids += @($Entry.With) }
    if ($Action -eq 'uninstall') { [array]::Reverse($ids) }

    $teile = New-Object System.Collections.Generic.List[object]
    foreach ($i in $ids) {
        # Die IrfanView-Plugins stehen nicht in "Programme und Features" - 'winget
        # upgrade' faende sie nie. 'install' bringt sie wie alles andere auf den neuesten Stand.
        $aktion = if ($Action -eq 'update' -and $i -ne $id) { 'install' } else { $Action }
        $r = Invoke-UwhWingetPaket $exe $i $Entry.Scope $aktion $Source
        if ($r.Status -eq 'fehler' -and $i -ne $id) {
            $r = New-UwhResult 'fehler' ('{0}: {1}' -f $i, $r.Message)
        } elseif ($r.Status -eq 'fehler' -and $Action -ne 'uninstall') {
            return $r   # ohne Hauptpaket haben die mitgelieferten nichts zu suchen
        }
        $teile.Add($r)
    }

    $neustart = @($teile | Where-Object { $_.Reboot }).Count -gt 0
    $fehler = @($teile | Where-Object { $_.Status -eq 'fehler' })
    if ($fehler.Count -gt 0) { return New-UwhResult 'fehler' $fehler[0].Message -Reboot:$neustart }
    if ($neustart) { return New-UwhResult 'ok' (T 'result.reboot') -Reboot }
    if (@($teile | Where-Object { $_.Status -eq 'ok' }).Count -gt 0) { return New-UwhResult 'ok' '' }
    return $teile[0]
}

# Ein einzelnes winget-Paket installieren, aktualisieren oder entfernen.
function Invoke-UwhWingetPaket {
    param([string]$Exe, [string]$Id, [string]$Scope, [string]$Action, [string]$Source)

    $common = @(
        '--id', $id, '--exact',
        '--source', $Source,
        '--accept-source-agreements',
        '--disable-interactivity',
        '--silent'
    )

    switch ($Action) {
        'install' {
            $cmd = @('install') + $common + @('--accept-package-agreements')
            if ($Scope -eq 'machine') { $cmd += @('--scope', 'machine') }
            $r = Invoke-UwhExe $exe $cmd

            # Manche Pakete gibt es nur fuer den angemeldeten Benutzer.
            # Deshalb bei jedem Fehlschlag einmal ohne Bereichsangabe nachfassen.
            if ($r.Code -ne 0 -and $Scope -eq 'machine') {
                Write-UwhLog 'INFO' "${id}: zweiter Versuch ohne --scope machine."
                $zweiter = Invoke-UwhExe $exe (@('install') + $common + @('--accept-package-agreements'))
                if ($zweiter.Code -eq 0 -or $zweiter.Code -in $script:UwhRebootCodes) { $r = $zweiter }
            }

            if ($r.Code -eq 0) { return New-UwhResult 'ok' '' }
            if ($r.Code -in $script:UwhRebootCodes) { return New-UwhResult 'ok' (T 'result.reboot') -Reboot }
            if (Test-UwhWingetPresent $id $Source) { return New-UwhResult 'nichts' (T 'result.installed') }
            return New-UwhResult 'fehler' (Get-UwhWingetFehler $r)
        }

        'update' {
            $r = Invoke-UwhExe $exe (@('upgrade') + $common + @('--accept-package-agreements'))

            if ($r.Code -eq 0) { return New-UwhResult 'ok' '' }
            if ($r.Code -in $script:UwhRebootCodes) { return New-UwhResult 'ok' (T 'result.reboot') -Reboot }
            # Steht es noch da, war schlicht nichts zu tun. Ist es gar nicht
            # installiert, gibt es auch nichts zu aktualisieren - kein Fehler.
            # Gefragt wird die Bestandsaufnahme vom Start: ein 'winget list' je
            # Paket kostete beim Aktualisieren von allem eine Sekunde pro Stueck.
            if ((Get-UwhInstalledIds).ContainsKey($id)) { return New-UwhResult 'nichts' (T 'result.current') }
            return New-UwhResult 'nichts' (T 'result.notinstalled')
        }

        'uninstall' {
            $r = Invoke-UwhExe $exe (@('uninstall') + $common)

            if ($r.Code -eq 0) { return New-UwhResult 'ok' '' }
            if ($r.Code -in $script:UwhRebootCodes) { return New-UwhResult 'ok' (T 'result.reboot') -Reboot }
            if (-not (Test-UwhWingetPresent $id $Source)) { return New-UwhResult 'nichts' (T 'result.notinstalled') }
            return New-UwhResult 'fehler' (Get-UwhWingetFehler $r)
        }
    }

    return New-UwhResult 'fehler' (T 'result.badaction' $Action)
}

# Klartext von winget mitnehmen - eine nackte Zahl hilft niemandem weiter.
function Get-UwhWingetFehler {
    param($Run)
    $zeilen = @($Run.Output -split "`r?`n" | ForEach-Object { $_.Trim() } |
                Where-Object { $_ -and $_ -notmatch '^[-\|/ ]+$' })
    $letzte = if ($zeilen.Count -gt 0) { $zeilen[-1] } else { '' }
    if ($letzte.Length -gt 90) { $letzte = $letzte.Substring(0, 89) + '.' }
    if ($letzte) { return ("{0} (Code {1})" -f $letzte, $Run.Code) }
    return (T 'result.wingetcode' $Run.Code)
}

# Einmalig alle installierten Pakete ermitteln, damit das Menue den Stand zeigt.
$script:UwhInstalledIds = $null

function Get-UwhInstalledIds {
    if ($null -ne $script:UwhInstalledIds) { return $script:UwhInstalledIds }
    $script:UwhInstalledIds = @{}

    $exe = Get-UwhWinget
    if (-not $exe) { return $script:UwhInstalledIds }

    $tmp = Join-Path $env:TEMP ('uwh-export-{0}.json' -f [guid]::NewGuid())
    try {
        $null = Invoke-UwhExe $exe @('export', '-o', $tmp, '--accept-source-agreements', '--disable-interactivity')
        if (Test-Path -LiteralPath $tmp) {
            $data = Get-Content -LiteralPath $tmp -Raw -Encoding UTF8 | ConvertFrom-Json
            foreach ($src in @($data.Sources)) {
                foreach ($pkg in @($src.Packages)) {
                    if ($pkg.PackageIdentifier) { $script:UwhInstalledIds[$pkg.PackageIdentifier] = $true }
                }
            }
        }
    } catch {
        Write-UwhLog 'WARN' "Bestandsaufnahme fehlgeschlagen: $($_.Exception.Message)"
    } finally {
        Remove-Item -LiteralPath $tmp -Force -ErrorAction SilentlyContinue
    }
    return $script:UwhInstalledIds
}

# Alle Paketkennungen eines Eintrags - bei Firefox eine je Sprache.
function Get-UwhEntryIds {
    param($Entry)
    if ($Entry.PSObject.Properties['Ids'] -and @($Entry.Ids).Count -gt 0) { return @($Entry.Ids) }
    return @($Entry.Id)
}

# Welche Fassung eines Eintrags installiert ist. Gibt es nur eine Kennung,
# wird winget gar nicht erst gefragt.
function Get-UwhInstalledVariant {
    param($Entry)
    $ids = @(Get-UwhEntryIds $Entry)
    if ($ids.Count -lt 2) { return $null }
    $da = Get-UwhInstalledIds
    foreach ($i in @($Entry.Id) + $ids) { if ($da.ContainsKey($i)) { return $i } }
    return $null
}

function Test-UwhEntryInstalled {
    param($Entry)

    switch ($Entry.Provider) {
        { $_ -in @('winget', 'msstore') } {
            # In welcher Sprache es installiert wurde, ist egal - da ist da.
            $da = Get-UwhInstalledIds
            foreach ($i in (Get-UwhEntryIds $Entry)) { if ($da.ContainsKey($i)) { return $true } }
            return $false
        }
        'feature' {
            try {
                $f = Get-WindowsOptionalFeature -Online -FeatureName $Entry.Id -ErrorAction Stop
                return ($f.State -eq 'Enabled')
            } catch { return $false }
        }
        'capability' {
            try {
                $c = Get-WindowsCapability -Online -Name $Entry.Id -ErrorAction Stop
                return ($c.State -eq 'Installed')
            } catch { return $false }
        }
        'psmodule' {
            return ($null -ne (Get-Module -ListAvailable -Name $Entry.Id -ErrorAction SilentlyContinue))
        }
    }
    return $false
}

# ------------------------------------------------------------------
# Windows-Funktionen
# ------------------------------------------------------------------

function Invoke-UwhFeature {
    param($Entry, [string]$Action)

    try {
        if ($Action -eq 'install') {
            $state = Get-WindowsOptionalFeature -Online -FeatureName $Entry.Id -ErrorAction Stop
            if ($state.State -eq 'Enabled') { return New-UwhResult 'nichts' (T 'result.active') }
            $r = Enable-WindowsOptionalFeature -Online -FeatureName $Entry.Id -All -NoRestart -ErrorAction Stop
        } elseif ($Action -eq 'uninstall') {
            $state = Get-WindowsOptionalFeature -Online -FeatureName $Entry.Id -ErrorAction Stop
            if ($state.State -ne 'Enabled') { return New-UwhResult 'nichts' (T 'result.inactive') }
            $r = Disable-WindowsOptionalFeature -Online -FeatureName $Entry.Id -NoRestart -ErrorAction Stop
        } else {
            return New-UwhResult 'fehler' (T 'result.badaction' $Action)
        }

        if ($r.RestartNeeded) { return New-UwhResult 'ok' (T 'result.reboot') -Reboot }
        return New-UwhResult 'ok' ''
    } catch {
        return New-UwhResult 'fehler' $_.Exception.Message
    }
}

function Invoke-UwhCapability {
    param($Entry, [string]$Action)

    try {
        $state = Get-WindowsCapability -Online -Name $Entry.Id -ErrorAction Stop
        if ($Action -eq 'install') {
            if ($state.State -eq 'Installed') { return New-UwhResult 'nichts' (T 'result.present') }
            $r = Add-WindowsCapability -Online -Name $Entry.Id -ErrorAction Stop
        } elseif ($Action -eq 'uninstall') {
            if ($state.State -ne 'Installed') { return New-UwhResult 'nichts' (T 'result.absent') }
            $r = Remove-WindowsCapability -Online -Name $Entry.Id -ErrorAction Stop
        } else {
            return New-UwhResult 'fehler' (T 'result.badaction' $Action)
        }

        if ($r -and $r.RestartNeeded) { return New-UwhResult 'ok' (T 'result.reboot') -Reboot }
        return New-UwhResult 'ok' ''
    } catch {
        return New-UwhResult 'fehler' $_.Exception.Message
    }
}

# ------------------------------------------------------------------
# Direkter Download
# ------------------------------------------------------------------

function Invoke-UwhUrl {
    param($Entry, [string]$Action)

    if ($Action -ne 'install') { return New-UwhResult 'fehler' (T 'result.badaction' $Action) }
    if (-not (Test-UwhHttpsUrl $Entry.Url)) { return New-UwhResult 'fehler' (T 'result.badurl') }
    if (-not (Test-UwhSha256 $Entry.Sha256)) { return New-UwhResult 'fehler' (T 'catalog.nosha') }

    Initialize-UwhTls
    $ext = [IO.Path]::GetExtension(([uri]$Entry.Url).AbsolutePath)
    if ($ext -notin @('.exe', '.msi')) { $ext = '.exe' }
    $target = Join-Path $env:TEMP ('uwh-{0}{1}' -f [guid]::NewGuid(), $ext)

    try {
        Invoke-WebRequest -Uri $Entry.Url -OutFile $target -UseBasicParsing -ErrorAction Stop

        $hash = (Get-FileHash -LiteralPath $target -Algorithm SHA256).Hash
        if ($hash -ne $Entry.Sha256.ToUpperInvariant()) {
            return New-UwhResult 'fehler' (T 'result.checksum')
        }

        $silent = $Entry.SilentArgs
        if (-not $silent) { if ($ext -eq '.msi') { $silent = '/qn /norestart' } else { $silent = '/S' } }

        if ($ext -eq '.msi') {
            $r = Invoke-UwhExe 'msiexec.exe' (@('/i', $target) + ($silent -split ' +' | Where-Object { $_ }))
        } else {
            $r = Invoke-UwhExe $target (@($silent -split ' +' | Where-Object { $_ }))
        }

        if ($r.Code -eq 0) { return New-UwhResult 'ok' '' }
        if ($r.Code -eq 3010 -or $r.Code -eq 1641) { return New-UwhResult 'ok' (T 'result.reboot') -Reboot }
        return New-UwhResult 'fehler' (T 'result.setupcode' $r.Code)
    } catch {
        return New-UwhResult 'fehler' $_.Exception.Message
    } finally {
        Remove-Item -LiteralPath $target -Force -ErrorAction SilentlyContinue
    }
}

# ------------------------------------------------------------------
# PowerShell-Module
# ------------------------------------------------------------------

function Invoke-UwhPsModule {
    param($Entry, [string]$Action)

    Initialize-UwhTls
    # Ohne Administratorrechte (scope: user) geht auch NuGet nur fuer den Benutzer.
    $scope = if ($Entry.Scope -eq 'user') { 'CurrentUser' } else { 'AllUsers' }
    try {
        if (-not (Get-PackageProvider -Name NuGet -ErrorAction SilentlyContinue)) {
            Install-PackageProvider -Name NuGet -Force -Scope $scope -ErrorAction Stop | Out-Null
        }
    } catch {
        return New-UwhResult 'fehler' (T 'result.nuget' $_.Exception.Message)
    }

    try {
        switch ($Action) {
            'install' {
                if (Get-Module -ListAvailable -Name $Entry.Id) { return New-UwhResult 'nichts' (T 'result.present') }
                # Das PowerShellGet, das Windows mitbringt (1.0.0.1), kennt
                # -AcceptLicense noch nicht - dann ginge gar keine Installation.
                $extra = @{}
                if ((Get-Command Install-Module).Parameters.ContainsKey('AcceptLicense')) { $extra['AcceptLicense'] = $true }
                Install-Module -Name $Entry.Id -Scope $scope -Force -AllowClobber -ErrorAction Stop @extra
            }
            'update'    { Update-Module -Name $Entry.Id -Force -ErrorAction Stop }
            'uninstall' { Uninstall-Module -Name $Entry.Id -AllVersions -Force -ErrorAction Stop }
            default     { return New-UwhResult 'fehler' (T 'result.badaction' $Action) }
        }
        return New-UwhResult 'ok' ''
    } catch {
        return New-UwhResult 'fehler' $_.Exception.Message
    }
}

# ------------------------------------------------------------------
# Eigene Skripte
# ------------------------------------------------------------------

function Invoke-UwhScript {
    param($Entry, [string]$Action, [hashtable]$Answers)

    # Eingebaute Skripte liegen neben dem Katalog (assets\), eigene Repos haben
    # ein scripts\ - wie bei ulh wird an beiden Stellen gesucht.
    $path = Join-Path $Entry.BaseDir $Entry.File
    if (-not (Test-Path -LiteralPath $path)) {
        $path = Join-Path (Join-Path $Entry.BaseDir 'scripts') $Entry.File
    }
    if (-not (Test-Path -LiteralPath $path)) {
        return New-UwhResult 'fehler' (T 'result.noscript' $Entry.File)
    }

    # Eigene Skripte laufen in einem eigenen Prozess. Sonst koennte ein fremdes
    # Skript uwh-Funktionen ueberschreiben oder die Sitzung durcheinanderbringen.
    # Antworten werden ueber die Umgebung vererbt, die Sprache in UWH_LANG.
    #
    # Weitergegeben wird nur, wonach der Katalog fuer diese Aktion fragt. Ein
    # Profil kommt womoeglich von fremden Rechnern und koennte sonst beliebige
    # Variablen setzen - PATH etwa, fuer ein Skript mit Administratorrechten.
    $gefragt = @{}
    $aktion = Get-UwhAction $Entry $Action
    if ($aktion) { foreach ($p in $aktion.Prompts) { $gefragt[$p.Variable] = $true } }
    $umgebung = @{}
    foreach ($k in $Answers.Keys) {
        if ($gefragt.ContainsKey([string]$k)) { $umgebung[[string]$k] = [string]$Answers[$k] }
    }
    $umgebung['UWH_LANG'] = Get-UwhLanguage

    $saved = @{}
    try {
        foreach ($k in $umgebung.Keys) {
            $saved[$k] = [Environment]::GetEnvironmentVariable($k, 'Process')
            [Environment]::SetEnvironmentVariable($k, $umgebung[$k], 'Process')
        }

        $r = Invoke-UwhExe (Get-UwhPowerShellExe) @(
            '-NoProfile', '-ExecutionPolicy', 'Bypass',
            '-File', (Resolve-UwhUncPath $path),
            '-Action', $Action
        )

        if ($r.Code -eq 0 -or $r.Code -eq 3010) {
            # Gelungen: zeigen, was das Skript gesagt hat.
            Show-UwhSkriptAusgabe $r.Output
            if ($r.Code -eq 3010) { return New-UwhResult 'ok' (T 'result.reboot') -Reboot }
            return New-UwhResult 'ok' ''
        }

        # Schiefgegangen: nur die eine Zeile, die zaehlt. Die Fehlerlawine
        # von PowerShell steht im Protokoll, nicht auf dem Bildschirm.
        return New-UwhResult 'fehler' (Get-UwhSkriptFehler $r)
    } catch {
        return New-UwhResult 'fehler' $_.Exception.Message
    } finally {
        foreach ($k in $saved.Keys) {
            [Environment]::SetEnvironmentVariable($k, $saved[$k], 'Process')
        }
    }
}

function Show-UwhSkriptAusgabe {
    param([string]$Output)
    if (-not $Output) { return }
    foreach ($z in ($Output -split "`r?`n")) {
        $t = $z.TrimEnd()
        if ($t) { Write-Host $t -ForegroundColor DarkGray }
    }
}

# Aus der Fehlerlawine von PowerShell die eine verstaendliche Zeile holen.
function Get-UwhSkriptFehler {
    param($Run)

    $zeilen = @($Run.Output -split "`r?`n" | ForEach-Object { $_.Trim() } | Where-Object {
        $_ -and
        $_ -notmatch '^(At |In |\+|~)' -and
        $_ -notmatch '^(CategoryInfo|FullyQualifiedErrorId)'
    })
    if ($zeilen.Count -eq 0) { return (T 'result.scriptcode' $Run.Code) }

    # 'powershell.exe : C:\pfad\zum\skript.ps1 : Die eigentliche Meldung'
    $text = $zeilen[0]
    $text = $text -replace '^powershell\.exe\s*:\s*', ''
    $text = $text -replace '^.*\.ps1\s*:\s*', ''
    $text = $text.Trim()
    if (-not $text) { return (T 'result.scriptcode' $Run.Code) }
    if ($text.Length -gt 90) { $text = $text.Substring(0, 89) + '.' }

    return ("{0} (Code {1})" -f $text, $Run.Code)
}
