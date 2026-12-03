# Configuración

Todas las rutas de este archivo están dentro de `apps\cli-uwh`. Tus ajustes están en `config\` y `data\`. Una
actualización de uwh nunca los toca.

| Archivo | Qué contiene |
|---|---|
| `config\settings.yaml` | el [idioma](#idioma) |
| `data\profiles\<nombre>.yaml` | los [perfiles](#perfiles) |
| `data\eigene\config.yaml` | tus [programas propios](#programas-propios) |
| `config\repo.yaml` | tus [repos propios](#repos-propios) |
| `data\keys\` | claves SSH para tus repos propios |

uwh crea los tres primeros archivos a partir de plantillas en el primer inicio
([installation.md](installation.md#primer-inicio)). Sus comentarios están en alemán.

## Editar los archivos

Los archivos son texto plano en una forma sencilla de YAML. Basta con el Bloc de notas. Guárdalos en UTF-8. Las
reglas:

- Un ajuste por línea: `nombre: valor` – con un espacio tras los dos puntos.
- Sangra con **espacios**, nunca con la tecla Tab. Un tabulador da «La línea … contiene un tabulador. YAML solo admite
  espacios.»
- Las líneas que pertenecen a un ajuste van más sangradas que el ajuste.
- Listas: cada elemento en su propia línea, empezando por `- `. Las listas cortas caben también en una línea:
  `[install, update]`.
- `#` inicia un comentario – al principio de una línea o tras un espacio.
- Pon un texto entre comillas si contiene `: ` o ` #`, o si empieza por `[`, `"` o `'`:
  `question: "Plan: 1 = Equilibrado"`. Entre comillas dobles, `\"` es una comilla y `\\` una barra invertida; entre
  comillas simples, `''` es una comilla simple.
- `true` y `false` son sí y no. Los números son números. Nada, `~` o `null` significa «vacío».
- No se entiende: texto en varias líneas (`|`, `>`), `{clave: valor}` en una línea, anclas (`&`, `*`).

Tras un cambio, comprueba los archivos con:

```powershell
.\uwh.cmd -Doctor
```

