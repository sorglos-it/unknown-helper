# WindowGrid: Fenster mit der Maus in einem Raster anordnen (windowgrid.net).
# Braucht Administratorrechte. Die Sprache gibt uwh in UWH_LANG mit - ohne uwh gilt die von Windows.
#
# Es gibt kein winget-Paket und keinen Installer, nur eine portable EXE im ZIP
# (letzte Fassung 1.3.1.1 vom Mai 2016). Das Skript legt sie nach Program Files,
# setzt eine Startmenue-Verknuepfung und auf Wunsch den Autostart.
#
# Den eingebauten Installer der EXE (/install) absichtlich NICHT benutzen: er gibt
# der Gruppe Benutzer Vollzugriff auf alle Dateien im Programmordner. Dann koennte
# jeder die EXE tauschen, die bei Administratoren mit vollen Rechten startet.

[CmdletBinding()]
param([Parameter(Mandatory)][string]$Action)

$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'

# windowgrid.net liefert nur ueber http. Bitbucket ist die Ablage des Herstellers; der
# Commit legt die Fassung fest, die Datei ist byte-gleich mit der auf windowgrid.net.
$quelle = 'https://bitbucket.org/joshua_wilding/windowgrid-binaries/raw/742eab7e5bc3591aace7d4a62e1c3b8d5aab92b7/1.3.1.1/WindowGrid_1.3.1.1.zip'
$zipSumme = 'EF7558B2869A1F74B81E19F1F84C715D95ABCA819920E6882D467323506EA25F'
$exeSumme = '19381FF3F1AE2208B1042D7FA3BFCD9052D38E55D2F8D4BC82AD870E58D141DB'

$ordner = Join-Path $env:ProgramFiles 'WindowGrid'
$exe = Join-Path $ordner 'WindowGrid.exe'
$verknuepfung = Join-Path ([Environment]::GetFolderPath('CommonPrograms')) 'WindowGrid.lnk'
# Name wie beim Hersteller: so raeumt die Deinstallation auch dessen Autostart-Aufgabe ab.
$aufgabe = 'WindowGrid'

$texte = @{
    de = @{
        vorhanden = 'WindowGrid 1.3.1.1 ist schon installiert.'
        laden = 'Lade WindowGrid 1.3.1.1 herunter...'
        ladefehler = 'Download fehlgeschlagen: {0}'
        pruefsumme = 'Die Prüfsumme des Downloads stimmt nicht. Abgebrochen.'
        installiert = 'Installiert nach: {0}'
        autostartAn = 'Startet mit Windows (in Administratorkonten).'
        autostartAus = 'Startet nicht mit Windows.'
        hinweis = 'Beim ersten Start die Frage nach dem Setup mit Nein beantworten.'
        entfernt = 'WindowGrid entfernt.'
        belegt = 'Dateien sind noch in Gebrauch. Windows neu starten und erneut deinstallieren.'
        aktion = "Unbekannte Aktion '{0}'."
    }
    en = @{
        vorhanden = 'WindowGrid 1.3.1.1 is already installed.'
        laden = 'Downloading WindowGrid 1.3.1.1...'
        ladefehler = 'Download failed: {0}'
        pruefsumme = 'The download checksum does not match. Aborted.'
        installiert = 'Installed to: {0}'
        autostartAn = 'Starts with Windows (in administrator accounts).'
        autostartAus = 'Does not start with Windows.'
        hinweis = 'At first start, answer the setup question with No.'
        entfernt = 'WindowGrid removed.'
        belegt = 'Files are still in use. Restart Windows and uninstall again.'
        aktion = "Unknown action '{0}'."
    }
    fr = @{
        vorhanden = 'WindowGrid 1.3.1.1 est déjà installé.'
        laden = 'Téléchargement de WindowGrid 1.3.1.1...'
        ladefehler = 'Échec du téléchargement : {0}'
        pruefsumme = 'La somme de contrôle du téléchargement ne correspond pas. Abandon.'
        installiert = 'Installé dans : {0}'
        autostartAn = 'Démarre avec Windows (comptes administrateur).'
        autostartAus = 'Ne démarre pas avec Windows.'
        hinweis = "Au premier démarrage, répondez Non à la question d'installation."
        entfernt = 'WindowGrid supprimé.'
        belegt = 'Des fichiers sont encore utilisés. Redémarrez Windows et désinstallez à nouveau.'
        aktion = "Action inconnue '{0}'."
    }
    it = @{
        vorhanden = 'WindowGrid 1.3.1.1 è già installato.'
        laden = 'Download di WindowGrid 1.3.1.1...'
        ladefehler = 'Download non riuscito: {0}'
        pruefsumme = 'Il checksum del download non corrisponde. Interrotto.'
        installiert = 'Installato in: {0}'
        autostartAn = 'Si avvia con Windows (account amministratore).'
        autostartAus = 'Non si avvia con Windows.'
        hinweis = "Al primo avvio rispondere No alla domanda sull'installazione."
        entfernt = 'WindowGrid rimosso.'
        belegt = 'Alcuni file sono ancora in uso. Riavviare Windows e disinstallare di nuovo.'
        aktion = "Azione sconosciuta '{0}'."
    }
    es = @{
        vorhanden = 'WindowGrid 1.3.1.1 ya está instalado.'
        laden = 'Descargando WindowGrid 1.3.1.1...'
        ladefehler = 'Error en la descarga: {0}'
        pruefsumme = 'La suma de comprobación de la descarga no coincide. Cancelado.'
        installiert = 'Instalado en: {0}'
        autostartAn = 'Se inicia con Windows (cuentas de administrador).'
        autostartAus = 'No se inicia con Windows.'
        hinweis = 'En el primer inicio, responda No a la pregunta de instalación.'
        entfernt = 'WindowGrid eliminado.'
        belegt = 'Hay archivos en uso. Reinicie Windows y vuelva a desinstalar.'
        aktion = "Acción desconocida '{0}'."
    }
}

