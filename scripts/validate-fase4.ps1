# Fase 4 – Validación del stack (Docker Compose en la raíz del repo).
# Requisitos: Docker en PATH, stack arriba (`docker compose up -d`) y archivo .env en la raíz.
# Uso (desde cualquier sitio):
#   pwsh -File scripts/validate-fase4.ps1
# Puertos por defecto: backend 3000, frontend 8080 (como en .env.example).

param(
    [int] $BackendPort = 3000,
    [int] $FrontendPort = 8080
)

$ErrorActionPreference = "Continue"
$RepoRoot = Split-Path -Parent $PSScriptRoot
Set-Location $RepoRoot

if (-not (Test-Path -LiteralPath (Join-Path $RepoRoot ".env"))) {
    Write-Warning "No existe .env en la raíz. Copia .env.example a .env antes de levantar el stack."
}

function Test-Http {
    param([string] $Label, [string] $Url)
    Write-Host "`n$Label" -ForegroundColor Cyan
    Write-Host "  GET $Url"
    try {
        $r = Invoke-WebRequest -Uri $Url -UseBasicParsing -TimeoutSec 15
        Write-Host "  -> $($r.StatusCode) ($($r.Content.Length) bytes)" -ForegroundColor Green
        if ($r.Content.Length -lt 2000) { Write-Host "  $($r.Content)" }
    }
    catch {
        Write-Host "  -> ERROR: $($_.Exception.Message)" -ForegroundColor Red
    }
}

Write-Host "=== 1. Contenedores activos ===" -ForegroundColor Cyan
docker compose ps 2>&1 | Write-Host

Write-Host "`n=== 2. Base de datos (conexión Postgres) ===" -ForegroundColor Cyan
docker compose exec -T db sh -c 'psql -U "$POSTGRES_USER" -d "$POSTGRES_DB" -c "SELECT current_database() AS db, current_user AS role;"' 2>&1 | Write-Host

Test-Http "=== 3. API backend (directo)" "http://127.0.0.1:$BackendPort/api/products?limit=2"
Test-Http "=== 4. Comunicación frontend -> backend (proxy /api)" "http://127.0.0.1:$FrontendPort/api/products?limit=2"

Write-Host "`n=== 5. Seed (GET /api/seed) ===" -ForegroundColor Cyan
Write-Host "  Ejecutando contra backend directo (puerto $BackendPort)..."
try {
    $seed = Invoke-WebRequest -Uri "http://127.0.0.1:$BackendPort/api/seed" -UseBasicParsing -TimeoutSec 120
    Write-Host "  -> $($seed.StatusCode) $($seed.Content)" -ForegroundColor Green
}
catch {
    Write-Host "  -> ERROR: $($_.Exception.Message)" -ForegroundColor Red
}

Write-Host "`n=== 6. Comprobación tras seed ===" -ForegroundColor Cyan
docker compose exec -T db sh -c 'psql -U "$POSTGRES_USER" -d "$POSTGRES_DB" -c "SELECT COUNT(*)::int AS products FROM products; SELECT COUNT(*)::int AS users FROM users;"' 2>&1 | Write-Host
Test-Http "API (muestra)" "http://127.0.0.1:$BackendPort/api/products?limit=1"

Write-Host "`nListo. En el navegador: http://localhost:$FrontendPort  |  Swagger/API: http://localhost:$BackendPort/api" -ForegroundColor Yellow
