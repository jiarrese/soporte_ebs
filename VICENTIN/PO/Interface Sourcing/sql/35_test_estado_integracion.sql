-- =====================================================================
-- 35_test_estado_integracion.sql   (APPS, TAAA1I)  -- F5 en Toad. Solo lectura.
-- Integración Sourced: qué OC pasó el conector, cómo quedaron y qué se informó a Sourced
-- (CREATED / CONFIRMED / PDF), más las corridas del concurrente de los últimos días.
-- Salida: D:\soporte_ebs\VICENTIN\PO\Interface Sourcing\salidas\35_test_estado_integracion.txt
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
COLUMN sourced_code  FORMAT A12
COLUMN status        FORMAT A10
COLUMN error_message FORMAT A90
COLUMN pdf_error     FORMAT A60
COLUMN programa      FORMAT A15
COLUMN argumentos    FORMAT A45
WHENEVER SQLERROR CONTINUE
SPOOL "D:\soporte_ebs\VICENTIN\PO\Interface Sourcing\salidas\35_test_estado_integracion.txt"

PROMPT >>> 1. OC recibidas del conector (XX_SRC_PO_IN), más recientes primero
SELECT in_id, sourced_po_id, sourced_code, status, TO_CHAR(received_date, 'DD/MM HH24:MI') recibida,
       SUBSTR(error_message, 1, 90) error_message
  FROM bolinf.xx_src_po_in
 ORDER BY in_id DESC;

PROMPT >>> 2. Resultado por OC y qué se informó a Sourced
SELECT v.sourced_po_id, v.sourced_code, v.process_status, v.ebs_segment1 oc, v.ebs_auth_status,
       v.accion_pendiente, v.pdf_status, v.pdf_pendiente,
       TO_CHAR(v.notif_created_date, 'DD/MM HH24:MI')   avisado_created,
       TO_CHAR(v.notif_confirmed_date, 'DD/MM HH24:MI') avisado_confirmed,
       TO_CHAR(v.notif_pdf_date, 'DD/MM HH24:MI')       avisado_pdf,
       SUBSTR(v.error_message, 1, 90) error_message
  FROM bolinf.xx_src_po_result_v v
 ORDER BY v.sourced_po_id DESC;

PROMPT >>> 3. Líneas con error
SELECT l.sourced_po_id, l.line_num, l.external_line_id, l.process_status, SUBSTR(l.error_message, 1, 90) error_message
  FROM bolinf.xx_src_po_lines l
 WHERE l.process_status = 'ERROR'
 ORDER BY l.sourced_po_id, l.line_num;

PROMPT >>> 4. Corridas del concurrente y de la impresión (últimos 10 días)
SELECT r.request_id, cp.concurrent_program_name programa, r.phase_code, r.status_code,
       TO_CHAR(r.actual_start_date, 'DD/MM HH24:MI') inicio, SUBSTR(r.argument_text, 1, 45) argumentos,
       SUBSTR(r.completion_text, 1, 60) completion
  FROM fnd_concurrent_requests r, fnd_concurrent_programs cp
 WHERE cp.concurrent_program_id = r.concurrent_program_id AND cp.application_id = r.program_application_id
   AND cp.concurrent_program_name IN ('XX_SRC_PO_IMP', 'XXPOCSTD')
   AND r.request_date > SYSDATE - 10
   AND (cp.concurrent_program_name = 'XX_SRC_PO_IMP' OR r.description LIKE 'Sourced%')
 ORDER BY r.request_id DESC;

PROMPT ===== FIN =====
SPOOL OFF
