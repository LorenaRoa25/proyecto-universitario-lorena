@echo off
rem ============================================================
rem  ARCHIVO: config.bat
rem  DESCRIPCION: Modulo de configuracion del sistema.
rem               Carga variables de entorno desde settings.conf
rem               o las define con valores por defecto.
rem               Puede llamarse con --init para crear el archivo
rem               o con --silent para no mostrar mensajes.
rem  AUTOR: Lorena Roa
rem  FECHA: 2025
rem ============================================================

rem Detectar modo de ejecucion
rem --init   : Crear/sobreescribir settings.conf con valores por defecto
rem --silent : Cargar configuracion sin mostrar mensajes en pantalla
rem (sin param) : Mostrar configuracion cargada

set CONFIG_MODE=normal
if "%1"=="--init"   set CONFIG_MODE=init
if "%1"=="--silent" set CONFIG_MODE=silent

rem ============================================================
rem  SECCION 1: DEFINIR VARIABLES DE ENTORNO POR DEFECTO
rem ============================================================
rem  Estas variables se usan si no existe settings.conf
rem  o como plantilla para crearlo.

rem --- Configuracion de la Aplicacion ---
set APP_NAME=SistemaUniversitario
set APP_VERSION=1.0.0
set APP_PORT=8080
set APP_PORT_ALT=8081
set APP_ENV=desarrollo
set APP_GIT_REPO=https://github.com/usuario/proyecto-universitario.git
set APP_DIR=%~dp0app

rem --- Configuracion de Base de Datos ---
set DB_HOST=localhost
set DB_PORT=3306
set DB_NAME=universidad
set DB_USER=root
set DB_PASS=root123
set DB_CHARSET=utf8mb4

rem --- Configuracion de Logs ---
set LOG_DIR=%~dp0logs
set LOG_FILE=%~dp0logs\deployment.log
set LOG_LEVEL=INFO

rem --- Configuracion de Rutas del Proyecto ---
set PROJECT_ROOT=%~dp0
set BACKUP_DIR=%~dp0backup
set TEMP_DIR=%~dp0temp
set SQL_DIR=%~dp0sql
set CONFIG_DIR=%~dp0config

rem ============================================================
rem  SECCION 2: CARGAR DESDE settings.conf SI EXISTE
rem ============================================================
rem  El archivo settings.conf contiene pares CLAVE=VALOR
rem  que sobreescriben los valores por defecto definidos arriba.

if "%CONFIG_MODE%"=="init" goto CREAR_CONFIG

if exist "%~dp0config\settings.conf" (
    rem Leer el archivo linea por linea y ejecutar cada set
    for /f "usebackq tokens=* eol=#" %%L in ("%~dp0config\settings.conf") do (
        rem Cada linea del archivo tiene formato: VARIABLE=valor
        rem Ignorar lineas en blanco y comentarios (#)
        set "%%L"
    )
    if "%CONFIG_MODE%"=="normal" (
        echo  [OK] Configuracion cargada desde settings.conf
    )
) else (
    if "%CONFIG_MODE%"=="normal" (
        echo  [AVISO] settings.conf no existe. Usando valores por defecto.
    )
)

rem Si el modo es normal, mostrar resumen de variables
if "%CONFIG_MODE%"=="normal" (
    goto MOSTRAR_CONFIG
) else (
    exit /b 0
)

rem ============================================================
rem  SECCION 3: MOSTRAR CONFIGURACION (modo normal)
rem ============================================================
:MOSTRAR_CONFIG
title [ CONFIGURACION DEL SISTEMA ]
color 0B
cls

echo.
echo  ================================================================
echo   CONFIGURACION DE VARIABLES DE ENTORNO
echo  ================================================================
echo.
echo  --- APLICACION ---
echo   APP_NAME     = %APP_NAME%
echo   APP_VERSION  = %APP_VERSION%
echo   APP_PORT     = %APP_PORT%
echo   APP_ENV      = %APP_ENV%
echo   APP_DIR      = %APP_DIR%
echo.
echo  --- BASE DE DATOS ---
echo   DB_HOST      = %DB_HOST%
echo   DB_PORT      = %DB_PORT%
echo   DB_NAME      = %DB_NAME%
echo   DB_USER      = %DB_USER%
echo   DB_PASS      = ********  (oculta por seguridad)
echo   DB_CHARSET   = %DB_CHARSET%
echo.
echo  --- RUTAS DEL SISTEMA ---
echo   PROJECT_ROOT = %PROJECT_ROOT%
echo   LOG_FILE     = %LOG_FILE%
echo   BACKUP_DIR   = %BACKUP_DIR%
echo   SQL_DIR      = %SQL_DIR%
echo.
echo  ================================================================
echo.
pause
exit /b 0

rem ============================================================
rem  SECCION 4: CREAR ARCHIVO settings.conf (modo --init)
rem ============================================================
:CREAR_CONFIG

rem Asegurarse de que la carpeta config existe
if not exist "%~dp0config" mkdir "%~dp0config"

echo  Creando archivo de configuracion: config\settings.conf
echo.

rem Escribir el archivo settings.conf con formato legible
(
    echo # ============================================================
    echo # settings.conf - Archivo de configuracion del sistema
    echo # Generado automaticamente por config.bat
    echo # Fecha: %DATE% %TIME%
    echo # ============================================================
    echo.
    echo # --- Configuracion de la Aplicacion ---
    echo APP_NAME=%APP_NAME%
    echo APP_VERSION=%APP_VERSION%
    echo APP_PORT=%APP_PORT%
    echo APP_PORT_ALT=%APP_PORT_ALT%
    echo APP_ENV=%APP_ENV%
    echo APP_GIT_REPO=%APP_GIT_REPO%
    echo.
    echo # --- Configuracion de Base de Datos ---
    echo DB_HOST=%DB_HOST%
    echo DB_PORT=%DB_PORT%
    echo DB_NAME=%DB_NAME%
    echo DB_USER=%DB_USER%
    echo DB_PASS=%DB_PASS%
    echo DB_CHARSET=%DB_CHARSET%
    echo.
    echo # --- Configuracion de Logs ---
    echo LOG_LEVEL=%LOG_LEVEL%
    echo.
    echo # --- INSTRUCCIONES ---
    echo # Edite este archivo para personalizar la configuracion.
    echo # Los comentarios comienzan con #
    echo # No use espacios alrededor del signo =
    echo # Ejemplo correcto:   DB_PORT=3306
    echo # Ejemplo incorrecto: DB_PORT = 3306
) > "%~dp0config\settings.conf"

if %ERRORLEVEL%==0 (
    echo  [OK] Archivo settings.conf creado correctamente.
) else (
    echo  [ERROR] No se pudo crear settings.conf
    exit /b 1
)

exit /b 0
