-- paso3_contabilidad_xla.sql
-- Custom Dif. de Cambio -> cuentas de ingreso de las facturas aplicadas (Vicentin, org 83)
-- Correr en TAAA1I con F5 (Ejecutar secuencia de comandos) en TOAD.
-- Verifica la contabilidad (SLA) de las ND/NC de prueba. Correr despues de Crear Contabilidad.
SET ECHO OFF
SET FEEDBACK OFF
SET VERIFY OFF
SET DEFINE OFF
SET TIMING OFF
SET SQLBLANKLINES ON
SET TRIMSPOOL ON
SET LINESIZE 300
SET PAGESIZE 5000
WHENEVER SQLERROR CONTINUE
SPOOL "D:\soporte_ebs\VICENTIN\AR\Custom Dif de Cambio\salidas\paso3_contabilidad_xla.txt"

BEGIN
  dbms_session.set_nls('NLS_TERRITORY','"ARGENTINA"');
  dbms_session.set_nls('NLS_LANGUAGE','"LATIN AMERICAN SPANISH"');
  mo_global.set_policy_context('S', 83);
END;
/

PROMPT >>> 1. Eventos contables de las ND/NC de prueba
SELECT t.trx_number, e.event_id, e.event_type_code, e.event_status_code, e.process_status_code, TO_CHAR(e.event_date,'DD/MM/YYYY') fecha
FROM   ra_customer_trx_all t, xla.xla_transaction_entities te, xla_events e
WHERE  t.org_id = 83
AND    t.trx_number IN ('A-0059-00037954','A-0059-00037955','A-0059-00036043','A-0059-00036044')
AND    t.creation_date >= TRUNC(SYSDATE) - 3
AND    te.application_id = 222 AND te.entity_code = 'TRANSACTIONS'
AND    te.source_id_int_1 = t.customer_trx_id
AND    e.application_id = 222 AND e.entity_id = te.entity_id
ORDER  BY t.trx_number, e.event_id;

PROMPT >>> 2. Errores de contabilidad (no debe devolver filas)
SELECT t.trx_number, er.message_number, SUBSTR(er.encoded_msg,1,200) mensaje
FROM   ra_customer_trx_all t, xla.xla_transaction_entities te, xla_accounting_errors er
WHERE  t.org_id = 83
AND    t.trx_number IN ('A-0059-00037954','A-0059-00037955','A-0059-00036043','A-0059-00036044')
AND    t.creation_date >= TRUNC(SYSDATE) - 3
AND    te.application_id = 222 AND te.entity_code = 'TRANSACTIONS'
AND    te.source_id_int_1 = t.customer_trx_id
AND    er.application_id = 222 AND er.entity_id = te.entity_id;

PROMPT >>> 3. Asientos SLA por comprobante, clase y cuenta (ingresos deben ir a las cuentas de las facturas)
SELECT t.trx_number, h.accounting_entry_status_code estado, h.gl_transfer_status_code transf_gl,
       l.accounting_class_code clase, k.concatenated_segments cuenta,
       SUM(NVL(l.accounted_dr,0)) debe, SUM(NVL(l.accounted_cr,0)) haber
FROM   ra_customer_trx_all t, xla.xla_transaction_entities te, xla_ae_headers h, xla_ae_lines l, gl_code_combinations_kfv k
WHERE  t.org_id = 83
AND    t.trx_number IN ('A-0059-00037954','A-0059-00037955','A-0059-00036043','A-0059-00036044')
AND    t.creation_date >= TRUNC(SYSDATE) - 3
AND    te.application_id = 222 AND te.entity_code = 'TRANSACTIONS'
AND    te.source_id_int_1 = t.customer_trx_id
AND    h.application_id = 222 AND h.entity_id = te.entity_id
AND    l.application_id = 222 AND l.ae_header_id = h.ae_header_id
AND    k.code_combination_id = l.code_combination_id
GROUP  BY t.trx_number, h.accounting_entry_status_code, h.gl_transfer_status_code, l.accounting_class_code, k.concatenated_segments
ORDER  BY t.trx_number, l.accounting_class_code, k.concatenated_segments;

PROMPT >>> 4. Balanceo por asiento (debe = haber)
SELECT t.trx_number, h.ae_header_id, SUM(NVL(l.accounted_dr,0)) debe, SUM(NVL(l.accounted_cr,0)) haber,
       SUM(NVL(l.accounted_dr,0)) - SUM(NVL(l.accounted_cr,0)) diferencia
FROM   ra_customer_trx_all t, xla.xla_transaction_entities te, xla_ae_headers h, xla_ae_lines l
WHERE  t.org_id = 83
AND    t.trx_number IN ('A-0059-00037954','A-0059-00037955','A-0059-00036043','A-0059-00036044')
AND    t.creation_date >= TRUNC(SYSDATE) - 3
AND    te.application_id = 222 AND te.entity_code = 'TRANSACTIONS'
AND    te.source_id_int_1 = t.customer_trx_id
AND    h.application_id = 222 AND h.entity_id = te.entity_id
AND    l.application_id = 222 AND l.ae_header_id = h.ae_header_id
GROUP  BY t.trx_number, h.ae_header_id
ORDER  BY t.trx_number, h.ae_header_id;

PROMPT ===== FIN =====
SPOOL OFF
