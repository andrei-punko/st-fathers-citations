@echo off
setlocal
pushd "%~dp0"

call "%~dp0generate.bat"
if errorlevel 1 (
    popd
    exit /b 1
)

echo.
echo Working tree after generation:
git status --short
git diff --stat

set "CONFIRM="
set /p "CONFIRM=Commit and push generated HTML changes? [y/N]: "
if /I not "%CONFIRM%"=="y" (
    echo Cancelled. Generated files were left uncommitted for review.
    popd
    exit /b 0
)

git add -- index.html
for %%f in (src\*.txt) do (
    if /I not "%%~nxf"=="citations.txt" git add -- "%%~nf.html"
)

git diff --cached --quiet
if not errorlevel 1 (
    echo No staged HTML changes to commit.
    popd
    exit /b 0
)

git commit -m "Regenerate site content"
if errorlevel 1 goto :error

git fetch origin master
if errorlevel 1 goto :error

git rebase origin/master
if errorlevel 1 goto :error

git push origin master
if errorlevel 1 goto :error

popd
endlocal
exit /b 0

:error
echo Failed. Check git status before continuing.
popd
exit /b 1
