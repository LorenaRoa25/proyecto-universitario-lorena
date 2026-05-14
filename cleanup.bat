@echo off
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

if exist "%~dp0temp" (
    rem Contar archivos antes de limpiar
    set COUNT=0
    for %%F in ("%~dp0temp\*.*") do set /a COUNT+=1

    del /q /f "%~dp0temp\*.*" >nul 2>&1
    for /d %%D in ("%~dp0temp\*") do rd /s /q "%%D" >nul 2>&1

    echo  [OK] Carpeta temp\ limpiada.
    echo >> "%LOG_FILE_CLEAN%" [%DATE% %TIME%] [INFO] Carpeta temp limpiada
) else (
    echo  [INFO] Carpeta temp\ no existe (ya esta limpia).
)

echo.

rem ============================================================
rem  SECCION 2: ROTAR LOGS ANTIGUOS
rem ============================================================
echo  [CLEAN-2] Gestionando logs del sistema...

if exist "%~dp0logs\deployment.log" (
    rem Calcular tamano aproximado del log actual
    for %%F in ("%~dp0logs\deployment.log") do set LOG_SIZE=%%~zF

    rem Si el log supera 100KB, hacer backup y comenzar nuevo
    if %LOG_SIZE% GTR 102400 (
        echo  [INFO] Log actual supera 100KB. Rotando archivo...

        rem Crear nombre de backup con fecha
        set LOG_BACKUP=deployment_%DATE:~6,4%%DATE:~3,2%%DATE:~0,2%.log
        rem Limpiar posibles caracteres invalidos del nombre
        set LOG_BACKUP=%LOG_BACKUP:/=-%
        set LOG_BACKUP=%LOG_BACKUP: =_%

        copy "%~dp0logs\deployment.log" "%~dp0logs\%LOG_BACKUP%" >nul
        echo. > "%~dp0logs\deployment.log"
        echo  [OK] Log rotado: logs\%LOG_BACKUP%
        echo >> "%LOG_FILE_CLEAN%" [%DATE% %TIME%] [INFO] Log rotado a %LOG_BACKUP%
    ) else (
        echo  [OK] Log actual: %LOG_SIZE% bytes (no requiere rotacion).
    )
) else (
    echo  [INFO] No existe log actual. Nada que rotar.
)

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
        echo >> "%LOG_FILE_CLEAN%" [%DATE% %TIME%] [INFO] node_modules eliminado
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

echo >> "%LOG_FILE_CLEAN%" [%DATE% %TIME%] [INFO] Limpieza del sistema completada
exit /b 0
