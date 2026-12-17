# =====================================================================
# 43_conector_vuelta.ps1   --  CONECTOR MANUAL (paso 3 de 3)
# Hace la vuelta del conector a Sourced con lo exportado por el 42:
#   #ACC -> PATCH /purchase-orders/{id}  {"external_id": "<OC>", "status": "<CREATED|CONFIRMED>"}
#   #PDF -> PUT   /purchase-orders/{id}/attachments/erp_po_pdf  (multipart, campo "file")
# y genera ..\sql\44_conector_marcar_notificado.sql con marcar_notificado para lo que dio OK.
#
# Uso (Windows PowerShell 5.1, desde la carpeta sql):
#   powershell -ExecutionPolicy Bypass -File .\43_conector_vuelta.ps1            (test)
#   powershell -ExecutionPolicy Bypass -File .\43_conector_vuelta.ps1 -Ambiente prod
#   Agregar -SoloPdf o -SoloEstado para hacer una sola parte.
# Pide la API key del ambiente (no se guarda).
# Después: correr 44_conector_marcar_notificado.sql en Toad (APPS, F5).
# Salida: ..\salidas\43_conector_vuelta.txt  y los PDF en ..\salidas\pdf\
# =====================================================================
param(
    [ValidateSet("test", "prod")] [string]$Ambiente = "test",
    [switch]$SoloPdf,
    [switch]$SoloEstado
)
$BaseUrl   = if ($Ambiente -eq "prod") { "https://api.gosourced.ai/api/v1" } else { "https://api-dev.gosourced.ai/api/v1" }
$Instancia = if ($Ambiente -eq "prod") { "PAAA1I" } else { "TAAA1I" }
$SqlDir    = Split-Path -Parent $MyInvocation.MyCommand.Path
$OutDir    = Join-Path (Split-Path -Parent $SqlDir) "salidas"
$PdfDir    = Join-Path $OutDir "pdf"
$InFile    = Join-Path $OutDir "42_conector_pendientes.txt"
$Log       = Join-Path $OutDir "43_conector_vuelta.txt"
$SqlFile   = Join-Path $SqlDir "44_conector_marcar_notificado.sql"
New-Item -ItemType Directory -Force -Path $PdfDir | Out-Null

function Log($m, $color = "Gray") { Write-Host $m -ForegroundColor $color; $m | Out-File $Log -Append -Encoding UTF8 }
"Conector manual - vuelta  $(Get-Date -Format 'yyyy-MM-dd HH:mm')  ambiente=$Ambiente  base=$BaseUrl" | Out-File $Log -Encoding UTF8

# ---------- Leer el export del 42 ----------
if (-not (Test-Path $InFile)) { Log "No existe $InFile (correr antes el 42)" Red; exit 1 }
$lines = Get-Content $InFile -Encoding UTF8 | ForEach-Object { $_.Trim() } | Where-Object { $_ -like "#*" }
$db = ($lines | Where-Object { $_ -like "#DB|*" } | Select-Object -First 1)
if (-not $db) { Log "El archivo del 42 no tiene la marca de instancia" Red; exit 1 }
$dbName = $db.Split("|")[1]
if ($dbName -ne $Instancia) { Log "El 42 se corrió en $dbName y el ambiente pedido es $Ambiente ($Instancia). No se hace nada." Red; exit 1 }
Log "Export del 42: $db"

$acc  = @($lines | Where-Object { $_ -like "#ACC|*" } | ForEach-Object { $p = $_.Split("|"); [pscustomobject]@{ id = $p[1]; oc = $p[2]; accion = $p[3] } })
$pdfs = @($lines | Where-Object { $_ -like "#PDF|*" } | ForEach-Object { $p = $_.Split("|"); [pscustomobject]@{ id = $p[1]; oc = $p[2]; file = $p[3]; bytes = [int]$p[4] } })
$b64  = $lines | Where-Object { $_ -like "#B64|*" }
Log "Pendientes: estado $($acc.Count)  PDF $($pdfs.Count)"

# ---------- Cliente HTTP ----------
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12
Add-Type -AssemblyName System.Net.Http
$sec    = Read-Host "API Key de Sourced ($Ambiente)" -AsSecureString
$ApiKey = [Runtime.InteropServices.Marshal]::PtrToStringAuto([Runtime.InteropServices.Marshal]::SecureStringToBSTR($sec))
$http   = New-Object System.Net.Http.HttpClient
$http.DefaultRequestHeaders.Add("X-API-Key", $ApiKey)
$http.DefaultRequestHeaders.Add("Accept", "application/json")
function Leer($resp) { [System.Text.Encoding]::UTF8.GetString($resp.Content.ReadAsByteArrayAsync().Result) }

$ok = New-Object System.Collections.ArrayList   # llamadas a marcar_notificado

# ---------- 1. Estado + número de OC ----------
if (-not $SoloPdf) {
    foreach ($a in $acc) {
        $body = '{"external_id":"' + $a.oc + '","status":"' + $a.accion + '"}'
        $req  = New-Object System.Net.Http.HttpRequestMessage((New-Object System.Net.Http.HttpMethod "PATCH"), "$BaseUrl/purchase-orders/$($a.id)")
        $req.Content = New-Object System.Net.Http.StringContent($body, [System.Text.Encoding]::UTF8, "application/json")
        $resp = $http.SendAsync($req).Result
        $txt  = Leer $resp
        if ($resp.IsSuccessStatusCode) {
            Log ("PATCH OC Sourced {0} -> OC {1} {2}: OK {3}" -f $a.id, $a.oc, $a.accion, $txt) Green
            [void]$ok.Add("  m($($a.id), '$($a.accion)');")
        } else {
            Log ("PATCH OC Sourced {0} -> OC {1} {2}: HTTP {3} {4}" -f $a.id, $a.oc, $a.accion, [int]$resp.StatusCode, $txt) Red
        }
        Start-Sleep -Milliseconds 1100
    }
}

