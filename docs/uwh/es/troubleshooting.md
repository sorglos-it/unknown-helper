# Solución de problemas

## Primeros pasos

1. Haz la comprobación del sistema en la carpeta `apps\cli-uwh`:
   ```powershell
   .\uwh.cmd -Doctor
   ```
   Muestra si winget está, qué idioma está configurado, y cada entrada con errores ([usage.md](usage.md#comprobación-del-sistema--doctor)).
2. Lee el registro de la ejecución. Su ruta se muestra al final de la ejecución («Registro: …»); todos los registros
   están en `apps\cli-uwh\data\logs\`. Las líneas con `[CMD]` y `[OUT]` muestran lo que hicieron de verdad winget o
   un script ([how-it-works.md](how-it-works.md#registros)).
3. Inicia la ejecución otra vez. Los pasos ya hechos muestran INFO («Ya está instalado») y no cuestan tiempo.

En las tablas de abajo, `{0}`, `{1}` y `{2}` representan nombres, números o textos que rellena uwh.

## Problemas frecuentes

### Falta winget

winget viene con la aplicación «App Installer». Abre Microsoft Store, busca «App Installer», instálala o actualízala.
Después comprueba con `winget --version`. En Windows 10 sin Microsoft Store (algunas ediciones de empresa o LTSC),
winget hay que instalarlo de otra manera – uwh no puede hacerlo.

### La ventana se cierra enseguida, o Windows se niega a ejecutar el script

Inicia uwh con `uwh.cmd` o con el acceso directo del escritorio, no con doble clic en `uwh.ps1`. Ambos inician
PowerShell con «ExecutionPolicy Bypass». Tras un error, uwh espera una tecla, para que el mensaje se pueda leer.

### Intro no hace nada

No hay nada marcado. Marca al menos una entrada con Espacio.

### Falta una entrada en el menú

- El modo: en Actualizar y Desinstalar solo aparecen las entradas que pueden hacerlo ([usage.md](usage.md#modos)).
  Pulsa `M`.
- Hay una búsqueda activa: la segunda línea muestra «Búsqueda: …». Pulsa Esc.
- La entrada tiene un error: `-Doctor` la lista bajo «Entradas con errores».
- Una entrada propia: ¿está activado su repo (`enabled:`) en `config\repo.yaml`, y hay un `config.yaml` en su
  carpeta? `-Doctor` muestra el estado de cada repo.

### No aparece la columna instalado

- La ventana es demasiado estrecha: hazla de al menos unos 73 caracteres de ancho.
- uwh se inició con `-NoScan`.
- La entrada no es un programa de winget ni de Microsoft Store. Para características y componentes de Windows,
  scripts y similares, uwh solo comprueba durante la ejecución.

### uwh no se actualiza

Ver [installation.md](installation.md#actualizaciones): sin Internet, `-NoUpdate`, una copia de trabajo de git, o
`apps\cli-uwh` se copió fuera de la carpeta de su proyecto. La versión se muestra en la cabecera del menú y con
`-Version`.

### Un programa no se instala

- Lee el motivo tras ERROR y las líneas `[OUT]` del registro.
- Prueba lo mismo con winget a mano, en PowerShell como administrador, por ejemplo:
  `winget install --id Mozilla.Firefox --exact --source winget`
- Algunos instaladores piden clics aunque se les diga que se ejecuten sin ventanas (Razer Synapse, Bitdefender). La
  nota de la entrada lo dice. Fíjate en ventanas que queden detrás de la de uwh.
- Los ID de los paquetes cambian: los fabricantes renombran o retiran paquetes. Entonces la entrada del catálogo
  necesita una actualización.

### Actualizar dice Ya está actualizado, pero hay una versión más reciente

uwh no puede distinguir «nada que actualizar» de «la actualización falló»: cuando `winget upgrade` no termina con
éxito, uwh muestra «Ya está actualizado» para un programa instalado. El registro muestra lo que dijo winget de verdad.

### El PC se reinició sin preguntar

La ejecución era desatendida (`-Unattended` o `unattended: true`) y el perfil tenía `reboot: ask` o `reboot: auto`.
En una ejecución desatendida, `ask` no puede preguntar y reinicia. Usa `reboot: never` si el PC no debe reiniciarse
([settings.md](settings.md#reboot)).

### Tras el reinicio uwh no continuó

- Inicia sesión con la **misma** cuenta que inició la ejecución. La continuación solo arranca al iniciar sesión esa
  cuenta.
- Busca en el Programador de tareas una tarea `uwh-weiter-<id>`. La parte tras `uwh-weiter-` es el ID de la
  ejecución.
- Inicia la continuación a mano en la carpeta `apps\cli-uwh`:
  ```powershell
  .\uwh.cmd -Resume <id>
  ```
- Los estados intermedios se guardan 30 días. Después, la ejecución ya no puede continuar – iníciala otra vez.

### Permisos de administrador de otra cuenta

Si Windows pide un **nombre y una contraseña** de administrador y escribes otra cuenta, la ejecución ocurre con esa
otra cuenta. Entonces:

- Las respuestas no se pueden leer: los pasos con respuestas fallan con «No se pueden leer las respuestas - los
  permisos de administrador vinieron de otra cuenta.» Las respuestas están cifradas para la cuenta que inició uwh.
- Los ajustes para «el usuario que ha iniciado sesión» (Ajustar el Explorador, Autodesk Fusion, programas con
  `scope: user`) van a la otra cuenta. Esto se deduce de cómo funciona Windows y **no se ha probado** con uwh.
- Tras un reinicio, la continuación espera a que inicie sesión la otra cuenta (tampoco **probado**).

Mejor: trabaja en una cuenta que sea administradora ella misma, y responde «Sí» a la pregunta de Windows.

### uwh está en una unidad de red

Funciona. Windows no da a las ventanas de administrador las unidades de red del usuario, así que uwh usa allí la ruta
de red (`\\servidor\recurso\…`). `-Doctor` lo muestra en «Unidad de red». La cuenta con permisos de administrador
debe poder leer y escribir en ese recurso compartido.

### Preguntas y perfiles

- Una ejecución desatendida omite un paso cuya pregunta no tiene respuesta ni sugerencia: «Se omite {0} - Sin
  respuesta para: {1}» en el aviso, y el paso cuenta como fallido. Añade la respuesta al perfil (`answers`), o
  ejecuta sin `-Unattended`.
- Las respuestas secretas nunca están en los perfiles. En una ejecución desatendida, un paso así siempre se omite –
  salvo que el catálogo tenga una sugerencia para él.

## Mensajes

### Al iniciar

| Mensaje | Causa | Qué hacer |
|---|---|---|
| «Idioma desconocido '{0}'. Disponibles: {1}» | `-Language` con un valor distinto de de, en, fr, it, es. | Usa uno de los cinco códigos. |
| «ID de ejecución no válido.» | `-Resume` con caracteres que un ID de ejecución nunca tiene. | Copia el ID exactamente del mensaje o del nombre de la tarea. |
| «No se encontró ninguna ejecución con el ID '{0}'.» | El estado intermedio de esta ejecución no existe (ya): terminada, de más de 30 días, u otra carpeta de datos. | Inicia la ejecución otra vez. |
| «Catálogo: {0}» | Una entrada o un archivo de un catálogo tiene un error; {0} lo indica. La entrada se deja fuera. | Ver [Mensajes sobre los archivos del catálogo](#mensajes-sobre-los-archivos-del-catálogo). |
| «No hay nada seleccionado.» | Ninguna de las entradas seleccionadas se puede ejecutar (todas desconocidas, por ejemplo). | Marca entradas que existan. |
| «El perfil no contiene nada que se pueda ejecutar.» | Todas las entradas del perfil son desconocidas o no admiten la acción. | Comprueba los ID con `-List`. |
| «Cancelado.» | Respondiste «No» a «¿Empezar ahora?». No se cambió nada. | – |

### Menú y entrada de datos

| Mensaje | Causa | Qué hacer |
|---|---|---|
| «Sin resultados. ESC borra la búsqueda.» | Ninguna entrada coincide con la palabra buscada en este modo. | Esc, y después busca otra vez, o cambia de modo. |
| «Por favor, escribe s o n.» | Una pregunta de sí/no recibió otra respuesta. | Escribe s o n (o la palabra de tu idioma). |
| «Hace falta una respuesta para continuar.» / «Cancelar con Ctrl+C.» | Una pregunta de texto sin sugerencia recibió una respuesta vacía. | Escribe una respuesta. Ctrl+C cierra uwh; todavía no se ha instalado nada. |

### Perfiles

| Mensaje | Causa | Qué hacer |
|---|---|---|
| «El perfil '{0}' no existe.» | No hay ningún archivo `data\profiles\{0}.yaml`. Debajo, uwh lista los «Perfiles disponibles:», o dice «Todavía no hay perfiles.» | Comprueba el nombre. Mayúsculas y minúsculas dan igual. |
| «El perfil '{0}' está vacío.» | El archivo está vacío o solo tiene comentarios. | Añade `select:` con entradas. |
| «El nombre de perfil '{0}' no está permitido.» | El nombre tiene caracteres no permitidos, o es un nombre reservado como CON. | «Permitido: letras, números, espacios, - y _ (hasta 64 caracteres).» |
| «El perfil '{0}' se refiere a sí mismo.» | `extends` da vueltas en círculo. | Quita un `extends`. |
| «Demasiados perfiles anidados.» | Más de cinco perfiles se extienden unos a otros. | Acorta la cadena. |
| «Entrada en 'select' sin 'key'.» | Un bloque en `select` no tiene la línea `key:`. | Añade `key:` o escribe solo el ID. |
| «Se omite la entrada desconocida '{0}'.» | Un ID del perfil no está en el catálogo. | Comprueba con `-List`. ¿Está activado el repo propio con esta entrada? |
| «'{0}' no admite la acción '{1}'.» | La entrada {0} no puede hacer {1} (por ejemplo `uninstall` para «.NET Frameworks»). | Cambia `action`. |

### Preguntas

| Mensaje | Causa | Qué hacer |
|---|---|---|
| «Se omite {0} - {1}» con {1} = «Sin respuesta para: {0}» | Ejecución desatendida, una pregunta sin respuesta y sin sugerencia. El paso cuenta como fallido. | Ver [Preguntas y perfiles](#preguntas-y-perfiles). |

### La ejecución

| Mensaje | Causa | Qué hacer |
|---|---|---|
| «La instalación necesita permisos de administrador.» | Información antes de que pregunte Windows. | Responde «Sí» en la ventana de Windows. |
| «No se puede continuar sin permisos de administrador.» | A la pregunta de Windows se respondió «No» o se cerró. No se cambió nada. Código de salida 2. | Inicia otra vez y responde «Sí». O selecciona solo entradas que no necesiten permisos. |
| «No se pueden leer las respuestas - los permisos de administrador vinieron de otra cuenta.» | Ver [Permisos de administrador de otra cuenta](#permisos-de-administrador-de-otra-cuenta). | Inicia otra vez en una cuenta de administrador. |
| «Ya no está en el catálogo» | Una ejecución interrumpida continúa, pero la entrada ya no está en el catálogo (una actualización la quitó, o su repo está desactivado). | Aparece en el informe final. Instálala de otra manera, o vuelve a activar el repo. |

### Reinicio

| Mensaje | Causa | Qué hacer |
|---|---|---|
| «Windows debe reiniciarse para el siguiente paso.» / «¿Reiniciar ahora y continuar automáticamente después?» | Un paso necesita un reinicio. | Guarda tu trabajo, y después Intro. O «n» para reiniciar más tarde por tu cuenta. |
| «Windows se reiniciará en 10 segundos...» | Sigue el reinicio. | Guarda tu trabajo ya. |
| «De acuerdo - uwh seguirá solo después del próximo reinicio.» | Elegiste reiniciar más tarde. | Reinicia cuando te venga bien, e inicia sesión con la misma cuenta. |
| «Hace falta reiniciar - se omite. Reinicia el equipo más tarde por tu cuenta.» | El perfil dice `reboot: never`. La ejecución sigue. | Reinicia Windows cuando termine la ejecución. |
| «No se puede continuar automáticamente. Tras el reinicio:  uwh.cmd -Resume {0}» | No se pudo crear la tarea programada. | Tras el reinicio, ejecuta el comando mostrado en `apps\cli-uwh`. |

### Resultados de un paso

| Mensaje | Etiqueta | Significado |
|---|---|---|
| «Hace falta reiniciar» | OK | Hecho; Windows debe reiniciarse. |
| «Ya está instalado» | INFO | winget informó de un problema, pero el paquete está instalado. |
| «Ya está actualizado» | INFO | Nada que actualizar – o la actualización falló, ver [arriba](#actualizar-dice-ya-está-actualizado-pero-hay-una-versión-más-reciente). |
| «No está instalado» | INFO | Actualizar o Desinstalar algo que no está instalado. |
| «Ya está activado» / «No está activado» | INFO | La característica de Windows ya está activada / ya está desactivada. |
| «Ya está presente» / «No está presente» | INFO | El componente de Windows o el módulo de PowerShell ya está / no está. |

| Mensaje | Causa | Qué hacer |
|---|---|---|
| «Falta winget. Instala "App Installer" desde Microsoft Store.» | No se encontró winget, ni en la ruta de búsqueda ni en la carpeta de aplicaciones de Windows. | Ver [Falta winget](#falta-winget). |
| «La acción '{0}' no está disponible aquí.» | El modo de instalación no puede hacer esta acción (por ejemplo Actualizar para una característica de Windows). | Usa otra acción. |
| «{texto} (Code {0})» o «winget devuelve el código {0}» | winget falló. El texto es la última línea que escribió winget; si no hay, solo el código. | Ver [Un programa no se instala](#un-programa-no-se-instala). |
| «No es un enlace https válido.» | Descarga directa con una dirección que no es https. | Corrige `url` en la entrada. |
| «La suma de comprobación no coincide. Descarga descartada.» | El archivo descargado no es el que describe la entrada. No se inició nada. | Descarga cambiada por el fabricante: la entrada necesita un `sha256` nuevo. Si no esperabas un cambio, no te fíes del archivo. |
| «El instalador devuelve el código {0}» | El instalador descargado terminó con este código. | Busca el código de ese instalador; revisa `args`. |
| «Falta el proveedor NuGet: {0}» | Los módulos de PowerShell necesitan el proveedor NuGet, y no se pudo instalar. | Comprueba la conexión a Internet; prueba a mano `Install-PackageProvider -Name NuGet`. |
| «No se encontró el script: {0}» | El archivo del script no está ni junto al catálogo ni en su carpeta `scripts\`. | Pon el archivo ahí, o corrige `file`. |
| «El script devuelve el código {0}» | El script falló sin texto de error. | Mira las líneas `[OUT]` del registro. |
| «{texto} (Code {0})» | Un script falló; el texto es la primera línea con sentido de su salida de error. | Lee el texto; la salida completa está en el registro. |

### Mensajes sobre los archivos del catálogo

Aparecen como «Catálogo: …» al iniciar y bajo «Entradas con errores» en `-Doctor`. Casi todos empiezan por el ID de la
entrada, y en los repos propios por el nombre del repo.

| Mensaje | Causa | Qué hacer |
|---|---|---|
| «No se encontró el catálogo: {0}» | Falta `assets\catalog.yaml` – la instalación está dañada. | Vuelve a instalar uwh ([installation.md](installation.md#volver-a-instalar)). |
| «El catálogo no tiene la sección 'scripts'.» | El catálogo de uwh no tiene `scripts:`. | Vuelve a instalar uwh. |
| «La entrada está vacía.» | Una entrada no tiene campos. | Añade los campos o quita el ID. |
| «El ID '{0}' contiene caracteres no permitidos.» | Un ID, un `id` o un paquete en `with` tiene caracteres distintos de letras, números y `. _ ~ + -` (ID de entradas: letras, números, espacios, `-`, `_`). | Corrige el nombre. |
| «Falta el campo 'provider'.» | La entrada no tiene `provider`. | Añade uno ([settings.md](settings.md#campos-de-una-entrada)). |
| «provider '{0}' desconocido.» | `provider` tiene un valor que uwh no conoce. | winget, msstore, feature, capability, url, psmodule o script. |
| «Falta el campo 'id' para el provider '{0}'.» | winget, msstore, feature, capability y psmodule necesitan un `id`. | Añade `id`. |
| «El campo 'url' falta o no es un enlace https.» | Provider url sin una dirección https válida. | Corrige `url`. |
| «Falta el campo 'sha256' o no es válido - sin suma de comprobación no se descarga nada.» | Provider url sin una suma de comprobación válida (64 caracteres 0–9, A–F). | Añade la suma de comprobación: `Get-FileHash <archivo>` en PowerShell. |
| «Falta el campo 'file' para el provider 'script'.» | Provider script sin `file`. | Añade `file: nombre.ps1`. |
| «El nombre de archivo '{0}' no debe contener una ruta.» | `file` contiene `\`, `/` o `..`. | Solo el nombre del archivo. |
| «El nombre de archivo '{0}' debe terminar en .ps1.» | `file` no es un script de PowerShell. | Renómbralo. |
| «El campo 'scope' debe ser 'machine' o 'user'.» | Otro valor en `scope`. | Corrígelo. |
| «Acción sin 'name'.» | Un bloque en `actions` no tiene `name:`. | Añade `name: install` (o update, uninstall). |
| «Pregunta sin 'variable'.» | Una pregunta en `prompts` no tiene `variable:`. | Añádela. |
| «El nombre de variable '{0}' no está permitido.» | El nombre de la variable tiene caracteres distintos de letras, números y `_`, o empieza por un número. | Renómbrala. |
| «Tipo de pregunta desconocido '{0}'.» | `type` no es text, yesno ni secret. | Corrígelo. |
| «El campo 'with' solo funciona con el provider winget o msstore.» | `with` en una entrada de otro provider. | Quita `with`, o crea entradas separadas. |
| «El archivo '{0}' tiene errores: {1}» | Un archivo YAML no se puede leer; {1} dice por qué. Un catálogo propio o `repo.yaml` se deja entonces fuera; un perfil no se ejecuta; si es el catálogo de uwh, uwh se detiene (código de salida 1). | Corrige la línea indicada en {1}. |
| «La línea {0} contiene un tabulador. YAML solo admite espacios.» | Un tabulador en el archivo. | Sustituye los tabuladores por espacios. |
| «Línea {0}: '{1}' no es una entrada válida.» | Una línea sin `nombre: valor` donde se espera una. | Revisa los dos puntos y la sangría ([settings.md](settings.md#editar-los-archivos)). |

### Repos propios

| Mensaje | Causa | Qué hacer |
|---|---|---|
| «El ID contiene caracteres no permitidos.» | La clave de un repo en `repo.yaml` tiene caracteres distintos de letras, números, espacios, `-`, `_`. | Renómbrala. |
| «path '{0}' debe ser un nombre de carpeta simple.» | `path` contiene un separador de carpetas u otros caracteres. | Solo un nombre de carpeta: el repo siempre está en `data\`. |
| «path '{0}' está reservado para uwh.» | `path` es `profiles`, `keys`, `state` o `logs`. | Elige otro nombre. |
| «url '{0}' no es una dirección permitida (https, ssh, git@... o file:///).» | Por ejemplo `http://`. | Usa https o ssh. |
| «auth_method '{0}' no existe.» | Un valor distinto de none, ssh, https_token, https_basic. | Corrígelo. |
| «Falta git - los repos propios de la red no se descargan. Los repos locales siguen funcionando.» | Un repo tiene una `url`, pero git no está instalado. | Instala git (por ejemplo con uwh: categoría Desarrollo), o rellena la carpeta a mano. |
| «Descargando el repo propio '{0}'...» / «Actualizando el repo propio '{0}'...» | Información al iniciar. | – |
| «No se pudo descargar el repo propio '{0}'. Comprueba la dirección y el acceso en config\repo.yaml.» | `git clone` falló tras todos los intentos. | Revisa `url`, los permisos de acceso, la clave o el token. Prueba a mano `git clone <url>`. |
| «No se pudo actualizar el repo propio '{0}' - uwh sigue con la copia existente.» | `git pull` falló – sin red, o hay cambios locales en la carpeta del repo. | Nada urgente. Para limpiar, borra la carpeta; se vuelve a descargar en el próximo inicio. |

En `-Doctor`, un repo puede mostrar: «desactivado» (no activado), «falta la carpeta» (todavía no descargado, o un repo
local sin su carpeta), «sin config.yaml» (la carpeta no tiene archivo de catálogo), «{0} entrada(s)», «, sustituye {0}
entrada(s) de uwh».

### Actualización automática

| Mensaje | Causa | Qué hacer |
|---|---|---|
| «Descargando la nueva versión {0} (actual: {1})...» | Hay una versión más reciente en GitHub. | Espera. |
| «Actualizado a la versión {0}.» | Hecho; uwh se inicia de nuevo. | – |
| «La actualización falló - uwh sigue con la versión actual.» | Falló la descarga o la copia (sin red, carpeta bloqueada, sin espacio en disco). | Nada urgente – uwh lo intenta otra vez en el próximo inicio. Si sigue fallando: vuelve a instalarlo. |

### Comprobación del sistema

| Mensaje | Causa | Qué hacer |
|---|---|---|
| «FALTA» junto a winget, y «Falta winget. Instala "App Installer" desde Microsoft Store.» | No hay winget. Código de salida 1. | Ver [Falta winget](#falta-winget). |
| «falta - repos propios solo como carpeta local» junto a git | git no está instalado. | Solo hace falta para repos propios de un servidor. |
| «ERROR: {0}» junto a Catálogo | El catálogo no se puede leer en absoluto. | Lee {0}; si es el catálogo de uwh, vuelve a instalar uwh. |

### Mensajes del instalador

El instalador (`tools\uwh\install.ps1`) muestra «No se pudo completar la instalación.» y después uno de estos, más
«Detalles técnicos: …»:

| Mensaje | Causa | Qué hacer |
|---|---|---|
| «Se necesita al menos Windows PowerShell 5.1.» | Un Windows PowerShell muy antiguo. | Actualiza Windows. |
| «No se encontró uwh en la dirección indicada.» – «Posibles causas:» – «el repositorio (todavía) no es público» – «la dirección del script ya no es correcta» | La dirección de descarga responde «no encontrado» (404). | Revisa la dirección, o usa el ZIP de la versión. |
| «Acceso denegado. Probablemente el repositorio no es público.» | El servidor lo rechaza (401/403). | Usa el ZIP de la versión. |
| «No hay conexión a Internet o no se puede acceder al servidor.» | No se resuelven los nombres – no hay red. | Comprueba la conexión; o usa `-Quelle` con un ZIP. |
| «No se pudo establecer la conexión segura.» – «Suele deberse a un firewall o a un antivirus que analiza la conexión.» | Falló TLS. | Pregunta a quien gestione el firewall o el antivirus. |
| «No se permitió escribir en la carpeta de destino.» – «¿Está abierto uwh? En ese caso, hay que cerrarlo primero.» | Los archivos de la carpeta de destino están bloqueados o protegidos. | Cierra uwh y vuelve a intentarlo. |
| «El archivo comprimido no contiene ninguna carpeta.» | El archivo ZIP no es un archivo de uwh. | Usa un ZIP de GitHub o de las versiones publicadas. |
| «Conviene comprobar la conexión a Internet y volver a intentarlo.» | Cualquier otro problema. | Lee los detalles técnicos. |

Otras líneas del instalador: «Descargando uwh...», «Obteniendo uwh desde {0} ...», «Instalado en: {0}», «Acceso
directo creado en el escritorio.», «No se pudo crear el acceso directo.» (uwh funciona igual; inícialo con
`uwh.cmd`), «Iniciando uwh...», «Para iniciar:  {0}» (con `-KeinStart`). La descripción del acceso directo es «uwh -
elegir e instalar software».

### Mensajes de los scripts integrados

Aparecen tras ERROR, o en gris tras OK.

**Ajustar el Explorador**

| Mensaje | Significado |
|---|---|
| «Extensiones de archivo: visibles» / «Extensiones de archivo: ocultas» | lo que se ajustó |
| «Archivos ocultos: visibles» / «Archivos ocultos: no visibles» | lo que se ajustó |
| «Surte efecto tras el próximo inicio de sesión o al reiniciar el Explorador.» | cierra sesión y vuelve a iniciarla |
| «Acción desconocida '{0}'.» | el script se llamó con una acción distinta de install – solo posible a mano |

**Plan de energía**

| Mensaje | Significado / qué hacer |
|---|---|
| «Plan de energía: {0}» | el plan que está activo ahora: Equilibrado, Alto rendimiento o Economizador |
| «Pantalla: permanece encendida» / «Pantalla apagada tras: {0} minutos» | el tiempo de pantalla que se ajustó |
| «Tiempo de pantalla sin cambios (no se indicó un número válido).» | la respuesta no era un número entero de 0 o más |
| «Plan desconocido '{0}'. Posibles: 1, 2 o 3.» | respuesta incorrecta a la pregunta del plan – responde 1, 2 o 3 |
| «No se pudo establecer el plan de energía. Puede que esté bloqueado en este equipo.» | `powercfg` se negó, a menudo porque una directiva de empresa fija el plan |
| «Acción desconocida '{0}'.» | solo posible a mano |

Los dos errores sobre el plan aparecen con «Invoke-Install :» delante, por ejemplo «Invoke-Install : Plan desconocido
'9'. Posibles: 1, 2 o 3. (Code 1)».

**WindowGrid**

| Mensaje | Significado / qué hacer |
|---|---|
| «WindowGrid 1.3.1.1 ya está instalado.» | no se descargó nada; el acceso directo y el inicio automático se vuelven a ajustar |
| «Descargando WindowGrid 1.3.1.1...» / «Instalado en: {0}» | progreso |
| «Se inicia con Windows (cuentas de administrador).» / «No se inicia con Windows.» | la respuesta sobre el inicio automático |
| «En el primer inicio, responda No a la pregunta de instalación.» | la instalación propia de WindowGrid daría a todos los usuarios permiso de escritura en su carpeta |
| «Error en la descarga: {0}» | fallaron tres intentos – comprueba la conexión |
| «La suma de comprobación de la descarga no coincide. Cancelado.» | el archivo de Bitbucket cambió – no lo uses; no se instaló nada |
| «WindowGrid eliminado.» | hecho |
| «Hay archivos en uso. Reinicie Windows y vuelva a desinstalar.» | WindowGrid no se pudo cerrar del todo |
| «Acción desconocida '{0}'.» | solo posible a mano |

**Autodesk Fusion**

| Mensaje | Significado / qué hacer |
|---|---|
| «Autodesk Fusion {0} ya está instalado. Se actualiza solo en cada inicio.» | nada que hacer |
| «Autodesk Fusion {0} está instalado.» | hecho |
| «Error al descargar de Autodesk: {0}» | comprueba la conexión |
| «El programa de descarga no tiene una firma válida de Autodesk. Cancelado.» | el archivo descargado no es de fiar; no se inició nada |
| «Fusion no se instaló. Registro en %LOCALAPPDATA%\Autodesk» | el programa de descarga se ejecutó, pero después Fusion no figura como instalado – mira allí el registro de Autodesk |
| «Autodesk Fusion no está instalado.» | Desinstalar: nada que hacer |
| «Autodesk Fusion se ha eliminado.» | hecho |
| «No se pudo eliminar Fusion. ¿Sigue abierto?» | cierra Fusion y vuelve a intentarlo |
| «Falta el desinstalador de Fusion (streamer.exe).» | desinstala Fusion desde Configuración de Windows → Aplicaciones |
| «Acción desconocida '{0}'.» | solo posible a mano |

**VMware Workstation Pro**

| Mensaje | Significado / qué hacer |
|---|---|
| «No se encontró el instalador de VMware en Descargas.» | descarga primero el instalador ([usage.md](usage.md#vmware-workstation-pro-vmwareworkstation)) |
| «Instalador sin firma válida de VMware: no se ejecutó.» | el archivo no es de VMware ni de Broadcom, o está dañado – descárgalo otra vez |
| «La instalación de VMware terminó con el código {0}.» | la instalación falló; el código es del instalador de VMware |
| «VMware Workstation instalado (compilación {0}).» | hecho |
| «VMware Workstation ya está instalado (compilación {0}).» | ya está la misma compilación o una más reciente |
| «VMware Workstation desinstalado.» / «VMware Workstation no está instalado.» | Desinstalar: hecho / nada que hacer |
| «Acción desconocida '{0}'.» | solo posible a mano |

## Códigos de salida

Lo que devuelve uwh al terminar – útil para scripts que llaman a uwh:

| Código | Significado |
|---|---|
| 0 | Todo funcionó, o no había nada que hacer; también tras «Cancelado.», tras salir del menú, y tras `-Version`, `-List` y `-Doctor` con winget. |
| 1 | Al menos un paso falló; o un error inesperado; o `-Doctor` sin winget. |
| 2 | Uso incorrecto: idioma desconocido, ID de ejecución no válido o desconocido, un problema con el perfil, nada que ejecutar, permisos de administrador denegados. |

Cuando la ejecución la hizo una segunda ventana con permisos de administrador, uwh termina con el código de esa
ventana. Tras una actualización automática, con el código del uwh reiniciado.

Un error inesperado muestra su mensaje tras ERROR. Los detalles técnicos van al registro como `TRAP` – si la ejecución
ya tiene registro.

## Límites conocidos

- En el modo Actualizar, una actualización fallida parece «Ya está actualizado» (ver arriba).
- El registro de una ejecución empieza con el plan; los problemas con la actualización o con los repos propios antes
  de eso solo aparecen en pantalla.
- Una ejecución interrumpida puede continuar durante 30 días.
- Las preguntas solo sirven a los scripts; las respuestas no se pasan a winget.
- El instalador y la actualización automática descargan todo el proyecto (unos 20 MB, incluido ulh para Linux) y
  copian también los archivos de ulh.
