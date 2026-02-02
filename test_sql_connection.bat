@echo off
echo ================================================
echo SQL Server Connection Troubleshooter
echo ================================================
echo.

echo [1/5] Checking if SQL Server service is running...
sc query MSSQLSERVER | find "RUNNING" >nul
if %errorlevel% equ 0 (
    echo    ✓ SQL Server (Default Instance) is RUNNING
    goto :check_browser
) else (
    echo    ✗ SQL Server (Default Instance) is NOT running
)

sc query "MSSQL$SQLEXPRESS" | find "RUNNING" >nul
if %errorlevel% equ 0 (
    echo    ✓ SQL Server (SQLEXPRESS Instance) is RUNNING
) else (
    echo    ✗ SQL Server (SQLEXPRESS Instance) is NOT running
    echo.
    echo    SOLUTION: Start SQL Server service
    echo    1. Press Win+R, type 'services.msc', press Enter
    echo    2. Find "SQL Server (SQLEXPRESS)" or "SQL Server (MSSQLSERVER)"
    echo    3. Right-click and select "Start"
    echo.
)

:check_browser
echo.
echo [2/5] Checking SQL Server Browser service...
sc query SQLBrowser | find "RUNNING" >nul
if %errorlevel% equ 0 (
    echo    ✓ SQL Server Browser is RUNNING
) else (
    echo    ⚠ SQL Server Browser is NOT running (optional if using port 1433)
)

echo.
echo [3/5] Checking if port 1433 is listening...
netstat -an | find "1433" | find "LISTENING" >nul
if %errorlevel% equ 0 (
    echo    ✓ Port 1433 is LISTENING
) else (
    echo    ✗ Port 1433 is NOT listening
    echo.
    echo    SOLUTION: Enable TCP/IP in SQL Server Configuration Manager
    echo    1. Open "SQL Server Configuration Manager"
    echo    2. Expand "SQL Server Network Configuration"
    echo    3. Click "Protocols for SQLEXPRESS" (or MSSQLSERVER)
    echo    4. Right-click "TCP/IP" and select "Enable"
    echo    5. Restart SQL Server service
    echo.
)

echo.
echo [4/5] Current connection string in db.properties:
type "src\config\db.properties" | find "db.url"
echo.

echo.
echo [5/5] Available SQL Server instances on this machine:
reg query "HKLM\SOFTWARE\Microsoft\Microsoft SQL Server\Instance Names\SQL" 2>nul
if %errorlevel% neq 0 (
    echo    ⚠ No SQL Server instances found in registry
) else (
    echo    ✓ Found SQL Server instances
)

echo.
echo ================================================
echo Troubleshooting Summary
echo ================================================
echo.
echo RECOMMENDED ACTIONS:
echo.
echo Option 1 (EASIEST - Already configured in db.properties):
echo   - Use: localhost:1433 (connects to default instance on port 1433)
echo   - Updated db.properties uses this approach
echo   - Just ensure SQL Server is running and TCP/IP is enabled
echo.
echo Option 2 (If you have SQLEXPRESS instance):
echo   - Start SQL Server Browser service
echo   - Use: localhost\SQLEXPRESS in db.properties
echo.
echo Option 3 (Find SQLEXPRESS port and use it directly):
echo   - Open SQL Server Configuration Manager
echo   - Go to: SQL Server Network Configuration ^> Protocols for SQLEXPRESS ^> TCP/IP
echo   - Check "IPAll" section for the port number (often dynamic)
echo   - Use: localhost:PORT_NUMBER in db.properties
echo.
echo ================================================
echo.
pause
