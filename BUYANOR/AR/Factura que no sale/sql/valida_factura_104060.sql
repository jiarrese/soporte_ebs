-- =====================================================================
-- Validacion post AutoInvoice: pedido 104060 (org 824). Solo lectura. F5.
-- =====================================================================
SET ECHO OFF
SET FEEDBACK OFF
SET VERIFY OFF
SET DEFINE OFF
SET TIMING OFF
SET SQLBLANKLINES ON
SET TRIMSPOOL ON
SET LINESIZE 400
SET PAGESIZE 5000
WHENEVER SQLERROR CONTINUE

BEGIN
  dbms_session.set_nls('NLS_TERRITORY','"ARGENTINA"');
  dbms_session.set_nls('NLS_LANGUAGE','"LATIN AMERICAN SPANISH"');
  mo_global.set_policy_context('S', 824);
  fnd_global.apps_initialize(6545,56339,7004);
END;
/
ALTER SESSION SET NLS_DATE_FORMAT = 'DD/MM/YYYY HH24:MI:SS';

SPOOL "D:\soporte_ebs\BUYANOR\AR\Factura que no sale\salidas\valida_factura_104060.txt"

PROMPT >>> 1. Factura generada para el pedido 104060
SELECT t.customer_trx_id, t.trx_number, t.trx_date, t.creation_date, t.bill_to_site_use_id,
       t.ship_to_site_use_id, t.batch_source_id, t.cust_trx_type_id, t.complete_flag,
       COUNT(tl.customer_trx_line_id) lineas, SUM(tl.extended_amount) importe_lineas
  FROM ra_customer_trx_all t, ra_customer_trx_lines_all tl
 WHERE t.org_id = 824
   AND tl.customer_trx_id = t.customer_trx_id
   AND tl.line_type = 'LINE'
   AND tl.interface_line_context = 'ORDER ENTRY'
   AND tl.interface_line_attribute1 = '104060'
 GROUP BY t.customer_trx_id, t.trx_number, t.trx_date, t.creation_date, t.bill_to_site_use_id,
          t.ship_to_site_use_id, t.batch_source_id, t.cust_trx_type_id, t.complete_flag;

PROMPT >>> 2. Lineas que siguen en la interfaz (debe venir vacio)
SELECT il.interface_line_id, il.interface_line_attribute6 line_id, il.request_id, il.interface_status
  FROM ra_interface_lines_all il
 WHERE il.interface_line_context = 'ORDER ENTRY' AND il.interface_line_attribute1 = '104060' AND il.org_id = 824;

PROMPT >>> 3. Errores pendientes (debe venir vacio)
SELECT e.interface_line_id, SUBSTR(e.message_text,1,200) mensaje, e.invalid_value
  FROM ra_interface_errors_all e
 WHERE e.interface_line_id IN (SELECT il.interface_line_id FROM ra_interface_lines_all il
                                WHERE il.interface_line_context = 'ORDER ENTRY'
                                  AND il.interface_line_attribute1 = '104060' AND il.org_id = 824);

PROMPT >>> 4. Ultimas ejecuciones de AutoInvoice
SELECT * FROM (
SELECT r.request_id, p.concurrent_program_name, r.phase_code, r.status_code,
       r.actual_start_date, r.actual_completion_date, SUBSTR(r.argument_text,1,120) argumentos
  FROM fnd_concurrent_requests r, fnd_concurrent_programs p
 WHERE p.concurrent_program_id = r.concurrent_program_id AND p.application_id = r.program_application_id
   AND p.concurrent_program_name IN ('RAXMTR','RAXTRX')
 ORDER BY r.request_id DESC)
 WHERE ROWNUM <= 6;

PROMPT ===== FIN =====
SPOOL OFF
