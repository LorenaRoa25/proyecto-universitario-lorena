# Sistema de Deployment Automatizado

Proyecto academico para el taller **Deployment Local Automatizado con Archivos .bat** de Integracion de Aplicaciones.

**Estudiante:** Lorena Roa  
**Version:** 1.0.0  
**Plataforma:** Windows

## Descripcion general

Este proyecto automatiza el despliegue local de una aplicacion universitaria usando scripts `.bat`. La idea es que la instalacion se pueda iniciar desde un unico archivo, `install.bat`, y que el proceso cree la estructura necesaria, cargue variables, valide herramientas, prepare la base de datos, ejecute la aplicacion y abra el navegador.

El proyecto tambien incluye un menu interactivo para ejecutar modulos por separado durante pruebas o sustentacion.

## Cumplimiento del taller

| Requerimiento | Implementacion | Estado |
|---|---|---|
| Clonar repositorio Git | `install.bat` valida Git y usa `git clone` o `git pull` sobre `APP_GIT_REPO`. | Cumple |
| Validar Git instalado | Subrutina `:VERIFICAR_HERRAMIENTA`. | Cumple |
| Crear carpetas `logs`, `backup`, `config`, `temp` | Subrutina `:CREAR_CARPETA` en `install.bat`. | Cumple |
| Variables con `set` | `config.bat` define variables de aplicacion, BD, logs y rutas. | Cumple |
| Inicializar base de datos | `database.bat` valida MySQL, crea `universidad` y ejecuta `sql/init.sql`. | Cumple |
| Ejecutar aplicacion | `run.bat` sirve `app/index.html` con Python, Python 3 o Node.js. | Cumple |
| Abrir navegador automaticamente | `run.bat` usa `start http://localhost:%APP_PORT%`. | Cumple |
| Generar logs | Los scripts escriben en `logs/deployment.log`. | Cumple |
| Manejo de errores | Validaciones con `ERRORLEVEL`, existencia de archivos, herramientas y puerto. | Cumple |
| Validaciones extra | Internet, puerto, estructura, configuracion y estado del sistema. | Cumple |

## Estructura del proyecto

```text
deployment/
  install.bat
  menu.bat
  config.bat
  database.bat
  run.bat
  backup.bat
  cleanup.bat
  README.md
  DOCUMENTACION_MINIMA.docx
  app/
    index.html
  backup/
  config/
    settings.conf
  evidencias/
    01_instalacion/
    02_estructura/
    03_configuracion/
    04_base_datos/
    05_aplicacion/
    06_logs_validaciones/
  logs/
    deployment.log
  sql/
    init.sql
  temp/
```

## Como ejecutar

Desde CMD o Windows Terminal:

```bat
cd C:\Users\Usuario\OneDrive\Desktop\Deployment_automatizado-Lorena_roa\deployment
install.bat
```

Tambien se puede iniciar el menu:

```bat
menu.bat
```

Opciones principales del menu:

| Opcion | Accion |
|---|---|
| 1 | Instalacion completa |
| 2 | Configurar variables |
| 3 | Inicializar base de datos |
| 4 | Ejecutar aplicacion |
| 5 | Ver logs |
| 6 | Crear backup |
| 7 | Limpiar temporales |
| 8 | Verificar estado del sistema |
| 9 | Ver configuracion actual |

## Dependencias

| Herramienta | Uso |
|---|---|
| Git | Clonar o actualizar el repositorio configurado. |
| MySQL | Crear la base de datos y ejecutar `sql/init.sql`. |
| Python o Node.js | Levantar servidor local para la aplicacion. |
| Navegador web | Visualizar el dashboard en `localhost`. |

Si Python y Node.js no estan instalados, el script abre directamente `app/index.html` como respaldo.

## Variables de configuracion

Las variables se cargan desde `config/settings.conf` y se definen inicialmente con `set` en `config.bat`.

