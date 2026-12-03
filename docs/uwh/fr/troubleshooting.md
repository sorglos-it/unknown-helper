# Dépannage

## Premiers pas

1. Lancez la vérification du système dans le dossier `apps\cli-uwh` :
   ```powershell
   .\uwh.cmd -Doctor
   ```
   Elle indique si winget est présent, quelle langue est réglée, et chaque entrée erronée ([usage.md](usage.md#vérification-du-système--doctor)).
2. Lisez le journal de l'exécution. Son chemin est affiché à la fin de l'exécution (« Journal : … ») ; tous les
   journaux se trouvent dans `apps\cli-uwh\data\logs\`. Les lignes `[CMD]` et `[OUT]` montrent ce que winget ou un
   script a réellement fait ([how-it-works.md](how-it-works.md#journaux)).
3. Relancez l'exécution. Les étapes déjà faites affichent INFO (« Déjà installé ») et ne prennent pas de temps.

Dans les tableaux ci-dessous, `{0}`, `{1}` et `{2}` représentent des noms, des nombres ou des textes que uwh insère.

## Problèmes fréquents

### winget est absent

winget est fourni avec l'application « App Installer ». Ouvrez le Microsoft Store, cherchez « App Installer »,
installez-la ou mettez-la à jour. Vérifiez ensuite avec `winget --version`. Sous Windows 10 sans Microsoft Store
(certaines éditions entreprise ou LTSC), winget doit être installé par d'autres moyens – uwh ne peut pas le faire.

### La fenêtre se ferme aussitôt, ou Windows refuse d'exécuter le script

Démarrez uwh avec `uwh.cmd` ou le raccourci du Bureau, pas en double-cliquant sur `uwh.ps1`. Les deux lancent
PowerShell avec « ExecutionPolicy Bypass ». Après une erreur, uwh attend une touche pour que le message reste lisible.

### Entrée ne fait rien

Rien n'est coché. Cochez au moins une entrée avec Espace.

### Une entrée manque dans le menu

- Le mode : en Mettre à jour et Désinstaller, seules les entrées qui le permettent sont affichées
  ([usage.md](usage.md#modes)). Appuyez sur `M`.
- Une recherche est active : la deuxième ligne affiche « Recherche : … ». Appuyez sur Échap.
- L'entrée contient une erreur : `-Doctor` la liste sous « Entrées erronées ».
- Une entrée à vous : son dépôt est-il activé (`enabled:`) dans `config\repo.yaml`, et y a-t-il un `config.yaml` dans
  son dossier ? `-Doctor` affiche l'état de chaque dépôt.

### La colonne installé n'apparaît pas

- La fenêtre est trop étroite : élargissez-la à au moins 73 caractères environ.
- uwh a été démarré avec `-NoScan`.
- L'entrée n'est pas un programme winget ou Microsoft Store. Pour les fonctionnalités Windows, les composants, les
  scripts et autres, uwh ne vérifie que pendant l'exécution.

### uwh ne se met pas à jour

Voir [installation.md](installation.md#mises-à-jour) : pas d'Internet, `-NoUpdate`, une copie de travail git, ou
`apps\cli-uwh` a été copié hors de son dossier de projet. La version est affichée dans l'en-tête du menu et avec
`-Version`.

### Un programme ne s'installe pas

- Lisez la raison après ERREUR et les lignes `[OUT]` du journal.
- Essayez la même chose avec winget à la main, dans PowerShell en tant qu'administrateur, par exemple :
  `winget install --id Mozilla.Firefox --exact --source winget`
- Certains programmes d'installation demandent des clics même quand on leur dit de s'exécuter en silence (Razer
  Synapse, Bitdefender). La remarque de l'entrée le signale. Surveillez les fenêtres derrière la fenêtre uwh.
- Les identifiants de paquets changent : les éditeurs renomment ou retirent des paquets. L'entrée du catalogue doit
  alors être mise à jour.

### La mise à jour indique Déjà à jour alors qu'une version plus récente existe

uwh ne sait pas distinguer « rien à mettre à jour » de « la mise à jour a échoué » : quand `winget upgrade` ne se
termine pas avec succès, uwh affiche « Déjà à jour » pour un programme installé. Le journal montre ce que winget a
réellement dit.

### Le PC a redémarré sans demander

L'exécution était sans surveillance (`-Unattended` ou `unattended: true`) et le profil avait `reboot: ask` ou
`reboot: auto`. Dans une exécution sans surveillance, `ask` ne peut pas demander et redémarre. Utilisez
`reboot: never` si le PC ne doit pas redémarrer ([settings.md](settings.md#reboot)).

### Après le redémarrage, uwh n'a pas repris

- Connectez-vous avec le **même** compte que celui qui a lancé l'exécution. La reprise ne démarre qu'à la connexion
  de ce compte.
- Cherchez dans le Planificateur de tâches une tâche `uwh-weiter-<id>`. La partie après `uwh-weiter-` est
  l'identifiant de l'exécution.
- Lancez la reprise à la main dans le dossier `apps\cli-uwh` :
  ```powershell
  .\uwh.cmd -Resume <id>
  ```
- Les états intermédiaires sont conservés 30 jours. Ensuite, l'exécution ne peut plus être reprise – relancez-la.

### Droits d'administrateur d'un autre compte

Si Windows demande un **nom et un mot de passe** d'administrateur et que vous saisissez un autre compte, l'exécution
a lieu sous cet autre compte. Alors :

- Les réponses sont illisibles : les étapes avec réponses échouent avec « Réponses illisibles - les droits
  d'administrateur venaient d'un autre compte. » Les réponses sont chiffrées pour le compte qui a lancé uwh.
- Les réglages pour « l'utilisateur connecté » (Ajuster l'Explorateur, Autodesk Fusion, programmes avec
  `scope: user`) vont à l'autre compte. Cela découle du fonctionnement de Windows et n'a **pas été testé** avec uwh.
- Après un redémarrage, la reprise attend la connexion de l'autre compte (également **non testé**).

Mieux : travaillez dans un compte qui est lui-même administrateur, et répondez « Oui » à la question de Windows.

### uwh se trouve sur un lecteur réseau

Cela fonctionne. Windows ne donne pas aux fenêtres administrateur les lecteurs réseau de l'utilisateur, uwh y utilise
donc le chemin réseau (`\\serveur\partage\…`). `-Doctor` l'affiche sous « Lecteur réseau ». Le compte qui a les
droits d'administrateur doit pouvoir lire et écrire sur ce partage.

### Questions et profils

- Une exécution sans surveillance ignore une étape dont une question n'a ni réponse ni proposition : « {0} est ignoré
  - Aucune réponse pour : {1} » dans l'avertissement, et l'étape compte comme un échec. Ajoutez la réponse au profil
  (`answers`), ou exécutez sans `-Unattended`.
- Les réponses secrètes ne sont jamais dans les profils. Dans une exécution sans surveillance, une telle étape est
  toujours ignorée – sauf si le catalogue a une proposition pour elle.

## Messages

### Au démarrage

| Message | Cause | Que faire |
|---|---|---|
| « Langue inconnue '{0}'. Langues disponibles : {1} » | `-Language` avec une autre valeur que de, en, fr, it, es. | Utilisez l'un des cinq codes. |
| « Identifiant d'exécution non valide. » | `-Resume` avec des caractères qu'un identifiant d'exécution n'a jamais. | Recopiez l'identifiant exactement depuis le message ou le nom de la tâche. |
| « Aucune exécution trouvée avec l'identifiant '{0}'. » | L'état intermédiaire de cette exécution n'existe pas (ou plus) : terminée, plus vieille que 30 jours, ou un autre dossier de données. | Relancez l'exécution. |
| « Catalogue : {0} » | Une entrée ou un fichier d'un catalogue contient une erreur ; {0} la nomme. L'entrée est laissée de côté. | Voir [Messages sur les fichiers du catalogue](#messages-sur-les-fichiers-du-catalogue). |
| « Aucune sélection. » | Aucune des entrées sélectionnées ne peut s'exécuter (toutes inconnues, par exemple). | Cochez des entrées qui existent. |
| « Le profil ne contient rien d'exécutable. » | Toutes les entrées du profil sont inconnues ou ne savent pas faire l'action. | Vérifiez les identifiants avec `-List`. |
| « Annulé. » | Vous avez répondu « Non » à « Commencer maintenant ? ». Rien n'a été modifié. | – |

### Menu et saisie

| Message | Cause | Que faire |
|---|---|---|
| « Aucun résultat. ESC efface la recherche. » | Aucune entrée ne correspond au mot cherché dans ce mode. | Échap, puis cherchez à nouveau, ou changez de mode. |
| « Veuillez répondre par o ou n. » | Une question oui/non a reçu une autre réponse. | Tapez o ou n (ou le mot de votre langue). |
| « Une réponse est nécessaire pour continuer. » / « Annuler avec Ctrl+C. » | Une question texte sans proposition a reçu une réponse vide. | Tapez une réponse. Ctrl+C quitte uwh ; rien n'a encore été installé. |

### Profils

| Message | Cause | Que faire |
|---|---|---|
| « Le profil '{0}' n'existe pas. » | Il n'y a pas de fichier `data\profiles\{0}.yaml`. En dessous, uwh liste les « Profils disponibles : », ou indique « Aucun profil pour le moment. » | Vérifiez le nom. Majuscules et minuscules n'ont pas d'importance. |
| « Le profil '{0}' est vide. » | Le fichier est vide ou ne contient que des commentaires. | Ajoutez `select:` avec des entrées. |
| « Le nom de profil '{0}' n'est pas autorisé. » | Le nom contient des caractères non autorisés, ou c'est un nom réservé comme CON. | « Autorisés : lettres, chiffres, espaces, - et _ (64 caractères au maximum). » |
| « Le profil '{0}' fait référence à lui-même. » | `extends` tourne en rond. | Supprimez un `extends`. |
| « Trop de profils imbriqués. » | Plus de cinq profils s'étendent les uns les autres. | Raccourcissez la chaîne. |
| « Entrée dans 'select' sans 'key'. » | Un bloc dans `select` n'a pas de ligne `key:`. | Ajoutez `key:` ou écrivez l'identifiant seul. |
| « L'entrée inconnue '{0}' est ignorée. » | Un identifiant du profil n'est pas dans le catalogue. | Vérifiez avec `-List`. Le dépôt qui contient cette entrée est-il activé ? |
| « '{0}' ne prend pas en charge l'action '{1}'. » | L'entrée {0} ne sait pas faire {1} (par exemple `uninstall` pour « .NET Frameworks »). | Changez `action`. |

### Questions

| Message | Cause | Que faire |
|---|---|---|
| « {0} est ignoré - {1} » avec {1} = « Aucune réponse pour : {0} » | Exécution sans surveillance, une question sans réponse et sans proposition. L'étape compte comme un échec. | Voir [Questions et profils](#questions-et-profils). |

### L'exécution

| Message | Cause | Que faire |
|---|---|---|
| « L'installation nécessite des droits d'administrateur. » | Information avant que Windows ne demande. | Répondez « Oui » dans la fenêtre de Windows. |
| « Impossible de continuer sans droits d'administrateur. » | La question de Windows a reçu « Non » ou a été fermée. Rien n'a été modifié. Code de sortie 2. | Relancez et répondez « Oui ». Ou ne sélectionnez que des entrées qui n'ont pas besoin de droits. |
| « Réponses illisibles - les droits d'administrateur venaient d'un autre compte. » | Voir [Droits d'administrateur d'un autre compte](#droits-dadministrateur-dun-autre-compte). | Relancez dans un compte administrateur. |
| « Ne figure plus dans le catalogue » | Une exécution interrompue reprend, mais l'entrée a disparu du catalogue (une mise à jour l'a retirée, ou son dépôt est désactivé). | Affiché dans le bilan final. Installez-la autrement, ou réactivez le dépôt. |

### Redémarrage

| Message | Cause | Que faire |
|---|---|---|
| « Windows doit redémarrer pour l'étape suivante. » / « Redémarrer maintenant et continuer automatiquement ensuite ? » | Une étape a besoin d'un redémarrage. | Enregistrez votre travail, puis Entrée. Ou « n » pour redémarrer plus tard vous-même. |
| « Windows redémarre dans 10 secondes... » | Le redémarrage suit. | Enregistrez votre travail maintenant. |
| « D'accord - uwh reprendra tout seul après le prochain redémarrage. » | Vous avez choisi de redémarrer plus tard. | Redémarrez quand cela vous convient, et connectez-vous avec le même compte. |
| « Redémarrage nécessaire - ignoré. Veuillez redémarrer plus tard vous-même. » | Le profil indique `reboot: never`. L'exécution continue. | Redémarrez Windows quand l'exécution est terminée. |
| « Reprise automatique impossible. Après le redémarrage :  uwh.cmd -Resume {0} » | La tâche planifiée n'a pas pu être créée. | Après le redémarrage, lancez la commande affichée dans `apps\cli-uwh`. |

### Résultats d'une étape

| Message | Badge | Signification |
|---|---|---|
| « Redémarrage nécessaire » | OK | Fait ; Windows doit redémarrer. |
| « Déjà installé » | INFO | winget a signalé un problème, mais le paquet est installé. |
| « Déjà à jour » | INFO | Rien à mettre à jour – ou la mise à jour a échoué, voir [plus haut](#la-mise-à-jour-indique-déjà-à-jour-alors-quune-version-plus-récente-existe). |
| « Non installé » | INFO | Mettre à jour ou Désinstaller quelque chose qui n'est pas installé. |
| « Déjà activé » / « Non activé » | INFO | La fonctionnalité Windows est déjà activée / déjà désactivée. |
| « Déjà présent » / « Absent » | INFO | Le composant Windows ou le module PowerShell est déjà là / n'est pas là. |

| Message | Cause | Que faire |
|---|---|---|
| « winget est absent. Veuillez installer "App Installer" depuis le Microsoft Store. » | winget n'a été trouvé ni dans le chemin de recherche ni dans le dossier des applications Windows. | Voir [winget est absent](#winget-est-absent). |
| « L'action '{0}' n'est pas disponible ici. » | Le mode d'installation ne sait pas faire cette action (par exemple Mettre à jour pour une fonctionnalité Windows). | Utilisez une autre action. |
| « {texte} (Code {0}) » ou « winget renvoie le code {0} » | winget a échoué. Le texte est la dernière ligne écrite par winget ; sans elle, seulement le code. | Voir [Un programme ne s'installe pas](#un-programme-ne-sinstalle-pas). |
| « Lien https non valide. » | Téléchargement direct avec une adresse qui n'est pas en https. | Corrigez `url` dans l'entrée. |
| « La somme de contrôle ne correspond pas. Téléchargement rejeté. » | Le fichier téléchargé n'est pas celui que décrit l'entrée. Rien n'a été lancé. | Téléchargement modifié chez l'éditeur : l'entrée a besoin d'un nouveau `sha256`. Si vous ne vous attendiez à aucun changement, ne faites pas confiance au fichier. |
| « Le programme d'installation renvoie le code {0} » | Le programme d'installation téléchargé s'est terminé avec ce code. | Cherchez la signification du code pour ce programme ; vérifiez `args`. |
| « Fournisseur NuGet manquant : {0} » | Les modules PowerShell ont besoin du fournisseur NuGet, et il n'a pas pu être installé. | Vérifiez la connexion Internet ; essayez `Install-PackageProvider -Name NuGet` à la main. |
| « Script introuvable : {0} » | Le fichier du script n'est ni à côté du catalogue ni dans son dossier `scripts\`. | Placez le fichier là, ou corrigez `file`. |
| « Le script renvoie le code {0} » | Le script a échoué sans texte d'erreur. | Regardez les lignes `[OUT]` du journal. |
| « {texte} (Code {0}) » | Un script a échoué ; le texte est la première ligne significative de sa sortie d'erreur. | Lisez le texte ; la sortie complète est dans le journal. |

### Messages sur les fichiers du catalogue

Ils apparaissent au démarrage sous la forme « Catalogue : … » et sous « Entrées erronées » dans `-Doctor`. La plupart
commencent par l'identifiant de l'entrée, et pour vos propres dépôts par le nom du dépôt.

| Message | Cause | Que faire |
|---|---|---|
| « Catalogue introuvable : {0} » | `assets\catalog.yaml` manque – l'installation est endommagée. | Réinstallez uwh ([installation.md](installation.md#réinstaller)). |
| « Le catalogue n'a pas de section 'scripts'. » | Le catalogue de uwh n'a pas de `scripts:`. | Réinstallez uwh. |
| « L'entrée est vide. » | Une entrée n'a aucun champ. | Ajoutez les champs ou supprimez l'identifiant. |
| « L'identifiant '{0}' contient des caractères non autorisés. » | Un identifiant, un `id` ou un paquet dans `with` contient des caractères autres que lettres, chiffres et `. _ ~ + -` (identifiants d'entrée : lettres, chiffres, espaces, `-`, `_`). | Corrigez le nom. |
| « Le champ 'provider' est absent. » | L'entrée n'a pas de `provider`. | Ajoutez-en un ([settings.md](settings.md#champs-dune-entrée)). |
| « provider '{0}' inconnu. » | `provider` a une valeur que uwh ne connaît pas. | winget, msstore, feature, capability, url, psmodule ou script. |
| « Le champ 'id' est absent pour le provider '{0}'. » | winget, msstore, feature, capability et psmodule ont besoin d'un `id`. | Ajoutez `id`. |
| « Le champ 'url' est absent ou n'est pas un lien https. » | Provider url sans adresse https valide. | Corrigez `url`. |
| « Le champ 'sha256' est absent ou non valide - rien n'est téléchargé sans somme de contrôle. » | Provider url sans somme de contrôle valide (64 caractères 0–9, A–F). | Ajoutez la somme de contrôle : `Get-FileHash <fichier>` dans PowerShell. |
| « Le champ 'file' est absent pour le provider 'script'. » | Provider script sans `file`. | Ajoutez `file: nom.ps1`. |
| « Le nom de fichier '{0}' ne doit pas contenir de chemin. » | `file` contient `\`, `/` ou `..`. | Seulement le nom du fichier. |
| « Le nom de fichier '{0}' doit se terminer par .ps1. » | `file` n'est pas un script PowerShell. | Renommez. |
| « Le champ 'scope' doit valoir 'machine' ou 'user'. » | Une autre valeur dans `scope`. | Corrigez. |
| « Action sans 'name'. » | Un bloc dans `actions` n'a pas de `name:`. | Ajoutez `name: install` (ou update, uninstall). |
| « Question sans 'variable'. » | Une question dans `prompts` n'a pas de `variable:`. | Ajoutez-la. |
| « Le nom de variable '{0}' n'est pas autorisé. » | Le nom de variable contient d'autres caractères que lettres, chiffres et `_`, ou commence par un chiffre. | Renommez-la. |
| « Type de question inconnu '{0}'. » | `type` ne vaut pas text, yesno ou secret. | Corrigez. |
| « Le champ 'with' ne fonctionne qu'avec le provider winget ou msstore. » | `with` dans une entrée d'un autre provider. | Retirez `with`, ou créez des entrées séparées. |
| « Le fichier '{0}' contient une erreur : {1} » | Un fichier YAML ne peut pas être lu ; {1} dit pourquoi. Un catalogue à vous ou `repo.yaml` est alors laissé de côté ; un profil ne s'exécute pas ; s'il s'agit du catalogue de uwh lui-même, uwh s'arrête (code de sortie 1). | Corrigez la ligne indiquée dans {1}. |
| « La ligne {0} contient une tabulation. YAML n'accepte que des espaces. » | Un caractère de tabulation dans le fichier. | Remplacez les tabulations par des espaces. |
| « Ligne {0} : '{1}' n'est pas une entrée valide. » | Une ligne sans `nom: valeur` là où il en faut une. | Vérifiez les deux-points et l'indentation ([settings.md](settings.md#modifier-les-fichiers)). |

### Vos propres dépôts

| Message | Cause | Que faire |
|---|---|---|
| « L'identifiant contient des caractères non autorisés. » | La clé d'un dépôt dans `repo.yaml` contient d'autres caractères que lettres, chiffres, espaces, `-`, `_`. | Renommez-la. |
| « path '{0}' doit être un simple nom de dossier. » | `path` contient un séparateur de dossiers ou d'autres caractères. | Seulement un nom de dossier : le dépôt se trouve toujours dans `data\`. |
| « path '{0}' est réservé à uwh. » | `path` vaut `profiles`, `keys`, `state` ou `logs`. | Choisissez un autre nom. |
| « url '{0}' n'est pas une adresse autorisée (https, ssh, git@... ou file:///). » | Par exemple `http://`. | Utilisez https ou ssh. |
| « auth_method '{0}' n'existe pas. » | Une autre valeur que none, ssh, https_token, https_basic. | Corrigez. |
| « git est absent - vos dépôts sur le réseau ne sont pas récupérés. Les dépôts locaux fonctionnent toujours. » | Un dépôt a une `url`, mais git n'est pas installé. | Installez git (par exemple avec uwh : catégorie Développement), ou remplissez le dossier à la main. |
| « Récupération de votre dépôt '{0}'... » / « Mise à jour de votre dépôt '{0}'... » | Information au démarrage. | – |
| « Impossible de récupérer votre dépôt '{0}'. Vérifiez l'adresse et l'accès dans config\repo.yaml. » | `git clone` a échoué après toutes les tentatives. | Vérifiez `url`, les droits d'accès, la clé ou le jeton. Essayez `git clone <url>` à la main. |
| « Impossible de mettre à jour votre dépôt '{0}' - uwh continue avec la copie existante. » | `git pull` a échoué – pas de réseau, ou des modifications locales dans le dossier du dépôt. | Rien d'urgent. Pour remettre au propre, supprimez le dossier ; il sera récupéré à nouveau au prochain démarrage. |

Dans `-Doctor`, un dépôt peut afficher : « désactivé » (non activé), « dossier absent » (pas encore récupéré, ou un
dépôt local sans son dossier), « pas de config.yaml » (le dossier n'a pas de fichier de catalogue), « {0} entrée(s) »,
« , remplace {0} entrée(s) uwh ».

### Mise à jour automatique

| Message | Cause | Que faire |
|---|---|---|
| « Téléchargement de la nouvelle version {0} (actuelle : {1})... » | Une version plus récente est sur GitHub. | Attendez. |
| « Mis à jour vers la version {0}. » | Fait ; uwh redémarre. | – |
| « Échec de la mise à jour - uwh continue avec la version actuelle. » | Le téléchargement ou la copie a échoué (pas de réseau, dossier verrouillé, plus d'espace disque). | Rien d'urgent – uwh réessaie au prochain démarrage. Si l'échec se répète : réinstallez. |

### Vérification du système

| Message | Cause | Que faire |
|---|---|---|
| « ABSENT » à côté de winget, et « winget est absent. Installez "App Installer" depuis le Microsoft Store. » | Pas de winget. Code de sortie 1. | Voir [winget est absent](#winget-est-absent). |
| « absent - vos dépôts seulement en dossier local » à côté de git | git n'est pas installé. | Nécessaire seulement pour vos propres dépôts sur un serveur. |
| « ERREUR : {0} » à côté de Catalogue | Le catalogue ne peut pas être lu du tout. | Lisez {0} ; s'il s'agit du catalogue de uwh, réinstallez uwh. |

### Messages de l'installeur

L'installeur (`tools\uwh\install.ps1`) affiche « L'installation a échoué. » puis l'un de ces messages, plus « Détails
techniques : … » :

| Message | Cause | Que faire |
|---|---|---|
| « Il faut au moins Windows PowerShell 5.1. » | Un Windows PowerShell très ancien. | Mettez Windows à jour. |
| « uwh est introuvable à l'adresse indiquée. » – « Causes possibles : » – « le dépôt n'est pas (encore) public » – « l'adresse dans le script n'est plus à jour » | L'adresse de téléchargement renvoie « introuvable » (404). | Vérifiez l'adresse, ou utilisez le ZIP de la version. |
| « L'accès a été refusé. Le dépôt n'est probablement pas public. » | Le serveur refuse (401/403). | Utilisez le ZIP de la version. |
| « Pas de connexion à Internet, ou le serveur est injoignable. » | Pas de résolution de noms – pas de réseau. | Vérifiez la connexion ; ou utilisez `-Quelle` avec un ZIP. |
| « La connexion sécurisée n'a pas pu être établie. » – « C'est souvent dû à un pare-feu ou à un antivirus qui analyse la connexion. » | TLS a échoué. | Demandez à la personne qui gère le pare-feu ou l'antivirus. |
| « L'écriture dans le dossier cible a été refusée. » – « uwh est-il ouvert ? Si oui, veuillez d'abord le fermer. » | Des fichiers du dossier cible sont verrouillés ou protégés. | Fermez uwh, réessayez. |
| « L'archive ne contient aucun dossier. » | Le fichier ZIP n'est pas une archive uwh. | Utilisez un ZIP de GitHub ou des releases. |
| « Veuillez vérifier la connexion Internet et réessayer. » | Tout autre problème. | Lisez les détails techniques. |

Autres lignes de l'installeur : « Téléchargement de uwh... », « Récupération de uwh depuis {0} ... », « Installé dans :
{0} », « Raccourci créé sur le Bureau. », « Le raccourci n'a pas pu être créé. » (uwh fonctionne quand même ;
démarrez-le avec `uwh.cmd`), « Démarrage de uwh... », « Pour démarrer :  {0} » (avec `-KeinStart`). La description du
raccourci est « uwh - choisir et installer des logiciels ».

### Messages des scripts intégrés

Ils apparaissent après ERREUR, ou en gris après OK.

**Ajuster l'Explorateur**

| Message | Signification |
|---|---|
| « Extensions de fichiers : affichées » / « Extensions de fichiers : masquées » | ce qui a été réglé |
| « Fichiers cachés : affichés » / « Fichiers cachés : masqués » | ce qui a été réglé |
| « Prend effet à la prochaine connexion ou au redémarrage de l'Explorateur. » | déconnectez-vous puis reconnectez-vous |
| « Action inconnue '{0}'. » | le script a été appelé avec une autre action que install – possible seulement à la main |

**Mode d'alimentation**

| Message | Signification / que faire |
|---|---|
| « Mode d'alimentation : {0} » | le mode désormais actif : Utilisation normale, Performances élevées ou Économies d'énergie |
| « Écran : reste allumé » / « Écran éteint après : {0} minutes » | le délai de l'écran qui a été réglé |
| « Délai de l'écran inchangé (aucun nombre valide indiqué). » | la réponse n'était pas un nombre entier de 0 ou plus |
| « Mode inconnu '{0}'. Possible : 1, 2 ou 3. » | mauvaise réponse à la question du mode – répondez 1, 2 ou 3 |
| « Le mode d'alimentation n'a pas pu être défini. Il est peut-être verrouillé sur cet appareil. » | `powercfg` a refusé, souvent parce qu'une stratégie d'entreprise impose le mode |
| « Action inconnue '{0}'. » | possible seulement à la main |

Les deux erreurs sur le mode apparaissent précédées de « Invoke-Install : », par exemple « Invoke-Install : Mode
inconnu '9'. Possible : 1, 2 ou 3. (Code 1) ».

**WindowGrid**

| Message | Signification / que faire |
|---|---|
| « WindowGrid 1.3.1.1 est déjà installé. » | rien n'est téléchargé ; raccourci et démarrage automatique sont réglés à nouveau |
| « Téléchargement de WindowGrid 1.3.1.1... » / « Installé dans : {0} » | progression |
| « Démarre avec Windows (comptes administrateur). » / « Ne démarre pas avec Windows. » | la réponse sur le démarrage automatique |
| « Au premier démarrage, répondez Non à la question d'installation. » | la propre installation de WindowGrid donnerait à tous les utilisateurs l'accès en écriture à son dossier |
| « Échec du téléchargement : {0} » | trois tentatives ont échoué – vérifiez la connexion |
| « La somme de contrôle du téléchargement ne correspond pas. Abandon. » | le fichier chez Bitbucket a changé – ne l'utilisez pas ; rien n'a été installé |
| « WindowGrid supprimé. » | fait |
| « Des fichiers sont encore utilisés. Redémarrez Windows et désinstallez à nouveau. » | WindowGrid n'a pas pu être fermé complètement |
| « Action inconnue '{0}'. » | possible seulement à la main |

**Autodesk Fusion**

| Message | Signification / que faire |
|---|---|
| « Autodesk Fusion {0} est déjà installé. Il se met à jour à chaque démarrage. » | rien à faire |
| « Autodesk Fusion {0} est installé. » | fait |
| « Échec du téléchargement depuis Autodesk : {0} » | vérifiez la connexion |
| « Le programme de téléchargement n'est pas signé valablement par Autodesk. Annulé. » | le fichier téléchargé n'est pas digne de confiance ; rien n'a été lancé |
| « Fusion n'a pas été installé. Journal dans %LOCALAPPDATA%\Autodesk » | le programme de téléchargement a tourné, mais Fusion n'est pas enregistré ensuite – voir le journal d'Autodesk à cet endroit |
| « Autodesk Fusion n'est pas installé. » | Désinstaller : rien à faire |
| « Autodesk Fusion a été supprimé. » | fait |
| « Impossible de supprimer Fusion. Est-il encore ouvert ? » | fermez Fusion et réessayez |
| « Le programme de désinstallation de Fusion (streamer.exe) est introuvable. » | supprimez Fusion via Paramètres Windows → Applications |
| « Action inconnue '{0}'. » | possible seulement à la main |

**VMware Workstation Pro**

| Message | Signification / que faire |
|---|---|
| « Aucun installeur VMware dans Téléchargements. » | téléchargez d'abord l'installeur ([usage.md](usage.md#vmware-workstation-pro-vmwareworkstation)) |
| « Installeur sans signature VMware valide - non lancé. » | le fichier ne vient pas de VMware ou de Broadcom, ou il est endommagé – téléchargez-le à nouveau |
| « L'installation de VMware s'est terminée avec le code {0}. » | l'installation a échoué ; le code vient de l'installeur de VMware |
| « VMware Workstation installé (build {0}). » | fait |
| « VMware Workstation est déjà installé (build {0}). » | le même build ou un plus récent est déjà là |
| « VMware Workstation désinstallé. » / « VMware Workstation n'est pas installé. » | Désinstaller : fait / rien à faire |
| « Action inconnue '{0}'. » | possible seulement à la main |

## Codes de sortie

Ce que uwh renvoie en se terminant – utile pour les scripts qui appellent uwh :

| Code | Signification |
|---|---|
| 0 | Tout a fonctionné, ou il n'y avait rien à faire ; aussi après « Annulé. », après avoir quitté le menu, et après `-Version`, `-List` et `-Doctor` avec winget. |
| 1 | Au moins une étape a échoué ; ou une erreur inattendue ; ou `-Doctor` sans winget. |
| 2 | Mauvaise utilisation : langue inconnue, identifiant d'exécution non valide ou inconnu, un problème avec le profil, rien à exécuter, droits d'administrateur refusés. |

Quand une deuxième fenêtre avec droits d'administrateur a effectué l'exécution, uwh se termine avec le code de cette
fenêtre. Après une mise à jour automatique, avec le code du uwh redémarré.

Une erreur inattendue affiche son message après ERREUR. Les détails techniques vont dans le journal sous `TRAP` – si
l'exécution a déjà un journal.

## Limites connues

- En mode Mettre à jour, une mise à jour en échec ressemble à « Déjà à jour » (voir plus haut).
- Le journal d'une exécution commence avec le plan ; les problèmes de mise à jour ou de vos propres dépôts survenus
  avant ne sont qu'à l'écran.
- Une exécution interrompue peut être reprise pendant 30 jours.
- Les questions ne servent qu'aux scripts ; les réponses ne sont pas transmises à winget.
- L'installeur et la mise à jour automatique téléchargent tout le projet (environ 20 Mo, ulh pour Linux compris) et
  copient aussi les fichiers de ulh.
