# uwh - unknown windows helper

[![Platform](https://img.shields.io/badge/platform-Windows-0078D6?logo=windows&logoColor=white)](#)
[![License: MIT](https://img.shields.io/badge/License-MIT-green.svg)](../../../LICENSE)
[![Donate with PayPal](https://img.shields.io/badge/Donate-PayPal-00457C?logo=paypal&logoColor=white)](https://www.paypal.com/donate/?hosted_button_id=6CDEVZGJWTNQQ)

[English](../README.md) · [Deutsch](../de/README.md) · [Français](../fr/README.md) · [Italiano](../it/README.md) · **Español**

Elige software para Windows e instálalo todo de una vez. La selección se puede
guardar como perfil y repetir en el siguiente PC.
El equivalente para Windows de [ulh](../../ulh/README.md).

**Documentación completa** en español: [index.md](index.md) – otros idiomas: [../index.md](../index.md).

| Carpeta | Propósito | Lenguaje | Inicio | Compilación |
|---|---|---|---|---|
| `apps/cli-uwh` | elegir e instalar software | PowerShell 5.1 | `apps\cli-uwh\uwh.cmd` | `tools\uwh\build.ps1` (pruebas + zip de la versión) |

## Empezar en 3 pasos

1. Abre **PowerShell**: menú Inicio, escribe `PowerShell`, Intro.
2. Pega esta línea, Intro:
   ```powershell
   irm https://raw.githubusercontent.com/sorglos-it/unknown-helper/main/tools/uwh/install.ps1 | iex
   ```
3. A partir de entonces, basta con hacer doble clic en **uwh** en el escritorio.

¿Ya tienes una copia de la carpeta – por ejemplo `uwh-<version>.zip` de las
[versiones publicadas](https://github.com/sorglos-it/unknown-helper/releases),
descomprimida? Entonces basta con hacer doble clic en **`apps\cli-uwh\uwh.cmd`**.

## Uso

uwh habla español, inglés, alemán, francés e italiano – el mismo idioma que
Windows. `L` cambia el idioma, y uwh recuerda la elección.

```text
+============================================================================+
|  uwh - unknown windows helper                                    v0.3.0.0  |
+============================================================================+
|  ¿Qué instalar?                                                            |
+============================================================================+
|                                                                            |
|  ESENCIALES                                                                |
|    [x] 7-Zip                    Comprime y extrae archivos                 |
|  > [ ] Everything               Encuentra archivos al instante             |
|    [x] Notepad++                Editor de texto                 instalado  |
|                                                                            |
+============================================================================+
|  Flechas Mover   ESPACIO Marcar   INTRO Siguiente   / Buscar   ESC Salir   |
|  A Marcar todos  P Cargar perfil  M Modo: Instalar     L Idioma: Español   |
|                                                         2 seleccionado(s)  |
+============================================================================+
```

| Tecla | Acción |
|---|---|
| Flechas | arriba y abajo |
| Espacio | marcar y desmarcar |
| Intro | continuar |
| `/` | buscar |
| `A` | marcar o desmarcar todos |
| `P` | cargar un perfil |
| `M` | modo: Instalar → Actualizar → Desinstalar |
| `L` | idioma: Deutsch → English → Français → Italiano → Español |
| Esc | salir |

Un idioma fijo para una ejecución, por ejemplo francés: `.\uwh.cmd -Language fr`.

Todas las preguntas van primero. Después todo sigue solo, incluso tras un
reinicio.

## Perfiles

Tras la selección, uwh pregunta si guardarla como perfil. Para volver a ejecutar
un perfil guardado, por ejemplo «Office», en la carpeta `apps\cli-uwh`:

```powershell
.\uwh.cmd -Profile Office
```

Los perfiles se guardan en `apps\cli-uwh\data\profiles\`. Las contraseñas nunca
se guardan.

## Tus propios programas

Añádelos en `apps\cli-uwh\data\eigene\config.yaml` – al principio del archivo se
explica cómo. Las traducciones son opcionales: `description` vale para todos los
idiomas, `descriptionDE`, `descriptionFR`, etc. la sustituyen.
`apps\cli-uwh\data\` y `apps\cli-uwh\config\` son tuyos: una actualización de uwh
nunca los toca.

Varios PC o un equipo: tus propios repositorios por git, listados en
`apps\cli-uwh\config\repo.yaml` – igual que con ulh.

## Si algo sale mal

En la carpeta `apps\cli-uwh`:

```powershell
.\uwh.cmd -Doctor
```

Los registros están en `apps\cli-uwh\data\logs\`.

Necesita Windows 10 u 11 y winget (incluido en Windows 11; en Windows 10 viene
como «App Installer» de Microsoft Store).

## Donar con PayPal

Si uwh te ahorra tiempo al preparar un PC, una donación es muy bienvenida.
¡Gracias!

[![Donate with PayPal](https://img.shields.io/badge/Donate-PayPal-00457C?logo=paypal&logoColor=white&style=for-the-badge)](https://www.paypal.com/donate/?hosted_button_id=6CDEVZGJWTNQQ)

## Licencia

[MIT](../../../LICENSE)
