# Guia de evidencias para entrega

**Proyecto:** Deployment local automatizado con archivos `.bat`  
**Estudiante:** Lorena Roa

## Capturas recomendadas

| # | Nombre sugerido | Carpeta | Que debe verse |
|---|---|---|---|
| 01 | `01_install_inicio.png` | `01_instalacion` | Inicio de `install.bat`. |
| 02 | `02_configuracion_cargada.png` | `03_configuracion` | Variables principales cargadas. |
| 03 | `03_carpetas_creadas.png` | `02_estructura` | Carpetas `logs`, `backup`, `config`, `temp`, `sql` y `app`. |
| 04 | `04_estructura_explorador.png` | `02_estructura` | Estructura completa en Explorador. |
| 05 | `05_git_mysql_validado.png` | `01_instalacion` | Resultado de `git --version` y `mysql --version`. |
| 06 | `06_clonacion_repositorio.png` | `01_instalacion` | Clonacion del repositorio Git. |
| 07 | `07_base_datos_creada.png` | `04_base_datos` | Creacion o validacion de la BD. |
| 08 | `08_sql_ejecutado_tablas.png` | `04_base_datos` | Ejecucion de `sql/init.sql`. |
| 09 | `09_bd_mysql.png` | `04_base_datos` | BD `universidad` en MySQL. |
| 10 | `10_puerto_validado.png` | `05_aplicacion` | Puerto `8080` o alternativo. |
| 11 | `11_servidor_local.png` | `05_aplicacion` | Servidor local iniciado. |
| 12 | `12_navegador_app.png` | `05_aplicacion` | Aplicacion abierta en navegador. |
| 13 | `13_logs_generados.png` | `06_logs_validaciones` | Archivo `logs/deployment.log`. |

## Paso a paso

1. Abrir CMD en la carpeta `deployment`.
2. Ejecutar `install.bat` y tomar la captura inicial.
3. Ejecutar `config.bat` para capturar variables.
4. Usar `dir logs backup config temp sql app` para evidenciar carpetas.
5. Usar `git --version` y `mysql --version` para validar herramientas.
6. Usar `git clone https://github.com/LorenaRoa25/proyecto-universitario-lorena.git app\src` para evidenciar clonacion.
7. Ejecutar `database.bat` para evidenciar base de datos.
8. Ejecutar `run.bat` para evidenciar servidor y navegador.
9. Abrir `logs/deployment.log` para evidenciar logs.
