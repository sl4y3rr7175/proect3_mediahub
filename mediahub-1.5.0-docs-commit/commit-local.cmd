@echo off
chcp 65001 >nul
cd /d "%~dp0"
where git >nul 2>nul || (echo Git не найден. Сначала запустите setup-git.cmd & pause & exit /b 1)
if not exist ".git" (echo Нет репозитория. Сначала запустите setup-git.cmd & pause & exit /b 1)
rem 1. release.yml должен лежать в .github\workflows (на него ссылается README и тест)
if not exist ".github\workflows" mkdir ".github\workflows"
if exist "tools\release.yml.src" (
  copy /y "tools\release.yml.src" ".github\workflows\release.yml" >nul
  del "tools\release.yml.src"
)
rem 2. Тесты перед коммитом
".venv\Scripts\python.exe" -m pytest -q > logs\tests-before-commit.txt 2>&1
if errorlevel 1 (
  echo Тесты не прошли, коммит не создан. См. logs\tests-before-commit.txt
  pause & exit /b 1
)
rem 3. Коммит (без отправки на GitHub)
git add -A
git commit -F COMMIT_MSG.txt
if errorlevel 1 (echo Коммит не создан. Возможно, нечего коммитить. & pause & exit /b 1)
del COMMIT_MSG.txt >nul 2>nul
echo.
git --no-pager log --stat -1
echo.
echo Коммит создан локально. Чтобы отправить его на GitHub, запустите push-github.cmd.
pause
