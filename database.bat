@echo off
rem ============================================================
rem  ARCHIVO: database.bat
rem  DESCRIPCION: Modulo de gestion de base de datos.
rem               Verifica MySQL, crea la BD y ejecuta el
rem               script SQL de inicializacion.
rem  AUTOR: Lorena Roa
rem  FECHA: 2025
rem ============================================================

title [ DEPLOYMENT - INICIALIZACION DE BASE DE DATOS ]
color 0E

rem Cargar configuracion si no esta cargada aun
if "%DB_NAME%"=="" (
    call config.bat --silent
)

rem Funcion de log interna
set LOG_FILE_DB=%~dp0logs\deployment.log
if not exist "%~dp0logs" mkdir "%~dp0logs"

echo.
echo  ================================================================
echo   MODULO: INICIALIZACION DE BASE DE DATOS
echo  ================================================================
echo.

rem ============================================================
rem  SECCION 1: VERIFICAR MYSQL INSTALADO
rem ============================================================
echo  [BD-1] Verificando instalacion de MySQL...

mysql --version >nul 2>&1
if %ERRORLEVEL% NEQ 0 (
    echo  [ERROR] MySQL no esta instalado o no esta en el PATH.
    echo.
    echo          Para instalar MySQL:
    echo          1. Descargue MySQL Installer: https://dev.mysql.com/downloads/installer/
    echo          2. Ejecute el instalador y seleccione "Developer Default"
    echo          3. Asegurese de agregar MySQL al PATH del sistema
    echo          4. Reinicie la consola y ejecute este script de nuevo
    echo.
    echo >> "%LOG_FILE_DB%" [%DATE% %TIME%] [ERROR] MySQL no encontrado en el sistema
    exit /b 1
)

rem Mostrar version de MySQL instalada
for /f "tokens=*" %%V in ('mysql --version 2^>^&1') do (
    echo  [OK] %%V
)
echo >> "%LOG_FILE_DB%" [%DATE% %TIME%] [INFO] MySQL verificado correctamente

echo.

rem ============================================================
rem  SECCION 2: VERIFICAR CONEXION A MYSQL
rem ============================================================
echo  [BD-2] Verificando conexion a MySQL (%DB_HOST%:%DB_PORT%)...

rem Intentar conectar a MySQL con las credenciales configuradas
mysql -h%DB_HOST% -P%DB_PORT% -u%DB_USER% -p%DB_PASS% -e "SELECT 1;" >nul 2>&1

if %ERRORLEVEL% NEQ 0 (
    echo  [ERROR] No se puede conectar a MySQL.
    echo.
    echo          Posibles causas:
    echo          - El servicio MySQL no esta iniciado
    echo          - Las credenciales son incorrectas
    echo          - El puerto %DB_PORT% no esta disponible
    echo.
    echo          Soluciones:
    echo          1. Inicie el servicio: net start mysql
    echo          2. Verifique usuario/contrasena en config\settings.conf
    echo          3. Verifique que el puerto %DB_PORT% este abierto
    echo.
    echo >> "%LOG_FILE_DB%" [%DATE% %TIME%] [ERROR] Fallo la conexion a MySQL en %DB_HOST%:%DB_PORT%

    rem Preguntar si desea reintentar
    set /p REINTENTAR="  Desea reintentar la conexion? (S/N): "
    if /i "%REINTENTAR%"=="S" (
        echo  Reintentando en 5 segundos...
        timeout /t 5 >nul
        goto :BD_REINTENTAR
    )
    exit /b 1
)

:BD_REINTENTAR
mysql -h%DB_HOST% -P%DB_PORT% -u%DB_USER% -p%DB_PASS% -e "SELECT 1;" >nul 2>&1
if %ERRORLEVEL% NEQ 0 (
    echo  [ERROR] No se pudo establecer conexion. Abortando.
    exit /b 1
)

echo  [OK] Conexion a MySQL establecida correctamente.
echo >> "%LOG_FILE_DB%" [%DATE% %TIME%] [INFO] Conexion a MySQL exitosa

echo.

rem ============================================================
rem  SECCION 3: CREAR BASE DE DATOS SI NO EXISTE
rem ============================================================
echo  [BD-3] Verificando base de datos '%DB_NAME%'...

rem Verificar si la base de datos ya existe
mysql -h%DB_HOST% -P%DB_PORT% -u%DB_USER% -p%DB_PASS% ^
    -e "SHOW DATABASES LIKE '%DB_NAME%';" 2>nul | findstr "%DB_NAME%" >nul

