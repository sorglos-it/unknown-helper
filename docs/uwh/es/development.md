# Desarrollo

## Carpetas

uwh comparte el repositorio `unknown-helper` con ulh, su equivalente para Linux. Las partes de uwh:

```text
unknown-helper\
├── apps\cli-uwh\        el programa (estructura: how-it-works.md)
│   └── tests\           comprobaciones automáticas
├── tools\uwh\
│   ├── install.ps1      el instalador (también el de una línea irm … | iex)
│   └── build.ps1        comprobaciones y archivo de la versión
├── docs\uwh\            README en cinco idiomas, CHANGELOG, esta documentación
└── dist\                archivos generados – no están en git
```

No están en git (ver `.gitignore`): `apps\cli-uwh\data\` y todo lo que hay en `apps\cli-uwh\config\` salvo los
archivos `*.example`. Pertenecen al usuario.

## Requisitos

- Windows con Windows PowerShell 5.1. uwh debe funcionar en 5.1 – las comprobaciones también se ejecutan ahí.
- git.
- 7-Zip en `C:\Program Files\7-Zip` para el archivo más pequeño. Sin él, `build.ps1` usa `Compress-Archive`.
- Internet solo para la comprobación en línea.

## Pruebas

Cada archivo de prueba se ejecuta por separado, desde la carpeta `apps\cli-uwh`:

```powershell
powershell -ExecutionPolicy Bypass -File tests\ablauf.tests.ps1
```

Cada archivo termina con «… bestanden, … fehlgeschlagen» («superadas», «fallidas») y el código de salida 0 o 1.

| Archivo | Qué comprueba | Comprobaciones en la 0.3.0.0 |
|---|---|---|
| `ablauf.tests.ps1` | todo el flujo: catálogo, plan, preguntas, ejecución, informe, perfiles, teclas del menú, comparación de versiones, las reglas de los textos del catálogo. El modo de instalación se sustituye por un sustituto. | 71 |
| `eigene.tests.ps1` | programas propios y repos propios: `repo.yaml`, interruptores, descarga y actualización con git de verdad contra un repo local (`file:///`), protección de las credenciales. Sin git, las partes de git se omiten. | 26 |
| `einrichtung.tests.ps1` | instalador y actualización automática: se crea un archivo parecido al de GitHub y se sirve en local. No se descarga, instala ni enlaza nada. | 20 |
| `fortsetzen.tests.ps1` | estado intermedio, cifrado, ventana de administrador y continuación tras un reinicio. El reinicio se sustituye por un sustituto. | 22 |
| `provider.tests.ps1` | características de Windows, componentes de Windows y módulos de PowerShell, con los comandos de Windows sustituidos por sustitutos. | 27 |
| `sprache.tests.ps1` | los cinco idiomas: las mismas claves y marcadores en todas partes, los textos caben en el marco, catálogo traducido, detección del idioma, guardado y transmisión. | 20 |
| `yaml.tests.ps1` | lectura y escritura del subconjunto de YAML. | 15 |
| `online.tests.ps1` | necesita Internet, tarda uno o dos minutos: ¿existe cada ID de paquete del catálogo, y conserva cada descarga directa su suma de comprobación? | – |

Ejecuta `online.tests.ps1` cada vez que se añada algo al catálogo. Los ID de los paquetes cambian; cuando se creó el
catálogo, 5 de 46 eran incorrectos.

**Hooks de git:** si tu git instala hooks en los repositorios nuevos (una carpeta de plantillas,
`init.templateDir`), `eigene.tests.ps1` puede fallar, porque sus repos de prueba también reciben esos hooks.
Ejecútalo con una carpeta de plantillas vacía:

```powershell
$env:GIT_TEMPLATE_DIR = 'C:\Temp\empty-git-template'
```

(la carpeta debe existir y estar vacía).

## Compilación

```powershell
powershell -ExecutionPolicy Bypass -File tools\uwh\build.ps1
```

1. Ejecuta cada archivo de prueba salvo el de en línea en Windows PowerShell 5.1 y muestra una línea por archivo. Si
   uno falla, muestra las comprobaciones fallidas y se detiene: no hay archivo.
