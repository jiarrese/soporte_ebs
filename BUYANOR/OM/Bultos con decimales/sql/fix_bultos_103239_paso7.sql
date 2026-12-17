/* =====================================================================
   BUYANOR (org 824 / inv 1748) - Pedido 103239 - PASO 7: REMITO impresion
   XXOMINVR imprime ABS(mtl_material_transactions.transaction_quantity).
   Transaccion 172849206 "Salida por Pedido" R-0039-00072025 PH10166
   Cambia SOLO transaction_quantity -48.9 -> -48.
   NO toca primary_quantity, secondary_transaction_quantity, costo,
   mtl_transaction_accounts ni onhand.
   El script NO hace COMMIT. Revisar salida y luego COMMIT / ROLLBACK.
   Rollback posterior: fix_bultos_103239_paso7_rollback.sql
   Salida: D:\soporte_ebs\BUYANOR\OM\Bultos con decimales\salidas\fix_bultos_103239_paso7.txt
   ===================================================================== */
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

SPOOL "D:\soporte_ebs\BUYANOR\OM\Bultos con decimales\salidas\fix_bultos_103239_paso7.txt"

BEGIN
  dbms_session.set_nls('NLS_TERRITORY','"ARGENTINA"');
  dbms_session.set_nls('NLS_LANGUAGE','"LATIN AMERICAN SPANISH"');
  mo_global.set_policy_context('S', 824);
  fnd_global.apps_initialize(6545,56339,7004);
END;
/

PROMPT >>> 1. Backup en BOLINF
CREATE TABLE bolinf.bkp_mmt_103239_20261126 AS
SELECT * FROM mtl_material_transactions WHERE transaction_id = 172849206;
SELECT COUNT(*) filas_backup FROM bolinf.bkp_mmt_103239_20261126;

PROMPT >>> 2. PRE
SELECT transaction_id, transaction_quantity, transaction_uom, primary_quantity,
       secondary_transaction_quantity, actual_cost, costed_flag, waybill_airbill, last_update_date
  FROM mtl_material_transactions WHERE transaction_id = 172849206;

PROMPT >>> 3. Update
BEGIN
  UPDATE mtl_material_transactions
     SET transaction_quantity = -48,
         last_update_date     = SYSDATE
   WHERE transaction_id = 172849206
     AND organization_id = 1748
     AND inventory_item_id = 502185
     AND transaction_quantity = -48.9;
  dbms_output.put_line('MTL_MATERIAL_TRANSACTIONS : '||SQL%ROWCOUNT||' (esperado 1)');
END;
/

PROMPT >>> 4. POST (transaction_quantity -48 ; primary/secundaria/costo sin cambios)
SELECT transaction_id, transaction_quantity, transaction_uom, primary_quantity,
       secondary_transaction_quantity, actual_cost, costed_flag, waybill_airbill, last_update_date
  FROM mtl_material_transactions WHERE transaction_id = 172849206;

PROMPT >>> 5. Control remito: total que imprimira (esperado 514)
SELECT SUM(ABS(transaction_quantity)) total_remito
  FROM mtl_material_transactions
 WHERE organization_id = 1748
   AND waybill_airbill = 'R-0039-00072025'
   AND transaction_quantity < 0;

PROMPT >>> *** SIN COMMIT: revisar y ejecutar COMMIT o ROLLBACK en esta sesion ***
PROMPT ===== FIN =====
SPOOL OFF
