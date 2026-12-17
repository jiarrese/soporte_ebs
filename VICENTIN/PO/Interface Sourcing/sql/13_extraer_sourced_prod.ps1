# =====================================================================
# 13_extraer_sourced_prod.ps1
# Baja OC y requisiciones de Sourced PRODUCCION (solo GET, solo lectura) para analizar
# qué viaja en cada campo. NO modifica nada en Sourced.
#
# Uso (PowerShell 5.1 o 7):
#   powershell -ExecutionPolicy Bypass -File ".\13_extraer_sourced_prod.ps1"
# Pide la API key (no se guarda en ningún lado).
# Salida en ..\salidas\ :
#   sourced_prod_purchase_orders.json   todas las OC (todas las páginas)
#   sourced_prod_requisitions.json      requisiciones (si el endpoint GET existe)
#   sourced_prod_resumen.txt            resumen de campos clave
# =====================================================================
$BaseUrl  = "https://api.gosourced.ai/api/v1"
$PageSize = 100
$MaxPages = 50          # tope de seguridad (5.000 registros)
$OutDir   = Join-Path (Split-Path -Parent (Split-Path -Parent $MyInvocation.MyCommand.Path)) "salidas"
New-Item -ItemType Directory -Force -Path $OutDir | Out-Null

[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
$sec    = Read-Host "API Key de Sourced PRODUCCION" -AsSecureString
$ApiKey = [Runtime.InteropServices.Marshal]::PtrToStringAuto([Runtime.InteropServices.Marshal]::SecureStringToBSTR($sec))
$Headers = @{ "X-API-Key" = $ApiKey; "Accept" = "application/json" }

function Get-AllPages([string]$path) {
    $all = @(); $page = 1
    do {
        $url = "$BaseUrl/$path" + "?page=$page&page_size=$PageSize"
        try {
            $r = Invoke-RestMethod -Uri $url -Headers $Headers -Method Get
        } catch {
            Write-Host "  $path página $page -> ERROR: $($_.Exception.Message)" -ForegroundColor Red
            return $null
        }
        $all += $r.data
        Write-Host ("  {0} página {1}: {2} registros (total {3})" -f $path, $page, @($r.data).Count, $r.total)
        $page++
        Start-Sleep -Milliseconds 1100      # límite de la API: 60 req/min
    } while ($r.has_more -and $page -le $MaxPages)
    return $all
}

Write-Host "`nBajando OC..." -ForegroundColor Cyan
$pos = Get-AllPages "purchase-orders"
if ($pos) {
    $pos | ConvertTo-Json -Depth 20 | Out-File (Join-Path $OutDir "sourced_prod_purchase_orders.json") -Encoding UTF8
}

Write-Host "`nBajando requisiciones..." -ForegroundColor Cyan
$reqs = Get-AllPages "requisitions"
if ($reqs) {
    $reqs | ConvertTo-Json -Depth 20 | Out-File (Join-Path $OutDir "sourced_prod_requisitions.json") -Encoding UTF8
}

# ---------- Resumen ----------
$res = @()
$res += "Extracción Sourced PROD: $(Get-Date -Format 'yyyy-MM-dd HH:mm')"
if ($pos) {
    $items = $pos | ForEach-Object { $po = $_; $_.items | ForEach-Object { $_ | Add-Member -NotePropertyName po_code -NotePropertyValue $po.code -PassThru -Force } }
    $res += "OC: $(@($pos).Count)   líneas: $(@($items).Count)"
    $res += "`nOC por estado:";              $res += ($pos | Group-Object status | Sort-Object Count -Descending | ForEach-Object { "  $($_.Name): $($_.Count)" })
    $res += "`nOC por moneda:";              $res += ($pos | Group-Object currency | ForEach-Object { "  $($_.Name): $($_.Count)" })
    $res += "`nOC por payment_terms_code:";  $res += ($pos | Group-Object payment_terms_code | Sort-Object Count -Descending | ForEach-Object { "  [$($_.Name)]: $($_.Count)" })
    $res += "`nOC sin requisition_external_id: $(@($pos | Where-Object { -not $_.requisition_external_id }).Count)"
    $res += "OC sin supplier_external_id:     $(@($pos | Where-Object { -not $_.supplier_external_id }).Count)"
    $res += "`nAdjudicadores (awarded_by_email):"; $res += ($pos | Group-Object awarded_by_email | Sort-Object Count -Descending | ForEach-Object { "  [$($_.Name)]: $($_.Count)" })
    $res += "`nLíneas sin external_line_id: $(@($items | Where-Object { -not $_.external_line_id }).Count)"
    $res += "Ejemplos de external_line_id:"; $res += ($items | Select-Object -First 15 | ForEach-Object { "  $($_.po_code): $($_.external_line_id)" })
    $res += "`nUnidades de medida:";         $res += ($items | Group-Object unit_of_measure | Sort-Object Count -Descending | ForEach-Object { "  [$($_.Name)]: $($_.Count)" })
}
$res | Out-File (Join-Path $OutDir "sourced_prod_resumen.txt") -Encoding UTF8
Write-Host "`nListo. Archivos en $OutDir" -ForegroundColor Green
$ApiKey = $null
