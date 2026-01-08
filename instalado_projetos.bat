@echo off
setlocal EnableExtensions EnableDelayedExpansion
chcp 65001 >nul

REM ==========================================================
REM INSTALADOR DE PROJETOS RPA
REM - Origem: SharePoint sincronizado localmente
REM - Icone unico: RPA.ico na raiz do SharePoint
REM - Instala em C:\RPA
REM - Atalho em Desktop\RPA com icone RPA
REM ==========================================================

REM =========================
REM CONFIGURACOES
REM =========================
set "INSTALL_ROOT=C:\RPA"
set "ASSETS_DIR=C:\RPA\_assets"
set "DESKTOP_RPA_FOLDER=%USERPROFILE%\Desktop\RPA"
set "LOG_FILE=%TEMP%\install_projeto.log"

echo.
echo ===== Instalador de Projetos RPA =====
echo Usuario: %USERPROFILE%
echo.

REM =========================
REM RESOLVER ORIGEM (UNICODE SAFE)
REM =========================
set "SOURCE_ROOT="

for /f "usebackq delims=" %%P in (`powershell -NoProfile -ExecutionPolicy Bypass -Command ^
  "$u=$env:USERPROFILE; " ^
  "$p = Join-Path $u 'FICTOR CONSIG\FICTOR CONSIG - OPERAÇÕES\43.JoaoDantas\Projetos_python'; " ^
  "if(Test-Path -LiteralPath $p){ $p }"`) do (
  set "SOURCE_ROOT=%%P"
)

if not defined SOURCE_ROOT (
  echo ERRO: Pasta de origem nao encontrada.
  goto :END_FAIL
)

echo Origem:
echo   !SOURCE_ROOT!
echo.

REM =========================
REM LOCALIZAR ICONE PADRAO (NA RAIZ)
REM =========================
set "ICON_SOURCE=!SOURCE_ROOT!\RPA.ico"
set "ICON_TARGET=%ASSETS_DIR%\RPA.ico"

if not exist "!ICON_SOURCE!" (
  echo ERRO: Icone RPA.ico nao encontrado na raiz do SharePoint.
  echo Esperado em:
  echo   !ICON_SOURCE!
  goto :END_FAIL
)

REM =========================
REM LISTAR PROJETOS
REM =========================
echo Projetos disponiveis:
echo.

set /a COUNT=0
for /f "delims=" %%D in ('dir "!SOURCE_ROOT!" /b /ad 2^>nul') do (
  set /a COUNT+=1
  set "PROJ[!COUNT!]=%%D"
  echo   !COUNT!. %%D
)

if !COUNT! LEQ 0 (
  echo ERRO: Nenhum projeto encontrado.
  goto :END_FAIL
)

REM =========================
REM PAUSA PARA DIGITAR INDICE
REM =========================
echo.
pause
set "SEL="
set /p SEL=Digite o INDICE do projeto para instalar (1-!COUNT!): 

REM =========================
REM VALIDACOES
REM =========================
set "NONNUM="
for /f "delims=0123456789" %%X in ("%SEL%") do set "NONNUM=%%X"
if defined NONNUM goto :END_FAIL
if "%SEL%"=="" goto :END_FAIL
if %SEL% LSS 1 goto :END_FAIL
if %SEL% GTR !COUNT! goto :END_FAIL

REM =========================
REM DEFINIR CAMINHOS
REM =========================
set "APP_NAME=!PROJ[%SEL%]!"
set "SOURCE_DIR=!SOURCE_ROOT!\!APP_NAME!"
set "INSTALL_DIR=%INSTALL_ROOT%\!APP_NAME!"
set "TARGET_BAT=!INSTALL_DIR!\Executar.bat"
set "SHORTCUT_NAME=Executar !APP_NAME!.lnk"

echo.
echo Projeto selecionado: !APP_NAME!
echo.

REM =========================
REM GARANTIR PASTAS
REM =========================
if not exist "%INSTALL_ROOT%" mkdir "%INSTALL_ROOT%" >nul 2>&1
if not exist "%ASSETS_DIR%" mkdir "%ASSETS_DIR%" >nul 2>&1
if not exist "%DESKTOP_RPA_FOLDER%" mkdir "%DESKTOP_RPA_FOLDER%" >nul 2>&1

REM =========================
REM COPIAR PROJETO
REM =========================
if not exist "!INSTALL_DIR!" mkdir "!INSTALL_DIR!" >nul 2>&1

echo Copiando projeto...
robocopy "!SOURCE_DIR!" "!INSTALL_DIR!" /E /COPY:DAT /DCOPY:DAT /R:2 /W:2 /NP /LOG:"%LOG_FILE%"
if errorlevel 8 goto :END_FAIL

REM =========================
REM COPIAR ICONE PADRAO
REM =========================
copy /y "!ICON_SOURCE!" "!ICON_TARGET!" >nul

REM =========================
REM VALIDAR Executar.bat
REM =========================
if not exist "!TARGET_BAT!" goto :END_FAIL

REM =========================
REM CRIAR ATALHO COM ICONE
REM =========================
powershell -NoProfile -ExecutionPolicy Bypass -Command ^
  "$lnk = Join-Path '%DESKTOP_RPA_FOLDER%' '%SHORTCUT_NAME%';" ^
  "$ws = New-Object -ComObject WScript.Shell;" ^
  "$s = $ws.CreateShortcut($lnk);" ^
  "$s.TargetPath = '!TARGET_BAT!';" ^
  "$s.WorkingDirectory = '!INSTALL_DIR!';" ^
  "$s.IconLocation = '!ICON_TARGET!';" ^
  "$s.Save();"

echo.
echo SUCESSO:
echo - Instalado em: "!INSTALL_DIR!"
echo - Atalho criado em: "%DESKTOP_RPA_FOLDER%\%SHORTCUT_NAME%"
echo - Icone aplicado: "!ICON_TARGET!"
echo.
exit /b 0

:END_FAIL
echo.
echo FALHA NA INSTALACAO.
exit /b 1
