# Cómo funciona

## Componentes

uwh es un conjunto de scripts de PowerShell para Windows PowerShell 5.1. No necesita módulos adicionales ni otros
programas – salvo winget para instalar, y git para repos propios en un servidor.

```text
apps\cli-uwh\
├── uwh.cmd           archivo de inicio: llama a uwh.ps1 con "ExecutionPolicy Bypass"
├── uwh.ps1           programa principal: opciones, orden de inicio, menú, perfil, ejecución
├── VERSION           número de versión
├── classes\
│   ├── core.ps1      salida, registros, permisos de administrador, rutas, comprobación de entradas, cifrado
│   ├── yaml.ps1      lectura y escritura de los archivos YAML
│   ├── lang.ps1      idiomas y textos
│   ├── repos.ps1     repos propios: repo.yaml, git
│   ├── catalog.ps1   lectura, comprobación y unión de los catálogos
│   ├── providers.ps1 los modos de instalación: winget, características, descargas …
│   ├── menu.ps1      menú, preguntas, resumen
│   ├── execute.ps1   plan, ejecución, reinicio, informe
│   ├── profiles.ps1  lectura y guardado de perfiles
│   └── update.ps1    actualización automática
├── lang\             los textos: de.yaml, en.yaml, fr.yaml, it.yaml, es.yaml
├── assets\           catalog.yaml y los scripts integrados
├── templates\        plantillas para tus propios archivos
├── config\           *.example de uwh; tus repo.yaml y settings.yaml
├── data\             tuyo: perfiles, programas propios, claves, registros, estados intermedios
└── tests\            comprobaciones automáticas
```

## Orden de inicio

1. `uwh.cmd` inicia `powershell.exe -NoProfile -ExecutionPolicy Bypass -File uwh.ps1` con las opciones que diste. La
   directiva de ejecución solo se omite para este proceso; en Windows no cambia nada.
2. La consola pasa a UTF-8, el título de la ventana pasa a ser «uwh - unknown windows helper», y se activa TLS 1.2
   para las descargas.
