/* =====================================================================
   TPR (UO 896) - PASO 3: verificación después de que corra el Cost Manager
   (esperar unos minutos tras paso2). F5 en TOAD.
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
SPOOL "D:\soporte_ebs\TPR\INV\ERROR CONTA\salidas\paso3_post_costeo_tpr.txt"

PROMPT >>> 1. Estado de costeo de las 16 transacciones
SELECT transaction_id, primary_quantity, distribution_account_id, costed_flag, error_code,
       actual_cost, prior_cost, new_cost
  FROM mtl_material_transactions
 WHERE transaction_id BETWEEN 170416066 AND 170416073
    OR transaction_id BETWEEN 170416087 AND 170416094
 ORDER BY transaction_id;

PROMPT >>> 2. Distribuciones generadas (MTA)
SELECT mta.transaction_id, mta.accounting_line_type, gcc.concatenated_segments cuenta,
       mta.primary_quantity, mta.base_transaction_value
  FROM mtl_transaction_accounts mta, gl_code_combinations_kfv gcc
 WHERE mta.transaction_id BETWEEN 170416066 AND 170416094
   AND gcc.code_combination_id = mta.reference_account
 ORDER BY mta.transaction_id, mta.accounting_line_type;

PROMPT >>> 3. Pendientes / en error que quedan en la org 910
SELECT costed_flag, COUNT(*) cant,
       TO_CHAR(MIN(transaction_date),'DD/MM/YYYY HH24:MI') desde,
       TO_CHAR(MAX(transaction_date),'DD/MM/YYYY HH24:MI') hasta
  FROM mtl_material_transactions
 WHERE costed_flag IN ('N','E')
   AND organization_id = 910
 GROUP BY costed_flag
 ORDER BY 1;

PROMPT >>> 4. Detalle de errores de costeo que queden en la org 910
SELECT transaction_id, inventory_item_id, transaction_type_id, distribution_account_id,
       TO_CHAR(transaction_date,'DD/MM/YYYY HH24:MI') fecha, error_code,
       SUBSTR(error_explanation,1,120) error_expl
  FROM mtl_material_transactions
 WHERE costed_flag = 'E'
   AND organization_id = 910
 ORDER BY transaction_id;

PROMPT >>> 5. Programa con el que se cargaron los vales (program_id 33733) - causa raíz
SELECT fcp.concurrent_program_id, fcp.concurrent_program_name, fcpt.user_concurrent_program_name, fa.application_short_name
  FROM fnd_concurrent_programs fcp, fnd_concurrent_programs_tl fcpt, fnd_application fa
 WHERE fcp.concurrent_program_id = 33733
   AND fcpt.concurrent_program_id = fcp.concurrent_program_id
   AND fcpt.application_id = fcp.application_id
   AND fcpt.language = USERENV('LANG')
   AND fa.application_id = fcp.application_id;

PROMPT ===== FIN =====
SPOOL OFF
