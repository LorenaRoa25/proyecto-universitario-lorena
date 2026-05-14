@echo off
rem ============================================================
rem  ARCHIVO: backup.bat
rem  DESCRIPCION: Modulo de backup automatico de la base de
rem               datos y archivos importantes del proyecto.
rem  AUTOR: Lorena Roa
rem  FECHA: 2025
rem ============================================================

title [ DEPLOYMENT - BACKUP AUTOMATICO ]
color 0D

rem Cargar configuracion
if "%DB_NAME%"=="" (
    call config.bat --silent
)

if not exist "%~dp0logs"   mkdir "%~dp0logs"
if not exist "%~dp0backup" mkdir "%~dp0backup"
if not exist "%~dp0temp"   mkdir "%~dp0temp"
set LOG_FILE_BK=%~dp0logs\deployment.log

rem Crear nombre del backup con timestamp
rem Formato: YYYYMMDD_HHMMSS
set YEAR=%DATE:~6,4%
set MONTH=%DATE:~3,2%
set DAY=%DATE:~0,2%
set HOUR=%TIME:~0,2%
set MIN=%TIME:~3,2%
set SEC=%TIME:~6,2%

rem Remover espacio del dia si tiene solo 1 digito
set HOUR=%HOUR: =0%

set TIMESTAMP=%YEAR%%MONTH%%DAY%_%HOUR%%MIN%%SEC%
set BACKUP_FILENAME=backup_%DB_NAME%_%TIMESTAMP%

echo.
echo  ================================================================
echo   MODULO: BACKUP AUTOMATICO
echo  ================================================================
echo   Timestamp : %TIMESTAMP%
echo   Base datos: %DB_NAME%
echo   Destino   : backup\%BACKUP_FILENAME%.sql
echo  ================================================================
echo.

rem ============================================================
rem  SECCION 1: VERIFICAR MYSQL Y MYSQLDUMP
rem ============================================================
echo  [BK-1] Verificando herramientas de backup...

mysqldump --version >nul 2>&1
if %ERRORLEVEL% NEQ 0 (
    echo  [ERROR] mysqldump no encontrado. No se puede hacer backup de la BD.
    echo >> "%LOG_FILE_BK%" [%DATE% %TIME%] [ERROR] mysqldump no encontrado
    goto BACKUP_ARCHIVOS
)

echo  [OK] mysqldump disponible.

rem ============================================================
rem  SECCION 2: BACKUP DE BASE DE DATOS
rem ============================================================
echo.
echo  [BK-2] Creando backup de base de datos '%DB_NAME%'...

rem Verificar si la BD existe antes de hacer backup
mysql -h%DB_HOST% -P%DB_PORT% -u%DB_USER% -p%DB_PASS% ^
    -e "SHOW DATABASES LIKE '%DB_NAME%';" 2>nul | findstr "%DB_NAME%" >nul

if %ERRORLEVEL% NEQ 0 (
    echo  [AVISO] La base de datos '%DB_NAME%' no existe aun.
    echo          No hay nada que respaldar.
    echo >> "%LOG_FILE_BK%" [%DATE% %TIME%] [AVISO] BD %DB_NAME% no existe - backup omitido
    goto BACKUP_ARCHIVOS
)

rem Ejecutar mysqldump para exportar la base de datos
mysqldump -h%DB_HOST% -P%DB_PORT% -u%DB_USER% -p%DB_PASS% ^
    --single-transaction ^
    --routines ^
    --triggers ^
    --add-drop-table ^
    %DB_NAME% > "%~dp0backup\%BACKUP_FILENAME%.sql" 2>"%~dp0temp\dump_error.txt"

if %ERRORLEVEL%==0 (
    rem Verificar que el archivo no este vacio
    for %%F in ("%~dp0backup\%BACKUP_FILENAME%.sql") do set DUMP_SIZE=%%~zF
    if %DUMP_SIZE% GTR 0 (
        echo  [OK] Backup de BD creado: backup\%BACKUP_FILENAME%.sql (%DUMP_SIZE% bytes^)
        echo >> "%LOG_FILE_BK%" [%DATE% %TIME%] [INFO] Backup BD: %BACKUP_FILENAME%.sql (%DUMP_SIZE% bytes)
    ) else (
        echo  [AVISO] El archivo de backup esta vacio. Puede que la BD este vacia.
    )
) else (
    echo  [ERROR] Fallo el backup de la base de datos.
    if exist "%~dp0temp\dump_error.txt" (
        echo  Detalles:
        type "%~dp0temp\dump_error.txt"
    )
    echo >> "%LOG_FILE_BK%" [%DATE% %TIME%] [ERROR] Fallo backup de BD: %DB_NAME%
)

rem ============================================================
rem  SECCION 3: BACKUP DE ARCHIVOS DE CONFIGURACION
rem ============================================================
:BACKUP_ARCHIVOS
echo.
echo  [BK-3] Respaldando archivos de configuracion...

set CONFIG_BACKUP=%~dp0backup\config_%TIMESTAMP%.zip

rem Intentar comprimir con PowerShell (disponible en Windows 7+)
powershell -Command ^
    "Compress-Archive -Path '%~dp0config\*' -DestinationPath '%CONFIG_BACKUP%' -Force" ^
    >nul 2>&1

if %ERRORLEVEL%==0 (
    echo  [OK] Config respaldada: backup\config_%TIMESTAMP%.zip
    echo >> "%LOG_FILE_BK%" [%DATE% %TIME%] [INFO] Config respaldada en config_%TIMESTAMP%.zip
) else (
    rem Si PowerShell falla, copiar directamente
    if not exist "%~dp0backup\config_%TIMESTAMP%" mkdir "%~dp0backup\config_%TIMESTAMP%"
    xcopy /s /q "%~dp0config\*" "%~dp0backup\config_%TIMESTAMP%\" >nul 2>&1
    echo  [OK] Config copiada a: backup\config_%TIMESTAMP%\
)

rem ============================================================
rem  SECCION 4: LIMPIAR BACKUPS ANTIGUOS (MAS DE 7 DIAS)
rem ============================================================
echo.
echo  [BK-4] Limpiando backups de mas de 7 dias...

rem Usar forfiles para eliminar archivos de backup con mas de 7 dias
forfiles /p "%~dp0backup" /s /m backup_*.sql /d -7 /c "cmd /c del @path" >nul 2>&1
forfiles /p "%~dp0backup" /s /m config_*.zip /d -7 /c "cmd /c del @path" >nul 2>&1

echo  [OK] Backups antiguos limpiados.

rem ============================================================
rem  RESUMEN DE BACKUP
rem ============================================================
echo.
echo  ================================================================
echo   BACKUP COMPLETADO
echo  ================================================================
echo   BD     : backup\%BACKUP_FILENAME%.sql
echo   Config : backup\config_%TIMESTAMP%.zip
echo   Tiempo : %DATE% %TIME%
echo  ================================================================
echo.

echo >> "%LOG_FILE_BK%" [%DATE% %TIME%] [INFO] === BACKUP COMPLETADO: %TIMESTAMP% ===
exit /b 0
