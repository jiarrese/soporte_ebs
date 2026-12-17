# =====================================================================
# 40_conector_bajar_y_generar.ps1   --  CONECTOR MANUAL (paso 1 de 3)
# Hace la parte de ida del conector sin depender de nadie:
#   1. Baja las OC de Sourced (GET /purchase-orders, paginado)
#   2. Genera ..\sql\41_conector_cargar_oc.sql, que manda cada OC a recibir_oc en Oracle
#
# Uso (Windows PowerShell 5.1, desde la carpeta sql):
#   powershell -ExecutionPolicy Bypass -File .\40_conector_bajar_y_generar.ps1 -Codigos PO-25E08465
#   powershell -ExecutionPolicy Bypass -File .\40_conector_bajar_y_generar.ps1 -Codigos "PO-25E08465,PO-705456C5"
#   powershell -ExecutionPolicy Bypass -File .\40_conector_bajar_y_generar.ps1 -Todas
#   Agregar -Ambiente prod para producción (por defecto: test).
# Pide la API key del ambiente (no se guarda en ningún lado).
#
# Después: correr 41_conector_cargar_oc.sql en Toad (APPS, F5). El concurrente programado
# procesa las OC (o lanzarlo a mano). Luego seguir con 42 y 43 (vuelta a Sourced).
# Salida: ..\salidas\40_conector_bajar.txt (resumen) y ..\sql\41_conector_cargar_oc.sql
# =====================================================================
param(
    [ValidateSet("test", "prod")] [string]$Ambiente = "test",
    [string]$Codigos = "",
    [switch]$Todas,
    [switch]$IncluirNoDraft
)
if (-not $Todas -and -not $Codigos) {
    Write-Host "Indicá -Codigos PO-xxxx[,PO-yyyy] o -Todas" -ForegroundColor Red; exit 1
}
$BaseUrl   = if ($Ambiente -eq "prod") { "https://api.gosourced.ai/api/v1" } else { "https://api-dev.gosourced.ai/api/v1" }
$Instancia = if ($Ambiente -eq "prod") { "PAAA1I" } else { "TAAA1I" }
$SqlDir    = Split-Path -Parent $MyInvocation.MyCommand.Path
$OutDir    = Join-Path (Split-Path -Parent $SqlDir) "salidas"
$Log       = Join-Path $OutDir "40_conector_bajar.txt"
$SqlFile   = Join-Path $SqlDir "41_conector_cargar_oc.sql"
$lista     = @($Codigos -split "," | ForEach-Object { $_.Trim().ToUpper() } | Where-Object { $_ })

