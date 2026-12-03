# uwh – documentación

uwh (unknown windows helper) es un menú para Windows. Marcas los programas que quieres, respondes a unas pocas
preguntas al principio, y uwh lo instala todo de una vez – incluso a través de un reinicio de Windows. La selección
se puede guardar como perfil y repetir en el siguiente PC.

Esta documentación describe la versión **0.3.0.0**.

## Contenido

| Archivo | Contenido |
|---|---|
| [installation.md](installation.md) | Requisitos, instalación, primer inicio, actualizaciones, desinstalación |
| [usage.md](usage.md) | El menú y cada tecla, las preguntas, la ejecución, los reinicios, los perfiles, las opciones de línea de comandos, los scripts integrados |
| [settings.md](settings.md) | Cada ajuste: idioma, perfiles, programas propios, repos propios, escribir scripts |
| [how-it-works.md](how-it-works.md) | Qué pasa por dentro: inicio, plan, permisos de administrador, modos de instalación, reinicio, registros, seguridad |
| [troubleshooting.md](troubleshooting.md) | Problemas frecuentes, cada mensaje con su causa y su solución, códigos de salida |
| [development.md](development.md) | Carpetas, pruebas, compilación, números de versión, publicación, decisiones y sus motivos |

## En resumen

| | |
|---|---|
| Funciona en | Windows 10 y Windows 11, en Windows PowerShell 5.1 (incluido en Windows) |
| Necesita | winget, el gestor de paquetes de Windows (aplicación «App Installer»). git solo para repos propios en un servidor. |
| Catálogo | 94 entradas en 16 categorías (versión 0.3.0.0) |
| Modos de instalación | winget, Microsoft Store, características de Windows, componentes opcionales de Windows, descarga directa, módulos de PowerShell, scripts |
| Idiomas de la interfaz | alemán, inglés, francés, italiano, español |
| Se instala en | `%LOCALAPPDATA%\Programs\uwh` (con la instalación de una línea) |
| Licencia | MIT, ver [LICENSE](../../../LICENSE) |
| Autor | Sorglos Thomas Weirich |

## Estado de las pruebas

- **Comprobaciones automáticas:** 201 comprobaciones en 7 archivos de prueba superadas en Windows PowerShell 5.1
  (versión 0.3.0.0). Sustituyen winget, las características de Windows, los reinicios y la petición de permisos de
  administrador por sustitutos. Por tanto, comprueban lo que decide uwh, no lo que hace Windows. Detalles:
  [development.md](development.md#pruebas).
- **Comprobación en línea:** cada ID de paquete del catálogo se encontró en winget y en Microsoft Store (versión
  0.3.0.0).
- **Instalación:** se probó la instalación desde el ZIP de la versión en una carpeta vacía (versión 0.3.0.0).
- **No cubierto por las comprobaciones automáticas:** instalaciones reales con winget, la petición real de permisos de
  administrador, un reinicio real con continuación automática, repos propios en red con SSH o token.
- **Todavía no probado:** los 42 programas añadidos en la 0.3.0.0 aún no se han instalado ni desinstalado con uwh.

## Términos de esta documentación

| Término | Significado |
|---|---|
| Catálogo | La lista de todo lo que uwh puede instalar: la lista de uwh más tus entradas propias. |
| Entrada | Un programa o un ajuste del catálogo. Cada entrada tiene un **ID** corto, por ejemplo `7zip`. |
| Perfil | Una selección guardada, con las respuestas. Un archivo en `apps\cli-uwh\data\profiles\`. |
| Ejecución | Una pasada por todo lo seleccionado. |
| Permisos de administrador | Permisos para cambiar Windows para todos los usuarios. Windows pregunta «¿Quieres permitir que esta aplicación haga cambios en el dispositivo?». |
| winget | El gestor de paquetes de Windows. uwh lo usa para instalar la mayoría de los programas. |
| Repo | Abreviatura de repositorio: una carpeta con entradas propias, a menudo descargada con git. |

## Ver también

- [README](README.md) – breve página de inicio
- [CHANGELOG](../CHANGELOG.md) – qué cambió en cada versión (en alemán)
- [ulh](../../ulh/README.md) – el equivalente para Linux