Los errores aparecen bajo «Entradas con errores» (ver
[troubleshooting.md](troubleshooting.md#mensajes-sobre-los-archivos-del-catálogo)).

## Idioma

Archivo `config\settings.yaml`:

```yaml
language: fr
```

| Ajuste | Significado | Predeterminado | Valores permitidos |
|---|---|---|---|
| `language` | idioma de uwh | vacío = como Windows | `de`, `en`, `fr`, `it`, `es` |

Cómo elige uwh el idioma, gana la primera coincidencia:

1. `-Language` en la línea de comandos (solo para este inicio),
2. `language` en `config\settings.yaml`,
3. el idioma de visualización de Windows,
4. inglés, si el idioma de Windows no es ninguno de los cinco.

La tecla `L` del menú escribe el nuevo idioma en este archivo. Solo cambia la línea `language:`; los comentarios y
las demás líneas se quedan como están. Un valor incorrecto en el archivo cuenta como uno vacío.

El idioma decide además

- en qué idioma se instalan los programas que existen en varios idiomas (Firefox y Thunderbird, por ejemplo),
- qué idioma hablan los scripts de uwh (lo reciben en `UWH_LANG`),
- los comentarios al principio de un perfil guardado.

Una ejecución que continúa tras un reinicio mantiene el idioma con el que empezó.

Si en un idioma falta un texto, uwh usa el inglés.

## Perfiles

Un perfil es un archivo `data\profiles\<nombre>.yaml`. El nombre del archivo es el nombre del perfil: `Office.yaml`
se inicia con `-Profile Office`. Nombres de perfil: letras (también con acentos), números, espacios, `-` y `_`, hasta
64 caracteres, empezando por una letra o un número; no CON, PRN, AUX, NUL, COM0–COM9, LPT0–LPT9.

Ejemplo – el perfil `beispiel` que uwh crea en el primer inicio:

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

| Ajuste | Significado | Predeterminado | Valores permitidos |
|---|---|---|---|
| `name` | nombre del perfil | – | texto. Solo para ti: uwh se guía por el nombre del archivo. |
| `description` | para qué sirve el perfil | – | texto. Solo para ti: uwh no lo muestra. |
| `extends` | tomar primero todo de este otro perfil y luego añadir este | – | el nombre de otro perfil |
| `select` | las entradas, en el orden en que deben ejecutarse | – | lista, ver abajo |
| `options` → `unattended` | ejecutar sin ninguna pregunta | `false` | sí o no |
| `options` → `continue_on_error` | seguir tras un paso fallido | `true` | sí o no. `false` detiene la ejecución en el primer fallo. |
| `options` → `reboot` | qué hacer cuando Windows debe reiniciarse | `ask` | `never`, `ask`, `auto` |

### select

Cada elemento de `select` es o solo un ID, o un bloque con más datos:

```yaml
select:
  - vlc
  - key: explorer
    action: install
    answers:
      ENDUNGEN: ja
```

| Ajuste | Significado | Predeterminado | Valores permitidos |
|---|---|---|---|
| `key` | qué entrada | – (obligatorio) | un ID de `.\uwh.cmd -List` |
| `action` | qué hacer | `install` | `install`, `update`, `uninstall` |
| `answers` | respuestas a las preguntas de esta entrada | – | `VARIABLE: respuesta`, una por línea |

- Los nombres de las variables están en el catálogo (`variable:`, ver [Preguntas](#preguntas)). Para los scripts
  integrados están en la lista de abajo.
- Las respuestas a preguntas que la entrada no hace se ignoran.
- Si el mismo ID aparece dos veces (también a través de `extends`), cuenta la `action` posterior, y las respuestas se
  combinan.
- Los ID desconocidos se omiten con un aviso («Se omite la entrada desconocida '…'.»), igual que las acciones que la
  entrada no tiene («'…' no admite la acción '…'.»).

Variables de los scripts integrados:

| Entrada | Variable | Pregunta | Respuesta |
|---|---|---|---|
| `explorer` | `ENDUNGEN` | ¿Mostrar siempre las extensiones? | sí o no |
| `explorer` | `VERSTECKT` | ¿Mostrar archivos ocultos? | sí o no |
| `energie` | `PLAN` | Plan: 1 = Equilibrado, 2 = Alto rendimiento, 3 = Economizador | `1`, `2` o `3` |
| `energie` | `BILDSCHIRM` | ¿Apagar la pantalla tras cuántos minutos? (0 = nunca) | un número |
| `windowgrid` | `AUTOSTART` | ¿Iniciar WindowGrid con Windows? | sí o no |

### Sí y no

Siempre que se quiere decir sí o no (`unattended`, `continue_on_error`, respuestas a preguntas de sí/no), uwh
entiende:

- sí: `true`, `1`, `y`, `yes`, `j`, `ja`, `o`, `oui`, `s`, `si`, `sí`, `sì`
- no: `false`, `0`, `n`, `no`, `nein`, `non`

Los perfiles guardados usan siempre `ja` y `nein` para las respuestas – así las reciben los scripts, sea cual sea el
idioma. Cualquier otra cosa cuenta como no en `unattended`, y como sí en `continue_on_error`.

### reboot

| Valor | Qué pasa cuando un paso necesita un reinicio |
|---|---|
| `never` (también `0` y cualquier «no») | uwh avisa «Hace falta reiniciar - se omite. Reinicia el equipo más tarde por tu cuenta.» y sigue. |
| `ask` (también cualquier otro valor) | uwh pregunta. En una ejecución desatendida nadie puede responder, así que uwh reinicia sin preguntar. |
| `auto` (también `1` y cualquier «sí») | uwh reinicia sin preguntar. |

Un error de escritura nunca lleva a `auto`.

### extends

```yaml
name: Office-Contabilidad
extends: Office
select:
  - key: firefox
    action: uninstall
```

uwh carga primero `Office` y después añade este perfil: sus entradas van detrás de las de `Office`; para el mismo
ID, gana este perfil. Las opciones también vienen primero de `Office` y aquí se pueden sobrescribir. Un perfil puede
extender a otro que extiende a otro, hasta cinco niveles. Un perfil no debe llevar de vuelta a sí mismo («El perfil
'…' se refiere a sí mismo.»).

### Qué escribe uwh al guardar un perfil

Cuando guardas un perfil en el menú, uwh escribe

- comentarios al principio, en el idioma de uwh:
  ```yaml
  # Perfil de uwh 'Office'
  # Creado el 2026-12-02 14:03
  #
  # Para ejecutarlo:  uwh.cmd -Profile Office
  # Por seguridad, las contraseñas no se guardan.
  ```
- `name`, `select` y `options` con `unattended: false`, `continue_on_error: true`, `reboot: ask`,
- cada entrada como un ID simple, o como un bloque con `key`, `action` y `answers` si tiene respuestas u otra acción.

Nunca se guardan:

- las respuestas a preguntas del tipo `secret`,
- las respuestas cuyo nombre de variable contiene `pass`, `pwd`, `kennwort`, `secret`, `token`, `credential`,
  `geheim` o `schluessel`, o termina en `key` o `pin` – por si a una entrada del catálogo se le olvidó
  `type: secret`.

## Programas propios

Archivo `data\eigene\config.yaml`. Tiene la misma forma que el catálogo de uwh (`assets\catalog.yaml`). Ejemplo:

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

- Todo lo que está bajo `scripts:` es una entrada por ID. Aquí el ID es `treesize`: letras, números, espacios, `-` y
  `_`, hasta 64 caracteres, empezando por una letra o un número. Los perfiles usan el ID.
- **Mismo ID que una entrada de uwh:** tu entrada sustituye a la de uwh.
- `category` es opcional aquí. Sin ella, la entrada va a una categoría con el nombre del repo – para este archivo «Mis
  programas» (en inglés «My programs», ver `config\repo.yaml`). Los nombres de categoría de uwh funcionan en cualquier
  idioma: `Esenciales` es lo mismo que `Essentials`. Un nombre nuevo crea una categoría nueva al final de la lista.
- Tus propios scripts van en `data\eigene\scripts\` (ver [Escribir un script](#escribir-un-script)).
- Comprueba con `.\uwh.cmd -Doctor`. Una entrada con errores se deja fuera; todas las demás siguen funcionando.

Para encontrar el ID de un paquete de winget: escribe `winget search treesize` en PowerShell y toma el valor de la
columna «Id».

Técnicamente, `data\eigene\` es un repo propio sin dirección (ver [Repos propios](#repos-propios)). Si lo quitas de
`config\repo.yaml`, el archivo ya no se lee.

### Campos de una entrada

| Campo | Significado | Predeterminado | Valores permitidos |
|---|---|---|---|
| `provider` | cómo se instala ([detalles](how-it-works.md#modos-de-instalación)) | – (obligatorio) | `winget`, `msstore`, `feature`, `capability`, `url`, `psmodule`, `script` |
| `id` | ID del paquete (winget, msstore), nombre de la característica de Windows (feature), del componente (capability) o del módulo (psmodule) | – (obligatorio para estos cinco) | letras, números y `.` `_` `~` `+` `-`, empezando por una letra o un número |
| `name` | nombre en el menú | el ID | texto. En una ventana a todo lo ancho caben 24 caracteres. |
| `description` | descripción breve en el menú | vacío | texto. En una ventana a todo lo ancho caben 31 caracteres. |
| `category` | categoría | en el catálogo de uwh: obligatorio; en archivos propios: el nombre del repo | texto |
| `scope` | para todos los usuarios, o solo para el usuario que ha iniciado sesión | `machine` | `machine`, `user` |
| `admin` | necesita permisos de administrador | `feature`, `capability`, `url`: sí; `winget`, `msstore`, `psmodule`: sí con `scope: machine`, no con `scope: user`; `script`: no | `true`, `false` |
| `reboot` | anunciar en el resumen que puede hacer falta un reinicio | – | `required` |
| `recommended` | marcar en el menú si no está instalado | `false` | `true`, `false` |
| `note` | nota que se muestra en gris antes del paso | – | texto |
| `with` | más paquetes que se instalan, actualizan y desinstalan junto con `id` | – | lista de ID de paquete; solo con `winget` y `msstore` |
| `url` | dirección de descarga | – (obligatorio para `url`) | una dirección `https://` |
| `sha256` | suma de comprobación de la descarga | – (obligatorio para `url`) | 64 caracteres 0–9 y A–F |
| `args` | opciones que hacen que el instalador descargado se ejecute sin ventanas | `/S` para un .exe, `/qn /norestart` para un .msi | texto |
| `file` | nombre de archivo del script | – (obligatorio para `script`) | `nombre.ps1`, sin carpeta |
| `actions` | qué acciones ofrece la entrada, con preguntas si hace falta | todas las acciones del provider | ver [Acciones](#acciones) |

`reboot: required` solo cambia el resumen. Que Windows se reinicie de verdad depende de lo que informe el paso
([usage.md](usage.md#reinicio)).

### Traducciones

Los textos sin marca de idioma valen para cada idioma que no tiene un texto propio. Una traducción lleva el código
del idioma en mayúsculas al final del nombre del campo:

```yaml
    description: Text editor
    descriptionDE: Texteditor
    descriptionFR: Éditeur de texte
```

Funciona para `name`, `description`, `category`, `note`, `id`, y para `description` y `question` en las acciones.
Códigos: `DE`, `EN`, `FR`, `IT`, `ES`.

Un `id` distinto por idioma solo hace falta cuando el fabricante ofrece un paquete por idioma, como Mozilla:
`id: Mozilla.Firefox`, `idDE: Mozilla.Firefox.de`. Instalar toma el paquete del idioma actual; Actualizar y
Desinstalar encuentran el que está instalado, sea cual sea su idioma.

### Acciones

Qué acciones ofrece un provider por sí mismo:

| Provider | Instalar | Actualizar | Desinstalar |
|---|---|---|---|
| `winget`, `msstore`, `psmodule` | sí | sí | sí |
| `feature`, `capability` | sí | – | sí |
| `url` | sí | – | – |
| `script` | sí | – | – |

Los nombres internos son `install`, `update` y `uninstall`. Con `actions`, una entrada ofrece solo las acciones de la
lista:

```yaml
    actions: [install, update]
```

Un script puede ofrecer las tres; uwh le pasa al script el nombre de la acción. La `description` de una acción se lee,
pero de momento no se muestra en ningún sitio.

### Preguntas

Las preguntas pertenecen a una acción:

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

| Campo | Significado | Predeterminado | Valores permitidos |
|---|---|---|---|
| `question` | la pregunta; se puede traducir (`questionES` …) | – | texto |
| `variable` | nombre con el que el script recibe la respuesta | – (obligatorio) | letras, números y `_`, sin empezar por un número |
| `type` | tipo de pregunta ([usage.md](usage.md#preguntas)) | `text` | `text`, `yesno`, `secret` |
| `default` | sugerencia | – | texto; para `yesno`, sí o no |

Solo los scripts reciben las respuestas. Las preguntas en entradas de otros providers se hacen, pero no tienen efecto.

### Escribir un script

La plantilla es `templates\script-template.ps1` (comentarios en alemán). Pon tu script en `data\eigene\scripts\` (o
junto al `config.yaml` de tu repo) y añade una entrada con `provider: script` y `file: nombre.ps1`.

Cómo lo llama uwh:

```text
powershell.exe -NoProfile -ExecutionPolicy Bypass -File <script> -Action install
```

- `-Action` es `install`, `update` o `uninstall`.
- Se ejecuta en un proceso propio – con permisos de administrador si la ejecución los tiene.
- Las respuestas llegan como variables de entorno: `$env:ORDNER`. Las respuestas a preguntas de sí/no son siempre
  `ja` o `nein`.
- `$env:UWH_LANG` contiene el idioma de uwh: `de`, `en`, `fr`, `it` o `es`.
- El script recibe solo las variables que su entrada pide en esta acción – nada de lo que un perfil añada además.
- Código de salida `0`: hecho. `3010`: hecho, Windows debe reiniciarse – uwh reinicia y continúa. Cualquier otro:
  fallido.
- Todo lo que escribe el script se muestra al terminar, en gris.
- Si falla, uwh muestra la primera línea con sentido de la salida de error (como mucho 90 caracteres) y el código. Un
  mensaje escrito con `throw` aparece sin el nombre de la función delante; con `Write-Error` dentro de una función,
  el nombre de la función va primero («Invoke-Install : …»).
- No preguntes nada dentro del script: su salida solo aparece al terminar, así que nadie vería la pregunta. Las
  preguntas van en el catálogo – así uwh las hace de antemano y puede guardarlas en perfiles.

## Repos propios

Para varios PC o un equipo: una carpeta con su propio `config.yaml` (la misma forma que el catálogo) y una carpeta
`scripts\`, descargada con git o rellenada a mano. Cada repo es una carpeta bajo `data\`. Sus entradas aparecen en el
menú como las de uwh.

Archivo `config\repo.yaml`:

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

### Ajustes de un repo

| Ajuste | Significado | Predeterminado | Valores permitidos |
|---|---|---|---|
| clave (aquí `firma`) | ID del repo | – | letras, números, espacios, `-`, `_`, hasta 64 caracteres |
| `name` | nombre; también la categoría de sus entradas que no tienen una. Se puede traducir (`nameES` …). | la clave | texto |
| `url` | de dónde descarga git el repo | vacío: una carpeta local que rellenas tú | `https://…`, `ssh://…`, `git@host:…`, `file:///…` – nunca `http://` |
| `path` | nombre de la carpeta bajo `data\` | la clave | un nombre de carpeta simple, no `profiles`, `keys`, `state` ni `logs` |
| `enabled` | mostrar sus entradas; si falta la carpeta y `url` está puesto, descargarlo | desactivado | interruptor |
| `auto_update` | actualizarlo con git en cada inicio | desactivado | interruptor |
| `auth_method` | cómo acceder | `none` | `none`, `ssh`, `https_token`, `https_basic` |
| `ssh_key` | archivo de clave para `ssh` | las claves SSH habituales | un nombre de archivo, buscado en `data\keys\` y luego en `%USERPROFILE%\.ssh\`; o una ruta completa |
| `token` | token de acceso para `https_token` | – | escribe `${NOMBRE}`, ver abajo |
| `username`, `password` | para `https_basic` | – | escribe `${NOMBRE}`, ver abajo |

**Los interruptores** funcionan por estar presentes: `enabled:` sin valor está activado. `false`, `no`, `nein`, `0`,
`off` o `aus` lo desactivan. Si falta, está desactivado.

### update_settings

| Ajuste | Significado | Predeterminado | Valores permitidos |
|---|---|---|---|
| `auto_update_on_start` | descargar y actualizar los repos en cada inicio | activado (también si falta) | interruptor |
| `retry_on_failure` | intentos para la primera descarga | `3` | de `1` a `10` |
| `retry_delay_seconds` | pausa entre intentos | `5` | de `0` a `60` |

Los valores fuera de rango cuentan como el predeterminado. La actualización de un repo que ya existe se intenta una
vez; si falla, uwh sigue con la copia que tiene.

### Cuándo se descargan los repos

En cada inicio normal – no con `-NoUpdate`, `-Resume`, `-Doctor`, `-List` ni `-Version`:

| Situación | Qué hace uwh |
|---|---|
| la carpeta existe, es una copia de git, `auto_update` activado, `url` puesto | `git pull` (solo avance rápido) |
| la carpeta existe, en los demás casos | nada |
| falta la carpeta, `enabled` activado, `url` puesto | `git clone` |
| falta la carpeta, en los demás casos | nada |

Sin git, los repos locales siguen funcionando. Los repos con dirección no se descargan entonces, y uwh avisa una vez.

### Contraseñas y tokens

Nunca escribas un token ni una contraseña en `repo.yaml`. Escribe en su lugar `${NOMBRE}` y define una variable de
entorno `NOMBRE`:

```yaml
    auth_method: https_token
    token: ${UWH_TOKEN}
```

uwh sustituye `${NOMBRE}` por el valor de la variable de entorno cuando ejecuta git. Funciona en `token`, `username`,
`password` y `ssh_key`.

- `https_token`: el token se envía como nombre de usuario, con una contraseña vacía (así acepta GitHub los tokens).
- `https_basic`: nombre de usuario y contraseña.
- uwh se los pasa a git a través del entorno, no en la dirección. Así no acaban en el `.git\config` del repo
  descargado, ni en la lista de procesos en ejecución. Esto necesita git 2.31 o posterior.
- `ssh`: git nunca espera una entrada. La clave de un servidor con el que nunca se ha contactado se acepta
  automáticamente en el primer contacto.

Las claves SSH van en `data\keys\`.
