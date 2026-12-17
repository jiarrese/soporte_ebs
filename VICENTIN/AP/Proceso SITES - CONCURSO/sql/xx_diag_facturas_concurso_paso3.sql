-- ============================================================================
-- Diagnostico 3: corridas del import de facturas de concurso (lote 101 sites)
-- Solo lectura. Ejecutar como script (F5) en TEST. Compatible con Toad y SQL Developer.
-- Salida: salidas\diag_facturas_concurso_paso3.txt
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
SPOOL "D:\soporte_ebs\VICENTIN\AP\Proceso SITES - CONCURSO\salidas\diag_facturas_concurso_paso3.txt"

PROMPT >>> 1) Fecha/hora actual del servidor (para comparar con group_id 20261015202858)
SELECT TO_CHAR(SYSDATE,'YYYY-MM-DD HH24:MI:SS') ahora FROM dual;

PROMPT >>> 2) Corridas de Payables Open Interface Import (APXIIMPT) en los ultimos 2 dias
SELECT r.request_id, p.concurrent_program_name programa, r.phase_code, r.status_code,
       u.user_name solicitante, TO_CHAR(r.requested_start_date,'YYYY-MM-DD HH24:MI:SS') solicitada,
       TO_CHAR(r.actual_completion_date,'YYYY-MM-DD HH24:MI:SS') termino,
       SUBSTR(r.completion_text,1,200) completion_text,
       SUBSTR(r.argument_text,1,150) argumentos
  FROM fnd_concurrent_requests r, fnd_concurrent_programs p, fnd_user u
 WHERE p.concurrent_program_id = r.concurrent_program_id
   AND p.application_id = r.program_application_id
   AND u.user_id(+) = r.requested_by
   AND p.concurrent_program_name = 'APXIIMPT'
   AND r.requested_start_date > SYSDATE - 2
 ORDER BY r.request_id DESC;

PROMPT >>> 3) Corridas de programas XX de carga de comprobantes en los ultimos 2 dias
SELECT * FROM (
  SELECT r.request_id, p.concurrent_program_name programa, r.phase_code, r.status_code,
         u.user_name solicitante, TO_CHAR(r.requested_start_date,'YYYY-MM-DD HH24:MI:SS') solicitada,
         SUBSTR(r.completion_text,1,200) completion_text
    FROM fnd_concurrent_requests r, fnd_concurrent_programs p, fnd_user u
   WHERE p.concurrent_program_id = r.concurrent_program_id
     AND p.application_id = r.program_application_id
     AND u.user_id(+) = r.requested_by
     AND UPPER(p.concurrent_program_name) LIKE 'XX%APINV%'
     AND r.requested_start_date > SYSDATE - 2
   ORDER BY r.request_id DESC)
 WHERE ROWNUM <= 10;

PROMPT >>> 4) Factura de G2 (9998-70005627) ya importada: estado en AP
SELECT i.invoice_id, i.invoice_num, i.vendor_site_id, i.invoice_amount, i.approval_status_lookup_code,
       i.payment_method_code, i.pay_group_lookup_code, i.terms_id, TO_CHAR(i.creation_date,'YYYY-MM-DD HH24:MI') creada
  FROM ap_invoices_all i
 WHERE i.invoice_num = '9998-70005627';

PROMPT ===== FIN =====
SPOOL OFF
