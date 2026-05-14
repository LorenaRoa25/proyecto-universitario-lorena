@echo off
rem ============================================================
rem  ARCHIVO: run.bat
rem  DESCRIPCION: Modulo de ejecucion de la aplicacion.
rem               Inicia el servidor local, verifica que este
rem               corriendo y abre el navegador automaticamente.
rem  AUTOR: Lorena Roa
rem  FECHA: 2025
rem ============================================================

title [ DEPLOYMENT - EJECUTANDO APLICACION ]
color 0A

rem Cargar configuracion si no esta cargada
if "%APP_PORT%"=="" (
    call config.bat --silent
)

rem Asegurar que carpeta de logs existe
if not exist "%~dp0logs" mkdir "%~dp0logs"
set LOG_FILE_RUN=%~dp0logs\deployment.log

echo.
echo  ================================================================
echo   MODULO: EJECUCION DE LA APLICACION
echo  ================================================================
echo.

rem ============================================================
rem  SECCION 1: VERIFICAR QUE LA APLICACION EXISTE
rem ============================================================
echo  [RUN-1] Verificando archivos de la aplicacion...

if not exist "%~dp0app\index.html" (
    echo  [ERROR] No se encontro app\index.html
    echo          La aplicacion no esta disponible.
    echo >> "%LOG_FILE_RUN%" [%DATE% %TIME%] [ERROR] app\index.html no encontrado
    exit /b 1
)

echo  [OK] Archivos de la aplicacion encontrados.
echo >> "%LOG_FILE_RUN%" [%DATE% %TIME%] [INFO] Archivos de aplicacion verificados

echo.

rem ============================================================
rem  SECCION 2: VERIFICAR DISPONIBILIDAD DEL PUERTO
rem ============================================================
echo  [RUN-2] Verificando puerto %APP_PORT%...

netstat -an 2>nul | findstr ":%APP_PORT% " | findstr "LISTENING" >nul

if %ERRORLEVEL%==0 (
    echo  [AVISO] El puerto %APP_PORT% ya esta ocupado.
    echo          Intentando con puerto alternativo: %APP_PORT_ALT%
    set APP_PORT=%APP_PORT_ALT%
    echo >> "%LOG_FILE_RUN%" [%DATE% %TIME%] [AVISO] Puerto cambiado a %APP_PORT_ALT%
) else (
    echo  [OK] Puerto %APP_PORT% disponible.
)

echo.

rem ============================================================
rem  SECCION 3: GENERAR ARCHIVO DE LOG DE INICIO
rem ============================================================
echo  [RUN-3] Registrando inicio en logs...

rem Crear entrada de inicio en el log
(
    echo.
    echo ================================================================
    echo  INICIO DE APLICACION
    echo  Fecha   : %DATE%
    echo  Hora    : %TIME%
    echo  Puerto  : %APP_PORT%
    echo  App     : %APP_NAME% v%APP_VERSION%
    echo  Entorno : %APP_ENV%
    echo  DB      : %DB_NAME%@%DB_HOST%:%DB_PORT%
    echo ================================================================
) >> "%LOG_FILE_RUN%"

echo  [OK] Log de inicio generado.
echo.

rem ============================================================
rem  SECCION 4: INICIAR EL SERVIDOR HTTP LOCAL
rem ============================================================
echo  [RUN-4] Iniciando servidor HTTP local en puerto %APP_PORT%...
echo.

rem Verificar si Python esta disponible para usar su servidor HTTP
python --version >nul 2>&1
set PYTHON_OK=%ERRORLEVEL%

python3 --version >nul 2>&1
set PYTHON3_OK=%ERRORLEVEL%

rem Tambien verificar si existe el servidor Node.js
node --version >nul 2>&1
set NODE_OK=%ERRORLEVEL%

