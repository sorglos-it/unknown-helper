# uwh – documentation

uwh (unknown windows helper) est un menu pour Windows. Vous cochez les programmes souhaités, répondez à quelques
questions au début, et uwh installe tout d'un seul coup – même à travers un redémarrage de Windows. La sélection peut
être enregistrée comme profil et rejouée sur le PC suivant.

Cette documentation décrit la version **0.3.0.0**.

## Sommaire

| Fichier | Contenu |
|---|---|
| [installation.md](installation.md) | Prérequis, installation, premier démarrage, mises à jour, suppression |
| [usage.md](usage.md) | Le menu et chaque touche, les questions, l'exécution, les redémarrages, les profils, les options de ligne de commande, les scripts intégrés |
| [settings.md](settings.md) | Chaque réglage : langue, profils, vos propres programmes, vos propres dépôts, écrire des scripts |
| [how-it-works.md](how-it-works.md) | Ce qui se passe à l'intérieur : démarrage, plan, droits d'administrateur, modes d'installation, redémarrage, journaux, sécurité |
| [troubleshooting.md](troubleshooting.md) | Problèmes fréquents, chaque message avec sa cause et sa solution, codes de sortie |
| [development.md](development.md) | Dossiers, tests, construction, numéros de version, publication, décisions et leurs raisons |

## En bref

| | |
|---|---|
| Fonctionne sous | Windows 10 et Windows 11, dans Windows PowerShell 5.1 (fourni avec Windows) |
| Nécessite | winget, le gestionnaire de paquets Windows (application « App Installer »). git uniquement pour vos propres dépôts sur un serveur. |
| Catalogue | 94 entrées dans 16 catégories (version 0.3.0.0) |
| Modes d'installation | winget, Microsoft Store, fonctionnalités Windows, composants Windows facultatifs, téléchargement direct, modules PowerShell, scripts |
| Langues de l'interface | allemand, anglais, français, italien, espagnol |
| Installé dans | `%LOCALAPPDATA%\Programs\uwh` (avec l'installation en une ligne) |
| Licence | MIT, voir [LICENSE](../../../LICENSE) |
| Auteur | Sorglos Thomas Weirich |

## État des tests

- **Contrôles automatiques :** 201 contrôles dans 7 fichiers de test réussissent dans Windows PowerShell 5.1 (version
  0.3.0.0). Ils remplacent winget, les fonctionnalités Windows, les redémarrages et la demande de droits
  d'administrateur par des substituts. Ils vérifient donc ce que uwh décide, pas ce que fait Windows. Détails :
  [development.md](development.md#tests).
- **Contrôle en ligne :** chaque identifiant de paquet du catalogue a été trouvé dans winget et le Microsoft Store
  (version 0.3.0.0).
- **Installation :** l'installation depuis le ZIP de la version dans un dossier vide a été essayée (version 0.3.0.0).
- **Non couvert par les contrôles automatiques :** les vraies installations avec winget, la vraie demande de droits
  d'administrateur, un vrai redémarrage avec reprise automatique, vos propres dépôts via le réseau avec SSH ou un
  jeton.
- **Pas encore essayé :** les 42 programmes ajoutés dans la 0.3.0.0 n'ont pas encore été installés ni supprimés avec
  uwh.

## Termes utilisés dans cette documentation

| Terme | Signification |
|---|---|
| Catalogue | La liste de tout ce que uwh peut installer : la liste de uwh plus vos propres entrées. |
| Entrée | Un programme ou un réglage du catalogue. Chaque entrée a un **identifiant** court, par exemple `7zip`. |
| Profil | Une sélection enregistrée, avec ses réponses. Un fichier dans `apps\cli-uwh\data\profiles\`. |
| Exécution | Un passage par tout ce qui a été sélectionné. |
| Droits d'administrateur | Droits permettant de modifier Windows pour tous les utilisateurs. Windows demande « Voulez-vous autoriser cette application à apporter des modifications à votre appareil ? ». |
| winget | Le gestionnaire de paquets Windows. uwh s'en sert pour installer la plupart des programmes. |
| Dépôt | Un dossier contenant vos propres entrées, souvent récupéré avec git (en anglais *repository*, « repo »). |

## Voir aussi

- [README](README.md) – page d'accueil courte
- [CHANGELOG](../CHANGELOG.md) – ce qui a changé dans chaque version (en allemand)
- [ulh](../../ulh/README.md) – l'équivalent pour Linux
