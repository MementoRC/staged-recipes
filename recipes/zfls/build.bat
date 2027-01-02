@echo on
setlocal

:: Zig cross-compiles: build for the package's platform, not the build
:: machine's
if "%target_platform%"=="win-arm64" (
    set "TARGET=aarch64-windows"
) else (
    set "TARGET=x86_64-windows"
)

set "ZIG_GLOBAL_CACHE_DIR=%SRC_DIR%\.zig-global-cache"
set "ZIG_LOCAL_CACHE_DIR=%SRC_DIR%\.zig-cache"
:: zig is a batch file wrapper here: without call, this script would end with it
call zig build bin -Dtarget=%TARGET% -Doptimize=safe --prefix "%LIBRARY_PREFIX%"
if errorlevel 1 exit 1

:: install the ifx kit (what ifx needs to link without Visual Studio) to
:: %LIBRARY_PREFIX%\lib\ifx, where zfls setup-ifx looks for it; the kit is
:: x86_64-only
if "%target_platform%"=="win-64" (
    call zig build ifx-kit -Dtarget=%TARGET% -Doptimize=safe --prefix "%LIBRARY_PREFIX%"
    if errorlevel 1 exit 1
)

:: Installed next to the binary, it makes zfls report a release candidate
:: version; a released zfls reports the plain one
del "%LIBRARY_BIN%\zfls.prerelease"
if errorlevel 1 exit 1

:: zig installs the debug info of zfls.exe next to it; it is far larger than
:: the executable and is not needed to run zfls
del "%LIBRARY_BIN%\zfls.pdb"
if errorlevel 1 exit 1
