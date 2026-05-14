# Documentacion minima del proyecto

**Proyecto:** Deployment local automatizado con archivos `.bat`  
**Estudiante:** Lorena Roa  
**Materia:** Integracion de Aplicaciones

## Como ejecutar

Abrir CMD o Windows Terminal, entrar a la carpeta del proyecto y ejecutar:

```bat
cd C:\Users\Usuario\OneDrive\Desktop\Deployment_automatizado-Lorena_roa\deployment
install.bat
```

Tambien se puede usar:

```bat
menu.bat
```

## Dependencias

| Dependencia | Uso |
|---|---|
| Windows | Ejecutar archivos `.bat`. |
| Git | Clonar o actualizar el repositorio configurado. |
| MySQL | Crear la base de datos `universidad` y ejecutar `sql/init.sql`. |
| Python o Node.js | Levantar servidor local para la aplicacion. |
| Navegador web | Ver la aplicacion en `http://localhost:8080`. |

## Variables usadas

Las variables estan en `config/settings.conf` y se cargan desde `config.bat`.

| Variable | Descripcion |
|---|---|
| `APP_NAME` | Nombre de la aplicacion. |
| `APP_PORT` | Puerto principal de ejecucion. |
| `APP_PORT_ALT` | Puerto alternativo. |
| `APP_GIT_REPO` | Repositorio Git a clonar. |
| `DB_NAME` | Base de datos. |
| `DB_USER` | Usuario de MySQL. |
| `DB_PASS` | Contrasena de MySQL. |
| `LOG_LEVEL` | Nivel de logs. |

## Flujo general

1. Ejecutar `install.bat`.
2. Cargar configuracion.
3. Verificar internet.
4. Crear carpetas `logs`, `backup`, `config`, `temp`, `sql` y `app`.
5. Validar Git y MySQL.
6. Clonar o actualizar el repositorio.
7. Inicializar base de datos.
8. Validar puerto.
9. Ejecutar aplicacion.
10. Abrir navegador y generar logs.
