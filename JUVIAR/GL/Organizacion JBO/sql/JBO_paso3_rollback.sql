-- =====================================================================
-- JUVIAR - Org JBO - ROLLBACK del paso2 (solo si ya se hizo COMMIT y
-- hay que volver atras). Restaura cuentas desde backups BOLINF.
-- Correr ANTES de volver a contabilizar. NO HACE COMMIT.
-- =====================================================================
SET ECHO OFF
SET FEEDBACK OFF
SET VERIFY OFF
SET DEFINE OFF
SET TIMING OFF
SET SQLBLANKLINES ON
SET TRIMSPOOL ON
SET LINESIZE 300
SET PAGESIZE 500
SET SERVEROUTPUT ON
WHENEVER SQLERROR CONTINUE
SPOOL "D:\soporte_ebs\JUVIAR\GL\Organizacion JBO\salidas\JBO_paso3_rollback.txt"

PROMPT >>> 1. Restaurar RRSL
DECLARE v1 NUMBER; v2 NUMBER;
BEGIN
  UPDATE rcv_receiving_sub_ledger r
  SET    r.code_combination_id = (SELECT b.code_combination_id FROM bolinf.bkp_rrsl_jbo_20261105 b
                                  WHERE b.rcv_sub_ledger_id = r.rcv_sub_ledger_id)
  WHERE  r.rcv_sub_ledger_id IN (SELECT rcv_sub_ledger_id FROM bolinf.bkp_rrsl_jbo_20261105);
  v1 := SQL%ROWCOUNT;

  UPDATE rcv_accounting_events a
  SET    (a.debit_account_id, a.credit_account_id) =
         (SELECT b.debit_account_id, b.credit_account_id FROM bolinf.bkp_rae_jbo_20261105 b
          WHERE b.accounting_event_id = a.accounting_event_id)
  WHERE  a.accounting_event_id IN (SELECT accounting_event_id FROM bolinf.bkp_rae_jbo_20261105);
  v2 := SQL%ROWCOUNT;

  DBMS_OUTPUT.PUT_LINE('RRSL restauradas: '||v1||' (esperado 16)');
  DBMS_OUTPUT.PUT_LINE('RAE restauradas : '||v2||' (esperado 8)');
END;
/

PROMPT >>> 2. Verificacion
SELECT r.rcv_transaction_id, r.accounting_line_type, g.concatenated_segments cuenta
FROM   rcv_receiving_sub_ledger r, gl_code_combinations_kfv g
WHERE  r.rcv_sub_ledger_id IN (SELECT rcv_sub_ledger_id FROM bolinf.bkp_rrsl_jbo_20261105)
AND    g.code_combination_id = r.code_combination_id
ORDER  BY r.rcv_transaction_id, r.rcv_sub_ledger_id;

PROMPT *** Revisar y ejecutar COMMIT; o ROLLBACK; ***
PROMPT ===== FIN =====
SPOOL OFF
