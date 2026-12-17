/* =====================================================================
   TPR (UO 896) - Transacciones de gasoil sin cuenta -> CST_NO_TXN_INVALID_ACCOUNT
   PASO 1: Diagnóstico (solo SELECT). Correr con F5 en TOAD.
   Orden: paso1_diag -> (revisar salida) -> paso2_fix -> paso3_post
   Sin cuenta : 170416066..170416073
   Correctas  : 170416087..170416094 (cuenta 08.90704009.35.35007.3690.00)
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
WHENEVER SQLERROR CONTINUE
SPOOL "D:\soporte_ebs\TPR\INV\ERROR CONTA\salidas\paso1_diag_err_costeo_tpr.txt"

PROMPT >>> 1. Organizaciones de inventario de la UO 896 y método de costeo
SELECT ood.organization_id, ood.organization_code, ood.organization_name,
       mp.primary_cost_method, mp.default_cost_group_id
  FROM org_organization_definitions ood, mtl_parameters mp
 WHERE ood.operating_unit = 896
   AND mp.organization_id = ood.organization_id;

PROMPT >>> 2. Las 16 transacciones (sin cuenta y correctas)
SELECT mmt.transaction_id, mmt.organization_id, msi.segment1 articulo,
       mmt.transaction_type_id, mtt.transaction_type_name, mmt.transaction_source_type_id src_type,
       mmt.transaction_source_id src_id, mmt.distribution_account_id dist_acct,
       gcc.concatenated_segments cuenta_dist,
       mmt.primary_quantity, mmt.transaction_uom, mmt.subinventory_code, mmt.locator_id,
       mmt.reason_id, mtr.reason_name, mmt.transaction_reference,
       mmt.costed_flag, mmt.transaction_group_id, mmt.error_code,
       SUBSTR(mmt.error_explanation,1,120) error_expl,
       TO_CHAR(mmt.transaction_date,'DD/MM/YYYY HH24:MI:SS') fecha_txn,
       TO_CHAR(mmt.creation_date,'DD/MM/YYYY HH24:MI:SS') fecha_crea,
       fu.user_name creado_por, mmt.source_code, mmt.program_id, mmt.acct_period_id
  FROM mtl_material_transactions mmt, mtl_system_items_b msi, mtl_transaction_types mtt,
       mtl_transaction_reasons mtr, gl_code_combinations_kfv gcc, fnd_user fu
 WHERE mmt.transaction_id BETWEEN 170416066 AND 170416094
   AND msi.inventory_item_id = mmt.inventory_item_id
   AND msi.organization_id   = mmt.organization_id
   AND mtt.transaction_type_id = mmt.transaction_type_id
   AND mtr.reason_id(+) = mmt.reason_id
   AND gcc.code_combination_id(+) = mmt.distribution_account_id
   AND fu.user_id(+) = mmt.created_by
 ORDER BY mmt.transaction_id;

PROMPT >>> 3. Cuenta en transaction_source_id (para tipo origen Account = 3)
SELECT mmt.transaction_id, mmt.transaction_source_id, gcc.concatenated_segments cuenta_src
  FROM mtl_material_transactions mmt, gl_code_combinations_kfv gcc
 WHERE mmt.transaction_id BETWEEN 170416066 AND 170416094
   AND gcc.code_combination_id(+) = mmt.transaction_source_id
 ORDER BY mmt.transaction_id;

PROMPT >>> 4. CCID de la cuenta 08.90704009.35.35007.3690.00
SELECT code_combination_id, concatenated_segments, enabled_flag,
       detail_posting_allowed, start_date_active, end_date_active
  FROM gl_code_combinations_kfv
 WHERE concatenated_segments = '08.90704009.35.35007.3690.00';

PROMPT >>> 5. Distribuciones contables ya generadas (MTA) para las 16
SELECT transaction_id, accounting_line_type, reference_account, base_transaction_value, gl_batch_id
  FROM mtl_transaction_accounts
 WHERE transaction_id BETWEEN 170416066 AND 170416094
 ORDER BY transaction_id;

PROMPT >>> 6. Pendientes / en error de costeo en las orgs de la UO 896 (por estado)
SELECT mmt.organization_id, mmt.costed_flag, COUNT(*) cant,
       TO_CHAR(MIN(mmt.transaction_date),'DD/MM/YYYY HH24:MI') desde,
       TO_CHAR(MAX(mmt.transaction_date),'DD/MM/YYYY HH24:MI') hasta
  FROM mtl_material_transactions mmt
 WHERE mmt.costed_flag IN ('N','E')
   AND mmt.organization_id IN (SELECT organization_id FROM org_organization_definitions WHERE operating_unit = 896)
 GROUP BY mmt.organization_id, mmt.costed_flag
 ORDER BY 1,2;

PROMPT >>> 7. Detalle de TODAS las transacciones en error de costeo en la UO 896
SELECT mmt.transaction_id, mmt.organization_id, msi.segment1 articulo, mmt.transaction_type_id,
       mmt.transaction_source_type_id, mmt.distribution_account_id,
       TO_CHAR(mmt.transaction_date,'DD/MM/YYYY HH24:MI') fecha, mmt.error_code,
       SUBSTR(mmt.error_explanation,1,120) error_expl
  FROM mtl_material_transactions mmt, mtl_system_items_b msi
 WHERE mmt.costed_flag = 'E'
   AND mmt.organization_id IN (SELECT organization_id FROM org_organization_definitions WHERE operating_unit = 896)
   AND msi.inventory_item_id = mmt.inventory_item_id
   AND msi.organization_id   = mmt.organization_id
 ORDER BY mmt.transaction_id;

PROMPT >>> 8. Definición del tipo de transacción usado
SELECT DISTINCT mtt.transaction_type_id, mtt.transaction_type_name, mtt.transaction_source_type_id,
       mtt.transaction_action_id, mtt.user_defined_flag, mtt.type_class, mtt.disable_date,
       mtt.attribute_category, mtt.attribute1, mtt.attribute2, mtt.attribute3
  FROM mtl_transaction_types mtt, mtl_material_transactions mmt
 WHERE mmt.transaction_id BETWEEN 170416066 AND 170416094
   AND mtt.transaction_type_id = mmt.transaction_type_id;

PROMPT >>> 9. Interfaz / pendientes del mismo artículo (por si quedó algo colgado)
SELECT 'MTI' origen, transaction_interface_id id, process_flag, lock_flag, error_code,
       SUBSTR(error_explanation,1,100) err, transaction_quantity, distribution_account_id
  FROM mtl_transactions_interface
 WHERE inventory_item_id IN (SELECT inventory_item_id FROM mtl_material_transactions WHERE transaction_id = 170416066)
UNION ALL
SELECT 'MMTT', transaction_temp_id, process_flag, lock_flag, error_code,
       SUBSTR(error_explanation,1,100), transaction_quantity, distribution_account_id
  FROM mtl_material_transactions_temp
 WHERE inventory_item_id IN (SELECT inventory_item_id FROM mtl_material_transactions WHERE transaction_id = 170416066);

PROMPT >>> 10. Estado de períodos de inventario Nov/Dic 2026 en las orgs de la UO 896
SELECT oap.organization_id, oap.acct_period_id, oap.period_name, oap.open_flag,
       TO_CHAR(oap.period_start_date,'DD/MM/YYYY') desde, TO_CHAR(oap.schedule_close_date,'DD/MM/YYYY') hasta
  FROM org_acct_periods oap
 WHERE oap.organization_id IN (SELECT organization_id FROM org_organization_definitions WHERE operating_unit = 896)
   AND oap.period_start_date >= TO_DATE('01/11/2026','DD/MM/YYYY')
   AND oap.period_start_date <  TO_DATE('01/01/2027','DD/MM/YYYY')
 ORDER BY 1,3;

PROMPT >>> 11. Stock en mano del artículo (MOQD) por subinventario
SELECT moqd.organization_id, moqd.subinventory_code, moqd.locator_id, SUM(moqd.primary_transaction_quantity) cant
  FROM mtl_onhand_quantities_detail moqd
 WHERE moqd.inventory_item_id IN (SELECT inventory_item_id FROM mtl_material_transactions WHERE transaction_id = 170416066)
   AND moqd.organization_id   IN (SELECT organization_id FROM mtl_material_transactions WHERE transaction_id = 170416066)
 GROUP BY moqd.organization_id, moqd.subinventory_code, moqd.locator_id;

PROMPT >>> 12. Cost Manager: últimas ejecuciones
SELECT * FROM (
 SELECT fcr.request_id, fcp.concurrent_program_name, fcr.phase_code, fcr.status_code,
        TO_CHAR(fcr.actual_start_date,'DD/MM/YYYY HH24:MI') inicio, SUBSTR(fcr.completion_text,1,100) txt
   FROM fnd_concurrent_requests fcr, fnd_concurrent_programs fcp
  WHERE fcp.concurrent_program_id = fcr.concurrent_program_id
    AND fcp.application_id = fcr.program_application_id
    AND fcp.concurrent_program_name IN ('CMCCTM','CMCACW','CMCMCW')
  ORDER BY fcr.request_id DESC) WHERE ROWNUM <= 10;

PROMPT ===== FIN =====
SPOOL OFF
