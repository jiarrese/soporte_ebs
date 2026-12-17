/* BUYANOR - Pedido 103239 - ROLLBACK paso 7 (restaura transaction_quantity -48.9)
   Salida: D:\soporte_ebs\BUYANOR\OM\Bultos con decimales\salidas\fix_bultos_103239_paso7_rollback.txt */
SET ECHO OFF
SET FEEDBACK OFF
SET VERIFY OFF
SET DEFINE OFF
SET TIMING OFF
SET SQLBLANKLINES ON
SET TRIMSPOOL ON
SET LINESIZE 4000
SET PAGESIZE 50000
SET SERVEROUTPUT ON SIZE UNLIMITED
WHENEVER SQLERROR CONTINUE

SPOOL "D:\soporte_ebs\BUYANOR\OM\Bultos con decimales\salidas\fix_bultos_103239_paso7_rollback.txt"

BEGIN
  dbms_session.set_nls('NLS_TERRITORY','"ARGENTINA"');
  dbms_session.set_nls('NLS_LANGUAGE','"LATIN AMERICAN SPANISH"');
  mo_global.set_policy_context('S', 824);
  fnd_global.apps_initialize(6545,56339,7004);
END;
/

PROMPT >>> 1. Restauracion desde bolinf.bkp_mmt_103239_20261126
BEGIN
  UPDATE mtl_material_transactions t
     SET (transaction_quantity, last_update_date) =
         (SELECT b.transaction_quantity, b.last_update_date
            FROM bolinf.bkp_mmt_103239_20261126 b WHERE b.transaction_id = t.transaction_id)
   WHERE t.transaction_id = 172849206
     AND EXISTS (SELECT 1 FROM bolinf.bkp_mmt_103239_20261126 b WHERE b.transaction_id = t.transaction_id);
  dbms_output.put_line('MTL_MATERIAL_TRANSACTIONS : '||SQL%ROWCOUNT||' (esperado 1)');
END;
/

PROMPT >>> 2. Verificacion (esperado -48.9)
SELECT transaction_id, transaction_quantity, primary_quantity FROM mtl_material_transactions WHERE transaction_id = 172849206;

PROMPT >>> *** SIN COMMIT: revisar y ejecutar COMMIT en esta sesion ***
PROMPT ===== FIN =====
SPOOL OFF
