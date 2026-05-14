@echo off
rem ============================================================
rem  ARCHIVO: install.bat
rem  DESCRIPCION: Script principal de instalacion y deployment
rem               completo. Orquesta todos los demas modulos.
rem               Este es el UNICO archivo que el desarrollador
rem               necesita ejecutar.
rem  AUTOR: Lorena Roa
rem  FECHA: 2025
rem ============================================================

rem Configurar entorno de la consola
title [ DEPLOYMENT AUTOMATIZADO - INSTALACION COMPLETA ]
color 0B
cls

rem ============================================================
rem  SECCION 1: ENCABEZADO Y BIENVENIDA
rem ============================================================
echo.
echo  ================================================================
echo   SISTEMA DE DEPLOYMENT AUTOMATIZADO v1.0
echo   Universidad - Taller de Automatizacion con Archivos .BAT
echo  ================================================================
echo   Iniciando proceso de instalacion completo...
echo   Fecha y hora: %DATE% %TIME%
echo  ================================================================
echo.

rem Pausa breve para que el usuario pueda leer el encabezado
timeout /t 2 >nul

rem ============================================================
rem  SECCION 2: VERIFICAR QUE EL SCRIPT CORRE DESDE SU DIRECTORIO
rem ============================================================
echo  [PASO 0] Verificando directorio de trabajo...

rem Cambiar al directorio donde esta install.bat
cd /d "%~dp0"

if not exist "config" (
    echo  [INFO] Preparando estructura inicial del proyecto...
)

echo  [OK] Directorio de trabajo: %CD%
echo.

rem ============================================================
rem  SECCION 3: CARGAR CONFIGURACION GLOBAL
rem ============================================================
echo  [PASO 1] Cargando configuracion del sistema...
echo  ----------------------------------------------------------------

rem Verificar si existe el archivo de configuracion
if not exist "config\settings.conf" (
    echo  [AVISO] No se encontro config\settings.conf
    echo          Se creara la configuracion por defecto...
    rem Llamar al modulo de configuracion para crear el archivo
    call config.bat --init
) else (
    call config.bat --silent
    echo  [OK] Configuracion cargada desde config\settings.conf
)

echo.

rem ============================================================
rem  SECCION 4: VERIFICAR CONEXION A INTERNET (OPCIONAL)
rem ============================================================
echo  [PASO 2] Verificando conexion a internet...
echo  ----------------------------------------------------------------

rem Hacer ping a Google DNS para verificar conectividad
ping -n 1 -w 3000 8.8.8.8 >nul 2>&1

if %ERRORLEVEL%==0 (
    echo  [OK] Conexion a internet: DISPONIBLE
    call :LOG "INFO" "Conexion a internet verificada correctamente"
) else (
    echo  [AVISO] No se detecta conexion a internet.
    echo          El deployment continuara en modo offline.
    echo          NOTA: La clonacion de Git requiere internet.
    call :LOG "AVISO" "No hay conexion a internet - modo offline"
)

echo.

rem ============================================================
rem  SECCION 5: CREAR ESTRUCTURA DE CARPETAS
rem ============================================================
echo  [PASO 3] Creando estructura de carpetas del proyecto...
echo  ----------------------------------------------------------------

call :CREAR_CARPETA "logs"
call :CREAR_CARPETA "backup"
call :CREAR_CARPETA "config"
call :CREAR_CARPETA "temp"
call :CREAR_CARPETA "sql"
call :CREAR_CARPETA "app"

echo  [OK] Estructura de carpetas lista.
call :LOG "INFO" "Estructura de carpetas creada correctamente"
echo.

rem ============================================================
rem  SECCION 6: VERIFICAR HERRAMIENTAS REQUERIDAS
rem ============================================================
echo  [PASO 4] Verificando herramientas requeridas...
echo  ----------------------------------------------------------------

rem Verificar Git
call :VERIFICAR_HERRAMIENTA "git" "Git" "https://git-scm.com/download/win"
set GIT_OK=%HERRAMIENTA_OK%

rem Verificar MySQL
call :VERIFICAR_HERRAMIENTA "mysql" "MySQL" "https://dev.mysql.com/downloads/installer/"
set MYSQL_OK=%HERRAMIENTA_OK%

echo.

rem Si falta alguna herramienta critica, advertir pero continuar
if "%GIT_OK%"=="0" (
    echo  [AVISO] Git no esta instalado. Se omitira la clonacion del repo.
)
if "%MYSQL_OK%"=="0" (
    echo  [AVISO] MySQL no esta instalado. Se omitira la BD.
)
echo.

rem ============================================================
rem  SECCION 7: CLONACION DEL REPOSITORIO GIT
rem ============================================================
echo  [PASO 5] Clonando repositorio del proyecto...
echo  ----------------------------------------------------------------

