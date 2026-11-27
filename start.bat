@echo off
chcp 65001 >nul
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0kobra3_menu.ps1"
setlocal EnableExtensions
rem Watcher for Anycubic Kobra 3 / 3 v2: Model1 -> fix -> Model2 as name_fixed.gcode
set "PS1=%~dp0kobra3_adapter.ps1"
set "MODEL1=%~dp0Model1"
set "MODEL2=%~dp0Model2"
set "STAGE=%MODEL1%\_staging.tmp"

if not exist "%PS1%" (
    echo [ERROR] kobra3_adapter.ps1 not found next to start.bat
    pause
    exit /b 30
)

if not exist "%MODEL1%" mkdir "%MODEL1%"
if not exist "%MODEL2%" mkdir "%MODEL2%"
if not exist "%MODEL1%\done" mkdir "%MODEL1%\done"
if not exist "%MODEL1%\error" mkdir "%MODEL1%\error"
if exist "%STAGE%" move /Y "%STAGE%" "%MODEL1%\error\recovered.gcode" >nul

echo ============================================================
echo  Kobra 3 / 3 v2 G-code watcher
echo  [RU] Кидай .gcode в папку Model1. Исправленные файлы
echo       появятся в Model2 с суффиксом _fixed, папка Model2
echo       откроется сама. Оригиналы уходят в Model1\done.
echo       Остановить: просто закрой это окно.
echo  [EN] Drop .gcode into Model1. Fixed files appear in Model2
echo       as name_fixed.gcode. Close this window to stop.
echo ============================================================
start "" "%MODEL1%"

:watch
set "FIXFLAG="
set "OKFLAG="
set "ERRFLAG="
for %%F in ("%MODEL1%\*.gcode") do call :process "%%~fF"
if defined ERRFLAG set "CODE=30"
if defined FIXFLAG if not defined ERRFLAG set "CODE=10"
if defined OKFLAG if not defined FIXFLAG if not defined ERRFLAG set "CODE=20"
if defined FIXFLAG goto :report
if defined OKFLAG goto :report
if defined ERRFLAG goto :report
goto :idle

:report
call :status
start "" "%MODEL2%"

:idle
timeout /t 3 >nul
goto :watch

:process
set "SRC=%~1"
set "BASE=%~n1"
rem Rename = lock check: if file is still being copied, move fails -> skip
move /Y "%SRC%" "%STAGE%" >nul 2>&1
if errorlevel 1 (
    echo [RU] ещё копируется, пропуск / [EN] still copying, skip: "%BASE%"
    goto :eof
)
echo.
echo Processing: %BASE%.gcode
copy /Y "%STAGE%" "%MODEL2%\%BASE%_fixed.gcode" >nul
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%PS1%" "%MODEL2%\%BASE%_fixed.gcode"
set "RC=%ERRORLEVEL%"
if "%RC%"=="30" (
    move /Y "%STAGE%" "%MODEL1%\error\%BASE%.gcode" >nul
    set "ERRFLAG=1"
    goto :eof
)
move /Y "%STAGE%" "%MODEL1%\done\%BASE%.gcode" >nul
if "%RC%"=="10" (set "FIXFLAG=1") else (set "OKFLAG=1")
goto :eof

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
goto :eof