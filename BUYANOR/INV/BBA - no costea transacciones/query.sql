BEGIN
    dbms_session.set_nls ('NLS_TERRITORY', '"ARGENTINA"');
    dbms_session.set_nls ('NLS_LANGUAGE', '"LATIN AMERICAN SPANISH"');
    mo_global.set_policy_context ('S', 824);
    fnd_global.apps_initialize(6545,56339,7004);  -- AR   
END;

select *
from mtl_parameters
where organization_code = 'BBA'

SELECT mmt.transaction_id, msi.segment1 item_code, mmt.transaction_date,
       mmt.transaction_quantity, mmt.actual_cost, mmt.costed_flag,
       mmt.transaction_source_type_id, mmt.opm_costed_flag
FROM mtl_material_transactions mmt
JOIN mtl_system_items_b msi ON msi.inventory_item_id = mmt.inventory_item_id
                             AND msi.organization_id = mmt.organization_id
WHERE mmt.organization_id = 1686
  AND mmt.transaction_date BETWEEN TO_DATE('01/06/2026','DD/MM/YYYY') AND TO_DATE('30/06/2026','DD/MM/YYYY')+1
  AND NVL(mmt.opm_costed_flag,'N') != 'Y'
ORDER BY mmt.transaction_date;


SELECT fcr.request_id, fcr.requested_by, fcr.request_date,
       fcpt.user_concurrent_program_name,
       fcr.phase_code, fcr.status_code, fcr.actual_completion_date
FROM fnd_concurrent_requests fcr
JOIN fnd_concurrent_programs_tl fcpt ON fcpt.concurrent_program_id = fcr.concurrent_program_id
                                      AND fcpt.language = USERENV('LANG')
WHERE fcpt.user_concurrent_program_name LIKE '%Cost%'
  AND fcr.request_date >= TO_DATE('01/06/2026','DD/MM/YYYY')
ORDER BY fcr.request_date DESC
FETCH FIRST 20 ROWS ONLY;


SELECT *
FROM gmf_period_statuses
WHERE organization_id = 1686
ORDER BY period_start_date DESC;

-- Columnas reales de la tabla que asumí mal
SELECT column_name, data_type
FROM all_tab_columns
WHERE table_name = 'GMF_PERIOD_STATUSES'
ORDER BY column_id;

-- Por si el nombre de tabla tampoco es el correcto para tu instalación
SELECT table_name
FROM all_tables
WHERE table_name LIKE '%PERIOD_STAT%'
   OR table_name LIKE 'GMF_%PERIOD%';
   
   
SELECT fcr.request_id, fcpt.user_concurrent_program_name,
       fcr.request_date, fcr.actual_start_date, fcr.actual_completion_date,
       fcr.phase_code, fcr.status_code
FROM fnd_concurrent_requests fcr
JOIN fnd_concurrent_programs_tl fcpt ON fcpt.concurrent_program_id = fcr.concurrent_program_id
                                      AND fcpt.language = USERENV('LANG')
WHERE fcr.request_date BETWEEN TO_DATE('01/06/2026','DD/MM/YYYY') AND TO_DATE('13/07/2026','DD/MM/YYYY')
  AND (UPPER(fcpt.user_concurrent_program_name) LIKE '%COST%'
    OR UPPER(fcpt.user_concurrent_program_name) LIKE '%COSTE%'
    OR UPPER(fcpt.user_concurrent_program_name) LIKE '%GMF%'
    OR UPPER(fcpt.user_concurrent_program_name) LIKE '%ACTUAL%')
ORDER BY fcr.request_date DESC;


SELECT table_name
FROM all_tab_columns a
WHERE column_name = 'LEGAL_ENTITY_ID'
  AND EXISTS (
    SELECT 1 FROM all_tab_columns b
    WHERE b.table_name = a.table_name
      AND b.column_name = 'ORGANIZATION_ID'
  )
  AND (a.table_name LIKE 'GMF%' OR a.table_name LIKE 'CST%' OR a.table_name LIKE 'HR_%ORG%');
  
  
  SELECT table_name FROM all_tables WHERE table_name LIKE 'GMF_COST_TYPES%' OR table_name LIKE 'CM_CST%';
  

SELECT COUNT(*), MIN(transaction_date), MAX(transaction_date)
FROM mtl_material_transactions
WHERE organization_id = 1686
  AND transaction_date BETWEEN TO_DATE('01/06/2026','DD/MM/YYYY') AND TO_DATE('01/07/2026','DD/MM/YYYY')
  AND NVL(opm_costed_flag,'N') != 'Y';  
  
  SELECT column_name FROM all_tab_columns
WHERE table_name = 'GMF_ORGANIZATION_DEFINITIONS'
ORDER BY column_id;

SELECT *
FROM gmf_organization_definitions
WHERE organization_id = 1686;

SELECT DISTINCT table_name
FROM all_tab_columns
WHERE column_name = 'COST_TYPE_ID'
  AND table_name LIKE 'GMF%'
