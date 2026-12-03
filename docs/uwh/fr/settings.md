# Réglages

Tous les chemins de ce fichier se trouvent dans `apps\cli-uwh`. Vos réglages sont dans `config\` et `data\`. Une mise
à jour de uwh n'y touche jamais.

| Fichier | Contenu |
|---|---|
| `config\settings.yaml` | la [langue](#langue) |
| `data\profiles\<nom>.yaml` | les [profils](#profils) |
| `data\eigene\config.yaml` | [vos propres programmes](#vos-propres-programmes) |
| `config\repo.yaml` | [vos propres dépôts](#vos-propres-dépôts) |
| `data\keys\` | les clés SSH de vos propres dépôts |

uwh crée les trois premiers fichiers à partir de modèles au premier démarrage
([installation.md](installation.md#premier-démarrage)). Leurs commentaires sont en allemand.

## Modifier les fichiers

Les fichiers sont du texte brut dans une forme simple de YAML. Le Bloc-notes suffit. Enregistrez-les en UTF-8. Les
règles :

- Un réglage par ligne : `nom: valeur` – avec un espace après les deux-points.
- Indentez avec des **espaces**, jamais avec la touche Tab. Une tabulation donne « La ligne … contient une tabulation.
  YAML n'accepte que des espaces. »
- Les lignes qui appartiennent à un réglage sont plus indentées que le réglage.
- Listes : chaque élément sur sa propre ligne, commençant par `- `. Les listes courtes tiennent aussi sur une ligne :
  `[install, update]`.
- `#` commence un commentaire – en début de ligne ou après un espace.
- Mettez un texte entre guillemets s'il contient `: ` ou ` #`, ou s'il commence par `[`, `"` ou `'` :
  `question: "Mode : 1 = Utilisation normale"`. Entre guillemets doubles, `\"` est un guillemet et `\\` une barre
  oblique inverse ; entre guillemets simples, `''` est une apostrophe.
- `true` et `false` signifient oui et non. Les nombres sont des nombres. Rien, `~` ou `null` signifie « vide ».
- Non compris : le texte sur plusieurs lignes (`|`, `>`), `{clé: valeur}` sur une ligne, les ancres (`&`, `*`).

Après une modification, vérifiez les fichiers avec :

```powershell
.\uwh.cmd -Doctor
```