if %PYTHON_OK%==0 (
    echo  [INFO] Usando Python http.server en puerto %APP_PORT%
    echo  [INFO] Directorio servido: %~dp0app
    echo.
    echo  ----------------------------------------------------------------
    echo   SERVIDOR INICIADO
    echo   URL: http://localhost:%APP_PORT%
    echo   Para detener: Presione CTRL+C en la ventana del servidor
    echo  ----------------------------------------------------------------
    echo.

    echo >> "%LOG_FILE_RUN%" [%DATE% %TIME%] [INFO] Servidor Python iniciado en puerto %APP_PORT%

    rem Abrir el navegador despues de 2 segundos (en paralelo)
    start "" cmd /c "timeout /t 2 >nul && start http://localhost:%APP_PORT%"

    rem Iniciar servidor Python en el directorio de la app
    cd /d "%~dp0app"
    python -m http.server %APP_PORT%
    cd /d "%~dp0"

) else if %PYTHON3_OK%==0 (
    echo  [INFO] Usando Python3 http.server en puerto %APP_PORT%
    echo >> "%LOG_FILE_RUN%" [%DATE% %TIME%] [INFO] Servidor Python3 iniciado en puerto %APP_PORT%

    start "" cmd /c "timeout /t 2 >nul && start http://localhost:%APP_PORT%"
    cd /d "%~dp0app"
    python3 -m http.server %APP_PORT%
    cd /d "%~dp0"

) else if %NODE_OK%==0 (
    echo  [INFO] Usando Node.js para servir la aplicacion...
    echo >> "%LOG_FILE_RUN%" [%DATE% %TIME%] [INFO] Servidor Node.js iniciado en puerto %APP_PORT%

    rem Crear servidor Node.js temporal en la carpeta temp
    call :CREAR_SERVIDOR_NODE

    start "" cmd /c "timeout /t 2 >nul && start http://localhost:%APP_PORT%"
    node "%~dp0temp\server.js"

) else (
    rem Sin Python ni Node, abrir directamente el archivo HTML
    echo  [AVISO] No se encontro Python ni Node.js.
    echo          Abriendo la aplicacion directamente como archivo...
    echo.
    echo  [INFO] Nota: Para un servidor completo instale:
    echo         Python: https://www.python.org/downloads/
    echo         Node.js: https://nodejs.org/
    echo.
    echo >> "%LOG_FILE_RUN%" [%DATE% %TIME%] [AVISO] Sin servidor - abriendo archivo directo

    rem Abrir el archivo HTML directamente en el navegador por defecto
    start "" "%~dp0app\index.html"
    echo  [OK] Aplicacion abierta en el navegador.
)

echo >> "%LOG_FILE_RUN%" [%DATE% %TIME%] [INFO] Aplicacion finalizada
exit /b 0

rem ============================================================
rem  SUBRUTINA: Crear servidor Node.js minimo
rem ============================================================
:CREAR_SERVIDOR_NODE
if not exist "%~dp0temp" mkdir "%~dp0temp"
(
    echo const http = require^('http'^);
    echo const fs   = require^('fs'^);
    echo const path = require^('path'^);
    echo const PORT = %APP_PORT%;
    echo const ROOT = path.join^(__dirname, '..', 'app'^);
    echo.
    echo const MIME = {
    echo   '.html': 'text/html', '.css': 'text/css',
    echo   '.js':   'application/javascript', '.json': 'application/json',
    echo   '.png':  'image/png', '.jpg': 'image/jpeg', '.svg': 'image/svg+xml'
    echo };
    echo.
    echo http.createServer^(^(req, res^) =^> {
    echo   let filePath = path.join^(ROOT, req.url === '/' ? 'index.html' : req.url^);
    echo   const ext = path.extname^(filePath^);
    echo   fs.readFile^(filePath, ^(err, data^) =^> {
    echo     if ^(err^) { res.writeHead^(404^); res.end^('404 Not Found'^); return; }
    echo     res.writeHead^(200, { 'Content-Type': MIME[ext] ^|^| 'text/plain' }^);
    echo     res.end^(data^);
    echo   }^);
    echo }^).listen^(PORT, ^(^) =^> {
    echo   console.log^(`Servidor corriendo en http://localhost:${PORT}`^);
    echo }^);
) > "%~dp0temp\server.js"
exit /b 0
