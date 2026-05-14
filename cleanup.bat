@echo off
setlocal EnableDelayedExpansion
rem ============================================================
rem  ARCHIVO: cleanup.bat
rem  DESCRIPCION: Modulo de limpieza del sistema.
rem               Elimina archivos temporales, logs antiguos
rem               y archivos innecesarios del proyecto.
rem  AUTOR: Lorena Roa
rem  FECHA: 2025
rem ============================================================

title [ DEPLOYMENT - LIMPIEZA DEL SISTEMA ]
color 0C

rem Cargar configuracion
if "%APP_NAME%"=="" (
    call config.bat --silent
)

if not exist "%~dp0logs" mkdir "%~dp0logs"
set LOG_FILE_CLEAN=%~dp0logs\deployment.log

echo.
echo  ================================================================
echo   MODULO: LIMPIEZA DE ARCHIVOS TEMPORALES
echo  ================================================================
echo.
echo  [AVISO] Este proceso eliminara archivos temporales.
echo.

rem Confirmar antes de proceder
set /p CONFIRMAR="  Desea continuar con la limpieza? (S/N): "
if /i not "%CONFIRMAR%"=="S" (
    echo  [INFO] Limpieza cancelada por el usuario.
    exit /b 0
)

echo.

rem ============================================================
rem  SECCION 1: LIMPIAR CARPETA TEMP
rem ============================================================
echo  [CLEAN-1] Limpiando carpeta temp\...

if not exist "%~dp0temp" goto TEMP_NO_EXISTE

rem Limpiar archivos y subcarpetas de temp de forma silenciosa
del /q /f "%~dp0temp\*.*" >nul 2>&1
for /d %%D in ("%~dp0temp\*") do rd /s /q "%%D" >nul 2>&1

echo  [OK] Carpeta temp\ limpiada.
>> "%LOG_FILE_CLEAN%" echo [%DATE% %TIME%] [INFO] Carpeta temp limpiada
goto TEMP_LISTA

:TEMP_NO_EXISTE
echo  [INFO] Carpeta temp\ no existe (ya esta limpia).

:TEMP_LISTA

echo.

rem ============================================================
rem  SECCION 2: ROTAR LOGS ANTIGUOS
rem ============================================================
echo  [CLEAN-2] Gestionando logs del sistema...

if not exist "%~dp0logs\deployment.log" goto LOG_NO_EXISTE

rem Calcular tamano aproximado del log actual
for %%F in ("%~dp0logs\deployment.log") do set LOG_SIZE=%%~zF
if "%LOG_SIZE%"=="" set LOG_SIZE=0

rem Si el log supera 100KB, hacer backup y comenzar nuevo
if %LOG_SIZE% LEQ 102400 goto LOG_NO_ROTAR

echo  [INFO] Log actual supera 100KB. Rotando archivo...
set LOG_BACKUP=deployment_%DATE:~6,4%%DATE:~3,2%%DATE:~0,2%.log
set LOG_BACKUP=%LOG_BACKUP:/=-%
set LOG_BACKUP=%LOG_BACKUP: =_%
copy "%~dp0logs\deployment.log" "%~dp0logs\%LOG_BACKUP%" >nul
echo. > "%~dp0logs\deployment.log"
echo  [OK] Log rotado: logs\%LOG_BACKUP%
>> "%LOG_FILE_CLEAN%" echo [%DATE% %TIME%] [INFO] Log rotado a %LOG_BACKUP%
goto LOG_LISTO

:LOG_NO_ROTAR
echo  [OK] Log actual: %LOG_SIZE% bytes (no requiere rotacion).
goto LOG_LISTO

:LOG_NO_EXISTE
echo  [INFO] No existe log actual. Nada que rotar.

:LOG_LISTO

echo.

rem ============================================================
rem  SECCION 3: LIMPIAR ARCHIVOS .TMP Y .BAK DEL PROYECTO
rem ============================================================
echo  [CLEAN-3] Eliminando archivos temporales del sistema...

rem Buscar y eliminar archivos .tmp en todo el proyecto
set TMP_COUNT=0
for /r "%~dp0" %%F in (*.tmp *.bak *.~*) do (
    del /q "%%F" >nul 2>&1
    set /a TMP_COUNT+=1
)

echo  [OK] Archivos temporales eliminados.
echo.

rem ============================================================
rem  SECCION 4: LIMPIAR CACHE DEL SERVIDOR NODE (SI EXISTE)
rem ============================================================
echo  [CLEAN-4] Limpiando cache de Node.js...

if exist "%~dp0node_modules" (
    echo  [INFO] Encontrada carpeta node_modules.
    set /p LIMPIAR_NODE="  Eliminar node_modules? (S/N): "
    if /i "%LIMPIAR_NODE%"=="S" (
        rd /s /q "%~dp0node_modules" >nul 2>&1
        echo  [OK] node_modules eliminado.
        >> "%LOG_FILE_CLEAN%" echo [%DATE% %TIME%] [INFO] node_modules eliminado
    )
) else (
    echo  [OK] No hay cache de Node.js que limpiar.
)

echo.

rem ============================================================
rem  RESUMEN DE LIMPIEZA
rem ============================================================
echo  ================================================================
echo   LIMPIEZA COMPLETADA
echo  ================================================================
echo   - Archivos temp eliminados
echo   - Logs gestionados
echo   - Archivos .tmp/.bak eliminados
echo  ================================================================
echo.

>> "%LOG_FILE_CLEAN%" echo [%DATE% %TIME%] [INFO] Limpieza del sistema completada
exit /b 0
