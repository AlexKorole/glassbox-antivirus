@echo off
chcp 65001 >nul
setlocal
cd /d "%~dp0"
set PYTHONUTF8=1
set PY=python
where py >nul 2>&1 && set PY=py -3

rem Узнаём, где лежат данные, пока пакет ещё установлен.
set "DATA="
set "DEFDATA="
for /f "usebackq delims=" %%D in (`%PY% -c "from glassbox_antivirus import common; print(common.DATA_DIR)" 2^>nul`) do set "DATA=%%D"
for /f "usebackq delims=" %%D in (`%PY% -c "from glassbox_antivirus import common; print(common.default_data_dir())" 2^>nul`) do set "DEFDATA=%%D"

echo Удаляю пакет glassbox-antivirus...
%PY% -m pip uninstall -y glassbox-antivirus
rem pip при сборке оставляет в папке проекта служебные build и *.egg-info: убираем их.
if exist build rmdir /s /q build
for /d %%D in (*.egg-info) do rmdir /s /q "%%D"
echo.

if not defined DATA goto done
if not exist "%DATA%" goto done

echo Папка данных: %DATA%
echo В ней лежат ключи, скачанные базы, отчёты и карантин.
echo Файлы из карантина после удаления восстановить будет нельзя.
choice /c YN /n /m "Удалить папку данных тоже? Y - да, N - нет: "
if errorlevel 2 goto keep

rem Удаляем только то, что создаёт сам сканер: если папкой данных выбрана,
rem например, D:\, остальные файлы на диске не пострадают.
call :wipe "%DATA%"
if defined DEFDATA if /i not "%DEFDATA%"=="%DATA%" call :wipe "%DEFDATA%"
echo Данные сканера удалены.
goto done

:keep
echo Папка данных оставлена: %DATA%
goto done

:wipe
if not exist "%~1" exit /b 0
for %%F in (config.json config.json.tmp home.txt) do if exist "%~1\%%F" del /q "%~1\%%F"
for %%F in (db reports quarantine local_rules) do if exist "%~1\%%F" rmdir /s /q "%~1\%%F"
rmdir "%~1" 2>nul
exit /b 0

:done
echo.
echo Готово.
pause
