-- ============================================================================
-- Diagnostico 2: importacion de facturas de concurso (lote 101 sites)
-- Solo lectura. Ejecutar como script (F5) en TEST. Compatible con Toad y SQL Developer (sin SET SQLFORMAT).
-- Salida: salidas\diag_facturas_concurso_paso2.txt (carpeta del cliente)
-- ============================================================================
SET ECHO OFF
SET FEEDBACK OFF
SET VERIFY OFF
SET DEFINE OFF
SET TIMING OFF
SET SQLBLANKLINES ON
SET TRIMSPOOL ON
SET LINESIZE 400
SET PAGESIZE 5000
SET HEADING ON
SET COLSEP ";"
WHENEVER SQLERROR CONTINUE
SPOOL "D:\soporte_ebs\VICENTIN\AP\Proceso SITES - CONCURSO\salidas\diag_facturas_concurso_paso2.txt"

PROMPT >>> 1) Cabeceras en interface: source / org / grupo / estado (lote 9998-70005628 a 9998-70005728)
SELECT i.source, i.org_id, i.group_id, NVL(i.status,'(NULL)') status, COUNT(*) cant,
       MIN(i.invoice_num) desde, MAX(i.invoice_num) hasta, MIN(i.creation_date) creadas
  FROM ap_invoices_interface i
 WHERE i.invoice_num BETWEEN '9998-70005628' AND '9998-70005728'
 GROUP BY i.source, i.org_id, i.group_id, i.status;

PROMPT >>> 2) Lineas en interface del lote
SELECT COUNT(*) lineas, COUNT(DISTINCT l.invoice_id) facturas, SUM(l.amount) total_lineas
  FROM ap_invoice_lines_interface l
 WHERE l.invoice_id IN (SELECT i.invoice_id FROM ap_invoices_interface i
                         WHERE i.invoice_num BETWEEN '9998-70005628' AND '9998-70005728');

PROMPT >>> 3) Muestra de cabeceras (primeras 5)
SELECT * FROM (
  SELECT i.invoice_id, i.invoice_num, i.vendor_id, i.vendor_site_id, i.vendor_site_code,
         i.invoice_amount, i.invoice_currency_code, i.payment_method_code, i.pay_group_lookup_code,
         i.terms_name, i.global_attribute_category
    FROM ap_invoices_interface i
   WHERE i.invoice_num BETWEEN '9998-70005628' AND '9998-70005728'
   ORDER BY i.invoice_num)
 WHERE ROWNUM <= 5;

PROMPT >>> 4) Ejecuciones recientes de Payables Open Interface Import (ultimos 2 dias)
SELECT r.request_id, r.program, r.phase, r.status, r.requestor, r.actual_start_date,
       r.actual_completion_date, SUBSTR(r.completion_text,1,200) completion_text,
       SUBSTR(r.argument_text,1,120) argumentos
  FROM fnd_conc_req_summary_v r
 WHERE r.program_short_name = 'APXIIMPT'
   AND r.actual_start_date > SYSDATE - 2
 ORDER BY r.request_id DESC;

PROMPT >>> 5) Ejecuciones recientes de programas XX de carga de comprobantes (ultimos 2 dias)
SELECT * FROM (
  SELECT r.request_id, r.program, r.phase, r.status, r.requestor, r.actual_start_date,
         SUBSTR(r.completion_text,1,200) completion_text
    FROM fnd_conc_req_summary_v r
   WHERE UPPER(r.program_short_name) LIKE 'XX%APINV%'
     AND r.actual_start_date > SYSDATE - 2
   ORDER BY r.request_id DESC)
 WHERE ROWNUM <= 10;

PROMPT >>> 6) El site de las facturas existe y esta activo en la org 83 (lote)
SELECT COUNT(*) facturas_lote,
       SUM(CASE WHEN s.vendor_site_id IS NULL THEN 1 ELSE 0 END) sin_site,
       SUM(CASE WHEN s.inactive_date IS NOT NULL AND s.inactive_date <= SYSDATE THEN 1 ELSE 0 END) site_inactivo
  FROM ap_invoices_interface i, ap_supplier_sites_all s
 WHERE i.invoice_num BETWEEN '9998-70005628' AND '9998-70005728'
   AND s.vendor_site_id(+) = i.vendor_site_id AND s.org_id(+) = 83;

PROMPT ===== FIN =====
SPOOL OFF
