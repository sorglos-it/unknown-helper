# Fonctionnement

## Composants

uwh est un ensemble de scripts PowerShell pour Windows PowerShell 5.1. Il n'a besoin d'aucun module supplémentaire ni
d'autres programmes – à part winget pour installer, et git pour vos propres dépôts sur un serveur.

```text
apps\cli-uwh\
├── uwh.cmd           fichier de démarrage : appelle uwh.ps1 avec « ExecutionPolicy Bypass »
├── uwh.ps1           programme principal : options, ordre de démarrage, menu, profil, exécution
├── VERSION           numéro de version
├── classes\
│   ├── core.ps1      affichage, journaux, droits d'administrateur, chemins, contrôles des saisies, chiffrement
│   ├── yaml.ps1      lecture et écriture des fichiers YAML
│   ├── lang.ps1      langues et textes
│   ├── repos.ps1     vos propres dépôts : repo.yaml, git
│   ├── catalog.ps1   lecture, contrôle et fusion des catalogues
│   ├── providers.ps1 les modes d'installation : winget, fonctionnalités, téléchargements …
│   ├── menu.ps1      menu, questions, récapitulatif
│   ├── execute.ps1   plan, exécution, redémarrage, bilan
│   ├── profiles.ps1  lecture et enregistrement des profils
│   └── update.ps1    mise à jour automatique
├── lang\             les textes : de.yaml, en.yaml, fr.yaml, it.yaml, es.yaml
├── assets\           catalog.yaml et les scripts intégrés
├── templates\        modèles pour vos propres fichiers
├── config\           *.example de uwh ; vos repo.yaml et settings.yaml
├── data\             à vous : profils, vos programmes, clés, journaux, états intermédiaires
└── tests\            contrôles automatiques
```

## Ordre de démarrage

1. `uwh.cmd` lance `powershell.exe -NoProfile -ExecutionPolicy Bypass -File uwh.ps1` avec les options que vous avez
   données. La stratégie d'exécution n'est contournée que pour ce seul processus ; rien ne change dans Windows.
2. La console passe en UTF-8, le titre de la fenêtre devient « uwh - unknown windows helper », et TLS 1.2 est activé
   pour les téléchargements.
