@echo off
chcp 65001 >nul
setlocal

echo ============================================================
echo   Ether 2050 - Correcao de Crash Vulkan (Direct3D 12)
echo ============================================================
echo.

set "GAME_DIR=%LOCALAPPDATA%\Programs\Ether 2050\game"
set "SRC_FILE=%~dp0override.cfg"

if not exist "%SRC_FILE%" (
    echo [ERRO] Arquivo override.cfg nao encontrado na mesma pasta deste script.
    echo Extraia todo o conteudo do ZIP antes de executar o instalador.
    echo.
    pause
    exit /b 1
)

if not exist "%GAME_DIR%\Ether2050.exe" (
    echo Nao encontrei o jogo no caminho padrao:
    echo   %GAME_DIR%
    echo.
    set /p "GAME_DIR=Cole o caminho completo da pasta 'game' onde esta o Ether2050.exe: "
)

if not exist "%GAME_DIR%\Ether2050.exe" (
    echo.
    echo [ERRO] Ether2050.exe nao foi encontrado em:
    echo   %GAME_DIR%
    echo Verifique o caminho e tente novamente.
    echo.
    pause
    exit /b 1
)

copy /Y "%SRC_FILE%" "%GAME_DIR%\override.cfg" >nul
if errorlevel 1 (
    echo.
    echo [ERRO] Nao foi possivel copiar override.cfg para:
    echo   %GAME_DIR%
    echo Tente copiar o arquivo override.cfg manualmente.
    echo.
    pause
    exit /b 1
)

echo [OK] Correcao instalada com sucesso em:
echo   %GAME_DIR%\override.cfg
echo.
echo Agora abra o Ether 2050 normalmente pelo Launcher.
echo (A primeira abertura pode levar alguns segundos extras para gerar o cache D3D12.)
echo.
pause
exit /b 0
