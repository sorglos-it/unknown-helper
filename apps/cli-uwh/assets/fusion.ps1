# Autodesk Fusion fuer den angemeldeten Benutzer - wie der Download von autodesk.com.
# Bewusst ohne --globalinstall (das nimmt winget): so installiert legt Fusion keinen
# Eintrag unter "Installierte Apps" an, und nichts findet es zum Entfernen wieder.
# Schalter laut Autodesk "Fusion 360 Lab Installation Instructions", Abschnitt 5:
# --quiet = ohne Oberflaeche. Updates holt sich Fusion bei jedem Start selbst.
# Die Sprache gibt uwh in UWH_LANG mit - ohne uwh gilt die von Windows.

[CmdletBinding()]
param([Parameter(Mandatory)][string]$Action)

$ErrorActionPreference = 'Stop'
# Mit Fortschrittsanzeige laedt Invoke-WebRequest in PowerShell 5.1 sehr langsam.
$ProgressPreference = 'SilentlyContinue'

$quelle = 'https://dl.appstreaming.autodesk.com/production/installers/Fusion%20Client%20Downloader.exe'
$appId = '73e72ada57b7480280f7a6f4a289729f'
$eintrag = "HKCU:\Software\Microsoft\Windows\CurrentVersion\Uninstall\$appId"
$signierer = '(^|, )O="?Autodesk, Inc\."?(,|$)'

$texte = @{
    de = @{
        da = 'Autodesk Fusion {0} ist schon installiert. Es aktualisiert sich bei jedem Start selbst.'
        fertig = 'Autodesk Fusion {0} ist installiert.'
        laden = 'Download von Autodesk fehlgeschlagen: {0}'
        signatur = 'Der Downloader ist nicht gültig von Autodesk signiert. Abgebrochen.'
        gescheitert = 'Fusion wurde nicht installiert. Protokoll in %LOCALAPPDATA%\Autodesk'
        nichtda = 'Autodesk Fusion ist nicht installiert.'
        entfernt = 'Autodesk Fusion ist entfernt.'
        bleibt = 'Fusion konnte nicht entfernt werden. Ist es noch geöffnet?'
        keinstreamer = 'Das Deinstallationsprogramm von Fusion (streamer.exe) fehlt.'
        aktion = "Unbekannte Aktion '{0}'."
    }
    en = @{
        da = 'Autodesk Fusion {0} is already installed. It updates itself on every start.'
        fertig = 'Autodesk Fusion {0} is installed.'
        laden = 'Download from Autodesk failed: {0}'
        signatur = 'The downloader is not validly signed by Autodesk. Cancelled.'
        gescheitert = 'Fusion was not installed. Log in %LOCALAPPDATA%\Autodesk'
        nichtda = 'Autodesk Fusion is not installed.'
        entfernt = 'Autodesk Fusion has been removed.'
        bleibt = 'Fusion could not be removed. Is it still open?'
        keinstreamer = "Fusion's uninstaller (streamer.exe) is missing."
        aktion = "Unknown action '{0}'."
    }
    fr = @{
        da = 'Autodesk Fusion {0} est déjà installé. Il se met à jour à chaque démarrage.'
        fertig = 'Autodesk Fusion {0} est installé.'
        laden = 'Échec du téléchargement depuis Autodesk : {0}'
        signatur = "Le programme de téléchargement n'est pas signé valablement par Autodesk. Annulé."
        gescheitert = "Fusion n'a pas été installé. Journal dans %LOCALAPPDATA%\Autodesk"
        nichtda = "Autodesk Fusion n'est pas installé."
        entfernt = 'Autodesk Fusion a été supprimé.'
        bleibt = 'Impossible de supprimer Fusion. Est-il encore ouvert ?'
        keinstreamer = 'Le programme de désinstallation de Fusion (streamer.exe) est introuvable.'
        aktion = "Action inconnue '{0}'."
    }
    it = @{
        da = 'Autodesk Fusion {0} è già installato. Si aggiorna da solo a ogni avvio.'
        fertig = 'Autodesk Fusion {0} è installato.'
        laden = 'Download da Autodesk non riuscito: {0}'
        signatur = 'Il programma di download non ha una firma Autodesk valida. Annullato.'
        gescheitert = 'Fusion non è stato installato. Registro in %LOCALAPPDATA%\Autodesk'
        nichtda = 'Autodesk Fusion non è installato.'
        entfernt = 'Autodesk Fusion è stato rimosso.'
        bleibt = 'Impossibile rimuovere Fusion. È ancora aperto?'
        keinstreamer = 'Il programma di disinstallazione di Fusion (streamer.exe) non è stato trovato.'
        aktion = "Azione sconosciuta '{0}'."
    }
    es = @{
        da = 'Autodesk Fusion {0} ya está instalado. Se actualiza solo en cada inicio.'
        fertig = 'Autodesk Fusion {0} está instalado.'
        laden = 'Error al descargar de Autodesk: {0}'
        signatur = 'El programa de descarga no tiene una firma válida de Autodesk. Cancelado.'
        gescheitert = 'Fusion no se instaló. Registro en %LOCALAPPDATA%\Autodesk'
        nichtda = 'Autodesk Fusion no está instalado.'
        entfernt = 'Autodesk Fusion se ha eliminado.'
        bleibt = 'No se pudo eliminar Fusion. ¿Sigue abierto?'
        keinstreamer = 'Falta el desinstalador de Fusion (streamer.exe).'
        aktion = "Acción desconocida '{0}'."
    }
}

