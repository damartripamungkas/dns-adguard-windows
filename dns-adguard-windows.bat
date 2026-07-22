@echo off
title AdGuard DNS Toggle
color 0A

net session >nul 2>&1
if %errorlevel%==0 goto OKADMIN
cls
echo.
echo   Run as Administrator!
echo   Right click file - Run as administrator
echo.
pause
exit /b

:OKADMIN

set DNS1=94.140.14.14
set DNS2=94.140.15.15
set IFNAME=Wi-Fi

for /f "tokens=1,2,3,*" %%a in ('netsh interface show interface 2^>nul ^| findstr /i "Connected"') do set IFNAME=%%d

:MENU
cls
echo.
echo   ================================================
echo              DNS AdGuard Windows
echo   ================================================
echo.
echo    Repository: github.com/damartripamungkas/dns-adguard-windows
echo    Interface : %IFNAME%
echo    DNS       : %DNS1%  /  %DNS2%
echo.
echo   -----------------------------------------------
echo    [1] ENABLE   Activate AdGuard DNS
echo    [2] DISABLE  Revert to auto DNS
echo    [3] STATUS   Show current DNS
echo    [4] FLUSH    Clear DNS cache
echo    [0] EXIT
echo   -----------------------------------------------
echo.
set CH=
set /p CH=   Select [0-4]:
if "%CH%"=="1" goto ENABLE
if "%CH%"=="2" goto DISABLE
if "%CH%"=="3" goto STATUS
if "%CH%"=="4" goto FLUSH
if "%CH%"=="0" goto QUIT
goto MENU

:ENABLE
cls
echo.
echo   Enabling AdGuard DNS...
echo.
echo   [1] Primary DNS: %DNS1%
netsh interface ip set dns name="%IFNAME%" static %DNS1% primary >nul 2>&1
echo       Done
echo.
echo   [2] Secondary DNS: %DNS2%
netsh interface ip add dns name="%IFNAME%" %DNS2% index=2 >nul 2>&1
echo       Done
echo.
echo   [3] Flushing cache
ipconfig /flushdns >nul 2>&1
echo       Done
echo.
echo   ================================================
echo    AdGuard DNS ACTIVE
echo   ================================================
echo.
pause
goto MENU

:DISABLE
cls
echo.
echo   Disabling AdGuard DNS...
echo.
echo   [1] Reverting to DHCP
netsh interface ip set dns name="%IFNAME%" dhcp >nul 2>&1
echo       Done
echo.
echo   [2] Flushing cache
ipconfig /flushdns >nul 2>&1
echo       Done
echo.
echo   ================================================
echo    DNS reverted to AUTO
echo   ================================================
echo.
pause
goto MENU

:STATUS
cls
echo.
echo   DNS Configuration
echo   -----------------------------------------------
ipconfig /all
echo   -----------------------------------------------
echo.
pause
goto MENU

:FLUSH
cls
echo.
echo   Flushing DNS cache...
ipconfig /flushdns
echo.
pause
goto MENU

:QUIT
exit
