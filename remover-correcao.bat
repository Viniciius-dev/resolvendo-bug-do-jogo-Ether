@echo off
chcp 65001 >nul
setlocal

echo ============================================================
echo   Ether 2050 - Remover Correcao (Voltar para Vulkan)
echo ============================================================
echo.

set "GAME_DIR=%LOCALAPPDATA%\Programs\Ether 2050\game"

if not exist "%GAME_DIR%\Ether2050.exe" (
    set /p "GAME_DIR=Cole o caminho completo da pasta 'game' onde esta o Ether2050.exe: "
)

if exist "%GAME_DIR%\override.cfg" (
    del /F /Q "%GAME_DIR%\override.cfg"
    if errorlevel 1 (
        echo [ERRO] Nao foi possivel remover %GAME_DIR%\override.cfg
        pause
        exit /b 1
    )
    echo [OK] Arquivo override.cfg removido. O jogo voltara a usar Vulkan.
) else (
    echo [INFO] Nenhum arquivo override.cfg encontrado em:
    echo   %GAME_DIR%
)

echo.
pause
exit /b 0
