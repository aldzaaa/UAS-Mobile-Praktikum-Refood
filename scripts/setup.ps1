param(
    [switch] $Demo,
    [string] $ComposerPhar
)

$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
Get-Command php -ErrorAction Stop | Out-Null

function Assert-CommandSucceeded {
    param([string] $Step)

    if ($LASTEXITCODE -ne 0) {
        throw "$Step gagal (kode $LASTEXITCODE)."
    }
}

if ($ComposerPhar) {
    $ComposerPhar = (Resolve-Path -LiteralPath $ComposerPhar).Path
} else {
    Get-Command composer -ErrorAction Stop | Out-Null
}

Push-Location (Join-Path $root 'backend')
try {
    if ($ComposerPhar) {
        $phpOptions = @()
        if ((php -m) -notcontains 'zip') {
            $phpOptions = @('-d', 'extension=zip')
        }
        php @phpOptions $ComposerPhar install --no-interaction --prefer-dist
    } else {
        composer install --no-interaction --prefer-dist
    }
    Assert-CommandSucceeded 'Instalasi Composer'

    if (-not (Test-Path -LiteralPath '.env')) {
        Copy-Item -LiteralPath '.env.example' -Destination '.env'
    }
    $envFile = Get-Content -Raw -LiteralPath '.env'
    if ($envFile -match '(?m)^APP_KEY=[ \t]*\r?$') {
        php artisan key:generate --no-interaction
        Assert-CommandSucceeded 'Pembuatan APP_KEY'
    }

    $database = 'database/database.sqlite'
    if ($envFile -match '(?m)^DB_CONNECTION=sqlite[ \t]*\r?$' -and
        $envFile -notmatch '(?m)^DB_(DATABASE|URL)=[^\r\n]+' -and
        -not $env:DB_DATABASE -and -not $env:DB_URL -and
        -not (Test-Path -LiteralPath $database)) {
        New-Item -ItemType File -Path $database | Out-Null
    }

    php artisan migrate --no-interaction
    Assert-CommandSucceeded 'Migrasi database'
    if ($Demo) {
        php artisan db:seed --class=DemoDataSeeder --no-interaction
    } else {
        php artisan db:seed --no-interaction
    }
    Assert-CommandSucceeded 'Pengisian data awal'
} finally {
    Pop-Location
}
