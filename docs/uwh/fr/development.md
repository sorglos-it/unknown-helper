# Développement

## Dossiers

uwh partage le dépôt `unknown-helper` avec ulh, son équivalent pour Linux. Les parties de uwh :

```text
unknown-helper\
├── apps\cli-uwh\        le programme (structure : how-it-works.md)
│   └── tests\           contrôles automatiques
├── tools\uwh\
│   ├── install.ps1      l'installeur (aussi pour la ligne irm … | iex)
│   └── build.ps1        contrôles et archive de version
├── docs\uwh\            README en cinq langues, CHANGELOG, cette documentation
└── dist\                archives construites – pas dans git
```

Pas dans git (voir `.gitignore`) : `apps\cli-uwh\data\` et tout ce qui est dans `apps\cli-uwh\config\` sauf les
fichiers `*.example`. Ils appartiennent à l'utilisateur.

## Prérequis

- Windows avec Windows PowerShell 5.1. uwh doit tourner en 5.1 – les contrôles y tournent aussi.
- git.
- 7-Zip dans `C:\Program Files\7-Zip` pour la plus petite archive. Sans lui, `build.ps1` utilise `Compress-Archive`.
- Internet seulement pour le contrôle en ligne.

## Tests

Chaque fichier de test s'exécute seul, depuis le dossier `apps\cli-uwh` :

```powershell
powershell -ExecutionPolicy Bypass -File tests\ablauf.tests.ps1
```

Chaque fichier se termine par « … bestanden, … fehlgeschlagen » (« réussis », « échoués ») et le code de sortie 0
ou 1.

| Fichier | Ce qu'il contrôle | Contrôles en 0.3.0.0 |
|---|---|---|
| `ablauf.tests.ps1` | tout le déroulement : catalogue, plan, questions, exécution, bilan, profils, touches du menu, comparaison de versions, les règles des textes du catalogue. Le mode d'installation est remplacé par un substitut. | 71 |
| `eigene.tests.ps1` | vos propres programmes et dépôts : `repo.yaml`, interrupteurs, récupération et mise à jour avec un vrai git sur un dépôt local (`file:///`), protection des identifiants de connexion. Sans git, les parties git sont sautées. | 26 |
| `einrichtung.tests.ps1` | installeur et mise à jour automatique : une archive qui ressemble à celle de GitHub est construite et servie localement. Rien n'est téléchargé, installé ni lié. | 20 |
| `fortsetzen.tests.ps1` | état intermédiaire, chiffrement, fenêtre administrateur et reprise après un redémarrage. Le redémarrage est remplacé par un substitut. | 22 |
| `provider.tests.ps1` | fonctionnalités Windows, composants Windows et modules PowerShell, avec les commandes Windows remplacées par des substituts. | 27 |
| `sprache.tests.ps1` | les cinq langues : mêmes clés et marqueurs partout, les textes tiennent dans le cadre, catalogue traduit, détection de la langue, enregistrement et transmission. | 20 |
| `yaml.tests.ps1` | lecture et écriture du sous-ensemble YAML. | 15 |
| `online.tests.ps1` | nécessite Internet, dure une à deux minutes : chaque identifiant de paquet du catalogue existe-t-il, et chaque téléchargement direct garde-t-il sa somme de contrôle ? | – |

Lancez `online.tests.ps1` à chaque ajout au catalogue. Les identifiants de paquets changent ; lors de la première
construction du catalogue, 5 sur 46 étaient faux.

**Hooks git :** si votre git installe des hooks dans les nouveaux dépôts (un dossier de modèles, `init.templateDir`),
`eigene.tests.ps1` peut échouer, car ses dépôts de test reçoivent aussi ces hooks. Lancez-le avec un dossier de
modèles vide :

```powershell
$env:GIT_TEMPLATE_DIR = 'C:\Temp\empty-git-template'
```

(le dossier doit exister et être vide).

## Construction

```powershell
powershell -ExecutionPolicy Bypass -File tools\uwh\build.ps1
```

1. Lance chaque fichier de test sauf le contrôle en ligne dans Windows PowerShell 5.1 et affiche une ligne par
   fichier. Si l'un échoue, il affiche les contrôles en échec et s'arrête : pas d'archive.
