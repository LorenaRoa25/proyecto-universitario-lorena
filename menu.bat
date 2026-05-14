@echo off
rem ============================================================
rem  ARCHIVO: menu.bat
rem  DESCRIPCION: Menu principal interactivo del sistema de
rem               deployment automatizado.
rem  AUTOR: Lorena Roa
rem  FECHA: 2025
rem ============================================================

rem Configurar titulo y color de la ventana (0A = fondo negro, texto verde)
title [ SISTEMA DE DEPLOYMENT - MENU PRINCIPAL ]
color 0A

rem Limpiar pantalla
cls

:MENU_PRINCIPAL
cls
echo.
echo  ================================================================
echo   ___  ___  ___ _    _____   ____  __  __ ___ _  _ _____
echo  ^|   \^| __^|^| _ \ ^|  ^/ _ \ ^\ \^/ / ^|  \/  ^| __^| \^| ^|_   _^|
echo  ^| ^|) ^| _^ ^|^|  _/ ^|_^| (_) ^| ^>  ^<  ^| ^|\/^| ^| _^|^| .` ^| ^| ^|
echo  ^|___/^|___^|^|_^| ^|____\___/ /_/\_\ ^|_^|  ^|_^|___^|_^|\_^| ^|_^|
echo.
echo  ================================================================
echo   SISTEMA DE DEPLOYMENT AUTOMATIZADO - UNIVERSIDAD
echo   Version 1.0  ^|  Windows Batch Automation
echo  ================================================================
echo.
echo   [1]  Instalacion Completa (Recomendado para primera vez)
echo   [2]  Solo configurar variables de entorno
echo   [3]  Solo inicializar base de datos
echo   [4]  Ejecutar aplicacion
echo   [5]  Ver logs del sistema
echo   [6]  Backup de base de datos
echo   [7]  Limpiar archivos temporales
echo   [8]  Verificar estado del sistema
echo   [9]  Ver configuracion actual
echo   [0]  Salir
echo.
echo  ================================================================
echo.

rem Solicitar opcion al usuario
set /p OPCION="  Seleccione una opcion [0-9]: "

rem Validar que la opcion no este vacia
if "%OPCION%"=="" (
    echo.
    echo  [!] Debe ingresar una opcion valida.
    timeout /t 2 >nul
    goto MENU_PRINCIPAL
)

rem Enrutar segun la opcion seleccionada
if "%OPCION%"=="1" goto OPCION_1
if "%OPCION%"=="2" goto OPCION_2
if "%OPCION%"=="3" goto OPCION_3
if "%OPCION%"=="4" goto OPCION_4
if "%OPCION%"=="5" goto OPCION_5
if "%OPCION%"=="6" goto OPCION_6
if "%OPCION%"=="7" goto OPCION_7
if "%OPCION%"=="8" goto OPCION_8
if "%OPCION%"=="9" goto OPCION_9
if "%OPCION%"=="0" goto SALIR

rem Si llegamos aqui, la opcion es invalida
echo.
echo  [!] Opcion invalida. Intente de nuevo.
timeout /t 2 >nul
goto MENU_PRINCIPAL

rem ============================================================
rem  OPCIONES DEL MENU
rem ============================================================

:OPCION_1
    cls
    echo  Iniciando instalacion completa...
    call install.bat
    goto FIN_OPCION

:OPCION_2
    cls
    echo  Configurando variables de entorno...
    call config.bat
    goto FIN_OPCION

:OPCION_3
    cls
    echo  Inicializando base de datos...
    call database.bat
    goto FIN_OPCION

:OPCION_4
    cls
    echo  Ejecutando aplicacion...
    call run.bat
    goto FIN_OPCION

:OPCION_5
    cls
    echo  ================================================================
    echo   LOGS DEL SISTEMA
    echo  ================================================================
    echo.
    if exist "logs\deployment.log" (
        echo  Mostrando ultimas 30 lineas del log:
        echo  ----------------------------------------------------------------
        rem Mostrar ultimas lineas del log usando more
        type logs\deployment.log | more
    ) else (
        echo  [!] No se encontraron logs. El sistema aun no ha sido ejecutado.
    )
    echo.
    pause
    goto MENU_PRINCIPAL

:OPCION_6
    cls
    echo  Iniciando backup de base de datos...
    call backup.bat
    goto FIN_OPCION

:OPCION_7
    cls
    echo  Limpiando archivos temporales...
    call cleanup.bat
    goto FIN_OPCION

:OPCION_8
    cls
    echo  ================================================================
    echo   VERIFICACION DE ESTADO DEL SISTEMA
    echo  ================================================================
    echo.

    rem Cargar configuracion para mostrar estado
    if exist "config\settings.conf" call config.bat --silent

    echo  Verificando componentes instalados...
    echo.

    rem Verificar Git
    git --version >nul 2>&1
    if %ERRORLEVEL%==0 (
        echo  [OK] Git ............. INSTALADO
    ) else (
        echo  [!!] Git ............. NO ENCONTRADO
    )

    rem Verificar MySQL
    mysql --version >nul 2>&1
    if %ERRORLEVEL%==0 (
        echo  [OK] MySQL ........... INSTALADO
    ) else (
        echo  [!!] MySQL ........... NO ENCONTRADO
    )

    rem Verificar carpetas del proyecto
    echo.
    echo  Verificando estructura de carpetas...
    echo.
    if exist "logs"   ( echo  [OK] /logs ........... EXISTE ) else ( echo  [!!] /logs ........... FALTA )
    if exist "backup" ( echo  [OK] /backup ......... EXISTE ) else ( echo  [!!] /backup ......... FALTA )
    if exist "config" ( echo  [OK] /config ......... EXISTE ) else ( echo  [!!] /config ......... FALTA )
    if exist "temp"   ( echo  [OK] /temp ........... EXISTE ) else ( echo  [!!] /temp ........... FALTA )
    if exist "sql\init.sql" ( echo  [OK] sql/init.sql ... EXISTE ) else ( echo  [!!] sql/init.sql ... FALTA )
    if exist "app\index.html" ( echo  [OK] app/index.html  EXISTE ) else ( echo  [!!] app/index.html  FALTA )

    echo.
    echo  ================================================================
    pause
    goto MENU_PRINCIPAL

:OPCION_9
    cls
    echo  ================================================================
    echo   CONFIGURACION ACTUAL DEL SISTEMA
    echo  ================================================================
    echo.
    if exist "config\settings.conf" (
        echo  Leyendo config\settings.conf:
        echo  ----------------------------------------------------------------
        type config\settings.conf
    ) else (
        echo  [!] Archivo de configuracion no encontrado.
        echo      Ejecute la opcion 1 o 2 primero.
    )
    echo.
    echo  ================================================================
    pause
    goto MENU_PRINCIPAL

:FIN_OPCION
    echo.
    echo  ----------------------------------------------------------------
    set /p VOLVER="  Presione ENTER para volver al menu principal..."
    goto MENU_PRINCIPAL

:SALIR
    cls
    echo.
    echo  ================================================================
    echo   Gracias por usar el Sistema de Deployment Automatizado.
    echo   Universidad - Taller de Automatizacion con .bat
    echo  ================================================================
    echo.
    timeout /t 3 >nul
    exit /b 0