$sprache = [string]$env:UWH_LANG
if (-not $texte.ContainsKey($sprache)) { $sprache = [Globalization.CultureInfo]::CurrentUICulture.TwoLetterISOLanguageName }
if (-not $texte.ContainsKey($sprache)) { $sprache = 'en' }
$t = $texte[$sprache]

function Get-Fassung { [string](Get-ItemProperty -LiteralPath $eintrag).DisplayVersion }

# Fehler per throw: dann zeigt uwh die Meldung ohne vorangestellten Funktionsnamen.
function Invoke-Install {
    if (Test-Path -LiteralPath $eintrag) {
        Write-Host ('  ' + ($t.da -f (Get-Fassung)))
        return
    }

    [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12
    # Eigener, leerer Ordner; der Dateiname bleibt der von Autodesk.
    $ordner = Join-Path $env:TEMP ('uwh-fusion-' + [guid]::NewGuid().ToString('N'))
    $datei = Join-Path $ordner 'Fusion Client Downloader.exe'
    New-Item -ItemType Directory -Path $ordner | Out-Null
    try {
        try {
            Invoke-WebRequest -Uri $quelle -OutFile $datei -UseBasicParsing -TimeoutSec 300
        } catch {
            throw ($t.laden -f $_.Exception.Message)
        }
        # Die Adresse traegt keine Version, eine Pruefsumme veraltet mit jedem Update - daher die Signatur.
        $sig = Get-AuthenticodeSignature -LiteralPath $datei
        if ($sig.Status -ne 'Valid' -or $sig.SignerCertificate.Subject -notmatch $signierer) { throw $t.signatur }

        # -Wait wartet auch auf Kindprozesse; mit --quiet startet Fusion danach nicht von selbst.
        Start-Process -FilePath $datei -ArgumentList '--quiet' -WindowStyle Hidden -Wait
    } finally {
        Remove-Item -LiteralPath $ordner -Recurse -Force -ErrorAction SilentlyContinue
    }

    # Der Downloader meldet auch Fehlschlaege mit 0 - es zaehlt nur der Eintrag.
    if (-not (Test-Path -LiteralPath $eintrag)) { throw $t.gescheitert }
    Write-Host ('  ' + ($t.fertig -f (Get-Fassung)))
}

function Invoke-Uninstall {
    if (-not (Test-Path -LiteralPath $eintrag)) {
        Write-Host ('  ' + $t.nichtda)
        return
    }

    # Wie der Eintrag unter "Installierte Apps" (uninstall.wsf): der neueste streamer.exe.
    # Dazu --quiet - sonst fragt Fusion nach, ob wirklich entfernt werden soll.
    $neuester = Get-ChildItem -LiteralPath (Join-Path $env:LOCALAPPDATA 'Autodesk\webdeploy\meta\streamer') -Directory -ErrorAction SilentlyContinue |
                Where-Object { $_.Name -match '^\d{14}$' } | Sort-Object Name | Select-Object -Last 1
    if (-not $neuester) { throw $t.keinstreamer }
    $streamer = Join-Path $neuester.FullName 'streamer.exe'
    if (-not (Test-Path -LiteralPath $streamer)) { throw $t.keinstreamer }

    Start-Process -FilePath $streamer -ArgumentList '-a', $appId, '-p', 'uninstall', '-s', 'production', '--quiet' -WindowStyle Hidden -Wait
    if (Test-Path -LiteralPath $eintrag) { throw $t.bleibt }
    Write-Host ('  ' + $t.entfernt)
}

switch ($Action) {
    'install'   { Invoke-Install }
    'uninstall' { Invoke-Uninstall }
    default     { throw ($t.aktion -f $Action) }
}

exit 0