if "%GIT_OK%"=="1" (
    rem Verificar si la carpeta del proyecto ya existe
    if exist "app\src" (
        echo  [INFO] La carpeta app\src ya existe.
        echo         Actualizando repositorio con git pull...
        cd app\src
        git pull origin main >nul 2>&1
        if %ERRORLEVEL%==0 (
            echo  [OK] Repositorio actualizado exitosamente.
            call :LOG "INFO" "Repositorio actualizado con git pull"
        ) else (
            echo  [AVISO] No se pudo actualizar. Continuando con version actual.
            call :LOG "AVISO" "git pull fallo - usando version local"
        )
        cd /d "%~dp0"
    ) else (
        rem Clonar el repositorio (usamos el proyecto de la aplicacion local)
        echo  [INFO] Clonando repositorio en app\src...
        git clone "%APP_GIT_REPO%" app\src >nul 2>&1
        if %ERRORLEVEL%==0 (
            echo  [OK] Repositorio clonado exitosamente.
            call :LOG "INFO" "Repositorio clonado: %APP_GIT_REPO%"
        ) else (
            echo  [AVISO] No se pudo clonar el repo remoto.
            echo          Usando archivos locales del proyecto.
            call :LOG "AVISO" "Clonacion fallida - usando archivos locales"
        )
    )
) else (
    echo  [OMITIDO] Git no disponible. Usando archivos locales.
    call :LOG "INFO" "Clonacion omitida - Git no instalado"
)

echo.

rem ============================================================
rem  SECCION 8: INICIALIZAR BASE DE DATOS
rem ============================================================
echo  [PASO 6] Inicializando base de datos...
echo  ----------------------------------------------------------------

if "%MYSQL_OK%"=="1" (
    call database.bat
    if %ERRORLEVEL%==0 (
        echo  [OK] Base de datos inicializada correctamente.
    ) else (
        echo  [ERROR] Fallo la inicializacion de la base de datos.
        echo          Revise los logs para mas detalles.
        call :LOG "ERROR" "Fallo la inicializacion de la base de datos"
    )
) else (
    echo  [OMITIDO] MySQL no disponible. Se omite la BD.
    call :LOG "INFO" "Inicializacion de BD omitida - MySQL no instalado"
)

echo.

rem ============================================================
rem  SECCION 9: VALIDAR PUERTO DISPONIBLE
rem ============================================================
echo  [PASO 7] Validando disponibilidad del puerto %APP_PORT%...
echo  ----------------------------------------------------------------

rem Verificar si el puerto esta en uso usando netstat
netstat -an 2>nul | findstr ":%APP_PORT% " >nul 2>&1

if %ERRORLEVEL%==0 (
    echo  [AVISO] El puerto %APP_PORT% ya esta en uso.
    echo          Intentando con puerto alternativo: %APP_PORT_ALT%
    call :LOG "AVISO" "Puerto %APP_PORT% ocupado - usando alternativo %APP_PORT_ALT%"
    set APP_PORT=%APP_PORT_ALT%
) else (
    echo  [OK] Puerto %APP_PORT% disponible.
    call :LOG "INFO" "Puerto %APP_PORT% verificado y disponible"
)

echo.

rem ============================================================
rem  SECCION 10: EJECUTAR LA APLICACION
rem ============================================================
echo  [PASO 8] Iniciando la aplicacion...
echo  ----------------------------------------------------------------

call run.bat
if %ERRORLEVEL%==0 (
    echo  [OK] Aplicacion iniciada correctamente.
    call :LOG "INFO" "Aplicacion iniciada en puerto %APP_PORT%"
) else (
    echo  [ERROR] No se pudo iniciar la aplicacion.
    call :LOG "ERROR" "Fallo el inicio de la aplicacion"
)

echo.

rem ============================================================
rem  SECCION 11: RESUMEN FINAL
rem ============================================================
echo  ================================================================
echo   RESUMEN DEL DEPLOYMENT
echo  ================================================================
echo.
echo   Fecha/Hora  : %DATE% %TIME%
echo   Directorio  : %CD%
echo   Puerto App  : %APP_PORT%
echo   Base Datos  : %DB_NAME%
echo   Ambiente    : %APP_ENV%
echo.
echo   Log guardado en: logs\deployment.log
echo.
echo  ================================================================
echo   DEPLOYMENT COMPLETADO EXITOSAMENTE
echo  ================================================================
echo.

call :LOG "INFO" "=== DEPLOYMENT COMPLETADO ==="
call :LOG "INFO" "Puerto: %APP_PORT% | BD: %DB_NAME% | Env: %APP_ENV%"

pause
exit /b 0

rem ============================================================
rem  SUBRUTINAS (FUNCIONES REUTILIZABLES)
rem ============================================================

:CREAR_CARPETA
    rem Parametro %1 = nombre de la carpeta a crear
    if not exist "%~1" (
        mkdir "%~1"
        if %ERRORLEVEL%==0 (
            echo  [OK] Carpeta creada: \%~1
        ) else (
            echo  [ERROR] No se pudo crear: \%~1
        )
    ) else (
        echo  [EXISTE] Carpeta ya existe: \%~1
    )
    exit /b 0

:VERIFICAR_HERRAMIENTA
    rem Parametros: %1=comando %2=nombre %3=url descarga
    set HERRAMIENTA_OK=0
    %~1 --version >nul 2>&1
    if %ERRORLEVEL%==0 (
        echo  [OK] %~2 detectado correctamente.
        set HERRAMIENTA_OK=1
        call :LOG "INFO" "%~2 verificado OK"
    ) else (
        echo  [!!] %~2 NO encontrado en el sistema.
        echo       Descargue desde: %~3
        call :LOG "AVISO" "%~2 no encontrado en el sistema"
    )
    exit /b 0

:LOG
    rem Parametros: %1=nivel %2=mensaje
    rem Escribe una entrada en el archivo de log con timestamp
    if not exist "logs" mkdir logs
    echo [%DATE% %TIME%] [%~1] %~2 >> logs\deployment.log
    exit /b 0