3. En el primer inicio, tus propios archivos se crean a partir de las plantillas
   ([installation.md](installation.md#primer-inicio)).
4. Se elige el idioma ([settings.md](settings.md#idioma)).
5. `-Version`, `-Doctor` y `-List` responden y terminan aquí.
6. Salvo con `-NoUpdate` o `-Resume`: se descargan o actualizan los repos propios, y después uwh busca una versión
   nueva de sí mismo. Tras una actualización, uwh se inicia de nuevo con las mismas opciones más `-NoUpdate`, y el
   proceso antiguo termina con el código de salida del nuevo.
7. Con `-Resume`: la ejecución guardada continúa ([Reinicio y continuación](#reinicio-y-continuación)).
8. Limpieza: de los registros solo se guardan los 20 más recientes; los estados intermedios de más de 30 días se
   borran.
9. Se carga el catálogo. Las entradas con errores se informan («Catálogo: …») y se dejan fuera.
10. Con `-Profile`: se ejecuta el perfil. Si no, uwh pregunta una vez a winget qué está instalado (`winget export`) y
    abre el menú.

## El catálogo

uwh lee `assets\catalog.yaml` y después el `config.yaml` de cada repo propio activado, en el orden de
`config\repo.yaml`.

- Una entrada con el mismo ID que una anterior la sustituye. Así tus entradas ganan a las de uwh.
- Cada entrada se comprueba: caracteres permitidos en los ID, un provider conocido, los campos que necesita el
  provider, una dirección https con suma de comprobación para las descargas, un nombre de archivo `.ps1` simple para
  los scripts, preguntas válidas. Una entrada con errores se deja fuera con un mensaje; las demás siguen funcionando.
- Categorías: primero la lista de uwh en su orden, después las categorías nuevas de los repos propios, después las
  categorías que solo aparecen en entradas. El nombre de una categoría en cualquier idioma indica la misma categoría.
- En el menú, las entradas se ordenan por nombre dentro de su categoría, en el idioma mostrado.

## El plan

Tras Intro en el menú, o con `-Profile`, uwh prepara un plan:

- los pasos en orden – entrada, acción y respuestas,
- un ID de 12 caracteres,
- el idioma,
- si hacen falta permisos de administrador – si alguna entrada los necesita,
- si puede llegar un reinicio – si una entrada indica `reboot: required` o es una característica o un componente de
  Windows,
- el archivo de registro.

Después se recogen las preguntas ([usage.md](usage.md#preguntas)). En una ejecución desatendida, uwh toma las
respuestas del perfil y después las sugerencias del catálogo. Un paso cuya pregunta de texto o secreta sigue sin
respuesta se marca enseguida como fallido («Sin respuesta para: …») y no se ejecutará. Las respuestas de sí/no se
convierten siempre en `ja` o `nein`.

## Permisos de administrador

uwh se inicia sin permisos de administrador. Si el plan los necesita, uwh

1. guarda el plan como estado intermedio,
2. inicia un segundo uwh con «Ejecutar como administrador», y Windows pide permiso,
3. le pasa `-Resume <id> -StateDir <carpeta> -NoUpdate -Language <código>`,
4. espera y termina con el código de salida de la segunda ventana.

Si se deniega el permiso, el estado intermedio se vuelve a borrar.

Un proceso con permisos de administrador no ve las unidades de red (como `Z:`) del usuario que ha iniciado sesión.
Por eso uwh usa la ruta de red (`\\servidor\recurso\…`) para sí mismo y sus datos cuando está en una unidad de red.
`-Doctor` lo muestra.

## La ejecución

Para cada paso, uwh

1. muestra el paso y la nota de la entrada,
2. ejecuta el modo de instalación de la entrada (ver abajo),
3. muestra el resultado: OK (hecho), INFO (nada que hacer) o ERROR (no funcionó),
4. guarda el estado intermedio,
5. gestiona un reinicio si el paso lo ha pedido.

Un error inesperado dentro de un paso cuenta como ERROR para ese paso; la ejecución sigue. Con
`continue_on_error: false`, la ejecución se detiene tras el primer fallo; los pasos siguientes quedan pendientes.

Si la entrada de un paso ya no está en el catálogo cuando la ejecución continúa (tras un reinicio, por ejemplo), el
paso falla con «Ya no está en el catálogo».

## Modos de instalación

El campo `provider` de una entrada decide el modo.

### winget y Microsoft Store (`winget`, `msstore`)

Instalar:

```text
winget install --id <id> --exact --source winget --accept-source-agreements --disable-interactivity --silent --accept-package-agreements --scope machine
```

`msstore` usa `--source msstore`. Con `scope: user` no hay `--scope`. Si la instalación con `--scope machine` falla,
uwh lo intenta otra vez sin ella, porque algunos paquetes solo existen para el usuario que ha iniciado sesión.

| winget termina con | Resultado |
|---|---|
| el código 0 | OK |
| el código 3010 o 1641 | OK, «Hace falta reiniciar» – sigue el reinicio |
| otro código, pero el paquete está instalado | INFO «Ya está instalado» |
| otro código | ERROR con la última línea que escribió winget y el código, por ejemplo «… (Code -1978335212)» |

Actualizar usa `winget upgrade` con las mismas opciones. Si no termina con 0 o con un código de reinicio, el
resultado es INFO: «Ya está actualizado» si el paquete estaba instalado cuando se inició uwh; si no, «No está
instalado». Desinstalar usa `winget uninstall`; si falla y el paquete no está, el resultado es INFO «No está
instalado»; si no, ERROR.

uwh acepta por ti los contratos de los orígenes de paquetes y las licencias de los paquetes
(`--accept-source-agreements`, `--accept-package-agreements`).

**Versiones por idioma:** si una entrada tiene un `id` por idioma, Instalar toma el del idioma actual. Actualizar y
Desinstalar buscan el que está instalado.

**Qué está instalado** se pregunta una vez por inicio con `winget export` a un archivo temporal. Sirve para la columna
«instalado», para la preselección y para las versiones por idioma.

**`with`:** los demás paquetes van después del paquete principal y se van antes que él:

| Acción | Orden | Nota |
|---|---|---|
| Instalar | paquete principal, después los demás | si el paquete principal falla, los demás no se intentan |
| Actualizar | paquete principal, después los demás | los demás se vuelven a *instalar*, porque `winget upgrade` no los ve todos (los plugins de IrfanView, por ejemplo) |
| Desinstalar | los demás, después el paquete principal | se intenta cada paquete |

Si uno de los demás paquetes falla, el paso falla con un mensaje que empieza por su ID de paquete.

### Características de Windows (`feature`)

Instalar: si la característica ya está activada, INFO «Ya está activado». Si no, `Enable-WindowsOptionalFeature
-Online -All -NoRestart` (con todo aquello de lo que depende). Desinstalar: si está desactivada, INFO «No está
activado»; si no, `Disable-WindowsOptionalFeature -Online -NoRestart`. Si Windows informa de que hace falta un
reinicio, sigue el reinicio.

### Componentes opcionales de Windows (`capability`)

Instalar: si está presente, INFO «Ya está presente»; si no, `Add-WindowsCapability -Online`. Desinstalar: si falta,
INFO «No está presente»; si no, `Remove-WindowsCapability -Online`. Sigue un reinicio si Windows lo pide.

### Descarga directa (`url`)

Solo Instalar. uwh descarga el archivo desde la dirección https a la carpeta temporal y compara su suma de
comprobación SHA-256 con `sha256`. Si no coinciden: ERROR «La suma de comprobación no coincide. Descarga
descartada.» – no se inicia nada.

- Una dirección que termina en `.msi` se inicia con `msiexec.exe /i <archivo>` y `args` (predeterminado
  `/qn /norestart`).
- Todo lo demás se trata como un `.exe` y se inicia con `args` (predeterminado `/S`).
- Código 0: OK. Código 3010 o 1641: OK, sigue el reinicio. Otros códigos: ERROR «El instalador devuelve el
  código …».
- Después se borra el archivo descargado.

Ninguna entrada del catálogo de uwh usa este modo (versión 0.3.0.0).

### Módulos de PowerShell (`psmodule`)

Primero uwh se asegura de que esté el proveedor de paquetes NuGet (para el usuario que ha iniciado sesión con
`scope: user`, si no, para todos los usuarios).

- Instalar: si el módulo está, INFO «Ya está presente». Si no, `Install-Module -Force -AllowClobber`, más
  `-AcceptLicense` si el PowerShellGet instalado lo conoce – así se acepta por ti la licencia del módulo.
- Actualizar: `Update-Module -Force`.
- Desinstalar: `Uninstall-Module -AllVersions -Force`.

Ninguna entrada del catálogo de uwh usa este modo (versión 0.3.0.0).

### Scripts (`script`)

uwh busca el archivo junto al archivo del catálogo y después en su carpeta `scripts\`. Lo ejecuta en un proceso
propio: `powershell.exe -NoProfile -ExecutionPolicy Bypass -File <script> -Action <acción>`. Las respuestas llegan
como variables de entorno – solo las que la entrada pide en esta acción – más `UWH_LANG`. El código 0 es OK, 3010 es
OK con reinicio, todo lo demás es ERROR. Reglas para escribir scripts:
[settings.md](settings.md#escribir-un-script).

## Reinicio y continuación

1. Tras cada paso, el plan se guarda como estado intermedio.
2. Un paso informa de que Windows debe reiniciarse. Entonces depende de `reboot` ([settings.md](settings.md#reboot)):
   - `never`: un aviso, y la ejecución sigue.
   - `ask` con alguien delante del PC: uwh pregunta. Con «No», prepara la continuación (abajo) y detiene la
     ejecución.
   - `auto`, o `ask` en una ejecución desatendida: sin pregunta.
3. uwh crea una tarea programada `uwh-weiter-<id>`: cuando el mismo usuario inicie sesión, ejecutar con los
   privilegios más altos
   `powershell.exe -NoProfile -ExecutionPolicy Bypass -File "<uwh.ps1>" -Resume <id> -StateDir "<carpeta>" -Language <código>`.
   También se ejecuta con batería y se detiene como muy tarde a las 4 horas.
4. «Windows se reiniciará en 10 segundos...» – después Windows se reinicia a la fuerza: los programas abiertos se
   cierran sin preguntar.
5. Tras el inicio de sesión, la tarea inicia uwh. uwh borra la tarea, carga el estado intermedio y continúa con el
   paso siguiente, en el idioma de la ejecución.
6. Cuando ya no queda ningún paso pendiente, el estado intermedio se borra.

## Estado intermedio

`data\state\<id>.json` contiene el plan: los pasos con su estado (`offen` = pendiente, `ok`, `nichts` = nada que
hacer, `fehler` = fallido) y su mensaje, las opciones, el idioma, el archivo de registro – y las respuestas.

Las respuestas están **cifradas** con la protección de datos de Windows (DPAPI). Solo el mismo usuario en el mismo
PC puede leerlas. Si el cifrado falla, la respuesta no se guarda en absoluto, en lugar de guardarse legible. Si los
permisos de administrador los dio otra cuenta, esa cuenta no puede leerlas (ver
[troubleshooting.md](troubleshooting.md#permisos-de-administrador-de-otra-cuenta)).

Los estados intermedios de las ejecuciones terminadas se borran. Los de las ejecuciones que nunca terminaron se
borran a los 30 días.

## Registros

Cada ejecución escribe un registro: `data\logs\uwh-<fecha>-<hora>.log`, por ejemplo `uwh-20261202-140311.log`. La
ejecución con permisos de administrador y la continuación tras un reinicio escriben en el mismo archivo. El registro
empieza cuando se prepara el plan; lo que pasa antes (actualización, repos propios, avisos sobre el catálogo) no está
en él.

Cada línea tiene la hora, un tipo y el texto:

```text
2026-12-02 14:03:15 [STEP] [2/5] Mozilla Firefox
2026-12-02 14:03:15 [CMD] C:\…\winget.exe install --id Mozilla.Firefox --exact …
```

| Tipo | Qué |
|---|---|
| `RUN` | inicio de la ejecución: ID, número de pasos, desde dónde empieza |
| `STEP` | empieza un paso |
| `CMD` | un comando que ejecuta uwh. El nombre de usuario y la contraseña en las direcciones se sustituyen por `***`. |
| `OUT` | lo que escribió ese comando |
| `OK`, `INFO`, `WARN`, `ERROR` | los mensajes que también estaban en pantalla |
| `TRAP` | un error inesperado, con detalles técnicos |

uwh guarda los 20 registros más recientes y borra los más antiguos al iniciarse.

## Actualización automática

1. Leer `https://raw.githubusercontent.com/sorglos-it/unknown-helper/main/apps/cli-uwh/VERSION` (como mucho 8
   segundos).
2. Compararlo como número de versión con el `VERSION` local. Solo cuenta un número mayor.
3. Descargar `https://codeload.github.com/sorglos-it/unknown-helper/zip/refs/heads/main` y descomprimirlo en la
   carpeta temporal.
4. Copiarlo archivo por archivo sobre la carpeta del proyecto, saltándose `apps\cli-uwh\data`,
   `apps\cli-uwh\config\repo.yaml` y `apps\cli-uwh\config\settings.yaml`. No se borra nada.
5. Iniciarse de nuevo.

Cuándo no se hace: [installation.md](installation.md#actualizaciones).

## Seguridad

- Los ID, los ID de paquete, los nombres de archivo y los nombres de variable se comprueban: solo pasan los
  caracteres permitidos. Así, los datos de un catálogo o de un perfil no pueden colar opciones extra en una línea de
  comandos.
- Descargas directas solo por https, y solo con suma de comprobación. Una descarga con una suma de comprobación
  incorrecta nunca se inicia.
- Los scripts se ejecutan en un proceso propio y solo reciben las variables que pide su entrada. Un perfil venido de
  otro sitio no puede definir, por ejemplo, `PATH` para un script con permisos de administrador.
- Las respuestas secretas nunca van a los perfiles. Las respuestas de los estados intermedios están cifradas.
- Las credenciales de los repos propios vienen solo de variables de entorno y llegan a git a través del entorno – no
  en la dirección, no en la línea de comandos. En los registros, las credenciales de las direcciones se ocultan.
- Los repos propios solo pueden estar en carpetas bajo `data\`.
- La actualización nunca toca `data\` ni tus dos archivos de configuración.
- Scripts integrados: el programa de descarga de Fusion y el instalador de VMware solo se ejecutan con una firma
  válida de Autodesk o de VMware/Broadcom; WindowGrid solo con las sumas de comprobación esperadas.
- **uwh acepta licencias por ti:** los contratos de los paquetes y orígenes de winget, las licencias de los módulos
  de PowerShell y los términos de licencia de VMware. Selecciona solo lo que tengas derecho a instalar.
- SSH para los repos propios acepta automáticamente la clave de un servidor nuevo en el primer contacto.
- Para `git pull` en los repos propios, uwh permite carpetas que pertenecen a otra cuenta (`safe.directory`), solo
  para este comando – para repos en un NAS.