2. Avisa si hay cambios sin confirmar (commit) – el archivo solo contiene el último commit.
3. Toma el último commit con `git archive`, pero solo las partes de uwh: `apps/cli-uwh`, `tools/uwh`, `docs/uwh`,
   `README.md`, `CHANGELOG.md`, `LICENSE`. (Con ulh y sus programas yq, el archivo tendría 20,7 MB en lugar de unos
   160 KB.)
4. Comprueba que `VERSION` en el commit es la versión que se está generando.
5. Empaqueta `dist\uwh-<versión>.zip` con una carpeta `uwh-<versión>\` arriba del todo, como los archivos de GitHub –
   con 7-Zip en el ajuste más alto, como un ZIP normal que cualquier Windows puede abrir.

El archivo también sirve como origen para el instalador: `.\tools\uwh\install.ps1 -Quelle dist\uwh-<versión>.zip`.

## Números de versión

- Cuatro números: `0.3.0.0`. El archivo `apps\cli-uwh\VERSION` lo contiene, sin salto de línea al final (LF).
- La cabecera del menú y `-Version` lo muestran.
- La actualización automática lo compara como número de versión: cada uwh instalado se actualiza en cuanto `VERSION`
  en la rama `main` es mayor. **Subir `VERSION` en `main` es la publicación para todos.**
- Volver atrás: no hay vuelta a una versión anterior. Revierte el cambio y publica un número mayor (por ejemplo
  `0.3.0.1`).
- Etiquetas: `uwh-v<versión>`, por ejemplo `uwh-v0.3.0.0` – el repositorio contiene más de un programa.

## Publicación

1. Sube `apps\cli-uwh\VERSION`.
2. Escribe los cambios en `docs\uwh\CHANGELOG.md` (en alemán).
3. Comprueba esta documentación contra el código y después crea de nuevo las versiones alemana, francesa, italiana y
   española a partir de la inglesa – completas, no a mano por partes. Lo mismo vale para el README
   (`docs\uwh\README.md` y `docs\uwh\<idioma>\README.md`).
4. Ejecuta `tools\uwh\build.ps1` y `tests\online.tests.ps1`.
5. Fusiona en `main`.
6. Crea la etiqueta `uwh-v<versión>` y una versión en GitHub con `dist\uwh-<versión>.zip` como archivo adjunto.

## Textos y traducciones

- Todos los textos de uwh están en `apps\cli-uwh\lang\<código>.yaml`, un archivo por idioma, con las mismas claves.
  El inglés es la reserva para los textos que faltan.
- Los marcadores `{0}`, `{1}` … deben estar en cada traducción. Valores siempre entre comillas dobles.
- Las etiquetas (OK, INFO …) tienen como mucho 6 caracteres; los rótulos de la comprobación del sistema, como mucho
  17.
- Los textos del catálogo están en las propias entradas (`descriptionDE` …, ver
  [settings.md](settings.md#traducciones)). `sprache.tests.ps1` comprueba que cada entrada esté traducida y quepa.
- El instalador tiene sus textos dentro de `install.ps1`. Debe seguir siendo ASCII puro y sin BOM, porque
  `irm … | iex` se rompe con un BOM y Windows PowerShell 5.1 leería un archivo sin BOM como ANSI. Por eso letras como
  la ü se escriben como `\u00fc`.
- Los scripts integrados llevan ellos mismos sus textos para los cinco idiomas y los eligen con `UWH_LANG`.

## Reglas del catálogo

- `name` como mucho 24 caracteres, `description` como mucho 31 – en cada idioma (lo comprueba `ablauf.tests.ps1`).
- Nombres de categoría como mucho 40 caracteres (lo comprueba `sprache.tests.ps1`).
- Cada `category` debe estar en la lista `categories:` del principio.
- Ninguna descarga directa sin `sha256`.
- Tras los cambios: `.\uwh.cmd -Doctor`, `tests\sprache.tests.ps1`, `tests\online.tests.ps1`.

## Convenciones del código

- Windows PowerShell 5.1, `Set-StrictMode -Version 2.0`, `$ErrorActionPreference = 'Stop'`.
- Nombres de función `Verb-Uwh…`; dentro de las funciones, los nombres y los comentarios están en alemán.
- Los comentarios explican el porqué, no el qué.
- Finales de línea: CRLF para `.ps1`, `.cmd` y los archivos YAML y Markdown de uwh; LF para `VERSION` (ver
  `.gitattributes`).

## Decisiones y sus motivos

| Decisión | Motivo |
|---|---|
| Archivos propios en `config\` y `data\` junto al programa, no en AppData | uwh sigue siendo portátil: se copia la carpeta y todo va con ella. La actualización no toca ninguna de las dos. |
| Actualización automática con un ZIP, sin git | En Windows a menudo falta git. |
| Sin actualización automática en una copia de trabajo de git | Copiar encima sobrescribiría cambios sin confirmar. |
| Sin actualización automática cuando `apps\cli-uwh` no está dentro de la carpeta de su proyecto | Si no, todo el proyecto se copiaría en una carpeta ajena. |
| Lector de YAML propio para un pequeño subconjunto | Sin módulo adicional, nada que descargar. |
| Todas las preguntas antes del primer paso | Después, la ejecución no necesita a nadie – tampoco a través de un reinicio. |
| Respuestas del estado intermedio cifradas con DPAPI | Una ejecución interrumpida no deja ninguna contraseña legible en el disco. |
| Scripts en un proceso propio, solo con las variables que se pidieron | Un script no puede romper uwh, y un perfil venido de otro sitio no puede definir `PATH` o algo parecido para un script con permisos de administrador. |
| Descargas directas solo con suma de comprobación | Si no, cualquier cosa que entregue el servidor se ejecutaría con permisos de administrador. |
| Códigos de winget: solo se interpretan 0, 3010 y 1641; si no, uwh pregunta qué está instalado | Los códigos de winget cambian entre versiones y significan cosas distintas según el comando. |
| Segundo intento sin `--scope machine` | Algunos paquetes solo existen para el usuario que ha iniciado sesión. |
| Los paquetes de `with` se vuelven a instalar al actualizar | `winget upgrade` no ve los plugins de IrfanView, porque no están en «Aplicaciones instaladas». |
| Sin Desinstalar para los entornos de ejecución de .NET y C++ | Quitarlos rompería los programas que los necesitan. |
| Desinstalar pregunta con «No» como predeterminado | Un Intro accidental no debe desinstalar nada. |
| Reinicio solo con un «sí» claro o `auto` | Un error de escritura en un perfil nunca debe reiniciar un PC sin preguntar. |
| Repos propios solo bajo `data\` (ulh permite cualquier ruta) | Así están justo donde la actualización nunca escribe. |
| Interruptores por presencia (`enabled:`), como en ulh – pero `false` desactiva | Conocido para quien usa ulh, sin trampa para los demás. |
| Credenciales a git a través del entorno (ulh las pone en la dirección) | En la dirección acabarían legibles en `.git\config`. |
| La actualización de los repos propios se intenta una vez, la descarga tres veces | Sin red, cada inicio esperaría si no 10 segundos por repo. |
| Barra de progreso desactivada en las descargas | En Windows PowerShell 5.1 hace las descargas hasta cien veces más lentas. |
| Lista de paquetes una vez por inicio (`winget export`) | `winget list` por paquete cuesta como un segundo cada vez. |
| Archivo de la versión solo con las partes de uwh | 159 KB en lugar de 20,7 MB. |
| Fusion sin `--globalinstall` | Instalado así, Fusion no tiene ninguna entrada en «Aplicaciones instaladas» y no se podría volver a quitar. |
| WindowGrid sin su propio instalador | Su instalador da a todos los usuarios permiso de escritura en la carpeta del programa; así cualquiera podría cambiar el programa que los administradores inician con todos los permisos. |

## Puntos abiertos

- `install.ps1` y la actualización automática descargan todo el proyecto (unos 20 MB con ulh) y copian los archivos
  de ulh en una instalación de Windows.
- Los comentarios del principio de `install.ps1` todavía nombran la ruta antigua `tools\install.ps1`.
- El flujo de trabajo de GitHub (`.github/workflows/linux.yml`) solo comprueba ulh. Las comprobaciones de uwh se
  ejecutan en local con `build.ps1`.
- Los 42 programas añadidos en la 0.3.0.0 todavía no se han instalado ni desinstalado con uwh.
