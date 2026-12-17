# =====================================================================
# 30_sourced_test_bajar_oc.ps1
# Prueba punta a punta (paso 1): baja las OC del AMBIENTE DE TEST de Sourced (solo GET).
# Hace lo mismo que el conector: GET /purchase-orders paginado.
#
# Uso (PowerShell 5.1 o 7), desde la carpeta sql:
#   powershell -ExecutionPolicy Bypass -File ".\30_sourced_test_bajar_oc.ps1"
# Pide la API key de TEST (no se guarda en ningún lado).
# Salida en ..\salidas\ :
#   sourced_test_po_pagina_N.json   respuesta tal cual de cada página
#   30_sourced_test_bajar_oc.txt    resumen
# =====================================================================
$BaseUrl  = "https://api-dev.gosourced.ai/api/v1"   # ambiente de test (desarrollo) de Sourced
$PageSize = 100
$MaxPages = 10
$OutDir   = Join-Path (Split-Path -Parent (Split-Path -Parent $MyInvocation.MyCommand.Path)) "salidas"
New-Item -ItemType Directory -Force -Path $OutDir | Out-Null
$Log = Join-Path $OutDir "30_sourced_test_bajar_oc.txt"
"Sourced TEST - bajada de OC  $(Get-Date -Format 'yyyy-MM-dd HH:mm')  base=$BaseUrl" | Out-File $Log -Encoding UTF8

[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
$sec    = Read-Host "API Key de Sourced TEST" -AsSecureString
$ApiKey = [Runtime.InteropServices.Marshal]::PtrToStringAuto([Runtime.InteropServices.Marshal]::SecureStringToBSTR($sec))

function Get-Raw([string]$url) {
    $wc = New-Object System.Net.WebClient
    $wc.Encoding = [System.Text.Encoding]::UTF8
    $wc.Headers.Add("X-API-Key", $ApiKey)
    $wc.Headers.Add("Accept", "application/json")
    return $wc.DownloadString($url)
}

# Borra páginas de una corrida anterior
Get-ChildItem $OutDir -Filter "sourced_test_po_pagina_*.json" -ErrorAction SilentlyContinue | Remove-Item -Force

$page = 1; $total = 0
do {
    $url = "$BaseUrl/purchase-orders?page=$page&page_size=$PageSize"
    try {
        $raw = Get-Raw $url
    } catch {
        $m = "Página $page -> ERROR: $($_.Exception.Message)"
        Write-Host $m -ForegroundColor Red; $m | Out-File $Log -Append -Encoding UTF8
        break
    }
    $file = Join-Path $OutDir ("sourced_test_po_pagina_{0}.json" -f $page)
    [System.IO.File]::WriteAllText($file, $raw, (New-Object System.Text.UTF8Encoding $false))
    $r = $raw | ConvertFrom-Json
    $n = @($r.data).Count; $total += $n
    $m = "Página $page : $n OC (total informado $($r.total))"
    Write-Host $m; $m | Out-File $Log -Append -Encoding UTF8
    foreach ($po in $r.data) {
        ("  id={0} code={1} status={2} external_id={3} moneda={4} terms={5} lineas={6} sc={7}" -f `
          $po.id, $po.code, $po.status, $po.external_id, $po.currency, $po.payment_terms_code, `
          @($po.items).Count, (($po.items | ForEach-Object { $_.external_line_id }) -join ',')) |
          Out-File $Log -Append -Encoding UTF8
    }
    $page++
    Start-Sleep -Milliseconds 1100
} while ($r.has_more -and $page -le $MaxPages)

"Total OC bajadas: $total" | Out-File $Log -Append -Encoding UTF8
Write-Host "`nListo: $total OC. Archivos en $OutDir" -ForegroundColor Green
$ApiKey = $null
