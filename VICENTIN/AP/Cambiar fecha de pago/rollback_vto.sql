-- ROLLBACK - restaura due_date desde BOLINF.BKP_AP_PAY_SCHED_20261127. Solo si hay que volver atras.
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
SPOOL "D:\soporte_ebs\VICENTIN\AP\Cambiar fecha de pago\salidas\rollback_vto.txt"

PROMPT >>> Restaura due_date
UPDATE ap_payment_schedules_all ps
   SET (ps.due_date, ps.last_update_date) =
       (SELECT b.due_date, SYSDATE FROM bolinf.bkp_ap_pay_sched_20261127 b
         WHERE b.invoice_id = ps.invoice_id AND b.payment_num = ps.payment_num)
 WHERE (ps.invoice_id, ps.payment_num) IN
       (SELECT b.invoice_id, b.payment_num FROM bolinf.bkp_ap_pay_sched_20261127 b);
SELECT TO_CHAR(ps.due_date,'DD/MM/YYYY') due_date, COUNT(*) cuotas
  FROM ap_payment_schedules_all ps, bolinf.bkp_ap_pay_sched_20261127 b
 WHERE ps.invoice_id = b.invoice_id AND ps.payment_num = b.payment_num
 GROUP BY TO_CHAR(ps.due_date,'DD/MM/YYYY');
PROMPT Si OK ejecutar COMMIT;
PROMPT ===== FIN =====
SPOOL OFF
