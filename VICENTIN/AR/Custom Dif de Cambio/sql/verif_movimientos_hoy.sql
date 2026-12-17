-- verif_movimientos_hoy.sql
-- Custom Dif. de Cambio -> cuentas de ingreso de las facturas aplicadas (Vicentin, org 83)
-- Correr en TAAA1I con F5 (Ejecutar secuencia de comandos) en TOAD.
-- Verifica si la custom grabo algo hoy (aplicaciones, ND/NC, ajustes, lotes). Solo SELECT.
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
SPOOL "D:\soporte_ebs\VICENTIN\AR\Custom Dif de Cambio\salidas\verif_movimientos_hoy.txt"

BEGIN
  dbms_session.set_nls('NLS_TERRITORY','"ARGENTINA"');
  dbms_session.set_nls('NLS_LANGUAGE','"LATIN AMERICAN SPANISH"');
  mo_global.set_policy_context('M', NULL);
END;
/

PROMPT >>> 1. Lote 54449 (el que aparecio en pantalla)
SELECT ab.batch_id, ab.org_id, ab.name, TO_CHAR(ab.batch_date,'DD/MM/YYYY') fecha, ab.currency_code, ab.status,
       ab.attribute4, ab.attribute9, ab.attribute10, TO_CHAR(ab.last_update_date,'DD/MM/YYYY HH24:MI') ult_modif
FROM   ar_batches_all ab
WHERE  ab.name IN ('54449','206946');

PROMPT >>> 2. Aplicaciones creadas o modificadas hoy (todas las orgs)
SELECT ra.org_id, ra.receivable_application_id, cr.receipt_number, t.trx_number, ra.status, ra.display, ra.amount_applied,
       TO_CHAR(ra.creation_date,'DD/MM HH24:MI') creada, TO_CHAR(ra.last_update_date,'DD/MM HH24:MI') modif, u.user_name
FROM   ar_receivable_applications_all ra, ar_cash_receipts_all cr, ra_customer_trx_all t, fnd_user u
WHERE  ra.last_update_date >= TRUNC(SYSDATE)
AND    cr.cash_receipt_id(+) = ra.cash_receipt_id
AND    t.customer_trx_id(+) = ra.applied_customer_trx_id
AND    u.user_id = ra.last_updated_by
ORDER  BY ra.last_update_date;

PROMPT >>> 3. Recibo 290311 y sus aplicaciones
SELECT cr.org_id, cr.cash_receipt_id, cr.receipt_number, cr.currency_code, cr.amount, ra.status, ra.display, t.trx_number,
       ra.amount_applied, TO_CHAR(ra.creation_date,'DD/MM/YYYY HH24:MI') creada, TO_CHAR(ra.last_update_date,'DD/MM/YYYY HH24:MI') modif
FROM   ar_cash_receipts_all cr, ar_receivable_applications_all ra, ra_customer_trx_all t
WHERE  cr.receipt_number = '290311'
AND    ra.cash_receipt_id = cr.cash_receipt_id
AND    t.customer_trx_id(+) = ra.applied_customer_trx_id
ORDER  BY ra.receivable_application_id;

PROMPT >>> 4. Transacciones creadas hoy (ND/NC y otras)
SELECT t.org_id, t.customer_trx_id, t.trx_number, ty.name tipo, t.invoice_currency_code, TO_CHAR(t.creation_date,'DD/MM HH24:MI') creada, u.user_name
FROM   ra_customer_trx_all t, ra_cust_trx_types_all ty, fnd_user u
WHERE  t.creation_date >= TRUNC(SYSDATE)
AND    ty.cust_trx_type_id = t.cust_trx_type_id AND ty.org_id = t.org_id
AND    u.user_id = t.created_by
ORDER  BY t.creation_date;

PROMPT >>> 5. Ajustes creados hoy
SELECT a.org_id, a.adjustment_number, t.trx_number, a.amount, a.status, TO_CHAR(a.creation_date,'DD/MM HH24:MI') creado
FROM   ar_adjustments_all a, ra_customer_trx_all t
WHERE  a.creation_date >= TRUNC(SYSDATE)
AND    t.customer_trx_id = a.customer_trx_id
ORDER  BY a.creation_date;

PROMPT ===== FIN =====
SPOOL OFF
