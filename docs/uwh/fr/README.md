# uwh - unknown windows helper

[![Platform](https://img.shields.io/badge/platform-Windows-0078D6?logo=windows&logoColor=white)](#)
[![License: MIT](https://img.shields.io/badge/License-MIT-green.svg)](../../../LICENSE)
[![Donate with PayPal](https://img.shields.io/badge/Donate-PayPal-00457C?logo=paypal&logoColor=white)](https://www.paypal.com/donate/?hosted_button_id=6CDEVZGJWTNQQ)

[English](../README.md) · [Deutsch](../de/README.md) · **Français** · [Italiano](../it/README.md) · [Español](../es/README.md)

Choisissez des logiciels pour Windows et installez-les en une seule fois. La
sélection peut être enregistrée comme profil et rejouée sur le PC suivant.
L'équivalent Windows de [ulh](../../ulh/README.md).

**Documentation complète** en français : [index.md](index.md) – autres langues : [../index.md](../index.md).

| Dossier | Rôle | Langage | Démarrage | Construction |
|---|---|---|---|---|
| `apps/cli-uwh` | choisir et installer des logiciels | PowerShell 5.1 | `apps\cli-uwh\uwh.cmd` | `tools\uwh\build.ps1` (tests + archive de la version) |

## Démarrer en 3 étapes

1. Ouvrez **PowerShell** : menu Démarrer, tapez `PowerShell`, Entrée.
2. Collez cette ligne, Entrée :
   ```powershell
   irm https://raw.githubusercontent.com/sorglos-it/unknown-helper/main/tools/uwh/install.ps1 | iex
   ```
3. Ensuite, un double-clic sur **uwh** sur le bureau suffit.

Vous avez déjà une copie du dossier – par exemple `uwh-<version>.zip` tiré des
[versions publiées](https://github.com/sorglos-it/unknown-helper/releases),
décompressé ? Alors un double-clic sur **`apps\cli-uwh\uwh.cmd`** suffit.

## Utilisation

uwh parle français, allemand, anglais, italien et espagnol – la même langue que
Windows. `L` change la langue, et uwh retient ce choix.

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

| Touche | Action |
|---|---|
| Flèches | monter et descendre |
| Espace | cocher et décocher |
| Entrée | continuer |
| `/` | chercher |
| `A` | tout cocher ou tout décocher |
| `P` | charger un profil |
| `M` | mode : Installer → Mettre à jour → Désinstaller |
| `L` | langue : Deutsch → English → Français → Italiano → Español |
| Échap | quitter |

Une langue fixe pour une exécution, par exemple le français : `.\uwh.cmd -Language fr`.

Toutes les questions viennent d'abord. Ensuite, tout se déroule seul, même
au-delà d'un redémarrage.

## Profils

Après la sélection, uwh demande s'il faut l'enregistrer comme profil. Pour
relancer un profil enregistré, par exemple « Office », dans le dossier
`apps\cli-uwh` :

```powershell
.\uwh.cmd -Profile Office
```

Les profils se trouvent dans `apps\cli-uwh\data\profiles\`. Les mots de passe ne
sont jamais enregistrés.

## Vos propres programmes

Ajoutez-les dans `apps\cli-uwh\data\eigene\config.yaml` – le haut du fichier
explique comment. Les traductions sont facultatives : `description` vaut pour
toutes les langues, `descriptionDE`, `descriptionFR`, etc. la remplacent.
`apps\cli-uwh\data\` et `apps\cli-uwh\config\` vous appartiennent : une mise à
jour d'uwh n'y touche jamais.

Plusieurs PC ou une équipe : vos propres dépôts via git, listés dans
`apps\cli-uwh\config\repo.yaml` – comme avec ulh.

## En cas de problème

Dans le dossier `apps\cli-uwh` :

```powershell
.\uwh.cmd -Doctor
```

Les journaux se trouvent dans `apps\cli-uwh\data\logs\`.

Nécessite Windows 10 ou 11 et winget (inclus dans Windows 11 ; sous Windows 10,
il arrive avec « App Installer » du Microsoft Store).

## Faire un don via PayPal

Si uwh vous fait gagner du temps pour préparer un PC, un don est le bienvenu.
Merci !

[![Donate with PayPal](https://img.shields.io/badge/Donate-PayPal-00457C?logo=paypal&logoColor=white&style=for-the-badge)](https://www.paypal.com/donate/?hosted_button_id=6CDEVZGJWTNQQ)

## Licence

[MIT](../../../LICENSE)
