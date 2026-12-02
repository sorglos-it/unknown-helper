# VMware Workstation Pro installieren oder entfernen. Braucht Administratorrechte.
# Broadcom gibt den Installer nur nach Anmeldung heraus (kein winget-Paket, keine
# feste Adresse) - installiert wird, was der Nutzer selbst nach Downloads geladen hat.
# Die Sprache gibt uwh in UWH_LANG mit - ohne uwh gilt die von Windows.

[CmdletBinding()]
param([Parameter(Mandatory)][string]$Action)

$ErrorActionPreference = 'Stop'

$texte = @{
    de = @{
        fertig    = 'VMware Workstation installiert (Build {0}).'
        vorhanden = 'VMware Workstation ist schon installiert (Build {0}).'
        kein      = 'Kein VMware-Installer in Downloads gefunden.'
        signatur  = 'Installer ohne gültige VMware-Signatur - nicht gestartet.'
        code      = 'Das VMware-Setup endete mit Code {0}.'
        entfernt  = 'VMware Workstation entfernt.'
        fehlt     = 'VMware Workstation ist nicht installiert.'
        aktion    = "Unbekannte Aktion '{0}'."
    }
    en = @{
        fertig    = 'VMware Workstation installed (build {0}).'
        vorhanden = 'VMware Workstation is already installed (build {0}).'
        kein      = 'No VMware installer found in Downloads.'
        signatur  = 'Installer lacks a valid VMware signature - not started.'
        code      = 'VMware setup ended with code {0}.'
        entfernt  = 'VMware Workstation removed.'
        fehlt     = 'VMware Workstation is not installed.'
        aktion    = "Unknown action '{0}'."
    }
    fr = @{
        fertig    = 'VMware Workstation installé (build {0}).'
        vorhanden = 'VMware Workstation est déjà installé (build {0}).'
        kein      = 'Aucun installeur VMware dans Téléchargements.'
        signatur  = 'Installeur sans signature VMware valide - non lancé.'
        code      = "L'installation de VMware s'est terminée avec le code {0}."
        entfernt  = 'VMware Workstation désinstallé.'
        fehlt     = "VMware Workstation n'est pas installé."
        aktion    = "Action inconnue '{0}'."
    }
    it = @{
        fertig    = 'VMware Workstation installato (build {0}).'
        vorhanden = 'VMware Workstation è già installato (build {0}).'
        kein      = 'Nessun installer VMware nella cartella Download.'
        signatur  = 'Installer senza firma VMware valida - non avviato.'
        code      = "L'installazione di VMware è terminata con codice {0}."
        entfernt  = 'VMware Workstation disinstallato.'
        fehlt     = 'VMware Workstation non è installato.'
        aktion    = "Azione sconosciuta '{0}'."
    }
    es = @{
        fertig    = 'VMware Workstation instalado (compilación {0}).'
        vorhanden = 'VMware Workstation ya está instalado (compilación {0}).'
        kein      = 'No se encontró el instalador de VMware en Descargas.'
        signatur  = 'Instalador sin firma válida de VMware: no se ejecutó.'
        code      = 'La instalación de VMware terminó con el código {0}.'
        entfernt  = 'VMware Workstation desinstalado.'
        fehlt     = 'VMware Workstation no está instalado.'
        aktion    = "Acción desconocida '{0}'."
    }
}

$sprache = [string]$env:UWH_LANG
if (-not $texte.ContainsKey($sprache)) { $sprache = [Globalization.CultureInfo]::CurrentUICulture.TwoLetterISOLanguageName }
if (-not $texte.ContainsKey($sprache)) { $sprache = 'en' }
$t = $texte[$sprache]

# uwh zeigt bei einem Fehler nur die erste Zeile. Write-Error stellt den langen
# Skriptpfad davor und bricht dann um - deshalb die Meldung pur auf stderr.
function Stop-Fehler([string]$Text) {
    [Console]::Error.WriteLine($Text)
    exit 1
}

# Ab 26H1 ist VMware 64-Bit, aeltere Fassungen stehen unter WOW6432Node. Es zaehlt
# nur ein Schluessel mit echter Produkt-GUID - die landet auf der Befehlszeile.
function Get-Vmware {
    foreach ($pfad in 'HKLM:\SOFTWARE\VMware, Inc.\VMware Workstation',
                      'HKLM:\SOFTWARE\WOW6432Node\VMware, Inc.\VMware Workstation') {
        $k = Get-ItemProperty -LiteralPath $pfad -ErrorAction SilentlyContinue
        if ($k -and [string]$k.ProductCode -match '^\{[0-9A-Fa-f-]{36}\}$') { return $k }
    }
    return $null
}