# ---------- 2. PDF ----------
if (-not $SoloEstado) {
    foreach ($p in $pdfs) {
        $partes = $b64 | Where-Object { $_ -like "#B64|$($p.id)|*" } | Sort-Object { $_.Split("|")[2] }
        $bytes  = [Convert]::FromBase64String((($partes | ForEach-Object { $_.Split("|")[3] }) -join ""))
        if ($bytes.Length -ne $p.bytes) {
            Log "PDF OC Sourced $($p.id): armado con $($bytes.Length) bytes y Oracle informa $($p.bytes). No se sube." Red
            continue
        }
        $ruta = Join-Path $PdfDir $p.file
        [System.IO.File]::WriteAllBytes($ruta, $bytes)
        $form = New-Object System.Net.Http.MultipartFormDataContent
        $fc   = New-Object System.Net.Http.ByteArrayContent(,$bytes)
        $fc.Headers.ContentType = [System.Net.Http.Headers.MediaTypeHeaderValue]::Parse("application/pdf")
        $form.Add($fc, "file", $p.file)
        $resp = $http.PutAsync("$BaseUrl/purchase-orders/$($p.id)/attachments/erp_po_pdf", $form).Result
        $txt  = Leer $resp
        if ($resp.IsSuccessStatusCode) {
            Log ("PUT PDF OC Sourced {0} ({1}, {2} bytes): OK {3}" -f $p.id, $p.file, $bytes.Length, $txt) Green
            [void]$ok.Add("  m($($p.id), 'PDF');")
        } else {
            Log ("PUT PDF OC Sourced {0} ({1}): HTTP {2} {3}" -f $p.id, $p.file, [int]$resp.StatusCode, $txt) Red
        }
        Start-Sleep -Milliseconds 1100
    }
}

# ---------- 3. SQL de marcar_notificado ----------
$sql = @"
-- =====================================================================
-- 44_conector_marcar_notificado.sql   (APPS, $Instancia)  -- F5 en Toad
-- GENERADO por 43_conector_vuelta.ps1 el $(Get-Date -Format 'yyyy-MM-dd HH:mm'): registra en Oracle lo que se
-- informó OK a Sourced, para que no vuelva a aparecer pendiente. Corta si no está en $Instancia.
-- Salida: D:\soporte_ebs\VICENTIN\PO\Interface Sourcing\salidas\44_conector_marcar_notificado.txt
-- =====================================================================
SET ECHO OFF
SET FEEDBACK OFF
SET VERIFY OFF
SET DEFINE OFF
SET TIMING OFF
SET SQLBLANKLINES ON
SET TRIMSPOOL ON
SET LINESIZE 300
SET PAGESIZE 50000
COLUMN res FORMAT A250
WHENEVER SQLERROR CONTINUE
SPOOL "D:\soporte_ebs\VICENTIN\PO\Interface Sourcing\salidas\44_conector_marcar_notificado.txt"

PROMPT >>> 1. marcar_notificado
VARIABLE res VARCHAR2(4000)
DECLARE
  l_status VARCHAR2(30);
  l_msg    VARCHAR2(4000);
  PROCEDURE m (p_id NUMBER, p_que VARCHAR2) IS
  BEGIN
    bolinf.xx_src_po_in_pkg.marcar_notificado(p_id, p_que, l_status, l_msg);
    :res := SUBSTR(:res || p_id || ' ' || p_que || '=' || l_status || ' ' || l_msg || ' | ', 1, 4000);
  END;
BEGIN
  :res := NULL;
  IF SYS_CONTEXT('USERENV', 'DB_NAME') <> '$Instancia' THEN
    :res := 'ABORTADO: generado para $Instancia'; RETURN;
  END IF;
$(if ($ok.Count -gt 0) { $ok -join "`n" } else { "  :res := 'Nada para marcar';" })
END;
/
PRINT res

PROMPT >>> 2. Estado de lo informado
SELECT sourced_po_id, sourced_code, ebs_segment1 oc, ebs_auth_status, accion_pendiente, pdf_pendiente,
       TO_CHAR(notif_created_date, 'DD/MM HH24:MI') created, TO_CHAR(notif_confirmed_date, 'DD/MM HH24:MI') confirmed,
       TO_CHAR(notif_pdf_date, 'DD/MM HH24:MI') pdf
  FROM bolinf.xx_src_po_result_v
 WHERE process_status = 'CREADO'
 ORDER BY sourced_po_id;

PROMPT ===== FIN =====
SPOOL OFF
"@
[System.IO.File]::WriteAllText($SqlFile, $sql.Replace("`r`n", "`n").Replace("`n", "`r`n"), (New-Object System.Text.UTF8Encoding $false))

Log "`nListo: $($ok.Count) llamadas OK. Correr en Toad: $SqlFile" Green
$ApiKey = $null; $http.Dispose()
