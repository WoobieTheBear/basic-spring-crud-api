# Starts PostgreSQL in the WSL distro "postgres-host" and then the application.
# Use run.cmd to start it, so the execution policy does not get in the way.
#   .\run.cmd           start everything
#   .\run.cmd -Reset    create the database again first (deletes its data)
#   .\run.cmd -DbOnly   only run the database, until you press Enter
#   .\run.cmd -Test     run the tests instead of the application
param([switch]$Reset, [switch]$DbOnly, [switch]$Test)

$ErrorActionPreference = 'Stop'
$env:WSL_UTF8 = '1'
$distro = 'postgres-host'
$envFile = Join-Path $PSScriptRoot '.env'

function New-Password {
    $bytes = New-Object byte[] 16
    $rng = [System.Security.Cryptography.RandomNumberGenerator]::Create()
    $rng.GetBytes($bytes)
    $rng.Dispose()
    return -join ($bytes | ForEach-Object { $_.ToString('x2') })
}

if (-not (Test-Path $envFile)) {
    # a new .env needs a database that knows the new passwords
    $Reset = $true
    [System.IO.File]::WriteAllText($envFile, "DB_PASSWORD=$(New-Password)`nDEMO_PASSWORD=$(New-Password)`n")
    Write-Host 'Created .env with random passwords. DEMO_PASSWORD is the login for john, mary and susan.'
}

if ((wsl.exe --list --quiet) -notcontains $distro) {
    wsl.exe --install Debian --name $distro --no-launch
    if ($LASTEXITCODE -ne 0) { throw "Could not install the WSL distro $distro" }
}

# the Maven wrapper needs JAVA_HOME, so ask the installed java for it
if (-not $env:JAVA_HOME) {
    $javaHome = cmd.exe /c 'java -XshowSettings:properties -version 2>&1' | Select-String 'java\.home = (.+)'
    if (-not $javaHome) { throw 'No Java found, please install a JDK (17 or newer)' }
    $env:JAVA_HOME = $javaHome.Matches[0].Groups[1].Value.Trim()
}

# WSL stops a distro without open processes, so keep one open while this script runs
$keepAlive = Start-Process wsl.exe -ArgumentList '-d', $distro, '-u', 'root', '--', 'sleep', 'infinity' -WindowStyle Hidden -PassThru
try {
    $setup = @('-d', $distro, '-u', 'root', '--cd', $PSScriptRoot, '--', 'bash', './run.sh')
    if ($Reset) { $setup += '--reset' }
    wsl.exe @setup
    if ($LASTEXITCODE -ne 0) { throw 'The database setup failed' }

    if ($DbOnly) {
        Read-Host 'PostgreSQL is running on localhost:5432, press Enter to stop' | Out-Null
        return
    }

    Push-Location (Join-Path $PSScriptRoot 'gravel')
    try {
        if ($Test) {
            .\mvnw.cmd test
        } else {
            Write-Host 'Starting http://localhost:8837/black/ (stop with Ctrl+C)'
            .\mvnw.cmd spring-boot:run
        }
        $exitCode = $LASTEXITCODE
    } finally {
        Pop-Location
    }
} finally {
    Stop-Process -Id $keepAlive.Id -ErrorAction SilentlyContinue
}
exit $exitCode