ORDER BY table_name;

SELECT organization_id, organization_code, process_enabled_flag
FROM mtl_parameters
WHERE organization_id = 1686;

SELECT fcp.concurrent_process_id, fcp.process_status_code,
       fcq.concurrent_queue_name, fcqt.user_concurrent_queue_name
FROM fnd_concurrent_processes fcp
JOIN fnd_concurrent_queues fcq ON fcq.concurrent_queue_id = fcp.concurrent_queue_id
JOIN fnd_concurrent_queues_tl fcqt ON fcqt.concurrent_queue_id = fcq.concurrent_queue_id
                                    AND fcqt.language = USERENV('LANG')
WHERE UPPER(fcqt.user_concurrent_queue_name) LIKE '%COST%';


SELECT transaction_id, error_code, error_explanation
FROM mtl_material_transactions
WHERE transaction_id IN (
  171640487,171640486,171640481,171640482,171640585,171640557,171640589,
  171640575,171640597,171640532,171640586,171640558,171640512,171640584,
  171640553,171640535,171640574
)
AND (error_code IS NOT NULL OR error_explanation IS NOT NULL);


SELECT fcr.request_id, fcr.request_date, fcp.concurrent_program_name,
       fcr.phase_code, fcr.status_code,
       fcr.actual_start_date, fcr.actual_completion_date
FROM fnd_concurrent_requests fcr, fnd_concurrent_programs fcp
WHERE fcp.application_id = 702  -- INV
  AND fcp.concurrent_program_name IN ('CMCTCM','CMCMCW','CMCACW','CMCLCW')
  AND fcr.concurrent_program_id = fcp.concurrent_program_id
  AND fcr.program_application_id = 702
ORDER BY fcr.request_date DESC
FETCH FIRST 20 ROWS ONLY;


SELECT organization_id, costed_flag, COUNT(*)
FROM mtl_material_transactions
WHERE costed_flag IS NOT NULL
GROUP BY organization_id, costed_flag
ORDER BY organization_id;

SELECT organization_id, organization_code, primary_cost_method
FROM mtl_parameters
WHERE organization_id IN (1686, 1302, -1770);


SELECT fcr.request_id, fcr.request_date, fcr.phase_code, fcr.status_code,
       fcr.actual_start_date, fcr.actual_completion_date
FROM fnd_concurrent_requests fcr, fnd_concurrent_programs fcp
WHERE fcp.application_id = 702
  AND fcp.concurrent_program_name = 'CMCTCM'
  AND fcr.concurrent_program_id = fcp.concurrent_program_id
  AND fcr.program_application_id = 702
ORDER BY fcr.request_date DESC
FETCH FIRST 10 ROWS ONLY;


SELECT fcr.request_id, fcr.request_date, fcr.phase_code, fcr.status_code,
       fcr.actual_start_date, fcr.actual_completion_date
FROM fnd_concurrent_requests fcr, fnd_concurrent_programs fcp
WHERE fcp.application_id = 702
  AND fcp.concurrent_program_name = 'CMCMCW'
  AND fcr.concurrent_program_id = fcp.concurrent_program_id
  AND fcr.program_application_id = 702
ORDER BY fcr.request_date DESC
FETCH FIRST 10 ROWS ONLY;


SELECT request_id, argument_text
FROM fnd_concurrent_requests
WHERE request_id IN (216366775, 216366770, 216366764, 216366760)
ORDER BY request_id;

-- Y el argument_text del propio CMCTCM maestro
SELECT request_id, argument_text, description
FROM fnd_concurrent_requests
WHERE request_id = 179973399;


SELECT organization_id, costed_flag, COUNT(*)
FROM mtl_material_transactions
WHERE organization_id = 1686
GROUP BY organization_id, costed_flag;

SELECT DISTINCT mmt.inventory_item_id, msi.segment1 item_code
FROM mtl_material_transactions mmt
JOIN mtl_system_items_b msi ON msi.inventory_item_id = mmt.inventory_item_id
                             AND msi.organization_id = mmt.organization_id
WHERE mmt.transaction_id IN (
  171640487,171640486,171640481,171640482,171640585,171640557,171640589,
  171640575,171640597,171640532,171640586,171640558,171640512,171640584,
  171640553,171640535,171640574
);

SELECT layer_id, inventory_item_id, organization_id, layer_quantity, unit_cost, transaction_id
FROM cst_fifo_lifo_costs
WHERE organization_id = 1686
  AND inventory_item_id IN (4116611
,4043242
,4042248
,4042249
,4116612
,4043240
,4042250
)
ORDER BY inventory_item_id, transaction_id;

SELECT cql.layer_id, cql.inventory_item_id, msi.segment1 item_code,
       cql.organization_id, cql.cost_group_id,
       cil.layer_quantity, cil.unit_cost, cil.transaction_id
