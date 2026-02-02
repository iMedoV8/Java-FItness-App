# SQL Server Connection Diagnostic Script
Write-Host "================================================" -ForegroundColor Cyan
Write-Host "SQL Server Connection Troubleshooter" -ForegroundColor Cyan
Write-Host "================================================" -ForegroundColor Cyan
Write-Host ""

# Check SQL Server Services
Write-Host "[1/4] Checking SQL Server Services..." -ForegroundColor Yellow
Write-Host ""

try {
    $mssqlserver = Get-Service -Name "MSSQLSERVER" -ErrorAction SilentlyContinue
    if ($mssqlserver) {
        if ($mssqlserver.Status -eq "Running") {
            Write-Host "  ✓ SQL Server (Default Instance) is RUNNING" -ForegroundColor Green
        } else {
            Write-Host "  ✗ SQL Server (Default Instance) is STOPPED" -ForegroundColor Red
            Write-Host "    Run: net start MSSQLSERVER" -ForegroundColor Yellow
        }
    }
} catch {
    Write-Host "  ℹ SQL Server (Default Instance) not found" -ForegroundColor Gray
}

try {
    $sqlexpress = Get-Service -Name "MSSQL`$SQLEXPRESS" -ErrorAction SilentlyContinue
    if ($sqlexpress) {
        if ($sqlexpress.Status -eq "Running") {
            Write-Host "  ✓ SQL Server (SQLEXPRESS) is RUNNING" -ForegroundColor Green
        } else {
            Write-Host "  ✗ SQL Server (SQLEXPRESS) is STOPPED" -ForegroundColor Red
            Write-Host "    Run: net start MSSQL`$SQLEXPRESS" -ForegroundColor Yellow
        }
    }
} catch {
    Write-Host "  ℹ SQL Server (SQLEXPRESS) not found" -ForegroundColor Gray
}

# Check SQL Browser
Write-Host ""
Write-Host "[2/4] Checking SQL Server Browser..." -ForegroundColor Yellow
try {
    $browser = Get-Service -Name "SQLBrowser" -ErrorAction SilentlyContinue
    if ($browser) {
        if ($browser.Status -eq "Running") {
            Write-Host "  ✓ SQL Server Browser is RUNNING" -ForegroundColor Green
        } else {
            Write-Host "  ⚠ SQL Server Browser is STOPPED" -ForegroundColor Yellow
            Write-Host "    (Optional: Run 'net start SQLBrowser')" -ForegroundColor Gray
        }
    }
} catch {
    Write-Host "  ℹ SQL Server Browser not found" -ForegroundColor Gray
}

# Check Port 1433
Write-Host ""
Write-Host "[3/4] Checking if port 1433 is listening..." -ForegroundColor Yellow
$port1433 = netstat -an | Select-String "1433" | Select-String "LISTENING"
if ($port1433) {
    Write-Host "  ✓ Port 1433 is LISTENING" -ForegroundColor Green
    Write-Host "    $port1433" -ForegroundColor Gray
} else {
    Write-Host "  ✗ Port 1433 is NOT listening" -ForegroundColor Red
    Write-Host "    SQL Server may not be running or TCP/IP is disabled" -ForegroundColor Yellow
}

# Show current connection string
Write-Host ""
Write-Host "[4/4] Current connection string:" -ForegroundColor Yellow
if (Test-Path "src\config\db.properties") {
    $url = Get-Content "src\config\db.properties" | Select-String "db.url"
    Write-Host "  $url" -ForegroundColor Cyan
} else {
    Write-Host "  ✗ db.properties not found" -ForegroundColor Red
}

Write-Host ""
Write-Host "================================================" -ForegroundColor Cyan
Write-Host "RECOMMENDATIONS" -ForegroundColor Cyan
Write-Host "================================================" -ForegroundColor Cyan
Write-Host ""

# Determine which service needs to start
$needsAction = $false
if ($mssqlserver -and $mssqlserver.Status -ne "Running") {
    Write-Host "→ Start SQL Server (Default):" -ForegroundColor Yellow
    Write-Host "  net start MSSQLSERVER" -ForegroundColor White
    $needsAction = $true
}
if ($sqlexpress -and $sqlexpress.Status -ne "Running") {
    Write-Host "→ Start SQL Server Express:" -ForegroundColor Yellow
    Write-Host "  net start MSSQL`$SQLEXPRESS" -ForegroundColor White
    $needsAction = $true
}

if (-not $port1433 -and -not $needsAction) {
    Write-Host "→ Enable TCP/IP Protocol:" -ForegroundColor Yellow
    Write-Host "  1. Open 'SQL Server Configuration Manager'" -ForegroundColor White
    Write-Host "  2. SQL Server Network Configuration → Protocols" -ForegroundColor White
    Write-Host "  3. Enable TCP/IP" -ForegroundColor White
    Write-Host "  4. Restart SQL Server service" -ForegroundColor White
}

if (-not $mssqlserver -and -not $sqlexpress) {
    Write-Host "→ SQL Server may not be installed!" -ForegroundColor Red
    Write-Host "  Download SQL Server Express from:" -ForegroundColor White
    Write-Host "  https://www.microsoft.com/en-us/sql-server/sql-server-downloads" -ForegroundColor Cyan
}

Write-Host ""
Write-Host "For detailed help, see SQL_SERVER_FIX.md" -ForegroundColor Gray
Write-Host ""
