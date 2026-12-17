-- diag4_periodo_y_secuencia.sql
-- Custom Dif. de Cambio -> cuentas de ingreso de las facturas aplicadas (Vicentin, org 83)
-- Correr en TAAA1I con F5 (Ejecutar secuencia de comandos) en TOAD.
-- Error "Los periodos contables deben estar definidos" en build_trx: estado del periodo NOV-26 y lineas armadas en la secuencia 403899. Solo SELECT.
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
SPOOL "D:\soporte_ebs\VICENTIN\AR\Custom Dif de Cambio\salidas\diag4_periodo_y_secuencia.txt"

BEGIN
  dbms_session.set_nls('NLS_TERRITORY','"ARGENTINA"');
  dbms_session.set_nls('NLS_LANGUAGE','"LATIN AMERICAN SPANISH"');
  mo_global.set_policy_context('S', 83);
END;
/

PROMPT >>> 1. Estado de periodos AR (222) y GL (101) del ledger de la org 83 alrededor de hoy
SELECT ps.application_id, ps.ledger_id, ps.period_name, TO_CHAR(ps.start_date,'DD/MM/YYYY') desde, TO_CHAR(ps.end_date,'DD/MM/YYYY') hasta,
       ps.closing_status, DECODE(ps.closing_status,'O','Abierto','C','Cerrado','F','Futuro','N','Nunca abierto','P','Cerrado perm.',ps.closing_status) estado
FROM   gl_period_statuses ps, ar_system_parameters_all asp
WHERE  asp.org_id = 83
AND    ps.ledger_id = asp.set_of_books_id
AND    ps.application_id IN (101, 222)
AND    ps.end_date >= ADD_MONTHS(TRUNC(SYSDATE), -2)
AND    ps.start_date <= ADD_MONTHS(TRUNC(SYSDATE), 1)
AND    NVL(ps.adjustment_period_flag,'N') = 'N'
ORDER  BY ps.application_id, ps.start_date;

PROMPT >>> 2. Cabecera de la secuencia 403899 en el repositorio del generador
SELECT * FROM xx_ar_cust_trx_all WHERE trx_sequence = 403899;

PROMPT >>> 3. Lineas de la secuencia 403899 (deben tener DIST_CCID en las LINE)
SELECT l.line_sequence, l.link_line_sequence, l.line_type, l.extended_amount, l.tax_rate, l.dist_ccid,
       k.concatenated_segments cuenta, l.status, SUBSTR(l.description,1,80) descripcion
FROM   xx_ar_cust_trx_lines_all l, gl_code_combinations_kfv k
WHERE  l.trx_sequence = 403899
AND    k.code_combination_id(+) = l.dist_ccid
ORDER  BY l.line_sequence;

PROMPT >>> 4. Aplicaciones del recibo 6331 (confirmar que quedaron grabadas)
SELECT ra.status, ra.display, t.trx_number, ra.amount_applied, ra.amount_applied_from, rt.name actividad,
       TO_CHAR(ra.creation_date,'DD/MM/YYYY HH24:MI') creada
FROM   ar_receivable_applications_all ra, ar_cash_receipts_all cr, ar_cash_receipt_history_all crh,
       ra_customer_trx_all t, ar_receivables_trx_all rt
WHERE  cr.receipt_number = '6331' AND cr.org_id = 83
AND    crh.cash_receipt_id = cr.cash_receipt_id AND crh.first_posted_record_flag = 'Y' AND crh.batch_id = 1464234
AND    ra.cash_receipt_id = cr.cash_receipt_id
AND    ra.display = 'Y'
AND    t.customer_trx_id(+) = ra.applied_customer_trx_id
AND    rt.receivables_trx_id(+) = ra.receivables_trx_id
ORDER  BY ra.receivable_application_id;

PROMPT ===== FIN =====
SPOOL OFF
