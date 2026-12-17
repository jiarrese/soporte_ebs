/* =====================================================================
   TPR (UO 896) - ROLLBACK del paso2 (restaura desde BOLINF.BKP_MMT_TPR_20261201)
   Solo válido si las 8 transacciones TODAVÍA NO fueron costeadas
   (costed_flag = 'N' y sin filas en MTL_TRANSACTION_ACCOUNTS). F5 en TOAD.
   ===================================================================== */
SET ECHO OFF
SET FEEDBACK OFF
SET VERIFY OFF
SET DEFINE OFF
SET TIMING OFF
SET SQLBLANKLINES ON
SET TRIMSPOOL ON
SET LINESIZE 400
SET SERVEROUTPUT ON SIZE 1000000
WHENEVER SQLERROR CONTINUE
SPOOL "D:\soporte_ebs\TPR\INV\ERROR CONTA\salidas\paso2_rollback_cuenta_err_costeo_tpr.txt"

PROMPT >>> 1. Restauración
DECLARE
  l_mta  NUMBER;
  l_rows NUMBER;
BEGIN
  SELECT COUNT(*) INTO l_mta FROM mtl_transaction_accounts
   WHERE transaction_id BETWEEN 170416066 AND 170416073;
  IF l_mta > 0 THEN
    RAISE_APPLICATION_ERROR(-20010,'Ya hay '||l_mta||' filas en MTA: las transacciones fueron costeadas, no se restaura.');
  END IF;

  UPDATE mtl_material_transactions mmt
     SET (distribution_account_id, transaction_source_id, costed_flag,
          transaction_group_id, error_code, error_explanation, last_update_date) =
         (SELECT b.distribution_account_id, b.transaction_source_id, b.costed_flag,
                 b.transaction_group_id, b.error_code, b.error_explanation, b.last_update_date
            FROM bolinf.bkp_mmt_tpr_20261201 b
           WHERE b.transaction_id = mmt.transaction_id)
   WHERE mmt.transaction_id IN (SELECT transaction_id FROM bolinf.bkp_mmt_tpr_20261201)
     AND mmt.costed_flag = 'N';
  l_rows := SQL%ROWCOUNT;

  IF l_rows = 8 THEN
    COMMIT;
    DBMS_OUTPUT.PUT_LINE('OK: '||l_rows||' filas restauradas. COMMIT realizado.');
  ELSE
    ROLLBACK;
    DBMS_OUTPUT.PUT_LINE('ROLLBACK: se restaurarían '||l_rows||' filas (esperado 8).');
  END IF;
EXCEPTION
  WHEN OTHERS THEN
    ROLLBACK;
    DBMS_OUTPUT.PUT_LINE('ERROR - ROLLBACK: '||SQLERRM);
END;
/

PROMPT >>> 2. Estado final
SELECT transaction_id, transaction_source_id, distribution_account_id, costed_flag, error_code
  FROM mtl_material_transactions
 WHERE transaction_id BETWEEN 170416066 AND 170416073
 ORDER BY transaction_id;

PROMPT ===== FIN =====
SPOOL OFF
