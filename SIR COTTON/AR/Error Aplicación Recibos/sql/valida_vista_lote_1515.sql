-- Validacion de BOLINF.XX_AR_REC_A_APLIC_V para lote 1515 en SIR COTTON (org 995)
SET ECHO OFF
SET FEEDBACK OFF
SET VERIFY OFF
SET DEFINE OFF
SET TIMING OFF
SET SQLBLANKLINES ON
SET TRIMSPOOL ON
SET LINESIZE 300
SET PAGESIZE 5000
SET SERVEROUTPUT ON
WHENEVER SQLERROR CONTINUE
SPOOL "D:\soporte_ebs\SIR COTTON\AR\Error Aplicación Recibos\salidas\valida_vista_lote_1515.txt"

PROMPT >>> 1. Contexto MO
BEGIN
  mo_global.init('AR');
  mo_global.set_policy_context('S', 995);
  dbms_output.put_line('org actual: ' || mo_global.get_current_org_id || ' / modo: ' || mo_global.get_access_mode);
END;
/

PROMPT >>> 2. Recibos visibles por AR_CASH_RECEIPTS en los lotes 1515 (debe dar > 0)
SELECT COUNT(*) recibos_visibles FROM ar_cash_receipts cr
 WHERE cr.cash_receipt_id IN (SELECT cash_receipt_id FROM ar_cash_receipt_history_all WHERE batch_id = 7677799);

PROMPT >>> 3. LOV lote 1515 (deberia quedar solo NEOCYAVO del lote 7677799)
COLUMN customer_name FORMAT A40
COLUMN batch_name FORMAT A12
SELECT batch_name, customer_name, customer_number, batch_id
  FROM bolinf.xx_ar_rec_a_aplic_v
 WHERE batch_name = '1515'
 ORDER BY batch_id, customer_name;

PROMPT ===== FIN =====
SPOOL OFF