$sprache = [string]$env:UWH_LANG
if (-not $texte.ContainsKey($sprache)) { $sprache = [Globalization.CultureInfo]::CurrentUICulture.TwoLetterISOLanguageName }
if (-not $texte.ContainsKey($sprache)) { $sprache = 'en' }
$t = $texte[$sprache]

# uwh zeigt bei einem Fehler nur die erste Zeile. Write-Error stellt den Skriptpfad
# davor und bricht bei langem Pfad um - deshalb die Meldung pur auf stderr.
function Stop-Fehler([string]$Text) {
    [Console]::Error.WriteLine($Text)
    exit 1
}

# Antworten kommen von uwh als ja/nein - von Hand gestartet geht auch yes, 1 usw.
function Test-Ja {
    param([string]$Wert)
    return ($Wert -match '^(ja|j|yes|y|true|1)$')
}

# Overlay und Hook-Prozesse haengen an einem Job-Objekt von WindowGrid.exe - sie enden mit ihm.
function Stop-WindowGrid {
    $muster = [Management.Automation.WildcardPattern]::Escape($ordner) + '\*'
    $laufend = @(Get-Process -Name 'WindowGrid', 'WindowGridOverlay' -ErrorAction SilentlyContinue |
                 Where-Object { $_.Path -like $muster })
    if ($laufend.Count -eq 0) { return }
    $laufend | Stop-Process -Force -ErrorAction SilentlyContinue
    $laufend | Wait-Process -Timeout 10 -ErrorAction SilentlyContinue
}

# Nur die Aufgabe, die auf diese EXE zeigt - eine portable Kopie anderswo bleibt unberuehrt.
function Remove-Autostart {
    $a = Get-ScheduledTask -TaskName $aufgabe -TaskPath '\' -ErrorAction SilentlyContinue
    if ($a -and @($a.Actions | Where-Object { ([string]$_.Execute).Trim('"') -eq $exe }).Count -gt 0) {
        Unregister-ScheduledTask -TaskName $aufgabe -TaskPath '\' -Confirm:$false
    }
}

