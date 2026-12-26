@echo off
setlocal
pushd "%~dp0"

set "JAR=github-pages-content-generator\target\github-pages-content-generator.jar"
if not exist "%JAR%" (
    echo ERROR: JAR not found: %JAR%
    echo Build it first in github-pages-content-generator with: mvnw.cmd package
    popd
    exit /b 1
)

for %%f in (src\*.txt) do (
    if /I not "%%~nxf"=="citations.txt" (
        java -jar "%JAR%" "%%f" templates\template.html "%%~nf.html"
        if errorlevel 1 goto :error
    )
)

java -jar "%JAR%" src\citations.txt templates\template-index.html index.html
if errorlevel 1 goto :error

popd
endlocal
exit /b 0

:error
popd
exit /b 1
