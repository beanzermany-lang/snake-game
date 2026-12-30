@echo off
rem Commit everything and push to GitHub with the GitHub CLI.
rem Usage: push.bat [repo-name] [private^|public]   (default: snake-game private)
setlocal
cd /d "%~dp0"

set "REPO=%~1"
if "%REPO%"=="" set "REPO=snake-game"
set "VISIBILITY=%~2"
if "%VISIBILITY%"=="" set "VISIBILITY=private"

where git >nul 2>&1
if errorlevel 1 echo Git is not installed: https://git-scm.com & goto fail
where gh >nul 2>&1
if errorlevel 1 echo GitHub CLI is not installed: https://cli.github.com & goto fail
gh auth status >nul 2>&1
if errorlevel 1 echo You are not signed in. Run: gh auth login & goto fail

if exist ".git" goto commit
git init -b main
if errorlevel 1 goto fail

:commit
git add -A
if errorlevel 1 goto fail
git diff --cached --quiet
if not errorlevel 1 goto remote
git commit -m "Update %date% %time%"
if errorlevel 1 goto fail

:remote
git remote get-url origin >nul 2>&1
if not errorlevel 1 goto push

rem No remote yet: use the repository if it already exists, else create it.
gh repo view "%REPO%" >nul 2>&1
if errorlevel 1 goto create
for /f "delims=" %%u in ('gh repo view "%REPO%" --json url --jq .url') do git remote add origin "%%u.git"
if errorlevel 1 goto fail
goto push

:create
echo Creating %VISIBILITY% repository "%REPO%" ...
gh repo create "%REPO%" --%VISIBILITY% --source . --remote origin
if errorlevel 1 goto fail

:push
rem Let gh supply the HTTPS credentials for this command only.
git -c credential.helper= -c "credential.helper=!gh auth git-credential" push -u origin HEAD
if errorlevel 1 goto fail
echo.
echo Pushed to:
git remote get-url origin
pause
exit /b 0

:fail
echo.
echo Push failed. Nothing was force-pushed.
pause
exit /b 1