FROM cst_quantity_layers cql
JOIN cst_inv_layers cil ON cil.layer_id = cql.layer_id
JOIN mtl_system_items_b msi ON msi.inventory_item_id = cql.inventory_item_id
                             AND msi.organization_id = cql.organization_id
WHERE cql.organization_id = 1686
  AND cql.inventory_item_id IN (4116611,4043242,4042248,4042249,4116612,4043240,4042250)
ORDER BY cql.inventory_item_id, cil.transaction_id;


SELECT inventory_item_id, SUM(transaction_quantity) onhand_total
FROM mtl_onhand_quantities_detail
WHERE organization_id = 1686
  AND inventory_item_id IN (4116611,4043242,4042248,4042249,4116612,4043240,4042250)
GROUP BY inventory_item_id;


SELECT column_name, data_type
FROM all_tab_columns
WHERE table_name = 'CST_INV_LAYERS'
ORDER BY column_id;

SELECT column_name, data_type
FROM all_tab_columns
WHERE table_name = 'CST_QUANTITY_LAYERS'
ORDER BY column_id;

SELECT table_name FROM all_tables WHERE table_name LIKE 'CST_%LAYER%';


SELECT inventory_item_id, COUNT(*) num_capas, SUM(layer_quantity) qty_en_capas
FROM cst_quantity_layers
WHERE organization_id = 1686
  AND inventory_item_id IN (4116611,4043242,4042248,4042249,4116612,4043240,4042250)
GROUP BY inventory_item_id;


select *
from AP_LOOKUPS_values

-- Detalle completo de la transacción #171640481
SELECT transaction_id, inventory_item_id, transaction_type_id, transaction_action_id,
       transaction_source_type_id, transaction_source_id, transaction_source_name,
       transaction_quantity, transaction_uom, transaction_date, costed_flag
FROM mtl_material_transactions
WHERE transaction_id = 171640481;

-- ¿Tiene costo definido el ítem (4042248 / ALGODO_01_0008) en el cost type que usa la org?
SELECT organization_id, inventory_item_id, cost_type_id, item_cost
FROM cst_item_costs
WHERE organization_id = 1686
  AND inventory_item_id = 4042248;
  
  
  select *
  from fnd_lookup_values
  where lookup_code = 'CH_BIENES_SERVICIOS'
  
  select *
  from fnd_application
  where application_id = 201
  
  
  SELECT transaction_type_id, transaction_type_name
FROM mtl_transaction_types
WHERE transaction_type_id = 2109;

SELECT transaction_action_id, action_name
FROM mtl_transaction_action
WHERE transaction_action_id = 27;

SELECT transaction_source_type_id, transaction_source_type_name
FROM mtl_txn_source_types
WHERE transaction_source_type_id = 6;


SELECT *
FROM mtl_generic_dispositions
WHERE disposition_id = 3946;


select *
from gl_code_combinations
where code_combination_id = 1754495


SELECT code_combination_id, chart_of_accounts_id, enabled_flag,
       start_date_active, end_date_active,
       segment1, segment2, segment3, segment4, segment5, segment6, segment7,
       summary_flag, detail_posting_allowed_flag
FROM gl_code_combinations
WHERE code_combination_id = 1754495;


SELECT transaction_id, request_id, program_id, program_application_id, program_update_date
FROM mtl_material_transactions
WHERE transaction_id = 171640481;


-- Detalle del request que la tocó
SELECT request_id, phase_code, status_code, request_date,
       actual_start_date, actual_completion_date, argument_text
FROM fnd_concurrent_requests
WHERE request_id = 216372016;

-- Qué programa es el 40295
SELECT concurrent_program_id, concurrent_program_name
FROM fnd_concurrent_programs
WHERE concurrent_program_id = 40295
  AND application_id = 702;
  
  
  SELECT outfile_name, logfile_name
FROM fnd_concurrent_requests
WHERE request_id = 216372016;


SELECT transaction_id, transaction_type_id, transaction_action_id,
       transaction_source_type_id, transaction_quantity, primary_quantity,
       transaction_uom, costed_flag, transaction_date, creation_date
FROM mtl_material_transactions
WHERE organization_id = 1686
  AND inventory_item_id = 4042248
  AND transaction_type_id = 2109
  AND costed_flag IS NULL   -- una que sí costeó bien, mismo ítem, mismo tipo
  AND ROWNUM <= 3
ORDER BY transaction_id DESC;


SELECT transaction_id, transaction_quantity, primary_quantity, transaction_uom,
       primary_quantity - transaction_quantity diff
FROM mtl_material_transactions
WHERE transaction_id = 171640481;


SELECT segment1 item_code, primary_uom_code, dual_uom_control, secondary_uom_code, tracking_quantity_ind
FROM mtl_system_items_b
WHERE organization_id = 1686
  AND inventory_item_id = 4042248;
  
  
  SELECT organization_id, costed_flag, COUNT(*)
FROM mtl_material_transactions
WHERE organization_id = 1686
GROUP BY organization_id, costed_flag;