# ProductVersion lautet z. B. 26.0.1.25688693 - verglichen wird nur der Build.
function Get-Build($Vmware) {
    if ($Vmware -and [string]$Vmware.ProductVersion -match '\.(\d{1,18})$') { return [long]$Matches[1] }
    return [long]0
}

# Der Download-Ordner kann verlegt sein - Windows weiss, wo er liegt.
function Get-Downloads {
    try { $pfad = (New-Object -ComObject Shell.Application).NameSpace('shell:Downloads').Self.Path } catch { $pfad = $null }
    if (-not $pfad) { $pfad = Join-Path $env:USERPROFILE 'Downloads' }
    return $pfad
}

# VMware-workstation-full-17.6.3-24583834.exe, VMware-Workstation-Full-26H1-25388281.exe:
# die Zahl am Ende ist der Build. Liegen mehrere da, gilt der hoechste.
function Find-Setup {
    Get-ChildItem -LiteralPath (Get-Downloads) -Filter 'VMware-Workstation-*.exe' -File -ErrorAction SilentlyContinue |
        Where-Object { $_.Name -match '-\d{1,18}\.exe$' } |
        Sort-Object { [long]($_.Name -replace '^.*-(\d+)\.exe$', '$1') } -Descending |
        Select-Object -First 1
}

# Ohne Shell gestartet: keine Rueckfrage von Windows wegen der Herkunft aus dem Internet.
function Invoke-Setup([string]$Datei, [string]$Argumente) {
    $info = New-Object System.Diagnostics.ProcessStartInfo $Datei, $Argumente
    $info.UseShellExecute = $false
    $p = [System.Diagnostics.Process]::Start($info)
    $p.WaitForExit()
    return $p.ExitCode
}

function Invoke-Install {
    $da = Get-Vmware
    $hat = Get-Build $da
    $setup = Find-Setup
    if (-not $setup) {
        if ($da) { Write-Host ('  ' + ($t.vorhanden -f $hat)); exit 0 }
        Stop-Fehler $t.kein
    }

    $build = [long]($setup.Name -replace '^.*-(\d+)\.exe$', '$1')
    if ($da -and $hat -ge $build) { Write-Host ('  ' + ($t.vorhanden -f $hat)); exit 0 }

    # Die Datei kommt aus dem Download-Ordner und laeuft mit Administratorrechten.
    # Format($true) stellt jedes Namensteil auf eine eigene Zeile - so zaehlt nur
    # die echte Organisation (O=), kein "O=VMware" im Text eines anderen Teils.
    $signatur = Get-AuthenticodeSignature -LiteralPath $setup.FullName
    if ($signatur.Status -ne 'Valid' -or
        $signatur.SignerCertificate.SubjectName.Format($true) -notmatch '(?m)^O="?(VMware|Broadcom)\b') {
        Stop-Fehler $t.signatur
    }

    # REBOOT=ReallySuppress: nie selbst neu starten - den Neustart plant uwh nach Code 3010.
    $code = Invoke-Setup $setup.FullName '/s /v"/qn EULAS_AGREED=1 AUTOSOFTWAREUPDATE=0 DATACOLLECTION=0 REBOOT=ReallySuppress"'
    # Manche Setup-Codes melden Erfolg ungewohnt - es zaehlt, was danach installiert ist.
    if ($code -notin 0, 1641, 3010 -and (Get-Build (Get-Vmware)) -lt $build) { Stop-Fehler ($t.code -f $code) }
    Write-Host ('  ' + ($t.fertig -f $build))
    if ($code -in 1641, 3010) { exit 3010 }
    exit 0
}

function Invoke-Uninstall {
    $da = Get-Vmware
    if (-not $da) { Write-Host ('  ' + $t.fehlt); exit 0 }

    $msiexec = Join-Path $env:SystemRoot 'System32\msiexec.exe'
    $code = Invoke-Setup $msiexec ('/x {0} /qn REBOOT=ReallySuppress' -f $da.ProductCode)
    if ($code -notin 0, 1641, 3010) { Stop-Fehler ($t.code -f $code) }
    Write-Host ('  ' + $t.entfernt)
    if ($code -in 1641, 3010) { exit 3010 }
    exit 0
}

try {
    switch ($Action) {
        'install'   { Invoke-Install }
        'uninstall' { Invoke-Uninstall }
        default     { Stop-Fehler ($t.aktion -f $Action) }
    }
} catch {
    Stop-Fehler $_.Exception.Message
}
