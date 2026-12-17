/* =====================================================================
   TPR (UO 896) - PASO 2: completar cuenta en las 8 transacciones sin cuenta
   y liberarlas para que el Cost Manager las vuelva a tomar.
   Correr SOLO después de revisar la salida de paso1. F5 en TOAD.
   - Backup en BOLINF.BKP_MMT_TPR_20261201
   - Toma la cuenta de las transacciones correctas (170416087..094); si no
     tienen todas la misma cuenta o algo no cierra, NO actualiza y hace ROLLBACK.
   - COMMIT solo si se actualizan exactamente 8 filas.
   Rollback: paso2_rollback (solo sirve ANTES de que el Cost Manager las costee).
   ===================================================================== */
SET ECHO OFF
SET FEEDBACK OFF
SET VERIFY OFF
SET DEFINE OFF
SET TIMING OFF
SET SQLBLANKLINES ON
SET TRIMSPOOL ON
SET LINESIZE 400
SET PAGESIZE 5000
SET SERVEROUTPUT ON SIZE 1000000
WHENEVER SQLERROR CONTINUE
SPOOL "D:\soporte_ebs\TPR\INV\ERROR CONTA\salidas\paso2_fix_cuenta_err_costeo_tpr.txt"

PROMPT >>> 1. Backup de las 8 transacciones a corregir
CREATE TABLE bolinf.bkp_mmt_tpr_20261201 AS
SELECT * FROM mtl_material_transactions
 WHERE transaction_id BETWEEN 170416066 AND 170416073;

SELECT COUNT(*) filas_backup FROM bolinf.bkp_mmt_tpr_20261201;

PROMPT >>> 2. PRE - estado actual
SELECT transaction_id, transaction_source_type_id src_type, transaction_source_id src_id,
       distribution_account_id dist_acct, costed_flag, transaction_group_id, error_code
  FROM mtl_material_transactions
 WHERE transaction_id BETWEEN 170416066 AND 170416073
    OR transaction_id BETWEEN 170416087 AND 170416094
 ORDER BY transaction_id;

PROMPT >>> 2b. PRE - otras transacciones en error de costeo en la org 910
SELECT transaction_id, inventory_item_id, transaction_type_id,
       TO_CHAR(transaction_date,'DD/MM/YYYY HH24:MI') fecha, error_code
  FROM mtl_material_transactions
 WHERE costed_flag = 'E'
   AND organization_id = 910
 ORDER BY transaction_id;

PROMPT >>> 3. Update con validaciones
DECLARE
  l_ccid      NUMBER;
  l_cnt_ccid  NUMBER;
  l_enabled   VARCHAR2(1);
  l_cnt_mta   NUMBER;
  l_cnt_ok    NUMBER;
  l_rows      NUMBER;
BEGIN
  -- Cuenta de las transacciones bien cargadas
  SELECT COUNT(DISTINCT distribution_account_id), MAX(distribution_account_id)
    INTO l_cnt_ccid, l_ccid
    FROM mtl_material_transactions
   WHERE transaction_id BETWEEN 170416087 AND 170416094
     AND distribution_account_id IS NOT NULL;

  IF l_cnt_ccid <> 1 OR l_ccid IS NULL THEN
    RAISE_APPLICATION_ERROR(-20001,'Las transacciones correctas no tienen una única cuenta ('||l_cnt_ccid||'). No se actualiza.');
  END IF;

  SELECT enabled_flag INTO l_enabled FROM gl_code_combinations WHERE code_combination_id = l_ccid;
  IF l_enabled <> 'Y' THEN
    RAISE_APPLICATION_ERROR(-20002,'CCID '||l_ccid||' no habilitado. No se actualiza.');
  END IF;

  -- Las 8 a corregir: sin cuenta, sin costear, sin MTA
  SELECT COUNT(*) INTO l_cnt_ok
    FROM mtl_material_transactions
   WHERE transaction_id BETWEEN 170416066 AND 170416073
     AND organization_id = 910
     AND distribution_account_id IS NULL
     AND costed_flag IN ('N','E')
     AND transaction_source_type_id = 3;

  SELECT COUNT(*) INTO l_cnt_mta
    FROM mtl_transaction_accounts
   WHERE transaction_id BETWEEN 170416066 AND 170416073;

  IF l_cnt_ok <> 8 OR l_cnt_mta <> 0 THEN
    RAISE_APPLICATION_ERROR(-20003,'Validación fallida: candidatas='||l_cnt_ok||' (esperado 8), filas MTA='||l_cnt_mta||' (esperado 0).');
  END IF;

  UPDATE mtl_material_transactions
     SET distribution_account_id = l_ccid,
         transaction_source_id   = NVL(transaction_source_id, l_ccid),
         costed_flag             = 'N',
         transaction_group_id    = NULL,
         error_code              = NULL,
         error_explanation       = NULL,
         last_update_date        = SYSDATE
   WHERE transaction_id BETWEEN 170416066 AND 170416073
     AND organization_id = 910
     AND distribution_account_id IS NULL
     AND costed_flag IN ('N','E')
     AND transaction_source_type_id = 3;

  l_rows := SQL%ROWCOUNT;

  IF l_rows = 8 THEN
    COMMIT;
    DBMS_OUTPUT.PUT_LINE('OK: '||l_rows||' filas actualizadas con CCID '||l_ccid||'. COMMIT realizado.');
  ELSE
    ROLLBACK;
    DBMS_OUTPUT.PUT_LINE('ROLLBACK: se actualizaron '||l_rows||' filas (esperado 8).');
  END IF;
EXCEPTION
  WHEN OTHERS THEN
    ROLLBACK;
    DBMS_OUTPUT.PUT_LINE('ERROR - ROLLBACK: '||SQLERRM);
END;
/

PROMPT >>> 4. POST - estado después del update
SELECT mmt.transaction_id, mmt.transaction_source_id src_id, mmt.distribution_account_id dist_acct,
       gcc.concatenated_segments cuenta, mmt.costed_flag, mmt.transaction_group_id, mmt.error_code
  FROM mtl_material_transactions mmt, gl_code_combinations_kfv gcc
 WHERE mmt.transaction_id BETWEEN 170416066 AND 170416073
   AND gcc.code_combination_id(+) = mmt.distribution_account_id
 ORDER BY mmt.transaction_id;

PROMPT ===== FIN =====
SPOOL OFF
