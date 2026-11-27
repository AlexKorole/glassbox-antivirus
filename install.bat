@echo off
chcp 65001 >nul
setlocal
cd /d "%~dp0"
set PYTHONUTF8=1
set PY=python
where py >nul 2>&1 && set PY=py -3

%PY% -c "import struct, sys; sys.exit(0 if struct.calcsize('P') == 8 else 1)" >nul 2>&1
if errorlevel 1 goto nopython

echo Устанавливаю Glassbox Antivirus Scanner из этой папки...
%PY% -m pip install .
if errorlevel 1 goto failed
rem pip при сборке оставляет в папке проекта служебные build и *.egg-info: убираем их.
if exist build rmdir /s /q build
for /d %%D in (*.egg-info) do rmdir /s /q "%%D"

echo.
%PY% -m glassbox_antivirus config
echo.
echo Установка завершена. Дальше:
echo   glassbox config --vt-key        сохранить ключ VirusTotal, необязательно
echo   glassbox config --abusech-key   сохранить ключ abuse.ch, необязательно
echo   glassbox update                 скачать базы
echo   glassbox scan --elevate         проверить компьютер
echo.
echo Если команда glassbox не находится, пишите вместо неё: py -m glassbox_antivirus
goto end

:nopython
echo Не найден 64-битный Python 3.10 или новее.
echo Установите его с https://www.python.org/downloads/ и отметьте пункт "Add python.exe to PATH".
goto end

:failed
echo.
echo Установка не удалась. Текст ошибки выше.

:end
echo.
pause
