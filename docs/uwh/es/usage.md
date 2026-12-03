# Uso

## Iniciar uwh

- Haz doble clic en el acceso directo **uwh** del escritorio (lo crea el instalador), o
- haz doble clic en `uwh.cmd` en la carpeta `apps\cli-uwh`, o
- en PowerShell o en el símbolo del sistema, en la carpeta `apps\cli-uwh`: `.\uwh.cmd`, seguido de opciones si
  quieres (ver [Opciones de línea de comandos](#opciones-de-línea-de-comandos)).

`uwh.cmd` inicia Windows PowerShell con «ExecutionPolicy Bypass». Así Windows no bloquea los scripts de uwh, y no hay
que cambiar nada en Windows para ello.

Al iniciarse, uwh

1. actualiza tus repos propios y se actualiza a sí mismo, si hay algo nuevo (ver
   [installation.md](installation.md#actualizaciones)),
2. muestra «Un momento - buscando programas instalados...» mientras pregunta a winget qué está instalado,
3. abre el menú.

## El menú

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

De arriba abajo:

- **Cabecera:** nombre y versión de uwh.
- **Pregunta:** lo que hace el modo actual – «¿Qué instalar?», «¿Qué actualizar?» o «¿Qué desinstalar?». Durante una
  búsqueda muestra en su lugar «Búsqueda: …» con la palabra buscada.
- **Lista:** las entradas, agrupadas por categoría (nombres de categoría en mayúsculas), ordenadas por nombre. En cada
  línea:
  - `>` marca el cursor,
  - `[x]` significa marcada, `[ ]` sin marcar,
  - nombre y descripción breve,
  - **instalado** si el programa ya está. Esto solo funciona con programas de winget y de Microsoft Store, y solo en
    una ventana lo bastante ancha (unos 73 caracteres).
- **Teclas** abajo, el modo actual, el idioma y cuántas entradas están marcadas («2 seleccionado(s)»).

El marco mide como mucho 78 caracteres de ancho y se estrecha con ventanas estrechas (hasta 46 caracteres). Los
nombres y descripciones que no caben terminan en un punto. Si la lista es más larga que la ventana, se desplaza con el
cursor.

Cuando se abre el menú, uwh ya ha marcado las entradas recomendadas que todavía no están instaladas. En la versión
0.3.0.0 son 7-Zip, Notepad++, Windows Terminal, Mozilla Firefox y VLC media player.

### Teclas

| Tecla | Qué hace |
|---|---|
| Flecha arriba / flecha abajo | Mover el cursor una entrada. |
| Re Pág / Av Pág | Mover el cursor cinco entradas. |
| Inicio / Fin | Saltar a la primera / última entrada. |
| Espacio | Marcar o desmarcar la entrada bajo el cursor. |
| Intro | Continuar con las entradas marcadas. Mientras no haya nada marcado, Intro no hace nada. |
| `/` | Buscar: escribe una palabra abajo («Buscar:») y pulsa Intro. Intro sin palabra termina la búsqueda. |
| `A` | Marcar todas las entradas de la lista. Si ya están todas marcadas, desmarcarlas todas. Durante una búsqueda, solo afecta a los resultados. |
| `P` | Cargar un perfil guardado (ver [más abajo](#cargar-un-perfil-en-el-menú)). |
| `M` | Cambiar el modo: Instalar → Actualizar → Desinstalar → Instalar … Al cambiar se borran todas las marcas. |
| `L` | Cambiar el idioma: Deutsch → English → Français → Italiano → Español → Deutsch … Las marcas se mantienen. uwh recuerda el idioma para el próximo inicio (en `config\settings.yaml`). |
| Esc | Durante una búsqueda: terminar la búsqueda. Si no: salir de uwh. |

Las letras funcionan en minúscula y en mayúscula.

### Búsqueda

La búsqueda encuentra cada entrada cuyo nombre, ID, descripción o categoría contiene la palabra – en el idioma que
ves y en el texto base en inglés. Mayúsculas y minúsculas dan igual. Ejemplo: pulsa `/`, escribe `pdf`, pulsa Intro.

Si nada coincide, la lista muestra «Sin resultados. ESC borra la búsqueda.»

### Modos

| Modo | Qué muestra |
|---|---|
| Instalar | cada entrada que se puede instalar |
| Actualizar | solo entradas que se pueden actualizar: programas de winget y de Microsoft Store, módulos de PowerShell |
| Desinstalar | solo entradas que se pueden desinstalar |

Las entradas que no pueden hacer lo que hace el modo no aparecen en ese modo. Ejemplos: «.NET Frameworks» y
«C++ Runtimes» no se pueden desinstalar con uwh, porque otros programas los necesitan. «Ajustar el Explorador» y «Plan
de energía» son ajustes – solo existen en el modo Instalar.

### Cargar un perfil en el menú

`P` abre «Cargar perfil» con una lista numerada de los perfiles guardados y la línea «Número (o INTRO para volver):».
Escribe el número y pulsa Intro. Intro sin número, o un número que no está en la lista, vuelve atrás.

El perfil sustituye todas las marcas. Sus respuestas se usan como sugerencias para las preguntas (ver más abajo). Las
opciones de un perfil (`unattended`, `continue_on_error`, `reboot`) no cuentan en el menú – solo se aplican cuando un
perfil se inicia con `-Profile`.

Si todavía no hay ningún perfil, uwh muestra «Todavía no hay perfiles.» y cómo crear uno: «Un perfil se crea en el
menú: seleccionar y luego confirmar "¿Guardar primero la selección como perfil?" con s.» Después «Pulsa una tecla para
continuar...».

## Preguntas

Algunas entradas necesitan datos. «Ajustar el Explorador», por ejemplo, pregunta si se deben mostrar las extensiones
de archivo. Todas las preguntas vienen **antes** de que se instale nada, bajo el título «Hacen falta algunos datos»
con la línea «Después, todo se ejecuta sin interrupciones.» El nombre de cada entrada aparece encima de sus preguntas.

Hay tres tipos de preguntas:

| Tipo | Cómo responder |
|---|---|
| sí / no | `[S/n]` significa: Intro = sí. `[s/N]` significa: Intro = no. Sí es y, yes, j, ja, o, oui, s, si, sí, sì o true; no es n, no, nein, non o false – en cualquier idioma de la interfaz. Cualquier otra cosa: «Por favor, escribe s o n.» |
| texto | Una sugerencia entre corchetes, como `[15]`, se acepta con Intro. Sin sugerencia hace falta una respuesta: «Hace falta una respuesta para continuar.» y «Cancelar con Ctrl+C.» |
| secreta | Para contraseñas. Lo que escribes no se muestra. Las respuestas secretas nunca se guardan en un perfil. |

Si un perfil ya tiene una respuesta, se muestra como sugerencia.

## Resumen e inicio

Después viene «Se hará lo siguiente»: cada entrada con lo que se hará con ella (instalar, actualizar o desinstalar),
el número de pasos («1 paso», «4 pasos») y, si corresponde:

- «Windows pedirá permisos de administrador en un momento.»
- «Puede que haga falta reiniciar - después uwh sigue solo.»

Luego «¿Empezar ahora?». Intro significa sí – salvo que se vaya a desinstalar algo: entonces Intro significa no, para
que nada se desinstale por accidente.

- **No:** uwh pregunta «¿Guardar la selección como perfil?» (Intro = no) y termina con «Cancelado.»
- **Sí:** uwh pregunta «¿Guardar primero la selección como perfil?» (Intro = no) y después empieza la ejecución.

### Guardar un perfil

Tras un sí a una de las dos preguntas, uwh pregunta «Nombre del perfil:».

- Permitido: letras (también con acentos, como Büro u Oficina), números, espacios, `-` y `_`, hasta 64 caracteres,
  empezando por una letra o un número. No se permiten los nombres que Windows reserva para dispositivos: CON, PRN,
  AUX, NUL, COM0 a COM9, LPT0 a LPT9.
- Un nombre incorrecto da «El nombre de perfil '…' no está permitido.» y «Permitido: letras, números, espacios, - y _
  (hasta 64 caracteres).» – entonces escribe otro.
- Intro sin nombre: no se guarda ningún perfil.
- Un perfil con el mismo nombre se sustituye.

uwh muestra «Guardado: …» con la ruta del archivo. Qué contiene un perfil: [settings.md](settings.md#perfiles).

## La ejecución

### Permisos de administrador

La mayoría de los programas necesitan permisos de administrador. Si uwh no los tiene, muestra «La instalación
necesita permisos de administrador.» y Windows pide permiso.

- **Sí:** se abre una segunda ventana de uwh con permisos de administrador que hace la ejecución. La primera ventana
  espera a que termine.
- **No:** «No se puede continuar sin permisos de administrador.» No se ha cambiado nada. Pulsa una tecla para cerrar.

Si das los permisos con **otra** cuenta (un nombre y una contraseña de administrador), lee antes
[troubleshooting.md](troubleshooting.md#permisos-de-administrador-de-otra-cuenta).

### Pasos

La ventana muestra «Instalación en curso». Para cada paso:

```text
> [2/5] Mozilla Firefox
  En curso - puede tardar unos minutos...
  OK    Mozilla Firefox
```

- el número del paso y el nombre,
- la nota de la entrada en gris, si tiene una (por ejemplo «Versión de prueba, de pago tras 40 días.» para WinRAR),
- «En curso - puede tardar unos minutos...» – nada se mueve mientras se instala un programa. No cierres la ventana.
- el resultado:

| Etiqueta | Significado | Texto tras el nombre |
|---|---|---|
| **OK** (verde) | hecho | nada, o «Hace falta reiniciar» |
| **INFO** (azul) | nada que hacer | «Ya está instalado», «Ya está actualizado», «No está instalado», «Ya está activado», «No está activado», «Ya está presente» o «No está presente» |
| **ERROR** (rojo) | no funcionó | el motivo, por ejemplo la última línea que escribió winget y su código |
| **AVISO** (amarillo) | un aviso, por ejemplo sobre un reinicio | el aviso |

En otros idiomas las etiquetas tienen otras palabras, pero los mismos colores.

Los scripts muestran su propia salida en gris cuando terminan.

Un paso fallido no detiene la ejecución; sigue el paso siguiente. Un perfil puede cambiarlo
(`continue_on_error: false`).

### Reinicio

Algunos pasos necesitan reiniciar Windows antes del siguiente – las características de Windows, por ejemplo. Entonces
uwh muestra «Windows debe reiniciarse para el siguiente paso.» y pregunta «¿Reiniciar ahora y continuar
automáticamente después?» (Intro = sí).

- **Sí:** «Windows se reiniciará en 10 segundos...» – después Windows se reinicia. **Los programas que sigan abiertos
  se cierran sin preguntar. Guarda antes tu trabajo.** Cuando vuelvas a iniciar sesión con la misma cuenta, uwh se
  inicia solo y continúa con el paso siguiente, en el mismo idioma.
- **No:** «De acuerdo - uwh seguirá solo después del próximo reinicio.» La ejecución se detiene aquí. Cuando más
  tarde reinicies Windows por tu cuenta, uwh continúa después de que inicies sesión.

Si uwh no puede preparar la continuación automática, muestra «No se puede continuar automáticamente. Tras el
reinicio:  uwh.cmd -Resume …» con un ID de ejecución. Tras el reinicio, ejecuta tú mismo ese comando en la carpeta
`apps\cli-uwh`.

Un perfil puede decidirlo de antemano: no reiniciar nunca, preguntar siempre o reiniciar sin preguntar (`reboot`, ver
[settings.md](settings.md#perfiles)). Sin pregunta – en una ejecución desatendida, por ejemplo – uwh reinicia sin
preguntar, salvo que el perfil diga `reboot: never`.

### Fin

```text
+============================================================================+
|  Listo. Completados: 3, sin cambios: 1, fallidos: 1                        |
+============================================================================+

  No ha funcionado:
    - Bitdefender Antivirus: …

  Registro: C:\Users\Anna\AppData\Local\Programs\uwh\apps\cli-uwh\data\logs\uwh-20261202-140311.log
```

- **Completados:** hecho (OK),
- **sin cambios:** nada que hacer (INFO),
- **fallidos:** no funcionó, listado bajo «No ha funcionado:» con el motivo,
- «Pendientes: …» aparece si no se llegó a algunos pasos – tras un «No» a la pregunta del reinicio, por ejemplo, o
  cuando un perfil con `continue_on_error: false` se detuvo en un error.

«Registro:» indica dónde está el registro de esta ejecución (ver [how-it-works.md](how-it-works.md#registros)).
Después «Pulsa una tecla para salir...».

## Perfiles

Un perfil es una selección guardada con sus respuestas – por ejemplo «Office» para cada PC de oficina. Para
ejecutarlo en otro PC, escribe en la carpeta `apps\cli-uwh`:

```powershell
.\uwh.cmd -Profile Office
```

No hay menú. uwh hace las preguntas que el perfil no responde, muestra el resumen, pregunta «¿Empezar ahora?» y
ejecuta.

Completamente sin preguntas:

```powershell
.\uwh.cmd -Profile Office -Unattended
```

O con `unattended: true` en el perfil. Entonces no hay preguntas, ni resumen, ni «Pulsa una tecla». Las preguntas sin
respuesta en el perfil toman su sugerencia del catálogo. Un paso que sigue sin respuesta se omite y se informa (ver
[troubleshooting.md](troubleshooting.md#preguntas-y-perfiles)).

**A otro PC:** copia el archivo del perfil de `apps\cli-uwh\data\profiles\` a la misma carpeta del otro PC. Las
respuestas secretas no están en el archivo – uwh vuelve a preguntarlas, u omite el paso en una ejecución desatendida.

**El perfil de ejemplo:** en el primer inicio, uwh crea el perfil `beispiel` («ejemplo»): 7-Zip, Firefox, Notepad++,
VLC y «Ajustar el Explorador». Pruébalo con `.\uwh.cmd -Profile beispiel`.

Escribir perfiles tú mismo: [settings.md](settings.md#perfiles). Los ID de todas las entradas: `.\uwh.cmd -List`.

## Tus propios programas

Los programas que faltan en el catálogo de uwh se pueden añadir en `apps\cli-uwh\data\eigene\config.yaml`. Después
aparecen en el menú como todos los demás. Cómo: [settings.md](settings.md#programas-propios). Para varios PC o un
equipo existen los repos propios ([settings.md](settings.md#repos-propios)).

## Opciones de línea de comandos

Para `uwh.cmd` en la carpeta `apps\cli-uwh`. Mayúsculas y minúsculas dan igual.

| Opción | Qué hace |
|---|---|
| `-Profile <nombre>` | Ejecutar el perfil `data\profiles\<nombre>.yaml` sin el menú. |
| `-Unattended` | Junto con `-Profile`: sin preguntas, sin resumen, sin esperar una tecla. Sin `-Profile` no cambia ni el menú ni la ejecución. |
| `-Language <código>` | Usar este idioma solo en este inicio: `de`, `en`, `fr`, `it` o `es`. No se guarda. |
| `-List` | Mostrar todas las entradas por categoría, cada una con su ID y su descripción. Después termina. |
| `-Doctor` | Hacer la comprobación del sistema (ver más abajo). Después termina. |
| `-Version` | Mostrar la versión, por ejemplo `uwh 0.3.0.0`. Después termina. |
| `-NoUpdate` | Iniciar sin comprobar actualizaciones y sin actualizar los repos propios. |
| `-NoScan` | No buscar programas instalados. El inicio es más rápido, pero el menú no muestra «instalado», y se marcan todas las entradas recomendadas. |
| `-Resume <id>` | Continuar una ejecución interrumpida. uwh lo usa él mismo – para la ventana de administrador y tras un reinicio. |
| `-StateDir <carpeta>` | Guardar los estados intermedios y los registros de las ejecuciones en esta carpeta en lugar de `data\`. uwh lo usa él mismo, junto con `-Resume`. |

Ejemplos:

```powershell
.\uwh.cmd -Language fr
```

```powershell
.\uwh.cmd -Profile Office -Unattended
```

```powershell
.\uwh.cmd -List
```

Qué devuelve uwh al terminar (código de salida): [troubleshooting.md](troubleshooting.md#códigos-de-salida).

## Comprobación del sistema (-Doctor)

```powershell
.\uwh.cmd -Doctor
```

muestra bajo el título «Comprobación del sistema»:

| Línea | Qué muestra |
|---|---|
| Windows | edición, número de compilación y tipo de procesador, por ejemplo `Microsoft Windows 11 Pro (Build 26100, AMD64)` |
| PowerShell | versión de Windows PowerShell |
| Administrador | «sí» si uwh se ejecuta con permisos de administrador; si no, «no» |
| winget | dónde está winget, o «FALTA» |
| Idioma | el idioma y de dónde viene: «(como Windows)», «(configurado)» en `config\settings.yaml`, o «(en la línea de comandos)» |
| Carpeta de datos | dónde se guardan los estados intermedios y los registros |
| Carpeta | dónde está uwh |
| Unidad de red | solo si uwh está en una unidad de red: «sí -> como administrador, uwh usa \\\\servidor\\…» (la ruta de red que usan las ventanas de administrador) |
| git | dónde está git, o «falta - repos propios solo como carpeta local» |
| Catálogo | por ejemplo «94 entradas, 16 categorías» – o «ERROR: …» si no se puede leer el catálogo |
| Repos propios | una línea por repo propio: nombre, «git» o «local», y su estado: «desactivado», «falta la carpeta», «sin config.yaml» o «3 entrada(s)» (con «, sustituye 1 entrada(s) de uwh» si algunas de sus entradas sustituyen a las de uwh) |
| Entradas con errores: | cada entrada que tiene un error, con el motivo. Estas entradas no aparecen en el menú. |

Al final, si falta winget: «Falta winget. Instala "App Installer" desde Microsoft Store.»

## Qué contiene el catálogo

16 categorías, en este orden: Esenciales, Navegadores, Oficina, Desarrollo, Entornos de ejecución, Impresión 3D y CAD,
Multimedia, ArtCraft, Juegos, Dispositivos, Acceso remoto y redes, Virtualización, Comunicación, Seguridad,
Características de Windows, Configuración de Windows. Tus propias categorías van al final.

La lista actual con todos los ID:

```powershell
.\uwh.cmd -List
```

### Entradas con una nota

Estas entradas muestran una nota en gris antes de ejecutarse (versión 0.3.0.0):

| Entrada | Nota |
|---|---|
| WinRAR | Versión de prueba, de pago tras 40 días. |
| WindowGrid | Solo funciona en cuentas de administrador. Desactive su actualización automática insegura. |
| DeepL | Para iniciar sesión se necesita una cuenta gratuita de DeepL. |
| PhraseExpress | Gratis solo para uso privado. El uso profesional requiere licencia. |
| AusweisApp | Requiere un lector de tarjetas o un móvil NFC. |
| Docker Desktop | Necesita WSL2. Selecciónelo también. |
| C++ Runtimes | Instala también las versiones 2005-2013, que ya no reciben parches de seguridad. |
| .NET Frameworks | Instala también .NET 8, que ya no recibe parches de seguridad. |
| Autodesk Fusion | Necesita una cuenta de Autodesk. Gratis solo para uso privado; el uso profesional es de pago. |
| EasyEDA Pro | Necesita una cuenta gratuita de EasyEDA para activarse. |
| Steam | Para jugar se necesita una cuenta de Steam gratuita. |
| Epic Games Launcher | Se necesita una cuenta de Epic Games gratuita. |
| GOG Galaxy | Se necesita una cuenta de GOG gratuita. |
| EA app | Se necesita una cuenta de EA gratuita. |
| Ubisoft Connect | Se necesita una cuenta de Ubisoft gratuita. |
| Battle.net | Se necesita una cuenta de Battle.net gratuita. |
| Razer Synapse 4 | Abre el instalador de Razer. Pulse allí Instalar. |
| VMware Workstation Pro | Antes descargue el instalador de support.broadcom.com (cuenta gratuita) en Descargas. |
| Bitdefender Antivirus | Necesita clics al instalar y una cuenta de Bitdefender. |
| Hyper-V | Solo disponible en Windows Pro y Enterprise. |

«C++ Runtimes» y «.NET Frameworks» traen más paquetes consigo: los entornos de ejecución de C++ de 2005 a 2013 y el
de 2015+ para programas de 32 bits, y .NET 8 y .NET 11. IrfanView viene con sus plugins.

## Los scripts integrados

Cinco entradas no son paquetes, sino pequeños scripts que vienen con uwh (en `apps\cli-uwh\assets\`).

### Ajustar el Explorador (`explorer`)

Categoría Configuración de Windows. Solo modo Instalar («Aplicar ajustes»). Sin permisos de administrador; solo
cambia los ajustes del usuario que ha iniciado sesión.

| Pregunta | Sugerencia |
|---|---|
| ¿Mostrar siempre las extensiones? | sí |
| ¿Mostrar archivos ocultos? | no |

Muestra lo que ha ajustado («Extensiones de archivo: visibles», «Archivos ocultos: no visibles» …) y «Surte efecto
tras el próximo inicio de sesión o al reiniciar el Explorador.»

### Plan de energía (`energie`)

Categoría Configuración de Windows. Solo modo Instalar («Establecer el plan de energía»). Necesita permisos de
administrador.

| Pregunta | Sugerencia |
|---|---|
| Plan: 1 = Equilibrado, 2 = Alto rendimiento, 3 = Economizador | 1 |
| ¿Apagar la pantalla tras cuántos minutos? (0 = nunca) | 15 |

El tiempo de pantalla vale con corriente y con batería. Sin un número válido, el tiempo de pantalla se queda como
está («Tiempo de pantalla sin cambios (no se indicó un número válido).»). Los perfiles antiguos con las respuestas
`ausgewogen`, `hoechstleistung` o `energiesparen` siguen funcionando.

### WindowGrid (`windowgrid`)

Categoría Esenciales. Instalar y Desinstalar. Necesita permisos de administrador. WindowGrid coloca las ventanas en
una cuadrícula con el ratón. Solo funciona en cuentas de administrador.

- Descarga WindowGrid 1.3.1.1 (la última versión, de mayo de 2016) del almacenamiento del fabricante en Bitbucket,
  comprueba la descarga con una suma de comprobación fija y pone `WindowGrid.exe` en `C:\Program Files\WindowGrid`,
  con un acceso directo en el menú Inicio para todos los usuarios.
- Pregunta «¿Iniciar WindowGrid con Windows?» (sugerencia: sí). Sí: una tarea programada «WindowGrid» lo inicia en
  cada inicio de sesión de un administrador, con todos los permisos. No: esa tarea se elimina.
- Cuando WindowGrid se inicia por primera vez, pregunta por su propia instalación. Responde **No** – uwh te lo
  recuerda: «En el primer inicio, responda No a la pregunta de instalación.»
- WindowGrid descarga sus propias actualizaciones por una conexión insegura (http). Desactívalo en WindowGrid.
- Desinstalar: cierra WindowGrid, elimina la tarea, el acceso directo y la carpeta.

### Autodesk Fusion (`fusion`)

Categoría Impresión 3D y CAD. Instalar y Desinstalar; no Actualizar – Fusion se actualiza solo en cada inicio. Sin
permisos de administrador: Fusion se instala solo para el usuario que ha iniciado sesión, como la descarga de
autodesk.com.

- Descarga el «Fusion Client Downloader» de Autodesk, comprueba que tiene una firma válida de Autodesk, Inc., y lo
  ejecuta sin ventanas. Solo cuenta como hecho si después Fusion figura como instalado.
- Ya instalado: «Autodesk Fusion … ya está instalado. Se actualiza solo en cada inicio.»
- Desinstalar: ejecuta el desinstalador propio de Fusion sin ventanas.
- Necesitas una cuenta de Autodesk. Gratis solo para uso privado.

### VMware Workstation Pro (`vmwareworkstation`)

Categoría Virtualización. Instalar y Desinstalar. Necesita permisos de administrador; puede seguir un reinicio.

Broadcom solo entrega el instalador tras iniciar sesión, así que uwh no puede descargarlo:

1. Inicia sesión en support.broadcom.com (una cuenta gratuita) y descarga VMware Workstation Pro para Windows en tu
   carpeta **Descargas**. El archivo se llama más o menos `VMware-Workstation-Full-26H1-25388281.exe`.
2. Ejecuta uwh y marca VMware Workstation Pro.

uwh toma el archivo con el número de compilación más alto (el número del final), solo lo inicia si tiene una firma
válida de VMware o Broadcom, e instala sin ventanas. Con ello **acepta por ti los términos de licencia de VMware**, y
desactiva las actualizaciones automáticas de software de VMware y su recogida de datos. El instalador no reinicia
Windows por sí mismo; si hace falta un reinicio, uwh se encarga.

Ya instalado con la misma compilación o una más reciente: «VMware Workstation ya está instalado (compilación …).»
Desinstalar: con Windows Installer, sin ventanas.