| Variable | Descripcion | Valor por defecto |
|---|---|---|
| `APP_NAME` | Nombre de la aplicacion. | `SistemaUniversitario` |
| `APP_VERSION` | Version actual. | `1.0.0` |
| `APP_PORT` | Puerto principal. | `8080` |
| `APP_PORT_ALT` | Puerto alternativo. | `8081` |
| `APP_ENV` | Ambiente de ejecucion. | `desarrollo` |
| `APP_GIT_REPO` | Repositorio remoto a clonar. | Configurable |
| `DB_HOST` | Host de MySQL. | `localhost` |
| `DB_PORT` | Puerto de MySQL. | `3306` |
| `DB_NAME` | Base de datos. | `universidad` |
| `DB_USER` | Usuario de MySQL. | `root` |
| `DB_PASS` | Contrasena de MySQL. | `root123` |
| `DB_CHARSET` | Codificacion de la BD. | `utf8mb4` |
| `LOG_LEVEL` | Nivel del log. | `INFO` |

> Ajustar `DB_PASS` antes de ejecutar `database.bat` si la clave local de MySQL es diferente.

## Flujo del deployment

1. `install.bat` cambia al directorio del proyecto.
2. Carga la configuracion con `config.bat --silent`.
3. Verifica conexion a internet.
4. Crea o valida carpetas de trabajo.
5. Verifica Git y MySQL.
6. Clona o actualiza el repositorio configurado.
7. Inicializa la base de datos con `database.bat`.
8. Valida el puerto de la aplicacion.
9. Ejecuta `run.bat`.
10. Abre el navegador y registra el resultado en logs.

## Base de datos

`sql/init.sql` crea una base de datos academica de ejemplo con:

- Departamentos
- Profesores
- Estudiantes
- Cursos
- Inscripciones
- Notas
- Configuracion del sistema
- Vistas de consulta para rendimiento y detalle de cursos

Ejecucion manual, si se requiere:

```bat
mysql -u root -p universidad < sql\init.sql
```

## Logs

Los eventos principales se guardan en:

```text
logs/deployment.log
```

El log registra validaciones, avisos, errores, inicio de la aplicacion, puertos usados y resultado general del deployment.

## Posibles errores y solucion

| Situacion | Causa probable | Solucion |
|---|---|---|
| Git no se reconoce | Git no esta instalado o no esta en `PATH`. | Instalar Git y reiniciar la consola. |
| MySQL no se reconoce | MySQL no esta instalado o no esta en `PATH`. | Instalar MySQL y agregar su carpeta `bin` al `PATH`. |
| Error de acceso a MySQL | Usuario o contrasena incorrectos. | Revisar `DB_USER` y `DB_PASS` en `config/settings.conf`. |
| No conecta a MySQL | Servicio detenido o puerto incorrecto. | Iniciar el servicio y validar `DB_PORT`. |
| Puerto 8080 ocupado | Otro proceso usa el puerto. | El script cambia a `APP_PORT_ALT`. |
| No existe `app/index.html` | Falta la aplicacion local. | Verificar la carpeta `app`. |

## Buenas practicas aplicadas

- Separacion por modulos.
- Variables centralizadas en `config.bat` y `settings.conf`.
- Validaciones antes de ejecutar tareas criticas.
- Mensajes de consola claros.
- Logs con fecha y nivel.
- Respaldo de configuracion y base de datos.
- Limpieza de temporales.
- Menu interactivo para pruebas.

## Evidencias

Las capturas de soporte se organizan directamente en la carpeta `evidencias/`. Para una entrega minima se recomiendan capturas de:

1. Inicio de `install.bat`.
2. Carpetas creadas.
3. Base de datos inicializada.
4. Aplicacion ejecutandose en navegador.
5. Logs generados.

## Observaciones finales

El proyecto esta pensado para ejecutarse en Windows. Si Git o MySQL no estan instalados, el script muestra avisos y continua con las partes que si puede completar, lo cual permite demostrar el manejo de errores durante la sustentacion.
