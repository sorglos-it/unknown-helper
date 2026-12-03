# Instalación

## Requisitos

- **Windows 10 o Windows 11.**
- **Windows PowerShell 5.1.** Viene incluido en Windows 10 y 11. PowerShell 7 no hace falta: uwh siempre inicia el
  Windows PowerShell que trae Windows.
- **winget**, el gestor de paquetes de Windows. Viene con la aplicación «App Installer». Windows 11 lo tiene. En
  Windows 10, instala «App Installer» desde Microsoft Store si falta.
  Para comprobarlo, escribe `winget --version` en PowerShell – o inicia uwh con `-Doctor` (ver [usage.md](usage.md#comprobación-del-sistema--doctor)).
- **Internet** para la instalación, las actualizaciones y la mayoría de las instalaciones de programas.
- **Permisos de administrador** para la mayoría de los programas. Windows los pide una vez por ejecución.
- **git** solo si quieres descargar repos propios de un servidor (ver
  [settings.md](settings.md#repos-propios)). Sin git, todo lo demás funciona.

## Instalar con una línea (recomendado)

1. Abre **PowerShell**: menú Inicio, escribe `PowerShell`, pulsa Intro. No hacen falta permisos de administrador.
2. Pega esta línea y pulsa Intro:
   ```powershell
   irm https://raw.githubusercontent.com/sorglos-it/unknown-helper/main/tools/uwh/install.ps1 | iex
   ```
3. El instalador
   - descarga el estado actual del proyecto desde GitHub como archivo ZIP (git no hace falta),
   - lo descomprime en `%LOCALAPPDATA%\Programs\uwh` – por ejemplo `C:\Users\Anna\AppData\Local\Programs\uwh`,
   - crea el acceso directo **uwh** en el escritorio,
   - inicia uwh.

A partir de entonces, basta con hacer doble clic en **uwh** en el escritorio.

El instalador habla el idioma de Windows si es alemán, inglés, francés, italiano o español; si no, inglés.

Bueno saberlo: el archivo ZIP de GitHub contiene todo el proyecto, incluido ulh, el equivalente para Linux (unos
20 MB en total). uwh solo usa la carpeta `apps\cli-uwh`.

## Instalar desde el ZIP de una versión

Para una versión concreta, o para un PC sin acceso a Internet durante la instalación:

1. Descarga `uwh-<versión>.zip` de las [versiones publicadas](https://github.com/sorglos-it/unknown-helper/releases).
2. Descomprímelo, por ejemplo en `C:\Tools`.
3. Haz doble clic en `apps\cli-uwh\uwh.cmd` dentro de la carpeta descomprimida.

Así no se crea ningún acceso directo. uwh funciona desde esa carpeta y después se actualiza solo desde GitHub como
cualquier otra instalación, en cuanto tiene acceso a Internet (ver [Actualizaciones](#actualizaciones)).

Con acceso directo y en la carpeta habitual: inicia el instalador desde el ZIP descomprimido e indícale el ZIP como
origen. En PowerShell, dentro de la carpeta descomprimida:

```powershell
powershell -ExecutionPolicy Bypass -File tools\uwh\install.ps1 -Quelle C:\Downloads\uwh-0.3.0.0.zip
```

## Opciones del instalador

Estas opciones solo funcionan cuando el instalador se ejecuta como archivo, como en el ejemplo de arriba – no con
`irm … | iex`. Los nombres están en alemán: *Ziel* significa destino, *Quelle* significa origen.

| Opción | Qué hace | Predeterminado |
|---|---|---|
| `-Ziel <carpeta>` | Instalar en esta carpeta. | `%LOCALAPPDATA%\Programs\uwh` |
| `-Quelle <ZIP o dirección>` | Tomar uwh de este archivo ZIP en lugar de GitHub: un archivo local, una ruta de red como `\\servidor\recurso\uwh.zip`, o una dirección https. | la rama `main` en GitHub |
| `-KeineVerknuepfung` | No crear el acceso directo en el escritorio («sin acceso directo»). | se crea el acceso directo |
| `-KeinStart` | No iniciar uwh al final; en su lugar, mostrar el comando para iniciarlo («sin inicio»). | uwh se inicia |

Ejemplo para instalar varios PC desde un recurso compartido de red, sin acceso directo y sin inicio:

```powershell
powershell -ExecutionPolicy Bypass -File \\servidor\recurso\uwh-0.3.0.0\tools\uwh\install.ps1 -Quelle \\servidor\recurso\uwh-0.3.0.0.zip -KeineVerknuepfung -KeinStart
```

El acceso directo inicia `powershell.exe -NoProfile -ExecutionPolicy Bypass -File "<carpeta>\apps\cli-uwh\uwh.ps1"`
en la carpeta `apps\cli-uwh`.

### Volver a instalar

Ejecutar el instalador otra vez sobre una instalación existente (para repararla, por ejemplo) sustituye los archivos
del programa, pero nunca toca lo que es tuyo:

- `apps\cli-uwh\data\` – perfiles, programas propios, claves, registros
- `apps\cli-uwh\config\repo.yaml` – repos propios
- `apps\cli-uwh\config\settings.yaml` – el idioma elegido

Si algo sale mal, el instalador muestra un mensaje con palabras sencillas y, debajo, los detalles técnicos. Los
mensajes están en [troubleshooting.md](troubleshooting.md#mensajes-del-instalador).

## Primer inicio

En el primerísimo inicio, uwh crea tus archivos a partir de plantillas. Los archivos que ya existen nunca se
sobrescriben. Todas las rutas están en `apps\cli-uwh`:

| Archivo | Creado a partir de | Para qué sirve |
|---|---|---|
| `config\repo.yaml` | `config\repo.yaml.example` | repos propios ([settings.md](settings.md#repos-propios)) |
| `config\settings.yaml` | `config\settings.yaml.example` | el idioma ([settings.md](settings.md#idioma)) |
| `data\eigene\config.yaml` | `templates\eigene.yaml` | programas propios ([settings.md](settings.md#programas-propios)) |
| `data\profiles\beispiel.yaml` | `templates\beispiel-profil.yaml` | un perfil de ejemplo – solo se crea si la carpeta `data\profiles\` todavía no existe. Si lo borras, no vuelve. |

Los comentarios de estos archivos están en alemán. («eigene» significa «propios», «beispiel» significa «ejemplo».)

Después, uwh busca los programas ya instalados y abre el menú: [usage.md](usage.md).

## Actualizaciones

uwh se mantiene al día solo. En cada inicio

1. lee el número de versión en GitHub (archivo `apps/cli-uwh/VERSION` en la rama `main`, esperando como mucho 8
   segundos),
2. lo compara con el suyo. Solo si el de GitHub es mayor, muestra «Descargando la nueva versión …», descarga el
   proyecto como archivo ZIP y lo copia sobre la instalación – también aquí sin tocar `data\`, `config\repo.yaml` y
   `config\settings.yaml`,
3. muestra «Actualizado a la versión …» y se reinicia con las mismas opciones.

Sin Internet, o si GitHub no responde, uwh simplemente se inicia con la versión que tiene. Si la actualización falla a
medias, uwh lo dice y sigue con la versión actual.

No hay comprobación de actualizaciones

- con la opción `-NoUpdate`,
- cuando una ejecución continúa (`-Resume`, por ejemplo tras un reinicio),
- con `-Version`, `-Doctor` y `-List` – responden antes de la comprobación,
- en una copia de trabajo de git (la carpeta del proyecto contiene `.git`) – ahí actualiza git,
- cuando solo se copió la carpeta `apps\cli-uwh` a otro sitio, sin la carpeta del proyecto alrededor – uwh no sabría
  dónde poner los archivos nuevos.

Los archivos que una versión nueva ya no contiene no se borran con la actualización.

¿Qué versión está instalada? Arriba a la derecha en la cabecera del menú, o:

```powershell
.\uwh.cmd -Version
```

## Desinstalar uwh

No hay desinstalador. Para quitar uwh:

1. Cierra uwh.
2. ¿Quieres conservar tus perfiles? Copia antes `apps\cli-uwh\data\profiles\` a otro sitio.
3. Borra la carpeta `%LOCALAPPDATA%\Programs\uwh` – o la carpeta donde descomprimiste uwh.
4. Borra el acceso directo **uwh** del escritorio.
5. Solo si una ejecución se interrumpió por un reinicio y nunca terminó: abre el Programador de tareas y borra las
   tareas cuyo nombre empieza por `uwh-weiter-` («weiter» significa «continuar»).

Los programas que instaló uwh siguen instalados. Para quitarlos, usa el modo **Desinstalar** de uwh antes de borrar
uwh, o Configuración de Windows → Aplicaciones.
