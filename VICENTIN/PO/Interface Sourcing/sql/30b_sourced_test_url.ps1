# =====================================================================
# 30b_sourced_test_url.ps1
# Busca la URL base de la API del ambiente de TEST de Sourced (solo GET a /health, sin API key).
# Uso: powershell -ExecutionPolicy Bypass -File ".\30b_sourced_test_url.ps1"
# Salida: ..\salidas\30b_sourced_test_url.txt
# =====================================================================
$OutDir = Join-Path (Split-Path -Parent (Split-Path -Parent $MyInvocation.MyCommand.Path)) "salidas"
$Log    = Join-Path $OutDir "30b_sourced_test_url.txt"
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
"Prueba de URL base Sourced TEST  $(Get-Date -Format 'yyyy-MM-dd HH:mm')" | Out-File $Log -Encoding UTF8
$cands = @(
  "https://api.gosourced.ai/api/v1",
  "https://test.gosourced.ai/api/v1",
  "https://test.gosourced.ai/api",
  "https://api-test.gosourced.ai/api/v1",
  "https://test-api.gosourced.ai/api/v1",
  "https://api.test.gosourced.ai/api/v1",
  "https://testapi.gosourced.ai/api/v1",
  "https://api.gosourced.ai/test/api/v1"
)
foreach ($b in $cands) {
  foreach ($p in @("/health", "/purchase-orders")) {
    $u = "$b$p"
    try {
      $r = Invoke-WebRequest -Uri $u -Method Get -UseBasicParsing -TimeoutSec 15
      $line = "{0,-55} {1}  {2}" -f $u, $r.StatusCode, ($r.Content.Substring(0, [Math]::Min(120, $r.Content.Length)) -replace "`r|`n", " ")
    } catch {
      $code = $null
      if ($_.Exception.Response) { $code = [int]$_.Exception.Response.StatusCode }
      $line = "{0,-55} {1}  {2}" -f $u, $code, $_.Exception.Message
    }
    Write-Host $line; $line | Out-File $Log -Append -Encoding UTF8
  }
}
Write-Host "`nListo: $Log" -ForegroundColor Green
