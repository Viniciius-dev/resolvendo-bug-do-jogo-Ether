@echo off
setlocal EnableDelayedExpansion
title Ether 2050 - Instalador da correcao (Direct3D 12)

set "SCRIPT_DIR=%~dp0"
set "GAME_DIR=%LOCALAPPDATA%\Programs\Ether 2050\game"

echo ==============================================
echo   Ether 2050 - Instalador da correcao
echo ==============================================
echo.

rem --- Verifica se o override.cfg esta ao lado do script ---
if not exist "%SCRIPT_DIR%override.cfg" (
    echo [ERRO] O arquivo override.cfg nao foi encontrado nesta pasta.
    echo        Extraia o pacote completo e execute o instalador de dentro dele.
    echo.
    pause
    exit /b 1
)

rem --- Procura o jogo na pasta padrao ---
if exist "!GAME_DIR!\Ether2050.exe" (
    echo Jogo encontrado em:
    echo   !GAME_DIR!
) else (
    echo Nao encontrei o jogo na pasta padrao:
    echo   !GAME_DIR!
    echo.
    echo Cole o caminho da pasta "game" onde fica o Ether2050.exe
    set /p "GAME_DIR=Caminho: "
    set "GAME_DIR=!GAME_DIR:"=!"
    if "!GAME_DIR:~-1!"=="\" set "GAME_DIR=!GAME_DIR:~0,-1!"
)

if not exist "!GAME_DIR!\Ether2050.exe" (
    echo.
    echo [ERRO] Ether2050.exe nao encontrado em:
    echo        !GAME_DIR!
    echo.
    pause
    exit /b 1
)

rem --- Copia o override.cfg ---
echo.
echo Copiando override.cfg...
copy /Y "%SCRIPT_DIR%override.cfg" "!GAME_DIR!\override.cfg" >nul

if errorlevel 1 (
    echo [ERRO] Falha ao copiar o arquivo. Tente executar como administrador.
    echo.
    pause
    exit /b 1
)

echo.
echo [OK] Correcao instalada com sucesso
echo.
echo Agora abra o Ether 2050 normalmente pelo Launcher.
echo Obs: na primeira vez em Direct3D 12, o carregamento pode demorar
echo alguns segundos extras enquanto o cache de shaders e gerado.
echo.
echo Para confirmar, abra o log apos rodar o jogo uma vez:
echo   %%APPDATA%%\Godot\app_userdata\Ether 2050\logs\godot.log
echo Deve aparecer nas primeiras linhas: D3D12 12_0 - Forward+
echo.
pause
endlocal
exit /b 0
