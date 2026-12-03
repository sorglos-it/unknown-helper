# Installation

## Prérequis

- **Windows 10 ou Windows 11.**
- **Windows PowerShell 5.1.** Il est fourni avec Windows 10 et 11. PowerShell 7 n'est pas nécessaire : uwh démarre
  toujours le Windows PowerShell livré avec Windows.
- **winget**, le gestionnaire de paquets Windows. Il est fourni avec l'application « App Installer ». Windows 11 l'a.
  Sous Windows 10, installez « App Installer » depuis le Microsoft Store s'il manque.
  Pour vérifier, tapez `winget --version` dans PowerShell – ou démarrez uwh avec `-Doctor` (voir [usage.md](usage.md#vérification-du-système--doctor)).
- **Internet** pour l'installation, les mises à jour et la plupart des installations de programmes.
- **Droits d'administrateur** pour la plupart des programmes. Windows les demande une fois par exécution.
- **git** uniquement si vous voulez récupérer vos propres dépôts depuis un serveur (voir
  [settings.md](settings.md#vos-propres-dépôts)). Sans git, tout le reste fonctionne.

## Installer en une ligne (recommandé)

1. Ouvrez **PowerShell** : menu Démarrer, tapez `PowerShell`, appuyez sur Entrée. Les droits d'administrateur ne sont
   pas nécessaires.
2. Collez cette ligne et appuyez sur Entrée :
   ```powershell
   irm https://raw.githubusercontent.com/sorglos-it/unknown-helper/main/tools/uwh/install.ps1 | iex
   ```
3. L'installeur
   - télécharge l'état actuel du projet depuis GitHub sous forme de fichier ZIP (git n'est pas nécessaire),
   - le décompresse dans `%LOCALAPPDATA%\Programs\uwh` – par exemple `C:\Users\Anna\AppData\Local\Programs\uwh`,
   - crée le raccourci **uwh** sur le Bureau,
   - démarre uwh.

Ensuite, un double-clic sur **uwh** sur le Bureau suffit.

L'installeur parle la langue de Windows si c'est l'allemand, l'anglais, le français, l'italien ou l'espagnol, sinon
l'anglais.

Bon à savoir : le fichier ZIP de GitHub contient tout le projet, y compris ulh, l'équivalent pour Linux (environ 20 Mo
au total). uwh n'utilise que le dossier `apps\cli-uwh`.

## Installer depuis le ZIP d'une version

Pour une version précise, ou pour un PC sans accès à Internet pendant l'installation :

1. Téléchargez `uwh-<version>.zip` depuis les [releases](https://github.com/sorglos-it/unknown-helper/releases).
2. Décompressez-le, par exemple dans `C:\Tools`.
3. Double-cliquez sur `apps\cli-uwh\uwh.cmd` dans le dossier décompressé.

Aucun raccourci n'est créé de cette façon. uwh fonctionne depuis ce dossier et se met ensuite à jour lui-même depuis
GitHub comme toute autre installation, dès qu'il a accès à Internet (voir [Mises à jour](#mises-à-jour)).

Avec un raccourci et dans le dossier habituel : lancez l'installeur du ZIP décompressé et donnez-lui le ZIP comme
source. Dans PowerShell, dans le dossier décompressé :

```powershell
powershell -ExecutionPolicy Bypass -File tools\uwh\install.ps1 -Quelle C:\Downloads\uwh-0.3.0.0.zip
```

## Options de l'installeur

Ces options ne fonctionnent que lorsque l'installeur est lancé comme fichier, comme dans l'exemple ci-dessus – pas
avec `irm … | iex`. Les noms sont en allemand : *Ziel* signifie cible, *Quelle* signifie source.

| Option | Effet | Par défaut |
|---|---|---|
| `-Ziel <dossier>` | Installer dans ce dossier. | `%LOCALAPPDATA%\Programs\uwh` |
| `-Quelle <ZIP ou adresse>` | Prendre uwh dans ce fichier ZIP au lieu de GitHub : un fichier local, un chemin réseau comme `\\serveur\partage\uwh.zip`, ou une adresse https. | la branche `main` sur GitHub |
| `-KeineVerknuepfung` | Ne pas créer le raccourci sur le Bureau (« pas de raccourci »). | le raccourci est créé |
| `-KeinStart` | Ne pas démarrer uwh à la fin ; afficher plutôt la commande de démarrage (« pas de démarrage »). | uwh démarre |

Exemple pour installer plusieurs PC depuis un partage réseau, sans raccourci et sans démarrage :

```powershell
powershell -ExecutionPolicy Bypass -File \\serveur\partage\uwh-0.3.0.0\tools\uwh\install.ps1 -Quelle \\serveur\partage\uwh-0.3.0.0.zip -KeineVerknuepfung -KeinStart
```

Le raccourci lance `powershell.exe -NoProfile -ExecutionPolicy Bypass -File "<dossier>\apps\cli-uwh\uwh.ps1"` dans le
dossier `apps\cli-uwh`.

### Réinstaller

Relancer l'installeur sur une installation existante (pour la réparer, par exemple) remplace les fichiers du
programme, mais ne touche jamais à ce qui vous appartient :

- `apps\cli-uwh\data\` – profils, vos propres programmes, clés, journaux
- `apps\cli-uwh\config\repo.yaml` – vos propres dépôts
- `apps\cli-uwh\config\settings.yaml` – la langue choisie

En cas de problème, l'installeur affiche un message en termes simples et, en dessous, les détails techniques. Les
messages sont décrits dans [troubleshooting.md](troubleshooting.md#messages-de-linstalleur).

## Premier démarrage

Au tout premier démarrage, uwh crée vos propres fichiers à partir de modèles. Les fichiers existants ne sont jamais
écrasés. Tous les chemins se trouvent dans `apps\cli-uwh` :

| Fichier | Créé à partir de | À quoi il sert |
|---|---|---|
| `config\repo.yaml` | `config\repo.yaml.example` | vos propres dépôts ([settings.md](settings.md#vos-propres-dépôts)) |
| `config\settings.yaml` | `config\settings.yaml.example` | la langue ([settings.md](settings.md#langue)) |
| `data\eigene\config.yaml` | `templates\eigene.yaml` | vos propres programmes ([settings.md](settings.md#vos-propres-programmes)) |
| `data\profiles\beispiel.yaml` | `templates\beispiel-profil.yaml` | un profil d'exemple – créé seulement si le dossier `data\profiles\` n'existe pas encore. Si vous le supprimez, il ne revient pas. |

Les commentaires de ces fichiers sont en allemand. (« eigene » signifie « propres », « beispiel » signifie
« exemple ».)

Ensuite, uwh cherche les programmes déjà installés et ouvre le menu : [usage.md](usage.md).

## Mises à jour

uwh se tient lui-même à jour. À chaque démarrage, il

1. lit le numéro de version sur GitHub (fichier `apps/cli-uwh/VERSION` de la branche `main`, en attendant 8 secondes
   au plus),
2. le compare au sien. Seulement si celui de GitHub est plus élevé, il affiche « Téléchargement de la nouvelle
   version … », télécharge le projet sous forme de fichier ZIP et le copie sur l'installation – là encore sans toucher
   à `data\`, `config\repo.yaml` et `config\settings.yaml`,
3. affiche « Mis à jour vers la version … » et redémarre avec les mêmes options.

Sans Internet, ou si GitHub est injoignable, uwh démarre simplement avec la version qu'il a. Si la mise à jour échoue
en cours de route, uwh le signale et continue avec la version actuelle.

Il n'y a pas de recherche de mise à jour

- avec l'option `-NoUpdate`,
- quand une exécution reprend (`-Resume`, par exemple après un redémarrage),
- avec `-Version`, `-Doctor` et `-List` – ils répondent avant la vérification,
- dans une copie de travail git (le dossier du projet contient `.git`) – là, c'est git qui met à jour,
- quand seul le dossier `apps\cli-uwh` a été copié ailleurs, sans le dossier du projet autour – uwh ne saurait pas où
  mettre les nouveaux fichiers.

Les fichiers qu'une nouvelle version ne contient plus ne sont pas supprimés par la mise à jour.

Quelle version est installée ? En haut à droite dans l'en-tête du menu, ou :

```powershell
.\uwh.cmd -Version
```

## Supprimer uwh

Il n'y a pas de programme de désinstallation. Pour supprimer uwh :

1. Fermez uwh.
2. Vous voulez garder vos profils ? Copiez d'abord `apps\cli-uwh\data\profiles\` ailleurs.
3. Supprimez le dossier `%LOCALAPPDATA%\Programs\uwh` – ou le dossier où vous avez décompressé uwh.
4. Supprimez le raccourci **uwh** du Bureau.
5. Seulement si une exécution a été interrompue par un redémarrage et ne s'est jamais terminée : ouvrez le
   Planificateur de tâches et supprimez les tâches dont le nom commence par `uwh-weiter-` (« weiter » signifie
   « continuer »).

Les programmes installés par uwh restent installés. Pour les supprimer, utilisez le mode **Désinstaller** de uwh avant
de supprimer uwh, ou Paramètres Windows → Applications.
