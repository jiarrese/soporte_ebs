-- ============================================================================
-- Diagnostico 4: log de la corrida APXIIMPT 132802979 (termino en Error) + factura G2 en AP
-- Solo lectura. Ejecutar como script (F5) en TEST. Compatible con Toad y SQL Developer.
-- Salida: salidas\diag_facturas_concurso_paso4.txt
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
SPOOL "D:\soporte_ebs\VICENTIN\AP\Proceso SITES - CONCURSO\salidas\diag_facturas_concurso_paso4.txt"

PROMPT >>> 1) Archivos de log y output de la corrida 132802979 (APXIIMPT)
SELECT r.request_id, r.logfile_name, r.outfile_name, r.phase_code, r.status_code, r.resubmit_interval
  FROM fnd_concurrent_requests r
 WHERE r.request_id = 132802979;

PROMPT >>> 2) Corridas APXIIMPT de los ultimos 7 dias (para ver si alguna termino bien)
SELECT r.request_id, r.phase_code, r.status_code,
       TO_CHAR(r.requested_start_date,'YYYY-MM-DD HH24:MI:SS') solicitada,
       TO_CHAR(r.actual_completion_date,'YYYY-MM-DD HH24:MI:SS') termino,
       SUBSTR(r.argument_text,1,100) argumentos
  FROM fnd_concurrent_requests r, fnd_concurrent_programs p
 WHERE p.concurrent_program_id = r.concurrent_program_id
   AND p.application_id = r.program_application_id
   AND p.concurrent_program_name = 'APXIIMPT'
   AND r.requested_start_date > SYSDATE - 7
 ORDER BY r.request_id DESC;

PROMPT >>> 3) Factura de G2 (9998-70005627) en AP
SELECT i.invoice_id, i.invoice_num, i.vendor_site_id, i.invoice_amount, i.wfapproval_status,
       i.payment_method_code, i.pay_group_lookup_code, i.terms_id,
       TO_CHAR(i.creation_date,'YYYY-MM-DD HH24:MI') creada
  FROM ap_invoices_all i
 WHERE i.invoice_num = '9998-70005627';

PROMPT ===== FIN =====
SPOOL OFF