if %ERRORLEVEL%==0 (
    echo  [INFO] La base de datos '%DB_NAME%' ya existe.
    set /p RECREAR="  Desea recrearla? ADVERTENCIA: Se perderan los datos (S/N): "
    if /i "%RECREAR%"=="S" (
        echo  [INFO] Eliminando base de datos existente...
        mysql -h%DB_HOST% -P%DB_PORT% -u%DB_USER% -p%DB_PASS% ^
            -e "DROP DATABASE IF EXISTS %DB_NAME%;" >nul 2>&1
        echo  [OK] Base de datos eliminada.
        echo >> "%LOG_FILE_DB%" [%DATE% %TIME%] [AVISO] Base de datos %DB_NAME% eliminada y recreada
        goto CREAR_BD
    ) else (
        echo  [INFO] Usando base de datos existente.
        goto EJECUTAR_SQL
    )
) else (
    goto CREAR_BD
)

:CREAR_BD
echo  [BD-3] Creando base de datos '%DB_NAME%'...

mysql -h%DB_HOST% -P%DB_PORT% -u%DB_USER% -p%DB_PASS% ^
    -e "CREATE DATABASE IF NOT EXISTS %DB_NAME% CHARACTER SET %DB_CHARSET% COLLATE %DB_CHARSET%_unicode_ci;" >nul 2>&1

if %ERRORLEVEL% NEQ 0 (
    echo  [ERROR] No se pudo crear la base de datos '%DB_NAME%'.
    echo >> "%LOG_FILE_DB%" [%DATE% %TIME%] [ERROR] No se pudo crear BD: %DB_NAME%
    exit /b 1
)

echo  [OK] Base de datos '%DB_NAME%' creada correctamente.
echo >> "%LOG_FILE_DB%" [%DATE% %TIME%] [INFO] Base de datos %DB_NAME% creada

rem ============================================================
rem  SECCION 4: EJECUTAR SCRIPT SQL DE INICIALIZACION
rem ============================================================
:EJECUTAR_SQL
echo.
echo  [BD-4] Ejecutando script de inicializacion SQL...

rem Verificar que el archivo SQL existe
if not exist "%~dp0sql\init.sql" (
    echo  [ERROR] No se encontro el archivo: sql\init.sql
    echo          El script SQL de inicializacion es requerido.
    echo >> "%LOG_FILE_DB%" [%DATE% %TIME%] [ERROR] Archivo sql\init.sql no encontrado
    exit /b 1
)

echo  [INFO] Archivo SQL encontrado: sql\init.sql
echo  [INFO] Ejecutando en la base de datos: %DB_NAME%

rem Ejecutar el script SQL y capturar errores
mysql -h%DB_HOST% -P%DB_PORT% -u%DB_USER% -p%DB_PASS% %DB_NAME% < "%~dp0sql\init.sql" > "%~dp0temp\sql_output.txt" 2>&1

if %ERRORLEVEL% NEQ 0 (
    echo  [ERROR] Fallo la ejecucion del script SQL.
    echo          Detalles del error:
    type "%~dp0temp\sql_output.txt"
    echo >> "%LOG_FILE_DB%" [%DATE% %TIME%] [ERROR] Fallo ejecucion de init.sql
    exit /b 1
)

echo  [OK] Script SQL ejecutado exitosamente.
echo >> "%LOG_FILE_DB%" [%DATE% %TIME%] [INFO] init.sql ejecutado en %DB_NAME%

echo.

rem ============================================================
rem  SECCION 5: VERIFICAR QUE LAS TABLAS SE CREARON
rem ============================================================
echo  [BD-5] Verificando tablas creadas...

mysql -h%DB_HOST% -P%DB_PORT% -u%DB_USER% -p%DB_PASS% %DB_NAME% ^
    -e "SHOW TABLES;" 2>nul

if %ERRORLEVEL%==0 (
    echo.
    echo  [OK] Base de datos lista y tablas verificadas.
    echo >> "%LOG_FILE_DB%" [%DATE% %TIME%] [INFO] Tablas verificadas en %DB_NAME%
) else (
    echo  [AVISO] No se pudieron listar las tablas.
)

echo.
echo  ================================================================
echo   INICIALIZACION DE BD COMPLETADA
echo  ================================================================
echo.

exit /b 0