Les erreurs sont listées sous « Entrées erronées » (voir
[troubleshooting.md](troubleshooting.md#messages-sur-les-fichiers-du-catalogue)).

## Langue

Fichier `config\settings.yaml` :

```yaml
language: fr
```

| Réglage | Signification | Par défaut | Valeurs autorisées |
|---|---|---|---|
| `language` | langue de uwh | vide = comme Windows | `de`, `en`, `fr`, `it`, `es` |

Comment uwh choisit la langue, la première correspondance l'emporte :

1. `-Language` en ligne de commande (pour ce démarrage seulement),
2. `language` dans `config\settings.yaml`,
3. la langue d'affichage de Windows,
4. l'anglais, si la langue de Windows n'est aucune des cinq.

La touche `L` du menu écrit la nouvelle langue dans ce fichier. Seule la ligne `language:` change ; les commentaires
et les autres lignes restent tels quels. Une valeur erronée dans le fichier compte comme une valeur vide.

La langue décide aussi

- dans quelle langue sont installés les programmes qui existent en plusieurs langues (Firefox et Thunderbird, par
  exemple),
- quelle langue parlent les scripts de uwh (ils la reçoivent dans `UWH_LANG`),
- les commentaires en tête d'un profil enregistré.

Une exécution qui reprend après un redémarrage garde la langue avec laquelle elle a commencé.

S'il manque un texte dans une langue, uwh prend le texte anglais.

## Profils

Un profil est un fichier `data\profiles\<nom>.yaml`. Le nom du fichier est le nom du profil : `Office.yaml` se lance
avec `-Profile Office`. Noms de profil : lettres (aussi accentuées), chiffres, espaces, `-` et `_`, 64 caractères au
maximum, en commençant par une lettre ou un chiffre ; pas CON, PRN, AUX, NUL, COM0–COM9, LPT0–LPT9.

Exemple – le profil `beispiel` que uwh crée au premier démarrage :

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

| Réglage | Signification | Par défaut | Valeurs autorisées |
|---|---|---|---|
| `name` | nom du profil | – | texte. Seulement pour vous : uwh se fie au nom du fichier. |
| `description` | à quoi sert le profil | – | texte. Seulement pour vous : uwh ne l'affiche pas. |
| `extends` | prendre d'abord tout ce qui est dans cet autre profil, puis ajouter celui-ci | – | le nom d'un autre profil |
| `select` | les entrées, dans l'ordre où elles doivent s'exécuter | – | liste, voir plus bas |
| `options` → `unattended` | s'exécuter sans aucune question | `false` | oui ou non |
| `options` → `continue_on_error` | continuer après une étape en échec | `true` | oui ou non. `false` arrête l'exécution au premier échec. |
| `options` → `reboot` | que faire quand Windows doit redémarrer | `ask` | `never`, `ask`, `auto` |

### select

Chaque élément de `select` est soit un simple identifiant, soit un bloc avec davantage :

```yaml
select:
  - vlc
  - key: explorer
    action: install
    answers:
      ENDUNGEN: ja
```

| Réglage | Signification | Par défaut | Valeurs autorisées |
|---|---|---|---|
| `key` | quelle entrée | – (obligatoire) | un identifiant de `.\uwh.cmd -List` |
| `action` | que faire | `install` | `install`, `update`, `uninstall` |
| `answers` | réponses aux questions de cette entrée | – | `VARIABLE: réponse`, une par ligne |

- Les noms des variables se trouvent dans le catalogue (`variable:`, voir [Questions](#questions)). Pour les scripts
  intégrés, ils sont listés plus bas.
- Les réponses à des questions que l'entrée ne pose pas sont ignorées.
- Si le même identifiant apparaît deux fois (aussi via `extends`), c'est la dernière `action` qui compte, et les
  réponses sont fusionnées.
- Les identifiants inconnus sont ignorés avec un avertissement (« L'entrée inconnue '…' est ignorée. »), de même que
  les actions que l'entrée ne propose pas (« '…' ne prend pas en charge l'action '…'. »).

Variables des scripts intégrés :

| Entrée | Variable | Question | Réponse |
|---|---|---|---|
| `explorer` | `ENDUNGEN` | Toujours afficher les extensions ? | oui ou non |
| `explorer` | `VERSTECKT` | Afficher les fichiers cachés ? | oui ou non |
| `energie` | `PLAN` | Mode : 1 = Utilisation normale, 2 = Performances élevées, 3 = Économies d'énergie | `1`, `2` ou `3` |
| `energie` | `BILDSCHIRM` | Éteindre l'écran après combien de minutes ? (0 = jamais) | un nombre |
| `windowgrid` | `AUTOSTART` | Démarrer WindowGrid avec Windows ? | oui ou non |

### Oui et non

Partout où oui ou non est attendu (`unattended`, `continue_on_error`, réponses aux questions oui/non), uwh comprend :

- oui : `true`, `1`, `y`, `yes`, `j`, `ja`, `o`, `oui`, `s`, `si`, `sí`, `sì`
- non : `false`, `0`, `n`, `no`, `nein`, `non`

Les profils enregistrés utilisent toujours `ja` et `nein` pour les réponses – c'est ainsi que les scripts les
reçoivent, quelle que soit la langue. Une autre valeur compte comme non dans `unattended`, comme oui dans
`continue_on_error`.

### reboot

| Valeur | Ce qui se passe quand une étape demande un redémarrage |
|---|---|
| `never` (aussi `0` et chaque « non ») | uwh avertit « Redémarrage nécessaire - ignoré. Veuillez redémarrer plus tard vous-même. » et continue. |
| `ask` (aussi toute autre valeur) | uwh demande. Dans une exécution sans surveillance, personne ne peut répondre, donc uwh redémarre sans demander. |
| `auto` (aussi `1` et chaque « oui ») | uwh redémarre sans demander. |

Une faute de frappe ne mène jamais à `auto`.

### extends

```yaml
name: Office-Comptabilite
extends: Office
select:
  - key: firefox
    action: uninstall
```

uwh charge d'abord `Office`, puis ajoute ce profil : ses entrées viennent après celles d'`Office` ; pour le même
identifiant, ce profil l'emporte. Les options viennent aussi d'abord d'`Office` et peuvent être remplacées ici. Un
profil peut en étendre un qui en étend un autre, jusqu'à cinq niveaux. Un profil ne doit pas ramener à lui-même
(« Le profil '…' fait référence à lui-même. »).

### Ce que uwh écrit en enregistrant un profil

Quand vous enregistrez un profil dans le menu, uwh écrit

- des commentaires en tête, dans la langue de uwh :
  ```yaml
  # Profil uwh 'Office'
  # Créé le 2026-12-02 14:03
  #
  # Pour le lancer :  uwh.cmd -Profile Office
  # Les mots de passe ne sont volontairement pas enregistrés.
  ```
- `name`, `select` et `options` avec `unattended: false`, `continue_on_error: true`, `reboot: ask`,
- chaque entrée comme simple identifiant, ou comme bloc avec `key`, `action` et `answers` si elle a des réponses ou une
  autre action.

Jamais enregistrées :

- les réponses aux questions de la sorte `secret`,
- les réponses dont le nom de variable contient `pass`, `pwd`, `kennwort`, `secret`, `token`, `credential`, `geheim`
  ou `schluessel`, ou se termine par `key` ou `pin` – au cas où une entrée du catalogue aurait oublié `type: secret`.

## Vos propres programmes

Fichier `data\eigene\config.yaml`. Il a la même forme que le catalogue de uwh (`assets\catalog.yaml`). Exemple :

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

- Tout ce qui est sous `scripts:` est une entrée par identifiant. Ici l'identifiant est `treesize` : lettres,
  chiffres, espaces, `-` et `_`, 64 caractères au maximum, en commençant par une lettre ou un chiffre. Les profils
  utilisent l'identifiant.
- **Même identifiant qu'une entrée de uwh :** votre entrée remplace celle de uwh.
- `category` est facultatif ici. Sans lui, l'entrée atterrit dans une catégorie qui porte le nom du dépôt – pour ce
  fichier « Mes programmes » (en anglais « My programs », voir `config\repo.yaml`). Les noms de catégories de uwh
  fonctionnent dans toutes les langues : `Essentiels` est la même chose que `Essentials`. Un nouveau nom crée une
  nouvelle catégorie à la fin de la liste.
- Vos propres scripts vont dans `data\eigene\scripts\` (voir [Écrire un script](#écrire-un-script)).
- Vérifiez avec `.\uwh.cmd -Doctor`. Une entrée erronée est laissée de côté ; toutes les autres fonctionnent toujours.

Pour trouver l'identifiant d'un paquet winget : tapez `winget search treesize` dans PowerShell et prenez la valeur de
la colonne « ID ».

Techniquement, `data\eigene\` est un dépôt personnel sans adresse (voir [Vos propres dépôts](#vos-propres-dépôts)). Si
vous le retirez de `config\repo.yaml`, le fichier n'est plus lu.

### Champs d'une entrée

| Champ | Signification | Par défaut | Valeurs autorisées |
|---|---|---|---|
| `provider` | comment l'installer ([détails](how-it-works.md#modes-dinstallation)) | – (obligatoire) | `winget`, `msstore`, `feature`, `capability`, `url`, `psmodule`, `script` |
| `id` | identifiant du paquet (winget, msstore), nom de la fonctionnalité Windows (feature), du composant (capability) ou du module (psmodule) | – (obligatoire pour ces cinq) | lettres, chiffres et `.` `_` `~` `+` `-`, en commençant par une lettre ou un chiffre |
| `name` | nom dans le menu | l'identifiant | texte. 24 caractères tiennent dans une fenêtre pleine largeur. |
| `description` | courte description dans le menu | vide | texte. 31 caractères tiennent dans une fenêtre pleine largeur. |
| `category` | catégorie | dans le catalogue de uwh : obligatoire ; dans vos fichiers : le nom du dépôt | texte |
| `scope` | pour tous les utilisateurs, ou seulement pour l'utilisateur connecté | `machine` | `machine`, `user` |
| `admin` | nécessite les droits d'administrateur | `feature`, `capability`, `url` : oui ; `winget`, `msstore`, `psmodule` : oui avec `scope: machine`, non avec `scope: user` ; `script` : non | `true`, `false` |
| `reboot` | annoncer dans le récapitulatif qu'un redémarrage peut être nécessaire | – | `required` |
| `recommended` | cocher dans le menu si non installé | `false` | `true`, `false` |
| `note` | remarque affichée en gris avant l'étape | – | texte |
| `with` | autres paquets installés, mis à jour et supprimés avec `id` | – | liste d'identifiants de paquets ; seulement avec `winget` et `msstore` |
| `url` | adresse de téléchargement | – (obligatoire pour `url`) | une adresse `https://` |
| `sha256` | somme de contrôle du téléchargement | – (obligatoire pour `url`) | 64 caractères 0–9 et A–F |
| `args` | options qui font tourner le programme d'installation téléchargé sans fenêtres | `/S` pour un .exe, `/qn /norestart` pour un .msi | texte |
| `file` | nom de fichier du script | – (obligatoire pour `script`) | `nom.ps1`, sans dossier |
| `actions` | quelles actions l'entrée propose, avec des questions si besoin | toutes les actions du provider | voir [Actions](#actions) |

`reboot: required` ne change que le récapitulatif. Que Windows redémarre vraiment dépend de ce que signale l'étape
([usage.md](usage.md#redémarrage)).

### Traductions

Les textes sans marque de langue servent pour toutes les langues qui n'ont pas leur propre texte. Une traduction
reçoit le code de langue en majuscules à la fin du nom du champ :

```yaml
    description: Text editor
    descriptionDE: Texteditor
    descriptionFR: Éditeur de texte
```

Cela fonctionne pour `name`, `description`, `category`, `note`, `id`, et pour `description` et `question` dans les
actions. Codes : `DE`, `EN`, `FR`, `IT`, `ES`.

Un `id` distinct par langue n'est nécessaire que si l'éditeur propose un paquet par langue, comme Mozilla :
`id: Mozilla.Firefox`, `idDE: Mozilla.Firefox.de`. Installer prend le paquet de la langue actuelle ; Mettre à jour et
Désinstaller trouvent celui qui est installé, quelle que soit sa langue.

### Actions

Les actions qu'un provider propose de lui-même :

| Provider | Installer | Mettre à jour | Désinstaller |
|---|---|---|---|
| `winget`, `msstore`, `psmodule` | oui | oui | oui |
| `feature`, `capability` | oui | – | oui |
| `url` | oui | – | – |
| `script` | oui | – | – |

Les noms internes sont `install`, `update` et `uninstall`. Avec `actions`, une entrée ne propose que les actions
listées :

```yaml
    actions: [install, update]
```

Un script peut proposer les trois ; uwh transmet le nom de l'action au script. La `description` d'une action est lue,
mais n'est affichée nulle part pour le moment.

### Questions

Les questions appartiennent à une action :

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

| Champ | Signification | Par défaut | Valeurs autorisées |
|---|---|---|---|
| `question` | la question ; peut être traduite (`questionFR` …) | – | texte |
| `variable` | nom sous lequel le script reçoit la réponse | – (obligatoire) | lettres, chiffres et `_`, sans chiffre au début |
| `type` | sorte de question ([usage.md](usage.md#questions)) | `text` | `text`, `yesno`, `secret` |
| `default` | proposition | – | texte ; pour `yesno`, oui ou non |

Seuls les scripts reçoivent les réponses. Les questions des entrées d'autres providers sont posées, mais sans effet.

### Écrire un script

Le modèle est `templates\script-template.ps1` (commentaires en allemand). Placez votre script dans
`data\eigene\scripts\` (ou à côté du `config.yaml` de votre dépôt) et ajoutez une entrée avec `provider: script` et
`file: nom.ps1`.

Comment uwh l'appelle :

```text
powershell.exe -NoProfile -ExecutionPolicy Bypass -File <script> -Action install
```

- `-Action` vaut `install`, `update` ou `uninstall`.
- Il tourne dans un processus à part – avec les droits d'administrateur si l'exécution les a.
- Les réponses arrivent sous forme de variables d'environnement : `$env:ORDNER`. Les réponses aux questions oui/non
  valent toujours `ja` ou `nein`.
- `$env:UWH_LANG` contient la langue de uwh : `de`, `en`, `fr`, `it` ou `es`.
- Le script ne reçoit que les variables que son entrée demande dans cette action – rien de ce qu'un profil ajoute en
  plus.
- Code de sortie `0` : fait. `3010` : fait, Windows doit redémarrer – uwh redémarre et continue. Tout le reste : échec.
- Tout ce que le script écrit est affiché en gris après sa fin.
- En cas d'échec, uwh affiche la première ligne significative de la sortie d'erreur (90 caractères au plus) et le
  code. Un message écrit avec `throw` apparaît sans nom de fonction devant ; avec `Write-Error` dans une fonction, le
  nom de la fonction vient en premier (« Invoke-Install : … »).
- Ne demandez rien dans le script : sa sortie n'apparaît qu'à la fin, personne ne verrait la question. Les questions
  vont dans le catalogue – uwh les pose alors à l'avance et peut les enregistrer dans les profils.

## Vos propres dépôts

Pour plusieurs PC ou une équipe : un dossier avec son propre `config.yaml` (même forme que le catalogue) et un dossier
`scripts\`, récupéré avec git ou rempli à la main. Chaque dépôt est un dossier sous `data\`. Ses entrées apparaissent
dans le menu comme celles de uwh.

Fichier `config\repo.yaml` :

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

### Réglages d'un dépôt

| Réglage | Signification | Par défaut | Valeurs autorisées |
|---|---|---|---|
| clé (ici `firma`) | identifiant du dépôt | – | lettres, chiffres, espaces, `-`, `_`, 64 caractères au maximum |
| `name` | nom ; aussi la catégorie de ses entrées qui n'en ont pas. Peut être traduit (`nameFR` …). | la clé | texte |
| `url` | où git récupère le dépôt | vide : un dossier local que vous remplissez vous-même | `https://…`, `ssh://…`, `git@hôte:…`, `file:///…` – jamais `http://` |
| `path` | nom du dossier sous `data\` | la clé | un simple nom de dossier, pas `profiles`, `keys`, `state` ou `logs` |
| `enabled` | afficher ses entrées ; si le dossier manque et que `url` est renseigné, le récupérer | désactivé | interrupteur |
| `auto_update` | le mettre à jour avec git à chaque démarrage | désactivé | interrupteur |
| `auth_method` | comment se connecter | `none` | `none`, `ssh`, `https_token`, `https_basic` |
| `ssh_key` | fichier de clé pour `ssh` | les clés SSH habituelles | un nom de fichier, cherché dans `data\keys\` puis dans `%USERPROFILE%\.ssh\` ; ou un chemin complet |
| `token` | jeton d'accès pour `https_token` | – | écrivez `${NOM}`, voir plus bas |
| `username`, `password` | pour `https_basic` | – | écrivez `${NOM}`, voir plus bas |

**Les interrupteurs** fonctionnent par leur présence : `enabled:` sans valeur est activé. `false`, `no`, `nein`, `0`,
`off` ou `aus` le désactivent. Absent signifie désactivé.

### update_settings

| Réglage | Signification | Par défaut | Valeurs autorisées |
|---|---|---|---|
| `auto_update_on_start` | récupérer et mettre à jour les dépôts à chaque démarrage | activé (même s'il est absent) | interrupteur |
| `retry_on_failure` | tentatives pour la première récupération | `3` | `1` à `10` |
| `retry_delay_seconds` | pause entre les tentatives | `5` | `0` à `60` |

Les valeurs hors limites comptent comme la valeur par défaut. La mise à jour d'un dépôt déjà présent est tentée une
fois ; si elle échoue, uwh continue avec la copie qu'il a.

### Quand les dépôts sont récupérés

À chaque démarrage normal – pas avec `-NoUpdate`, `-Resume`, `-Doctor`, `-List` ou `-Version` :

| Situation | Ce que fait uwh |
|---|---|
| dossier présent, c'est une copie git, `auto_update` activé, `url` renseigné | `git pull` (avance rapide seulement) |
| dossier présent, autrement | rien |
| dossier absent, `enabled` activé, `url` renseigné | `git clone` |
| dossier absent, autrement | rien |

Sans git, les dépôts locaux fonctionnent toujours. Les dépôts avec une adresse ne sont alors pas récupérés, et uwh
avertit une fois.

### Mots de passe et jetons

N'écrivez jamais un jeton ou un mot de passe dans `repo.yaml`. Écrivez plutôt `${NOM}` et définissez une variable
d'environnement `NOM` :

```yaml
    auth_method: https_token
    token: ${UWH_TOKEN}
```

uwh remplace `${NOM}` par la valeur de la variable d'environnement lorsqu'il lance git. Cela fonctionne dans `token`,
`username`, `password` et `ssh_key`.

- `https_token` : le jeton est envoyé comme nom d'utilisateur, avec un mot de passe vide (c'est ainsi que GitHub
  accepte les jetons).
- `https_basic` : nom d'utilisateur et mot de passe.
- uwh les transmet à git par l'environnement, pas dans l'adresse. Ils ne se retrouvent donc ni dans `.git\config` du
  dépôt récupéré, ni dans la liste des processus en cours. Cela nécessite git 2.31 ou plus récent.
- `ssh` : git n'attend jamais de saisie. La clé d'un serveur jamais contacté auparavant est acceptée automatiquement
  au premier contact.

Les clés SSH vont dans `data\keys\`.
