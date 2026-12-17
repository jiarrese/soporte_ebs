-- diag3_centavos_recibo.sql
-- Custom Dif. de Cambio -> cuentas de ingreso de las facturas aplicadas (Vicentin, org 83)
-- Correr en TAAA1I con F5 (Ejecutar secuencia de comandos) en TOAD.
-- Como calcula la custom el importe no aplicado y que actividades de recibo hay (para resolver los 0,02 del recibo 6331). Solo SELECT.
SET ECHO OFF
SET FEEDBACK OFF
SET VERIFY OFF
SET DEFINE OFF
SET TIMING OFF
SET SQLBLANKLINES ON
SET TRIMSPOOL ON
SET LINESIZE 300
SET PAGESIZE 5000
SET LONG 200000
SET LONGCHUNKSIZE 200000
WHENEVER SQLERROR CONTINUE
SPOOL "D:\soporte_ebs\VICENTIN\AR\Custom Dif de Cambio\salidas\diag3_centavos_recibo.txt"

BEGIN
  dbms_session.set_nls('NLS_TERRITORY','"ARGENTINA"');
  dbms_session.set_nls('NLS_LANGUAGE','"LATIN AMERICAN SPANISH"');
  mo_global.set_policy_context('S', 83);
END;
/

PROMPT >>> 1. Texto de XX_AR_RECEIPTS_TO_APPLY_V (calculo del no aplicado)
SELECT DBMS_METADATA.GET_DDL('VIEW','XX_AR_RECEIPTS_TO_APPLY_V','BOLINF') ddl FROM dual;

PROMPT >>> 2. Recibo 6331: estado, saldo del payment schedule y aplicaciones vigentes
SELECT cr.cash_receipt_id, cr.receipt_number, cr.amount, cr.currency_code, cr.status,
       aps.amount_due_remaining, aps.status ps_status
FROM   ar_cash_receipts_all cr, ar_payment_schedules_all aps, ar_cash_receipt_history_all crh
WHERE  cr.receipt_number = '6331'
AND    cr.org_id = 83
AND    aps.cash_receipt_id = cr.cash_receipt_id
AND    crh.cash_receipt_id = cr.cash_receipt_id
AND    crh.first_posted_record_flag = 'Y'
AND    crh.batch_id = 1464234;

SELECT ra.status, ra.display, ra.applied_payment_schedule_id, ra.amount_applied, TO_CHAR(ra.creation_date,'DD/MM/YYYY HH24:MI') creada
FROM   ar_receivable_applications_all ra, ar_cash_receipts_all cr, ar_cash_receipt_history_all crh
WHERE  cr.receipt_number = '6331' AND cr.org_id = 83
AND    crh.cash_receipt_id = cr.cash_receipt_id AND crh.first_posted_record_flag = 'Y' AND crh.batch_id = 1464234
AND    ra.cash_receipt_id = cr.cash_receipt_id
ORDER  BY ra.receivable_application_id;

PROMPT >>> 3. Actividades de cobranza activas en org 83 (tipos de aplicacion especial)
SELECT rt.receivables_trx_id, rt.name, rt.type, rt.status, TO_CHAR(rt.end_date_active,'DD/MM/YYYY') fin, k.concatenated_segments cuenta
FROM   ar_receivables_trx_all rt, gl_code_combinations_kfv k
WHERE  rt.org_id = 83
AND    NVL(rt.status,'A') = 'A'
AND    k.code_combination_id(+) = rt.code_combination_id
ORDER  BY rt.type, rt.name;

PROMPT >>> 4. Parametro de cancelacion de recibos (write-off) y limites del usuario
SELECT asp.org_id, asp.max_wrtoff_amount max_cancelacion
FROM   ar_system_parameters_all asp WHERE asp.org_id = 83;

SELECT u.user_name, al.currency_code, al.amount_from, al.amount_to, al.document_type
FROM   ar_approval_user_limits al, fnd_user u
WHERE  u.user_id = al.user_id
AND    al.document_type = 'WRTOFF'
AND    u.user_name = FND_GLOBAL.USER_NAME;

PROMPT >>> 5. En PROD/TEST: lotes con ND/NC generada cuyos recibos tienen aplicaciones que no son a facturas (como resolvieron centavos)
SELECT * FROM (
SELECT ab.name lote, cr.receipt_number, ra.status, ra.applied_payment_schedule_id, rt.name actividad, ra.amount_applied,
       TO_CHAR(ra.apply_date,'DD/MM/YYYY') fecha
FROM   ar_batches_all ab, ar_cash_receipt_history_all crh, ar_cash_receipts_all cr,
       ar_receivable_applications_all ra, ar_receivables_trx_all rt
WHERE  ab.org_id = 83
AND    ab.attribute4 IS NOT NULL
AND    ab.batch_date >= ADD_MONTHS(TRUNC(SYSDATE), -12)
AND    crh.batch_id = ab.batch_id AND crh.first_posted_record_flag = 'Y'
AND    cr.cash_receipt_id = crh.cash_receipt_id
AND    ra.cash_receipt_id = cr.cash_receipt_id
AND    ra.display = 'Y'
AND    ra.applied_payment_schedule_id < 0
AND    rt.receivables_trx_id(+) = ra.receivables_trx_id
ORDER  BY ab.batch_date DESC)
WHERE ROWNUM <= 40;

PROMPT ===== FIN =====
SPOOL OFF
