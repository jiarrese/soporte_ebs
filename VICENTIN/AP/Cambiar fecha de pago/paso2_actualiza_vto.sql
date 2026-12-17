-- PASO 2 de 2 - Backup + UPDATE due_date 30/11/2026 -> 27/11/2026 en AP_PAYMENT_SCHEDULES_ALL (org 83). Requiere paso1. Correr con F5.
-- Commitea solo si las filas actualizadas = filas del backup; si no, hace ROLLBACK.
SET ECHO OFF
SET FEEDBACK OFF
SET VERIFY OFF
SET DEFINE OFF
SET TIMING OFF
SET SQLBLANKLINES ON
SET TRIMSPOOL ON
SET LINESIZE 400
SET PAGESIZE 50000
SET SERVEROUTPUT ON SIZE UNLIMITED
WHENEVER SQLERROR CONTINUE
ALTER SESSION SET NLS_DATE_FORMAT = 'DD/MM/YYYY';
SPOOL "D:\soporte_ebs\VICENTIN\AP\Cambiar fecha de pago\salidas\paso2_actualiza_vto.txt"

PROMPT >>> 1. Backup BOLINF.BKP_AP_PAY_SCHED_20261127
CREATE TABLE bolinf.bkp_ap_pay_sched_20261127 AS
SELECT ps.*
  FROM ap_payment_schedules_all ps
 WHERE ps.org_id = 83
   AND TRUNC(ps.due_date) = DATE '2026-11-30'
   AND NVL(ps.payment_status_flag,'N') <> 'Y'
   AND ps.invoice_id IN (SELECT ai.invoice_id
           FROM ap_invoices_all ai, bolinf.xx_ap_cambio_vto_20261127 s
          WHERE ai.org_id = 83
            AND ai.invoice_num = s.invoice_num
            AND ai.cancelled_date IS NULL
            AND (SELECT COUNT(*) FROM ap_invoices_all a2
                  WHERE a2.org_id = 83 AND a2.invoice_num = s.invoice_num
                    AND a2.cancelled_date IS NULL) = 1);

PROMPT >>> 2. Pre-chequeo: cuotas en backup
SELECT COUNT(*) cuotas, COUNT(DISTINCT invoice_id) facturas, SUM(amount_remaining) saldo
  FROM bolinf.bkp_ap_pay_sched_20261127;

PROMPT >>> 3. UPDATE + COMMIT condicionado
DECLARE
  v_esperadas NUMBER;
  v_upd       NUMBER;
BEGIN
  SELECT COUNT(*) INTO v_esperadas FROM bolinf.bkp_ap_pay_sched_20261127;

  UPDATE ap_payment_schedules_all ps
     SET ps.due_date         = DATE '2026-11-27',
         ps.last_update_date = SYSDATE
   WHERE ps.org_id = 83
     AND TRUNC(ps.due_date) = DATE '2026-11-30'
     AND (ps.invoice_id, ps.payment_num) IN
         (SELECT b.invoice_id, b.payment_num FROM bolinf.bkp_ap_pay_sched_20261127 b);
  v_upd := SQL%ROWCOUNT;

  IF v_upd = v_esperadas AND v_esperadas > 0 THEN
    COMMIT;
    DBMS_OUTPUT.PUT_LINE('OK - COMMIT. Cuotas actualizadas: ' || v_upd);
  ELSE
    ROLLBACK;
    DBMS_OUTPUT.PUT_LINE('ROLLBACK - esperadas ' || v_esperadas || ' / actualizadas ' || v_upd);
  END IF;
END;
/

PROMPT >>> 4. Post-chequeo: due_date actual de las cuotas del backup
SELECT TO_CHAR(ps.due_date,'DD/MM/YYYY') due_date_actual, COUNT(*) cuotas, SUM(ps.amount_remaining) saldo
  FROM ap_payment_schedules_all ps, bolinf.bkp_ap_pay_sched_20261127 b
 WHERE ps.invoice_id = b.invoice_id AND ps.payment_num = b.payment_num
 GROUP BY TO_CHAR(ps.due_date,'DD/MM/YYYY');

PROMPT >>> 5. Detalle
SELECT ai.invoice_num, sup.vendor_name, ps.payment_num,
       b.due_date due_ant, ps.due_date due_nueva, ps.amount_remaining
  FROM ap_payment_schedules_all ps, bolinf.bkp_ap_pay_sched_20261127 b,
       ap_invoices_all ai, ap_suppliers sup
 WHERE ps.invoice_id = b.invoice_id AND ps.payment_num = b.payment_num
   AND ai.invoice_id = ps.invoice_id AND sup.vendor_id = ai.vendor_id
 ORDER BY sup.vendor_name, ai.invoice_num, ps.payment_num;

PROMPT ===== FIN =====
SPOOL OFF
