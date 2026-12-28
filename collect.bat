@echo off
setlocal
rem Collects the information a support engineer asks for first.
rem Read-only: the only change is the report folder on the Desktop.

for /f %%i in ('powershell -NoProfile -Command "Get-Date -Format yyyyMMdd-HHmmss"') do set "STAMP=%%i"
set "OUT=%USERPROFILE%\Desktop\support-%COMPUTERNAME%-%STAMP%"
mkdir "%OUT%" || (echo Cannot create "%OUT%" & exit /b 1)

echo [1/6] System
systeminfo > "%OUT%\system.txt" 2>&1

echo [2/6] Network
ipconfig /all > "%OUT%\network.txt" 2>&1
route print >> "%OUT%\network.txt" 2>&1
arp -a >> "%OUT%\network.txt" 2>&1

echo [3/6] Connectivity
for /f "usebackq delims=" %%g in (`powershell -NoProfile -Command "(Get-NetRoute -DestinationPrefix 0.0.0.0/0 -ErrorAction SilentlyContinue | Sort-Object RouteMetric | Select-Object -First 1).NextHop"`) do (
    echo Gateway: %%g
    ping -n 4 %%g
) >> "%OUT%\connectivity.txt" 2>&1
nslookup example.com >> "%OUT%\connectivity.txt" 2>&1

echo [4/6] Disks
powershell -NoProfile -Command "Get-Volume | Format-Table -AutoSize; Get-PhysicalDisk | Format-Table FriendlyName, MediaType, HealthStatus, Size -AutoSize" > "%OUT%\disks.txt" 2>&1

echo [5/6] Services and drivers
powershell -NoProfile -Command "Get-CimInstance Win32_Service | Where-Object { $_.StartMode -eq 'Auto' -and $_.State -ne 'Running' } | Format-Table Name, DisplayName, State -AutoSize" > "%OUT%\services-stopped.txt" 2>&1
driverquery /v /fo csv > "%OUT%\drivers.csv" 2>&1

echo [6/6] Errors of the last 7 days
powershell -NoProfile -Command "Get-WinEvent -FilterHashtable @{LogName='System'; Level=1,2; StartTime=(Get-Date).AddDays(-7)} -MaxEvents 200 -ErrorAction SilentlyContinue | Format-List TimeCreated, ProviderName, Id, Message" > "%OUT%\errors.txt" 2>&1

echo.
echo Done: %OUT%
echo Read the files before you send them: they contain the PC name, user name and IP addresses.
endlocal
