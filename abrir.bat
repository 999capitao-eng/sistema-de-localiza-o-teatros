@echo off
cd /d "%~dp0"
title Radar de Teatros

if not exist ".venv\Scripts\python.exe" (
  echo Instalacao nao encontrada. Rode instalar.bat primeiro.
  pause
  exit /b 1
)

set "DADOS=%USERPROFILE%\Documents\Banco-localiza-teatro"
if exist "dados_dir.txt" set /p DADOS=<dados_dir.txt
if not exist "%DADOS%" mkdir "%DADOS%"

if not exist "data\processed\teatros.csv" (
  echo Primeira execucao: coletando dados, aguarde...
  ".venv\Scripts\python.exe" -m radar.cli tudo
)

if exist "data\processed" xcopy /y /e /q "data\processed\*" "%DADOS%\" >nul

echo Abrindo o mapa em http://localhost:8000/mapa.html
echo Deixe esta janela aberta enquanto usar. Feche-a para encerrar.
start "" cmd /c "timeout /t 2 >nul & start http://localhost:8000/mapa.html"
cd web
"..\.venv\Scripts\python.exe" -m http.server 8000