[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
Add-Type -AssemblyName System.Net.Http
$sec    = Read-Host "API Key de Sourced ($Ambiente)" -AsSecureString
$ApiKey = [Runtime.InteropServices.Marshal]::PtrToStringAuto([Runtime.InteropServices.Marshal]::SecureStringToBSTR($sec))
$http   = New-Object System.Net.Http.HttpClient
$http.DefaultRequestHeaders.Add("X-API-Key", $ApiKey)
$http.DefaultRequestHeaders.Add("Accept", "application/json")

"Conector manual - bajada  $(Get-Date -Format 'yyyy-MM-dd HH:mm')  ambiente=$Ambiente  base=$BaseUrl" | Out-File $Log -Encoding UTF8

# ---------- 1. Bajar OC ----------
$todas = @(); $page = 1
do {
    $resp = $http.GetAsync("$BaseUrl/purchase-orders?page=$page&page_size=100").Result
    $raw  = [System.Text.Encoding]::UTF8.GetString($resp.Content.ReadAsByteArrayAsync().Result)
    if (-not $resp.IsSuccessStatusCode) {
        $m = "GET página $page -> HTTP $([int]$resp.StatusCode): $raw"
        Write-Host $m -ForegroundColor Red; $m | Out-File $Log -Append -Encoding UTF8; exit 1
    }
    $r = $raw | ConvertFrom-Json
    $todas += @($r.data)
    $page++
    Start-Sleep -Milliseconds 1100
} while ($r.has_more -and $page -le 50)

$sel = $todas | Where-Object {
    ($Todas -or $lista -contains $_.code) -and ($IncluirNoDraft -or $_.status -eq "DRAFT")
}
"OC en Sourced: $(@($todas).Count)   seleccionadas: $(@($sel).Count)" | Out-File $Log -Append -Encoding UTF8
foreach ($c in $lista) {
    $po = $todas | Where-Object { $_.code -eq $c }
    if (-not $po) { "  $c : NO EXISTE en Sourced $Ambiente" | Out-File $Log -Append -Encoding UTF8 }
    elseif ($po.status -ne "DRAFT" -and -not $IncluirNoDraft) { "  $c : estado $($po.status), no se envía (usar -IncluirNoDraft)" | Out-File $Log -Append -Encoding UTF8 }
}
if (@($sel).Count -eq 0) { Write-Host "No hay OC para enviar. Ver $Log" -ForegroundColor Yellow; exit 0 }

# ---------- 2. Generar el SQL ----------
function To-AsciiJson($obj) {
    $j = $obj | ConvertTo-Json -Depth 30 -Compress
    # caracteres no ASCII como \uXXXX (el archivo SQL queda en ASCII puro)
    return [regex]::Replace($j, '[^\x00-\x7F]', { param($m) '\u{0:x4}' -f [int][char]$m.Value })
}
$sb = New-Object System.Text.StringBuilder
[void]$sb.AppendLine("-- =====================================================================")
[void]$sb.AppendLine("-- 41_conector_cargar_oc.sql   (APPS, $Instancia)  -- F5 en Toad")
[void]$sb.AppendLine("-- GENERADO por 40_conector_bajar_y_generar.ps1 el $(Get-Date -Format 'yyyy-MM-dd HH:mm') (Sourced $Ambiente).")
[void]$sb.AppendLine("-- Envía a recibir_oc: " + (($sel | ForEach-Object { $_.code }) -join ", "))
[void]$sb.AppendLine("-- Re-ejecutable (DUPLICADO si ya se recibió). Corta si no está en $Instancia.")
[void]$sb.AppendLine("-- Salida: D:\soporte_ebs\VICENTIN\PO\Interface Sourcing\salidas\41_conector_cargar_oc.txt")
[void]$sb.AppendLine("-- =====================================================================")
@("SET ECHO OFF","SET FEEDBACK OFF","SET VERIFY OFF","SET DEFINE OFF","SET TIMING OFF","SET SQLBLANKLINES ON",
  "SET TRIMSPOOL ON","SET LINESIZE 300","SET PAGESIZE 50000","COLUMN sourced_code FORMAT A12",
  "COLUMN error_message FORMAT A100","WHENEVER SQLERROR CONTINUE",
  'SPOOL "D:\soporte_ebs\VICENTIN\PO\Interface Sourcing\salidas\41_conector_cargar_oc.txt"', "",
  "PROMPT >>> 1. Envío de las OC (recibir_oc)", "VARIABLE res VARCHAR2(4000)", "DECLARE",
  "  l_json   CLOB;", "  l_in_id  NUMBER;", "  l_status VARCHAR2(30);", "  l_msg    VARCHAR2(4000);",
  "  PROCEDURE enviar (p_code VARCHAR2) IS", "  BEGIN",
  "    bolinf.xx_src_po_in_pkg.recibir_oc(l_json, l_in_id, l_status, l_msg);",
  "    :res := SUBSTR(:res || p_code || '=' || l_status || CASE WHEN l_status <> 'OK' THEN ' (' || SUBSTR(l_msg, 1, 80) || ')' END || ' | ', 1, 4000);",
  "  END;", "BEGIN", "  :res := NULL;",
  "  IF SYS_CONTEXT('USERENV', 'DB_NAME') <> '$Instancia' THEN",
  "    :res := 'ABORTADO: generado para $Instancia'; RETURN;", "  END IF;",
  "  DBMS_LOB.createtemporary(l_json, TRUE);") | ForEach-Object { [void]$sb.AppendLine($_) }
foreach ($po in $sel) {
    $j = To-AsciiJson $po
    [void]$sb.AppendLine("  -- $($po.code) (id $($po.id))")
    [void]$sb.AppendLine("  DBMS_LOB.trim(l_json, 0);")
    for ($i = 0; $i -lt $j.Length; $i += 900) {
        $c = $j.Substring($i, [Math]::Min(900, $j.Length - $i))
        [void]$sb.AppendLine("  DBMS_LOB.writeappend(l_json, $($c.Length), '" + $c.Replace("'", "''") + "');")
    }
    [void]$sb.AppendLine("  enviar('$($po.code)');")
    "  enviada: $($po.code) id=$($po.id) moneda=$($po.currency) terms=$($po.payment_terms_code) sc=" + (($po.items | ForEach-Object { $_.external_line_id }) -join ",") | Out-File $Log -Append -Encoding UTF8
}
@("  DBMS_LOB.freetemporary(l_json);", "END;", "/", "PRINT res", "",
  "PROMPT >>> 2. Recibidas en XX_SRC_PO_IN (últimas 20)",
  "SELECT * FROM (SELECT in_id, sourced_po_id, sourced_code, status, SUBSTR(error_message, 1, 100) error_message",
  "                 FROM bolinf.xx_src_po_in ORDER BY in_id DESC) WHERE ROWNUM <= 20;", "",
  "PROMPT ===== FIN =====", "SPOOL OFF") | ForEach-Object { [void]$sb.AppendLine($_) }
[System.IO.File]::WriteAllText($SqlFile, $sb.ToString().Replace("`r`n", "`n").Replace("`n", "`r`n"), (New-Object System.Text.UTF8Encoding $false))

Write-Host "`nListo: $(@($sel).Count) OC. Correr en Toad: $SqlFile" -ForegroundColor Green
$ApiKey = $null; $http.Dispose()
