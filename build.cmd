@echo off
setlocal EnableExtensions

set "ROOT=%~dp0"
pushd "%ROOT%" || exit /b 1
set "OUT=build\out"
set "VSDEVCMD=C:\Program Files (x86)\Microsoft Visual Studio\2022\BuildTools\Common7\Tools\VsDevCmd.bat"

if not exist "%VSDEVCMD%" (
    echo Visual Studio Build Tools 2022 was not found.
    popd
    exit /b 1
)

call "%VSDEVCMD%" -arch=x64 -host_arch=x64 >nul
if errorlevel 1 (popd & exit /b 1)

if not exist "%OUT%" mkdir "%OUT%"

set "COMMON=/nologo /std:c++17 /Zc:__cplusplus /EHsc /MD /O2 /DNDEBUG /DUNICODE /D_UNICODE /utf-8 /W4 /Fo:"%OUT%\\""
set "INCLUDES=/I"src" /I"third_party\TrafficMonitor\include" /I"third_party\nlohmann-json\single_include""

cl %COMMON% %INCLUDES% /LD ^
    "src\CcSwitchSource.cpp" ^
    "src\QuotaClient.cpp" ^
    "src\QuotaItem.cpp" ^
    "src\QuotaParser.cpp" ^
    "src\QuotaPlugin.cpp" ^
    "src\QuotaService.cpp" ^
    "src\QuotaSnapshot.cpp" ^
    "src\SelectorDialog.cpp" ^
    "src\Utf8.cpp" ^
    /Fe:"%OUT%\KimiQuotaPlugin.dll" ^
    /link /NOLOGO winhttp.lib winsqlite3.lib user32.lib gdi32.lib shell32.lib
if errorlevel 1 (popd & exit /b 1)

cl %COMMON% %INCLUDES% ^
    "tests\quota_parser_tests.cpp" ^
    "src\QuotaParser.cpp" ^
    "src\QuotaSnapshot.cpp" ^
    "src\Utf8.cpp" ^
    /Fe:"%OUT%\quota_parser_tests.exe" ^
    /link /NOLOGO user32.lib
if errorlevel 1 (popd & exit /b 1)

cl %COMMON% %INCLUDES% ^
    "tools\live_quota_check.cpp" ^
    "src\CcSwitchSource.cpp" ^
    "src\QuotaClient.cpp" ^
    "src\QuotaParser.cpp" ^
    "src\QuotaSnapshot.cpp" ^
    "src\Utf8.cpp" ^
    /Fe:"%OUT%\live_quota_check.exe" ^
    /link /NOLOGO winhttp.lib winsqlite3.lib user32.lib gdi32.lib
if errorlevel 1 (popd & exit /b 1)

"%OUT%\quota_parser_tests.exe"
if errorlevel 1 (popd & exit /b 1)

popd
echo Built %OUT%\KimiQuotaPlugin.dll
