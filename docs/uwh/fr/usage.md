# Utilisation

## Démarrer uwh

- Double-cliquez sur le raccourci **uwh** du Bureau (créé par l'installeur), ou
- double-cliquez sur `uwh.cmd` dans le dossier `apps\cli-uwh`, ou
- dans PowerShell ou l'invite de commandes, dans le dossier `apps\cli-uwh` : `.\uwh.cmd`, suivi d'options si vous le
  souhaitez (voir [Options de ligne de commande](#options-de-ligne-de-commande)).

`uwh.cmd` démarre Windows PowerShell avec « ExecutionPolicy Bypass ». Ainsi, Windows ne bloque pas les scripts de uwh,
et il n'y a rien à changer dans Windows pour cela.

Au démarrage, uwh

1. met à jour vos propres dépôts et lui-même, s'il y a du nouveau (voir [installation.md](installation.md#mises-à-jour)),
2. affiche « Un instant - recherche des programmes installés... » pendant qu'il demande à winget ce qui est installé,
3. ouvre le menu.

## Le menu

```text
+============================================================================+
|  uwh - unknown windows helper                                    v0.3.0.0  |
+============================================================================+
|  Que voulez-vous installer ?                                               |
+============================================================================+
|                                                                            |
|  ESSENTIELS                                                                |
|    [x] 7-Zip                    Crée et extrait des archives               |
|  > [ ] Everything               Trouve les fichiers aussitôt               |
|    [x] Notepad++                Éditeur de texte                installé   |
|                                                                            |
+============================================================================+
|  Flèches Déplacer  ESPACE Cocher  ENTRÉE Suivant  / Chercher  ESC Quitter  |
|  A Tout (dé)cocher  P Profils  M Mode: Installer      L Langue: Français   |
|                                                          2 sélectionné(s)  |
+============================================================================+
```

De haut en bas :

- **En-tête :** nom et version de uwh.
- **Question :** ce que fait le mode actuel – « Que voulez-vous installer ? », « Que voulez-vous mettre à jour ? » ou
  « Que voulez-vous désinstaller ? ». Pendant une recherche, elle affiche à la place « Recherche : … » avec le mot
  cherché.
- **Liste :** les entrées, groupées par catégorie (noms de catégories en majuscules), triées par nom. Sur chaque
  ligne :
  - `>` marque le curseur,
  - `[x]` signifie coché, `[ ]` non coché,
  - le nom et une courte description,
  - **installé** si le programme est déjà présent. Cela ne fonctionne que pour les programmes de winget et du
    Microsoft Store, et seulement dans une fenêtre assez large (environ 73 caractères).
- **Touches** en bas, le mode actuel, la langue et le nombre d'entrées cochées (« 2 sélectionné(s) »).

Le cadre fait au plus 78 caractères de large et se rétrécit dans les fenêtres étroites (jusqu'à 46 caractères). Les
noms et descriptions trop longs se terminent par un point. Si la liste est plus longue que la fenêtre, elle défile
avec le curseur.

À l'ouverture du menu, uwh a déjà coché les entrées recommandées qui ne sont pas encore installées. Dans la version
0.3.0.0, ce sont 7-Zip, Notepad++, Windows Terminal, Mozilla Firefox et VLC media player.

### Touches

| Touche | Effet |
|---|---|
| Flèche haut / flèche bas | Déplacer le curseur d'une entrée. |
| Page précédente / page suivante | Déplacer le curseur de cinq entrées. |
| Début / Fin | Aller à la première / dernière entrée. |
| Espace | Cocher ou décocher l'entrée sous le curseur. |
| Entrée | Continuer avec les entrées cochées. Tant que rien n'est coché, Entrée ne fait rien. |
| `/` | Rechercher : tapez un mot en bas (« Rechercher : ») et appuyez sur Entrée. Entrée sans mot met fin à la recherche. |
| `A` | Cocher toutes les entrées de la liste. Si elles sont déjà toutes cochées, les décocher toutes. Pendant une recherche, cela ne concerne que les résultats. |
| `P` | Charger un profil enregistré (voir [plus bas](#charger-un-profil-dans-le-menu)). |
| `M` | Changer de mode : Installer → Mettre à jour → Désinstaller → Installer … Le changement efface toutes les coches. |
| `L` | Changer de langue : Deutsch → English → Français → Italiano → Español → Deutsch … Les coches restent. uwh retient la langue pour le prochain démarrage (dans `config\settings.yaml`). |
| Échap | Pendant une recherche : terminer la recherche. Sinon : quitter uwh. |

Les lettres fonctionnent en minuscules et en majuscules.

### Recherche

La recherche trouve chaque entrée dont le nom, l'identifiant, la description ou la catégorie contient le mot – dans
la langue affichée et dans le texte de base anglais. Majuscules et minuscules n'ont pas d'importance. Exemple :
appuyez sur `/`, tapez `pdf`, appuyez sur Entrée.

Si rien ne correspond, la liste affiche « Aucun résultat. ESC efface la recherche. »

### Modes

| Mode | Ce qu'il affiche |
|---|---|
| Installer | chaque entrée qui peut être installée |
| Mettre à jour | seulement les entrées qui peuvent être mises à jour : programmes de winget et du Microsoft Store, modules PowerShell |
| Désinstaller | seulement les entrées qui peuvent être supprimées |

Les entrées qui ne savent pas faire ce que fait le mode n'apparaissent pas dans ce mode. Exemples : « .NET
Frameworks » et « C++ Runtimes » ne peuvent pas être supprimés avec uwh, car d'autres programmes en ont besoin.
« Ajuster l'Explorateur » et « Mode d'alimentation » sont des réglages – ils n'existent que dans le mode Installer.

### Charger un profil dans le menu

`P` ouvre « Charger un profil » avec une liste numérotée des profils enregistrés et la ligne « Numéro (ou ENTRÉE pour
revenir) : ». Tapez le numéro et appuyez sur Entrée. Entrée sans numéro, ou un numéro absent de la liste, revient en
arrière.

Le profil remplace toutes les coches. Ses réponses servent de propositions pour les questions (voir plus bas). Les
options d'un profil (`unattended`, `continue_on_error`, `reboot`) ne comptent pas dans le menu – elles ne
s'appliquent que lorsqu'un profil est lancé avec `-Profile`.

S'il n'y a encore aucun profil, uwh affiche « Aucun profil pour le moment. » et comment en créer un : « Un profil se
crée dans le menu : sélectionner, puis confirmer "Enregistrer d'abord la sélection comme profil ?" avec o. » Puis
« Appuyez sur une touche pour continuer... ».

## Questions

Certaines entrées ont besoin de précisions. « Ajuster l'Explorateur », par exemple, demande s'il faut afficher les
extensions de fichiers. Toutes les questions viennent **avant** toute installation, sous le titre « Quelques
informations sont nécessaires » avec la ligne « Ensuite, tout se déroule sans interruption. » Le nom de chaque entrée
figure au-dessus de ses questions.

Il y a trois sortes de questions :

| Sorte | Comment répondre |
|---|---|
| oui / non | `[O/n]` signifie : Entrée = oui. `[o/N]` signifie : Entrée = non. Oui, c'est o, oui, y, yes, j, ja, s, si, sí, sì ou true ; non, c'est n, non, no, nein ou false – dans toutes les langues de l'interface. Toute autre réponse : « Veuillez répondre par o ou n. » |
| texte | Une proposition entre crochets, comme `[15]`, est reprise avec Entrée. Sans proposition, une réponse est obligatoire : « Une réponse est nécessaire pour continuer. » et « Annuler avec Ctrl+C. » |
| secret | Pour les mots de passe. Ce que vous tapez n'est pas affiché. Les réponses secrètes ne sont jamais enregistrées dans un profil. |

Si un profil contient déjà une réponse, elle est affichée comme proposition.

## Récapitulatif et démarrage

Vient ensuite « Voici ce qui va être fait » : chaque entrée avec ce qui va lui arriver (installer, mettre à jour ou
désinstaller), le nombre d'étapes (« 1 étape », « 4 étapes ») et, le cas échéant :

- « Windows va demander les droits d'administrateur dans un instant. »
- « Un redémarrage peut être nécessaire - uwh reprend ensuite tout seul. »

Puis « Commencer maintenant ? ». Entrée signifie oui – sauf si quelque chose va être supprimé : Entrée signifie alors
non, pour que rien ne soit supprimé par erreur.

- **Non :** uwh demande « Enregistrer la sélection comme profil ? » (Entrée = non) et se termine par « Annulé. »
- **Oui :** uwh demande « Enregistrer d'abord la sélection comme profil ? » (Entrée = non), puis lance l'exécution.

### Enregistrer un profil

Après un oui à l'une des deux questions, uwh demande « Nom du profil : ».

- Autorisés : lettres (aussi accentuées, comme Büro ou Oficina), chiffres, espaces, `-` et `_`, 64 caractères au
  maximum, en commençant par une lettre ou un chiffre. Interdits : les noms que Windows réserve aux périphériques :
  CON, PRN, AUX, NUL, COM0 à COM9, LPT0 à LPT9.
- Un nom incorrect donne « Le nom de profil '…' n'est pas autorisé. » et « Autorisés : lettres, chiffres, espaces, -
  et _ (64 caractères au maximum). » – tapez-en alors un autre.
- Entrée sans nom : aucun profil n'est enregistré.
- Un profil du même nom est remplacé.

uwh affiche « Enregistré : … » avec le chemin du fichier. Ce que contient un profil :
[settings.md](settings.md#profils).

## L'exécution

### Droits d'administrateur

La plupart des programmes ont besoin des droits d'administrateur. Si uwh ne les a pas, il affiche « L'installation
nécessite des droits d'administrateur. » et Windows demande l'autorisation.

- **Oui :** une deuxième fenêtre uwh s'ouvre avec les droits d'administrateur et effectue l'exécution. La première
  fenêtre attend qu'elle soit terminée.
- **Non :** « Impossible de continuer sans droits d'administrateur. » Rien n'a été modifié. Appuyez sur une touche pour
  fermer.

Si vous donnez les droits avec un **autre** compte (nom et mot de passe d'un administrateur), lisez d'abord
[troubleshooting.md](troubleshooting.md#droits-dadministrateur-dun-autre-compte).

### Étapes

La fenêtre affiche « Installation en cours ». Pour chaque étape :

```text
> [2/5] Mozilla Firefox
  En cours - cela peut prendre quelques minutes...
   OK    Mozilla Firefox
```

- le numéro de l'étape et le nom,
- la remarque de l'entrée en gris, si elle en a une (par exemple « Version d'essai, payante après 40 jours. » pour
  WinRAR),
- « En cours - cela peut prendre quelques minutes... » – rien ne bouge pendant l'installation d'un programme. Ne
  fermez pas la fenêtre.
- le résultat :

| Badge | Signification | Texte après le nom |
|---|---|---|
| **OK** (vert) | fait | rien, ou « Redémarrage nécessaire » |
| **INFO** (bleu) | rien à faire | « Déjà installé », « Déjà à jour », « Non installé », « Déjà activé », « Non activé », « Déjà présent » ou « Absent » |
| **ERREUR** (rouge) | n'a pas fonctionné | la raison, par exemple la dernière ligne écrite par winget et son code |
| **ATTN** (jaune) | un avertissement, par exemple au sujet d'un redémarrage | l'avertissement |

Dans d'autres langues, les badges ont d'autres mots, mais les mêmes couleurs.

Les scripts affichent leur propre sortie en gris lorsqu'ils ont terminé.

Une étape en échec n'arrête pas l'exécution ; l'étape suivante suit. Un profil peut changer cela
(`continue_on_error: false`).

### Redémarrage

Certaines étapes demandent un redémarrage de Windows avant la suivante – les fonctionnalités Windows, par exemple.
uwh affiche alors « Windows doit redémarrer pour l'étape suivante. » et demande « Redémarrer maintenant et continuer
automatiquement ensuite ? » (Entrée = oui).

- **Oui :** « Windows redémarre dans 10 secondes... » – puis Windows redémarre. **Les programmes encore ouverts sont
  fermés sans confirmation. Enregistrez d'abord votre travail.** Une fois que vous vous reconnectez avec le même
  compte, uwh démarre tout seul et continue avec l'étape suivante, dans la même langue.
- **Non :** « D'accord - uwh reprendra tout seul après le prochain redémarrage. » L'exécution s'arrête ici. Quand
  vous redémarrez Windows vous-même plus tard, uwh reprend après votre connexion.

Si uwh ne peut pas mettre en place la reprise automatique, il affiche « Reprise automatique impossible. Après le
redémarrage :  uwh.cmd -Resume … » avec un identifiant d'exécution. Après le redémarrage, lancez vous-même cette
commande dans le dossier `apps\cli-uwh`.

Un profil peut décider à l'avance : ne jamais redémarrer, toujours demander, ou redémarrer sans demander (`reboot`,
voir [settings.md](settings.md#profils)). Sans question – dans une exécution sans surveillance, par exemple – uwh
redémarre sans demander, sauf si le profil indique `reboot: never`.

### Fin

```text
+============================================================================+
|  Terminé : 3 réussi(s), 1 sans changement, 1 en échec                      |
+============================================================================+

  Ce qui n'a pas fonctionné :
    - Bitdefender Antivirus: …

  Journal : C:\Users\Anna\AppData\Local\Programs\uwh\apps\cli-uwh\data\logs\uwh-20261202-140311.log
```

- **réussi(s) :** fait (OK),
- **sans changement :** rien à faire (INFO),
- **en échec :** n'a pas fonctionné, listé sous « Ce qui n'a pas fonctionné : » avec la raison,
- « … en attente » apparaît si des étapes n'ont pas été atteintes – après « Non » à la question du redémarrage, par
  exemple, ou quand un profil avec `continue_on_error: false` s'est arrêté sur une erreur.

« Journal : » indique où se trouve le journal de cette exécution (voir [how-it-works.md](how-it-works.md#journaux)).
Puis « Appuyez sur une touche pour quitter... ».

## Profils

Un profil est une sélection enregistrée avec ses réponses – par exemple « Office » pour chaque PC de bureau. Pour
l'exécuter sur un autre PC, tapez dans le dossier `apps\cli-uwh` :

```powershell
.\uwh.cmd -Profile Office
```

Il n'y a pas de menu. uwh pose les questions auxquelles le profil ne répond pas, affiche le récapitulatif, demande
« Commencer maintenant ? » et s'exécute.

Entièrement sans questions :

```powershell
.\uwh.cmd -Profile Office -Unattended
```

Ou avec `unattended: true` dans le profil. Il n'y a alors ni question, ni récapitulatif, ni « Appuyez sur une
touche ». Les questions sans réponse dans le profil reçoivent leur proposition du catalogue. Une étape qui n'a
toujours pas de réponse est ignorée et signalée (voir [troubleshooting.md](troubleshooting.md#questions-et-profils)).

**Vers un autre PC :** copiez le fichier du profil depuis `apps\cli-uwh\data\profiles\` dans le même dossier sur
l'autre PC. Les réponses secrètes ne sont pas dans le fichier – uwh les redemande, ou ignore l'étape dans une
exécution sans surveillance.

**Le profil d'exemple :** au premier démarrage, uwh crée le profil `beispiel` (« exemple ») : 7-Zip, Firefox,
Notepad++, VLC et « Ajuster l'Explorateur ». Essayez-le avec `.\uwh.cmd -Profile beispiel`.

Écrire des profils vous-même : [settings.md](settings.md#profils). Les identifiants de toutes les entrées :
`.\uwh.cmd -List`.

## Vos propres programmes

Les programmes absents du catalogue de uwh peuvent être ajoutés dans `apps\cli-uwh\data\eigene\config.yaml`. Ils
apparaissent alors dans le menu comme tous les autres. Comment : [settings.md](settings.md#vos-propres-programmes).
Pour plusieurs PC ou une équipe, il y a vos propres dépôts ([settings.md](settings.md#vos-propres-dépôts)).

## Options de ligne de commande

Pour `uwh.cmd` dans le dossier `apps\cli-uwh`. Majuscules et minuscules n'ont pas d'importance.

| Option | Effet |
|---|---|
| `-Profile <nom>` | Exécuter le profil `data\profiles\<nom>.yaml` sans le menu. |
| `-Unattended` | Avec `-Profile` : pas de questions, pas de récapitulatif, pas d'attente d'une touche. Sans `-Profile`, elle ne change ni le menu ni l'exécution. |
| `-Language <code>` | Utiliser cette langue pour ce démarrage seulement : `de`, `en`, `fr`, `it` ou `es`. Elle n'est pas enregistrée. |
| `-List` | Afficher toutes les entrées par catégorie, chacune avec son identifiant et sa description. Puis terminer. |
| `-Doctor` | Lancer la vérification du système (voir plus bas). Puis terminer. |
| `-Version` | Afficher la version, par exemple `uwh 0.3.0.0`. Puis terminer. |
| `-NoUpdate` | Démarrer sans recherche de mise à jour et sans mettre à jour vos propres dépôts. |
| `-NoScan` | Ne pas chercher les programmes installés. Le démarrage est plus rapide, mais le menu n'affiche pas « installé », et toutes les entrées recommandées sont cochées. |
| `-Resume <id>` | Reprendre une exécution interrompue. uwh l'utilise lui-même – pour la fenêtre administrateur et après un redémarrage. |
| `-StateDir <dossier>` | Conserver les états intermédiaires et les journaux des exécutions dans ce dossier au lieu de `data\`. uwh l'utilise lui-même, avec `-Resume`. |

Exemples :

```powershell
.\uwh.cmd -Language fr
```

```powershell
.\uwh.cmd -Profile Office -Unattended
```

```powershell
.\uwh.cmd -List
```

Ce que uwh renvoie en se terminant (code de sortie) : [troubleshooting.md](troubleshooting.md#codes-de-sortie).

## Vérification du système (-Doctor)

```powershell
.\uwh.cmd -Doctor
```

affiche sous le titre « Vérification du système » :

| Ligne | Ce qu'elle affiche |
|---|---|
| Windows | édition, numéro de build et type de processeur, par exemple `Microsoft Windows 11 Pro (Build 26100, AMD64)` |
| PowerShell | version de Windows PowerShell |
| Administrateur | « oui » si uwh tourne avec les droits d'administrateur, sinon « non » |
| winget | où se trouve winget, ou « ABSENT » |
| Langue | la langue et d'où elle vient : « (comme Windows) », « (choisie) » dans `config\settings.yaml`, ou « (en ligne de commande) » |
| Données | où sont conservés les états intermédiaires et les journaux |
| Dossier | où se trouve uwh |
| Lecteur réseau | seulement si uwh se trouve sur un lecteur réseau : « oui -> en administrateur, uwh utilise \\\\serveur\\… » (le chemin réseau qu'utilisent les fenêtres administrateur) |
| git | où se trouve git, ou « absent - vos dépôts seulement en dossier local » |
| Catalogue | par exemple « 94 entrées, 16 catégories » – ou « ERREUR : … » si le catalogue ne peut pas être lu |
| Vos dépôts | une ligne par dépôt : nom, « git » ou « local », et son état : « désactivé », « dossier absent », « pas de config.yaml » ou « 3 entrée(s) » (avec « , remplace 1 entrée(s) uwh » si certaines de ses entrées remplacent celles de uwh) |
| Entrées erronées : | chaque entrée qui contient une erreur, avec la raison. Ces entrées sont absentes du menu. |

À la fin, si winget est absent : « winget est absent. Installez "App Installer" depuis le Microsoft Store. »

## Contenu du catalogue

16 catégories, dans cet ordre : Essentiels, Navigateurs, Bureautique, Développement, Environnements d'exécution,
Impression 3D et CAO, Multimédia, ArtCraft, Jeux, Périphériques, Accès distant et réseau, Virtualisation,
Communication, Sécurité, Fonctionnalités Windows, Paramètres Windows. Vos propres catégories suivent à la fin.

La liste actuelle avec tous les identifiants :

```powershell
.\uwh.cmd -List
```

### Entrées avec une remarque

Ces entrées affichent une remarque en gris avant de s'exécuter (version 0.3.0.0) :

| Entrée | Remarque |
|---|---|
| WinRAR | Version d'essai, payante après 40 jours. |
| WindowGrid | Fonctionne uniquement dans les comptes administrateur. Désactivez sa mise à jour automatique non sécurisée. |
| DeepL | Un compte DeepL gratuit est nécessaire pour se connecter. |
| PhraseExpress | Gratuit pour un usage privé. Usage pro : licence payante requise. |
| AusweisApp | Nécessite un lecteur de cartes ou un smartphone NFC. |
| Docker Desktop | Nécessite WSL2. Sélectionnez-le aussi. |
| C++ Runtimes | Installe aussi les versions 2005-2013, qui ne reçoivent plus de mises à jour de sécurité. |
| .NET Frameworks | Installe aussi .NET 8, qui ne reçoit plus de mises à jour de sécurité. |
| Autodesk Fusion | Nécessite un compte Autodesk. Gratuit pour un usage privé, payant pour un usage pro. |
| EasyEDA Pro | Nécessite un compte EasyEDA gratuit pour l'activation. |
| Steam | Un compte Steam gratuit est nécessaire pour jouer. |
| Epic Games Launcher | Un compte Epic Games gratuit est nécessaire. |
| GOG Galaxy | Un compte GOG gratuit est nécessaire. |
| EA app | Un compte EA gratuit est nécessaire. |
| Ubisoft Connect | Un compte Ubisoft gratuit est nécessaire. |
| Battle.net | Un compte Battle.net gratuit est nécessaire. |
| Razer Synapse 4 | Ouvre l'installateur Razer. Cliquez sur Installer. |
| VMware Workstation Pro | Téléchargez d'abord l'installeur sur support.broadcom.com (compte gratuit) dans Téléchargements. |
| Bitdefender Antivirus | Nécessite des clics à l'installation et un compte Bitdefender. |
| Hyper-V | Disponible uniquement dans Windows Pro et Entreprise. |

« C++ Runtimes » et « .NET Frameworks » apportent d'autres paquets : les runtimes C++ 2005 à 2013 et le runtime
2015+ pour les programmes 32 bits, ainsi que .NET 8 et .NET 11. IrfanView est livré avec ses plugins.

## Les scripts intégrés

Cinq entrées ne sont pas des paquets mais de petits scripts fournis avec uwh (dans `apps\cli-uwh\assets\`).

### Ajuster l'Explorateur (`explorer`)

Catégorie Paramètres Windows. Mode Installer seulement (« Appliquer les réglages »). Pas de droits d'administrateur ;
il ne modifie que les réglages de l'utilisateur connecté.

| Question | Proposition |
|---|---|
| Toujours afficher les extensions ? | oui |
| Afficher les fichiers cachés ? | non |

Il affiche ce qu'il a réglé (« Extensions de fichiers : affichées », « Fichiers cachés : masqués » …) et « Prend effet
à la prochaine connexion ou au redémarrage de l'Explorateur. »

### Mode d'alimentation (`energie`)

Catégorie Paramètres Windows. Mode Installer seulement (« Définir le mode d'alimentation »). Nécessite les droits
d'administrateur.

| Question | Proposition |
|---|---|
| Mode : 1 = Utilisation normale, 2 = Performances élevées, 3 = Économies d'énergie | 1 |
| Éteindre l'écran après combien de minutes ? (0 = jamais) | 15 |

Le délai de l'écran s'applique sur secteur et sur batterie. Sans nombre valide, le délai reste tel quel (« Délai de
l'écran inchangé (aucun nombre valide indiqué). »). Les anciens profils avec les réponses `ausgewogen`,
`hoechstleistung` ou `energiesparen` fonctionnent toujours.

### WindowGrid (`windowgrid`)

Catégorie Essentiels. Installer et Désinstaller. Nécessite les droits d'administrateur. WindowGrid range les fenêtres
sur une grille avec la souris. Il ne fonctionne que dans les comptes administrateur.

- Télécharge WindowGrid 1.3.1.1 (la dernière version, de mai 2016) depuis l'espace de stockage de l'éditeur chez
  Bitbucket, vérifie le téléchargement avec une somme de contrôle fixe et place `WindowGrid.exe` dans
  `C:\Program Files\WindowGrid`, avec un raccourci dans le menu Démarrer pour tous les utilisateurs.
- Question « Démarrer WindowGrid avec Windows ? » (proposition : oui). Oui : une tâche planifiée « WindowGrid » le
  démarre à chaque connexion d'un administrateur, avec tous les droits. Non : cette tâche est supprimée.
- Au premier démarrage, WindowGrid pose une question sur sa propre installation. Répondez **Non** – uwh vous le
  rappelle : « Au premier démarrage, répondez Non à la question d'installation. »
- WindowGrid récupère ses propres mises à jour par une connexion non sécurisée (http). Désactivez cela dans
  WindowGrid.
- Désinstaller : ferme WindowGrid, supprime la tâche, le raccourci et le dossier.

### Autodesk Fusion (`fusion`)

Catégorie Impression 3D et CAO. Installer et Désinstaller ; pas de mise à jour – Fusion se met à jour lui-même à
chaque démarrage. Pas de droits d'administrateur : Fusion est installé pour l'utilisateur connecté seulement, comme le
téléchargement depuis autodesk.com.

- Télécharge le « Fusion Client Downloader » d'Autodesk, vérifie qu'il est valablement signé par Autodesk, Inc., et
  l'exécute sans fenêtres. L'étape ne compte comme faite que si Fusion est ensuite enregistré comme installé.
- Déjà installé : « Autodesk Fusion … est déjà installé. Il se met à jour à chaque démarrage. »
- Désinstaller : lance le programme de désinstallation de Fusion sans fenêtres.
- Un compte Autodesk est nécessaire. Gratuit pour un usage privé seulement.

### VMware Workstation Pro (`vmwareworkstation`)

Catégorie Virtualisation. Installer et Désinstaller. Nécessite les droits d'administrateur ; un redémarrage peut
suivre.

Broadcom ne fournit l'installeur qu'après connexion, uwh ne peut donc pas le télécharger :

1. Connectez-vous sur support.broadcom.com (compte gratuit) et téléchargez VMware Workstation Pro pour Windows dans
   votre dossier **Téléchargements**. Le fichier s'appelle par exemple `VMware-Workstation-Full-26H1-25388281.exe`.
2. Lancez uwh et cochez VMware Workstation Pro.

uwh prend le fichier avec le numéro de build le plus élevé (le nombre à la fin), ne le lance que s'il est valablement
signé par VMware ou Broadcom, et installe sans fenêtres. Il **accepte ainsi pour vous les conditions de licence de
VMware**, et désactive les mises à jour logicielles automatiques et la collecte de données de VMware. L'installeur ne
redémarre pas Windows lui-même ; si un redémarrage est nécessaire, uwh s'en charge.

Déjà installé avec le même build ou un build plus récent : « VMware Workstation est déjà installé (build …). »
Désinstaller : avec Windows Installer, sans fenêtres.
