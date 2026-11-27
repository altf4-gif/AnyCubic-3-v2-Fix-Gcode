@echo off
chcp 65001 >nul
setlocal EnableExtensions
rem Adapter for Anycubic Kobra 3 / Kobra 3 v2 (Marlin -> Klipper)
set "PS1=%~dp0kobra3_adapter.ps1"
set "CODE=20"

if not exist "%PS1%" (
    echo [ERROR] kobra3_adapter.ps1 not found next to this .bat
    set "CODE=30"
    goto :status
)

if "%~1"=="" goto :folder

rem Mode 1: file passed (drag-and-drop / cmd)
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%PS1%" "%~1" -Backup
set "CODE=%ERRORLEVEL%"
goto :status

:folder
rem Mode 2: double-click - all *.gcode in this folder, with .bak backup
echo No file passed. Processing all *.gcode in: %~dp0
set "FOUND="
set "ERRFLAG="
set "FIXFLAG="
for %%F in ("%~dp0*.gcode") do (
    set "FOUND=1"
    echo.
    echo Processing: %%~nxF
    powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%PS1%" "%%~fF" -Backup
    if errorlevel 30 set "ERRFLAG=1"
    if errorlevel 10 if not errorlevel 20 set "FIXFLAG=1"
)
if not defined FOUND echo No .gcode files found in this folder.
if defined FIXFLAG set "CODE=10"
if defined ERRFLAG set "CODE=30"

:status
echo.
echo ========================================
if "%CODE%"=="10" (
    echo [EN] Fixed / Successfully processed
    echo [RU] Исправлено / Успешно обработано
    echo [ZH] 已修复 / 处理成功
    echo [ES] Corregido / Procesado con exito
    echo [FR] Corrige / Traite avec succes
    echo [DE] Behoben / Erfolgreich verarbeitet
    echo [JA] 修正済み / 正常に処理されました
    echo [KO] 수정됨 / 성공적으로 처리됨
    echo [PT] Corrigido / Processado com sucesso
    echo [IT] Corretto / Elaborato con successo
) else if "%CODE%"=="20" (
    echo [EN] Nothing to change / Already OK
    echo [RU] Нечего менять / Уже в порядке
    echo [ZH] 无需更改 / 已经正常
    echo [ES] Nada que cambiar / Ya esta bien
    echo [FR] Rien a changer / Deja OK
    echo [DE] Nichts zu aendern / Bereits in Ordnung
    echo [JA] 変更なし / すでに正常です
    echo [KO] 변경 사항 없음 / 이미 정상임
    echo [PT] Nada a alterar / Ja esta OK
    echo [IT] Nulla da cambiare / Gia a posto
) else (
    echo [EN] Error / Processing failed
    echo [RU] Ошибка / Сбой обработки
    echo [ZH] 错误 / 处理失败
    echo [ES] Error / Fallo en el procesamiento
    echo [FR] Erreur / Echec du traitement
    echo [DE] Fehler / Verarbeitung fehlgeschlagen
    echo [JA] エラー / 処理に失敗しました
    echo [KO] 오류 / 처리 실패
    echo [PT] Erro / Falha no processamento
    echo [IT] Errore / Elaborazione fallita
)
echo ========================================
echo.
if "%~1"=="" pause
exit /b %CODE%