3. Au premier démarrage, vos propres fichiers sont créés à partir des modèles
   ([installation.md](installation.md#premier-démarrage)).
4. La langue est choisie ([settings.md](settings.md#langue)).
5. `-Version`, `-Doctor` et `-List` répondent et se terminent ici.
6. Sauf avec `-NoUpdate` ou `-Resume` : vos propres dépôts sont récupérés ou mis à jour, puis uwh cherche une nouvelle
   version de lui-même. Après une mise à jour, uwh redémarre avec les mêmes options plus `-NoUpdate`, et l'ancien
   processus se termine avec le code de sortie du nouveau.
7. Avec `-Resume` : l'exécution enregistrée reprend ([Redémarrage et reprise](#redémarrage-et-reprise)).
8. Nettoyage : des journaux, seuls les 20 plus récents sont gardés ; les états intermédiaires de plus de 30 jours sont
   supprimés.
9. Le catalogue est chargé. Les entrées erronées sont signalées (« Catalogue : … ») et laissées de côté.
10. Avec `-Profile` : le profil s'exécute. Sinon, uwh demande une fois à winget ce qui est installé (`winget export`)
    et ouvre le menu.

## Le catalogue

uwh lit `assets\catalog.yaml`, puis le `config.yaml` de chacun de vos dépôts activés, dans l'ordre de
`config\repo.yaml`.

- Une entrée avec le même identifiant qu'une précédente la remplace. Ainsi vos entrées l'emportent sur celles de uwh.
- Chaque entrée est contrôlée : caractères autorisés dans les identifiants, un provider connu, les champs dont le
  provider a besoin, une adresse https avec somme de contrôle pour les téléchargements, un simple nom de fichier
  `.ps1` pour les scripts, des questions valides. Une entrée erronée est laissée de côté avec un message ; les autres
  fonctionnent toujours.
- Catégories : d'abord la liste de uwh dans son ordre, puis les nouvelles catégories de vos dépôts, puis les
  catégories qui n'apparaissent que dans des entrées. Un nom de catégorie dans n'importe quelle langue désigne la même
  catégorie.
- Dans le menu, les entrées sont triées par nom au sein de leur catégorie, dans la langue affichée.

## Le plan

Après Entrée dans le menu, ou avec `-Profile`, uwh établit un plan :

- les étapes dans l'ordre – entrée, action et réponses,
- un identifiant de 12 caractères,
- la langue,
- si des droits d'administrateur sont nécessaires – dès qu'une entrée en a besoin,
- si un redémarrage peut survenir – si une entrée indique `reboot: required` ou est une fonctionnalité ou un composant
  Windows,
- le fichier journal.

Ensuite les questions sont recueillies ([usage.md](usage.md#questions)). Dans une exécution sans surveillance, uwh
prend les réponses du profil, puis les propositions du catalogue. Une étape dont une question texte ou secrète n'a
toujours pas de réponse est aussitôt marquée en échec (« Aucune réponse pour : … ») et ne s'exécutera pas. Les
réponses oui/non deviennent toujours `ja` ou `nein`.

## Droits d'administrateur

uwh démarre sans droits d'administrateur. Si le plan en a besoin, uwh

1. enregistre le plan comme état intermédiaire,
2. lance un deuxième uwh avec « Exécuter en tant qu'administrateur », et Windows demande l'autorisation,
3. transmet `-Resume <id> -StateDir <dossier> -NoUpdate -Language <code>`,
4. attend et se termine avec le code de sortie de la deuxième fenêtre.

Si l'autorisation est refusée, l'état intermédiaire est à nouveau supprimé.

Un processus avec droits d'administrateur ne voit pas les lecteurs réseau (comme `Z:`) de l'utilisateur connecté.
C'est pourquoi uwh utilise le chemin réseau (`\\serveur\partage\…`) pour lui-même et ses données lorsqu'il se trouve
sur un lecteur réseau. `-Doctor` l'affiche.

## L'exécution

Pour chaque étape, uwh

1. affiche l'étape et la remarque de l'entrée,
2. lance le mode d'installation de l'entrée (voir plus bas),
3. affiche le résultat : OK (fait), INFO (rien à faire) ou ERREUR (n'a pas fonctionné),
4. enregistre l'état intermédiaire,
5. gère un redémarrage si l'étape en a signalé un.

Une erreur inattendue dans une étape compte comme ERREUR pour cette étape ; l'exécution continue. Avec
`continue_on_error: false`, l'exécution s'arrête après le premier échec ; les étapes suivantes restent en attente.

Si l'entrée d'une étape n'est plus dans le catalogue quand l'exécution reprend (après un redémarrage, par exemple),
l'étape échoue avec « Ne figure plus dans le catalogue ».

## Modes d'installation

Le champ `provider` d'une entrée détermine le mode.

### winget et Microsoft Store (`winget`, `msstore`)

Installer :

```text
winget install --id <id> --exact --source winget --accept-source-agreements --disable-interactivity --silent --accept-package-agreements --scope machine
```

`msstore` utilise `--source msstore`. Avec `scope: user`, il n'y a pas de `--scope`. Si l'installation avec
`--scope machine` échoue, uwh réessaie une fois sans, car certains paquets n'existent que pour l'utilisateur connecté.

| winget se termine avec | Résultat |
|---|---|
| le code 0 | OK |
| le code 3010 ou 1641 | OK, « Redémarrage nécessaire » – le redémarrage suit |
| un autre code, mais le paquet est installé | INFO « Déjà installé » |
| un autre code | ERREUR avec la dernière ligne écrite par winget et le code, par exemple « … (Code -1978335212) » |

Mettre à jour utilise `winget upgrade` avec les mêmes options. S'il ne se termine pas par 0 ou un code de
redémarrage, le résultat est INFO : « Déjà à jour » si le paquet était installé au démarrage de uwh, sinon « Non
installé ». Désinstaller utilise `winget uninstall` ; en cas d'échec, si le paquet n'est pas là, le résultat est INFO
« Non installé », sinon ERREUR.

uwh accepte pour vous les contrats des sources de paquets et les licences des paquets
(`--accept-source-agreements`, `--accept-package-agreements`).

**Versions linguistiques :** si une entrée a un `id` par langue, Installer prend celui de la langue actuelle. Mettre
à jour et Désinstaller cherchent celui qui est installé.

**Ce qui est installé** est demandé une fois par démarrage avec `winget export` dans un fichier temporaire. Cela sert
à la colonne « installé », à la présélection et aux versions linguistiques.

**`with` :** les autres paquets viennent après le paquet principal et partent avant lui :

| Action | Ordre | Remarque |
|---|---|---|
| Installer | paquet principal, puis les autres | si le paquet principal échoue, les autres ne sont pas tentés |
| Mettre à jour | paquet principal, puis les autres | les autres sont *installés* à nouveau, car `winget upgrade` ne les voit pas tous (les plugins d'IrfanView, par exemple) |
| Désinstaller | les autres, puis le paquet principal | chaque paquet est tenté |

Si l'un des autres paquets échoue, l'étape échoue avec un message qui commence par son identifiant de paquet.

### Fonctionnalités Windows (`feature`)

Installer : si la fonctionnalité est déjà activée, INFO « Déjà activé ». Sinon `Enable-WindowsOptionalFeature -Online
-All -NoRestart` (avec tout ce dont elle dépend). Désinstaller : si elle est désactivée, INFO « Non activé » ; sinon
`Disable-WindowsOptionalFeature -Online -NoRestart`. Si Windows signale qu'un redémarrage est nécessaire, le
redémarrage suit.

### Composants Windows facultatifs (`capability`)

Installer : s'il est présent, INFO « Déjà présent » ; sinon `Add-WindowsCapability -Online`. Désinstaller : s'il
manque, INFO « Absent » ; sinon `Remove-WindowsCapability -Online`. Un redémarrage suit si Windows le demande.

### Téléchargement direct (`url`)

Installer seulement. uwh télécharge le fichier depuis l'adresse https dans le dossier temporaire et compare sa somme
de contrôle SHA-256 avec `sha256`. Si elles diffèrent : ERREUR « La somme de contrôle ne correspond pas.
Téléchargement rejeté. » – rien n'est lancé.

- Une adresse qui se termine par `.msi` est lancée avec `msiexec.exe /i <fichier>` et `args` (par défaut
  `/qn /norestart`).
- Tout le reste est traité comme un `.exe` et lancé avec `args` (par défaut `/S`).
- Code 0 : OK. Code 3010 ou 1641 : OK, le redémarrage suit. Autres codes : ERREUR « Le programme d'installation
  renvoie le code … ».
- Le fichier téléchargé est ensuite supprimé.

Aucune entrée du catalogue de uwh n'utilise ce mode (version 0.3.0.0).

### Modules PowerShell (`psmodule`)

D'abord, uwh s'assure que le fournisseur de paquets NuGet est présent (pour l'utilisateur connecté avec
`scope: user`, sinon pour tous les utilisateurs).

- Installer : si le module est là, INFO « Déjà présent ». Sinon `Install-Module -Force -AllowClobber`, plus
  `-AcceptLicense` si le PowerShellGet installé le connaît – cela accepte pour vous la licence du module.
- Mettre à jour : `Update-Module -Force`.
- Désinstaller : `Uninstall-Module -AllVersions -Force`.

Aucune entrée du catalogue de uwh n'utilise ce mode (version 0.3.0.0).

### Scripts (`script`)

uwh cherche le fichier à côté du fichier du catalogue, puis dans son dossier `scripts\`. Il l'exécute dans un
processus à part : `powershell.exe -NoProfile -ExecutionPolicy Bypass -File <script> -Action <action>`. Les réponses
arrivent sous forme de variables d'environnement – seulement celles que l'entrée demande dans cette action – plus
`UWH_LANG`. Le code 0 vaut OK, 3010 vaut OK avec redémarrage, tout le reste vaut ERREUR. Règles pour écrire des
scripts : [settings.md](settings.md#écrire-un-script).

## Redémarrage et reprise

1. Après chaque étape, le plan est enregistré comme état intermédiaire.
2. Une étape signale que Windows doit redémarrer. Cela dépend alors de `reboot` ([settings.md](settings.md#reboot)) :
   - `never` : un avertissement, et l'exécution continue.
   - `ask` avec quelqu'un devant le PC : uwh demande. Sur « Non », il met en place la reprise (ci-dessous) et arrête
     l'exécution.
   - `auto`, ou `ask` dans une exécution sans surveillance : pas de question.
3. uwh crée une tâche planifiée `uwh-weiter-<id>` : quand le même utilisateur se connecte, exécuter avec les
   privilèges les plus élevés
   `powershell.exe -NoProfile -ExecutionPolicy Bypass -File "<uwh.ps1>" -Resume <id> -StateDir "<dossier>" -Language <code>`.
   Elle s'exécute aussi sur batterie et est arrêtée au bout de 4 heures au plus tard.
4. « Windows redémarre dans 10 secondes... » – puis Windows redémarre de force : les programmes ouverts sont fermés
   sans confirmation.
5. Après la connexion, la tâche lance uwh. uwh supprime la tâche, charge l'état intermédiaire et continue avec
   l'étape suivante, dans la langue de l'exécution.
6. Quand plus aucune étape n'est en attente, l'état intermédiaire est supprimé.

## État intermédiaire

`data\state\<id>.json` contient le plan : les étapes avec leur état (`offen` = en attente, `ok`, `nichts` = rien à
faire, `fehler` = en échec) et leur message, les options, la langue, le fichier journal – et les réponses.

Les réponses sont **chiffrées** avec la protection des données de Windows (DPAPI). Seul le même utilisateur sur le
même PC peut les lire. Si le chiffrement échoue, la réponse n'est pas enregistrée du tout plutôt qu'enregistrée en
clair. Si un autre compte a fourni les droits d'administrateur, ce compte ne peut pas les lire (voir
[troubleshooting.md](troubleshooting.md#droits-dadministrateur-dun-autre-compte)).

Les états intermédiaires des exécutions terminées sont supprimés. Ceux des exécutions jamais terminées sont supprimés
au bout de 30 jours.

## Journaux

Chaque exécution écrit un journal : `data\logs\uwh-<date>-<heure>.log`, par exemple `uwh-20261202-140311.log`.
L'exécution avec droits d'administrateur et la reprise après un redémarrage écrivent dans le même fichier. Le journal
commence quand le plan est établi ; ce qui se passe avant (mise à jour, vos propres dépôts, avertissements sur le
catalogue) n'y figure pas.

Chaque ligne contient l'heure, un type et le texte :

```text
2026-12-02 14:03:15 [STEP] [2/5] Mozilla Firefox
2026-12-02 14:03:15 [CMD] C:\…\winget.exe install --id Mozilla.Firefox --exact …
```

| Type | Contenu |
|---|---|
| `RUN` | début de l'exécution : identifiant, nombre d'étapes, point de départ |
| `STEP` | une étape commence |
| `CMD` | une commande lancée par uwh. Le nom d'utilisateur et le mot de passe dans les adresses sont remplacés par `***`. |
| `OUT` | ce que cette commande a écrit |
| `OK`, `INFO`, `WARN`, `ERROR` | les messages qui étaient aussi à l'écran |
| `TRAP` | une erreur inattendue, avec des détails techniques |

uwh garde les 20 journaux les plus récents et supprime les plus anciens au démarrage.

## Mise à jour automatique

1. Lire `https://raw.githubusercontent.com/sorglos-it/unknown-helper/main/apps/cli-uwh/VERSION` (8 secondes au plus).
2. Le comparer comme numéro de version avec le `VERSION` local. Seul un numéro plus élevé compte.
3. Télécharger `https://codeload.github.com/sorglos-it/unknown-helper/zip/refs/heads/main` et le décompresser dans le
   dossier temporaire.
4. Le copier fichier par fichier sur le dossier du projet, en sautant `apps\cli-uwh\data`,
   `apps\cli-uwh\config\repo.yaml` et `apps\cli-uwh\config\settings.yaml`. Rien n'est supprimé.
5. Redémarrer.

Quand elle n'a pas lieu : [installation.md](installation.md#mises-à-jour).

## Sécurité

- Les identifiants, identifiants de paquets, noms de fichiers et noms de variables sont contrôlés : seuls les
  caractères autorisés passent. Ainsi, les données d'un catalogue ou d'un profil ne peuvent pas glisser des options
  supplémentaires dans une ligne de commande.
- Téléchargements directs uniquement via https, et uniquement avec une somme de contrôle. Un téléchargement dont la
  somme de contrôle est fausse n'est jamais lancé.
- Les scripts tournent dans un processus à part et ne reçoivent que les variables que leur entrée demande. Un profil
  venu d'ailleurs ne peut pas définir, par exemple, `PATH` pour un script avec droits d'administrateur.
- Les réponses secrètes ne vont jamais dans les profils. Les réponses des états intermédiaires sont chiffrées.
- Les identifiants de connexion de vos propres dépôts viennent uniquement de variables d'environnement et sont
  transmis à git par l'environnement – pas dans l'adresse, pas sur la ligne de commande. Dans les journaux, les
  identifiants présents dans les adresses sont masqués.
- Vos propres dépôts ne peuvent se trouver que dans des dossiers sous `data\`.
- La mise à jour ne touche jamais à `data\` ni à vos deux fichiers de réglages.
- Scripts intégrés : le programme de téléchargement de Fusion et l'installeur VMware ne s'exécutent qu'avec une
  signature valide d'Autodesk ou de VMware/Broadcom ; WindowGrid seulement avec les sommes de contrôle attendues.
- **uwh accepte des licences pour vous :** les contrats des paquets et sources winget, les licences des modules
  PowerShell et les conditions de licence de VMware. Ne sélectionnez que ce que vous avez le droit d'installer.
- SSH pour vos propres dépôts accepte automatiquement la clé d'un nouveau serveur au premier contact.
- Pour `git pull` dans vos propres dépôts, uwh autorise les dossiers appartenant à un autre compte (`safe.directory`),
  pour cette seule commande – pour les dépôts sur un NAS.
