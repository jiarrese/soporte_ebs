-- =====================================================================
-- Fix FC A-0056-00137631 (customer_trx_id 4674803, org 83)
-- Problema v2: tras completar de nuevo, se volvio a sumar 4753.43 al remaining
--           (PS 6058071: ADO 9692.8, ADR 14446.23, AMOUNT_APPLIED -4753.43).
-- Fix: restituir remaining = original y limpiar AMOUNT_APPLIED,
--      para poder incompletar desde la pantalla.
-- Backup: BOLINF.BKP_APS_4674803_20261124B
-- El script NO hace COMMIT. Revisar el POST en la salida y despues
-- ejecutar COMMIT (o ROLLBACK) en la misma sesion de TOAD.
-- =====================================================================
SET ECHO OFF
SET FEEDBACK OFF
SET VERIFY OFF
SET DEFINE OFF
SET TIMING OFF
SET SQLBLANKLINES ON
SET TRIMSPOOL ON
SET LINESIZE 400
SET PAGESIZE 200
WHENEVER SQLERROR CONTINUE

SPOOL "D:\soporte_ebs\VICENTIN\AR\Importe en comprobante\salidas\fix_ps_A-0056-00137631_v2.txt"

PROMPT >>> 1. Backup del payment schedule
CREATE TABLE bolinf.bkp_aps_4674803_20261124b AS
SELECT * FROM ar_payment_schedules_all
 WHERE customer_trx_id = 4674803;

SELECT COUNT(*) filas_backup FROM bolinf.bkp_aps_4674803_20261124b;

PROMPT >>> 2. Chequeo previo: sin aplicaciones / ajustes / contabilizacion
SELECT (SELECT COUNT(*) FROM ar_receivable_applications_all
         WHERE applied_customer_trx_id = 4674803 OR customer_trx_id = 4674803) apps,
       (SELECT COUNT(*) FROM ar_adjustments_all WHERE customer_trx_id = 4674803) adjs,
       (SELECT COUNT(*) FROM ra_cust_trx_line_gl_dist_all
         WHERE customer_trx_id = 4674803 AND posting_control_id <> -3) dist_posteadas
  FROM dual;

PROMPT >>> 3. PRE
SELECT payment_schedule_id, status, amount_due_original ado, amount_due_remaining adr,
       amount_line_items_original lin_orig, amount_line_items_remaining lin_rem,
       tax_original tax_orig, tax_remaining tax_rem, amount_applied,
       acctd_amount_due_remaining acctd_adr, exchange_rate
  FROM ar_payment_schedules_all
 WHERE customer_trx_id = 4674803;

PROMPT >>> 4. UPDATE
UPDATE ar_payment_schedules_all ps
   SET ps.amount_due_remaining        = ps.amount_due_original,
       ps.amount_line_items_remaining = ps.amount_line_items_original,
       ps.tax_remaining               = ps.tax_original,
       ps.amount_applied              = NULL,
       ps.acctd_amount_due_remaining  = (SELECT d.acctd_amount
                                           FROM ra_cust_trx_line_gl_dist_all d
                                          WHERE d.customer_trx_id = ps.customer_trx_id
                                            AND d.account_class = 'REC'
                                            AND d.latest_rec_flag = 'Y'),
       ps.last_update_date            = SYSDATE
 WHERE ps.customer_trx_id     = 4674803
   AND ps.payment_schedule_id = 6058071
   AND ps.amount_due_remaining = 14446.23;


PROMPT >>> 5. POST (esperado: ADR 9692.8 / LIN_REM 7513.8 / TAX_REM 2179 / APPLIED null / ACCTD_ADR = REC acctd)
SELECT ps.payment_schedule_id, ps.status, ps.amount_due_original ado, ps.amount_due_remaining adr,
       ps.amount_line_items_remaining lin_rem, ps.tax_remaining tax_rem, ps.amount_applied,
       ps.acctd_amount_due_remaining acctd_adr,
       (SELECT d.acctd_amount FROM ra_cust_trx_line_gl_dist_all d
         WHERE d.customer_trx_id = ps.customer_trx_id
           AND d.account_class = 'REC' AND d.latest_rec_flag = 'Y') rec_acctd,
       CASE WHEN ps.amount_due_remaining = ps.amount_due_original
             AND ps.amount_line_items_remaining = ps.amount_line_items_original
             AND ps.tax_remaining = ps.tax_original
            THEN 'OK' ELSE 'REVISAR' END control
  FROM ar_payment_schedules_all ps
 WHERE ps.customer_trx_id = 4674803;

PROMPT >>> Si POST = OK -> ejecutar COMMIT en la misma sesion. Si no, ROLLBACK
PROMPT >>> Rollback post-commit (si hiciera falta):
PROMPT UPDATE ar_payment_schedules_all ps SET (amount_due_remaining, amount_line_items_remaining, tax_remaining, amount_applied, acctd_amount_due_remaining, last_update_date) = (SELECT b.amount_due_remaining, b.amount_line_items_remaining, b.tax_remaining, b.amount_applied, b.acctd_amount_due_remaining, b.last_update_date FROM bolinf.bkp_aps_4674803_20261124b b WHERE b.payment_schedule_id = ps.payment_schedule_id) WHERE ps.payment_schedule_id = 6058071;

PROMPT ===== FIN =====
SPOOL OFF