function Invoke-Install {
    if ((Test-Path -LiteralPath $exe) -and ((Get-FileHash -LiteralPath $exe -Algorithm SHA256).Hash -eq $exeSumme)) {
        Write-Host ('  ' + $t.vorhanden)
    } else {
        Write-Host ('  ' + $t.laden)
        # Eigener, leerer Ordner; entpackt wird erst nach der Pruefsumme.
        $tmp = Join-Path $env:TEMP ('uwh-windowgrid-' + [guid]::NewGuid().ToString('N'))
        New-Item -ItemType Directory -Path $tmp | Out-Null
        try {
            $zip = Join-Path $tmp 'WindowGrid.zip'
            [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12
            for ($versuch = 1; ; $versuch++) {
                try {
                    Invoke-WebRequest -Uri $quelle -OutFile $zip -UseBasicParsing -TimeoutSec 60
                    break
                } catch {
                    if ($versuch -ge 3) { Stop-Fehler ($t.ladefehler -f $_.Exception.Message) }
                    Start-Sleep -Seconds 3
                }
            }
            if ((Get-FileHash -LiteralPath $zip -Algorithm SHA256).Hash -ne $zipSumme) { Stop-Fehler $t.pruefsumme }

            Expand-Archive -LiteralPath $zip -DestinationPath (Join-Path $tmp 'inhalt')
            Stop-WindowGrid
            New-Item -ItemType Directory -Path $ordner -Force | Out-Null
            Copy-Item -LiteralPath (Join-Path $tmp 'inhalt\WindowGrid.exe') -Destination $exe -Force
        } finally {
            Remove-Item -LiteralPath $tmp -Recurse -Force -ErrorAction SilentlyContinue
        }
        Write-Host ('  ' + ($t.installiert -f $ordner))
    }

    $lnk = (New-Object -ComObject WScript.Shell).CreateShortcut($verknuepfung)
    $lnk.TargetPath = $exe
    $lnk.Save()

    if (Test-Ja $env:AUTOSTART) {
        # Die EXE verlangt bei Administratoren volle Rechte. Aus Run-Schluessel und Autostart-Ordner
        # blockt Windows solche Programme beim Anmelden - eine Aufgabe mit hoechsten Rechten nicht.
        $admins = ([Security.Principal.SecurityIdentifier]'S-1-5-32-544').Translate([Security.Principal.NTAccount]).Value
        Register-ScheduledTask -TaskName $aufgabe -TaskPath '\' -Force `
            -Action (New-ScheduledTaskAction -Execute $exe) `
            -Trigger (New-ScheduledTaskTrigger -AtLogOn) `
            -Principal (New-ScheduledTaskPrincipal -GroupId $admins -RunLevel Highest) `
            -Settings (New-ScheduledTaskSettingsSet -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries -ExecutionTimeLimit ([TimeSpan]::Zero)) |
            Out-Null
        Write-Host ('  ' + $t.autostartAn)
    } else {
        Remove-Autostart
        Write-Host ('  ' + $t.autostartAus)
    }

    # Ohne Einstellungsdatei fragt WindowGrid beim Start nach seinem eigenen Setup (siehe Kopf).
    if (-not (Test-Path -LiteralPath (Join-Path $ordner 'WindowGrid.settings'))) { Write-Host ('  ' + $t.hinweis) }
}

function Invoke-Uninstall {
    Stop-WindowGrid
    Remove-Autostart
    Remove-Item -LiteralPath $verknuepfung -Force -ErrorAction SilentlyContinue

    # Die Hook-DLLs gibt Windows erst frei, wenn die anderen Programme ihre naechste Nachricht verarbeiten.
    for ($versuch = 1; Test-Path -LiteralPath $ordner; $versuch++) {
        if ($versuch -gt 10) { Stop-Fehler $t.belegt }
        try { Remove-Item -LiteralPath $ordner -Recurse -Force } catch { Start-Sleep -Seconds 1 }
    }
    Write-Host ('  ' + $t.entfernt)
}

switch ($Action) {
    'install'   { Invoke-Install }
    'uninstall' { Invoke-Uninstall }
    default     { Stop-Fehler ($t.aktion -f $Action) }
}

exit 0