2. Avertit s'il y a des modifications non validées (commit) – l'archive ne contient que le dernier commit.
3. Prend le dernier commit avec `git archive`, mais seulement les parties de uwh : `apps/cli-uwh`, `tools/uwh`,
   `docs/uwh`, `README.md`, `CHANGELOG.md`, `LICENSE`. (Avec ulh et ses programmes yq, l'archive ferait 20,7 Mo au
   lieu d'environ 160 Ko.)
4. Vérifie que `VERSION` dans le commit est bien la version construite.
5. Crée `dist\uwh-<version>.zip` avec un seul dossier `uwh-<version>\` au sommet, comme les archives de GitHub – avec
   7-Zip au réglage le plus élevé, sous forme de ZIP normal que tout Windows peut ouvrir.

L'archive sert aussi de source pour l'installeur : `.\tools\uwh\install.ps1 -Quelle dist\uwh-<version>.zip`.

## Numéros de version

- Quatre nombres : `0.3.0.0`. Le fichier `apps\cli-uwh\VERSION` le contient, sans saut de ligne à la fin (LF).
- L'en-tête du menu et `-Version` l'affichent.
- La mise à jour automatique le compare comme numéro de version : chaque uwh installé se met à jour dès que `VERSION`
  sur la branche `main` est plus élevé. **Augmenter `VERSION` sur `main`, c'est publier pour tout le monde.**
- Revenir en arrière : il n'y a pas de rétrogradation. Annulez la modification et publiez un numéro plus élevé (par
  exemple `0.3.0.1`).
- Étiquettes : `uwh-v<version>`, par exemple `uwh-v0.3.0.0` – le dépôt contient plus d'un programme.

## Publication

1. Augmentez `apps\cli-uwh\VERSION`.
2. Notez les changements dans `docs\uwh\CHANGELOG.md` (en allemand).
3. Vérifiez la documentation anglaise par rapport au code, puis recréez entièrement à partir d'elle les versions
   allemande, française, italienne et espagnole – pas à la main par morceaux. Il en va de même pour le README
   (`docs\uwh\README.md` et `docs\uwh\<langue>\README.md`).
4. Lancez `tools\uwh\build.ps1` et `tests\online.tests.ps1`.
5. Fusionnez dans `main`.
6. Étiquetez `uwh-v<version>` et créez une release GitHub avec `dist\uwh-<version>.zip` en pièce jointe.

## Textes et traductions

- Tous les textes de uwh sont dans `apps\cli-uwh\lang\<code>.yaml`, un fichier par langue, avec les mêmes clés.
  L'anglais sert de secours pour les textes manquants.
- Les marqueurs `{0}`, `{1}` … doivent figurer dans chaque traduction. Valeurs toujours entre guillemets doubles.
- Les badges (OK, INFO …) ont 6 caractères au plus, les libellés de la vérification du système 17 au plus.
- Les textes du catalogue sont dans les entrées elles-mêmes (`descriptionFR` …, voir
  [settings.md](settings.md#traductions)). `sprache.tests.ps1` vérifie que chaque entrée est traduite et tient dans
  le cadre.
- L'installeur a ses textes dans `install.ps1`. Il doit rester en ASCII pur et sans BOM, car `irm … | iex` échoue sur
  un BOM et Windows PowerShell 5.1 lirait un fichier sans BOM comme ANSI. Les lettres comme é y sont donc écrites
  `\u00e9`.
- Les scripts intégrés portent eux-mêmes leurs textes pour les cinq langues et les choisissent avec `UWH_LANG`.

## Règles du catalogue

- `name` 24 caractères au plus, `description` 31 au plus – dans chaque langue (contrôlé par `ablauf.tests.ps1`).
- Noms de catégories 40 caractères au plus (contrôlé par `sprache.tests.ps1`).
- Chaque `category` doit figurer dans la liste `categories:` en tête.
- Pas de téléchargement direct sans `sha256`.
- Après des modifications : `.\uwh.cmd -Doctor`, `tests\sprache.tests.ps1`, `tests\online.tests.ps1`.

## Conventions de code

- Windows PowerShell 5.1, `Set-StrictMode -Version 2.0`, `$ErrorActionPreference = 'Stop'`.
- Noms de fonctions `Verbe-Uwh…` ; à l'intérieur des fonctions, noms et commentaires sont en allemand.
- Les commentaires expliquent le pourquoi, pas le quoi.
- Fins de ligne : CRLF pour `.ps1`, `.cmd`, les fichiers YAML et Markdown de uwh ; LF pour `VERSION` (voir
  `.gitattributes`).

## Décisions et leurs raisons

| Décision | Raison |
|---|---|
| Vos fichiers dans `config\` et `data\` à côté du programme, pas dans AppData | uwh reste portable : copiez le dossier, et tout suit. La mise à jour ne touche à aucun des deux. |
| Mise à jour automatique avec un ZIP, sans git | git manque souvent sous Windows. |
| Pas de mise à jour automatique dans une copie de travail git | La copie par-dessus écraserait des modifications non validées. |
| Pas de mise à jour automatique quand `apps\cli-uwh` n'est pas dans son dossier de projet | Sinon tout le projet serait copié dans un dossier étranger. |
| Lecteur YAML maison pour un petit sous-ensemble | Pas de module supplémentaire, rien à télécharger. |
| Toutes les questions avant la première étape | Ensuite, l'exécution n'a besoin de personne – même à travers un redémarrage. |
| Réponses chiffrées avec DPAPI dans l'état intermédiaire | Une exécution interrompue ne laisse aucun mot de passe lisible sur le disque. |
| Scripts dans un processus à part, seulement avec les variables demandées | Un script ne peut pas casser uwh, et un profil venu d'ailleurs ne peut pas définir `PATH` ou autre pour un script avec droits d'administrateur. |
| Téléchargements directs seulement avec somme de contrôle | Sinon, ce que livre le serveur s'exécuterait avec les droits d'administrateur. |
| Codes winget : seuls 0, 3010 et 1641 sont interprétés ; sinon uwh demande ce qui est installé | Les codes winget changent d'une version à l'autre et ont des sens différents selon la commande. |
| Deuxième tentative sans `--scope machine` | Certains paquets n'existent que pour l'utilisateur connecté. |
| Les paquets `with` sont réinstallés lors d'une mise à jour | `winget upgrade` ne voit pas les plugins d'IrfanView, car ils ne figurent pas dans « Applications installées ». |
| Pas de suppression pour les runtimes .NET et C++ | Les supprimer casserait les programmes qui en ont besoin. |
| Désinstaller demande avec « Non » par défaut | Un Entrée accidentel ne doit rien désinstaller. |
| Redémarrage seulement sur un « oui » clair ou `auto` | Une faute de frappe dans un profil ne doit jamais redémarrer un PC sans demander. |
| Vos dépôts seulement sous `data\` (ulh accepte n'importe quel chemin) | Ils sont ainsi exactement là où la mise à jour n'écrit jamais. |
| Interrupteurs par présence (`enabled:`), comme ulh – mais `false` désactive | Familier pour les utilisateurs de ulh, sans piège pour les autres. |
| Identifiants de connexion transmis à git par l'environnement (ulh les met dans l'adresse) | Dans l'adresse, ils finiraient lisibles dans `.git\config`. |
| La mise à jour de vos dépôts est tentée une fois, la récupération trois fois | Sans réseau, chaque démarrage attendrait sinon 10 secondes par dépôt. |
| Barre de progression désactivée pour les téléchargements | Dans Windows PowerShell 5.1, elle rend les téléchargements jusqu'à cent fois plus lents. |
| Liste des paquets une fois par démarrage (`winget export`) | `winget list` par paquet coûte environ une seconde chacun. |
| Archive de version avec les seules parties de uwh | 159 Ko au lieu de 20,7 Mo. |
| Fusion sans `--globalinstall` | Installé ainsi, Fusion n'a pas d'entrée dans « Applications installées » et ne pourrait plus être supprimé. |
| WindowGrid sans son propre installeur | Son installeur donne à tous les utilisateurs l'accès en écriture au dossier du programme ; n'importe qui pourrait alors remplacer le programme que les administrateurs lancent avec tous les droits. |

## Points ouverts

- `install.ps1` et la mise à jour automatique téléchargent tout le projet (environ 20 Mo avec ulh) et copient les
  fichiers de ulh dans une installation Windows.
- Les commentaires en tête de `install.ps1` mentionnent encore l'ancien chemin `tools\install.ps1`.
- Le workflow GitHub (`.github/workflows/linux.yml`) ne contrôle que ulh. Les contrôles de uwh tournent en local avec
  `build.ps1`.
- Les 42 programmes ajoutés dans la 0.3.0.0 n'ont pas encore été installés ni supprimés avec uwh.
