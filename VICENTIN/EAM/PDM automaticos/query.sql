BEGIN
    dbms_session.set_nls ('NLS_TERRITORY', '"ARGENTINA"');
    dbms_session.set_nls ('NLS_LANGUAGE', '"LATIN AMERICAN SPANISH"');
    mo_global.set_policy_context ('S', 83);
    fnd_global.apps_initialize(1095,56339,7004);  -- AR   
END;


SELECT fcp.concurrent_program_id,
       fcp.concurrent_program_name  short_name,
       fcpt.user_concurrent_program_name,
       fcpt.description,
       fa.application_short_name,
       fe.executable_name,
       fe.execution_file_name,
       fcp.enabled_flag
FROM   fnd_concurrent_programs     fcp
JOIN   fnd_concurrent_programs_tl  fcpt ON fcpt.concurrent_program_id = fcp.concurrent_program_id
                                       AND fcpt.application_id        = fcp.application_id
                                       AND fcpt.language              = 'ESA'
JOIN   fnd_application             fa   ON fa.application_id  = fcp.application_id
JOIN   fnd_executables             fe   ON fe.executable_id   = fcp.executable_id
                                       AND fe.application_id  = fcp.executable_application_id
WHERE  (   UPPER(fcpt.user_concurrent_program_name) LIKE '%PDM%'
        OR UPPER(fcpt.description)                  LIKE '%PDM%'
        OR UPPER(fcpt.user_concurrent_program_name) LIKE '%PEDIDO%MATERIAL%'
        OR UPPER(fcpt.user_concurrent_program_name) LIKE '%EAM%'
        OR UPPER(fe.execution_file_name)            LIKE '%EAM%'
        OR UPPER(fe.execution_file_name)            LIKE '%PDM%')
AND    fa.application_short_name IN ('XBOL','EAM','WIP','INV')
ORDER  BY fa.application_short_name, fcpt.user_concurrent_program_name;

SELECT owner, name, type, MIN(line) primera_linea, COUNT(*) hits
FROM   all_source
WHERE  owner IN ('BOLINF','APPS')
AND    name LIKE 'XX%'
AND    (   UPPER(text) LIKE '%PDM%'
        OR UPPER(text) LIKE '%INV_MOVE_ORDER_PUB%'
        OR UPPER(text) LIKE '%WIP_PICKING_PUB%'
        OR UPPER(text) LIKE '%MTL_TXN_REQUEST_HEADERS%'
        OR (UPPER(text) LIKE '%WIP_REQUIREMENT_OPERATIONS%' AND UPPER(text) LIKE '%INSERT%'))
GROUP  BY owner, name, type
ORDER  BY hits DESC;

SELECT owner, trigger_name, table_name, triggering_event, status
FROM   all_triggers
WHERE  table_name IN ('WIP_DISCRETE_JOBS','WIP_REQUIREMENT_OPERATIONS','EAM_WORK_ORDER_DETAILS')
AND    trigger_name LIKE 'XX%';


SELECT fcr.request_id, fcr.requested_by, fu.user_name,
       fcr.actual_start_date, fcr.phase_code, fcr.status_code,
       fcr.argument_text,
       fcr.resubmit_interval, fcr.resubmit_interval_unit_code, fcr.resubmit_end_date
FROM   fnd_concurrent_requests fcr
JOIN   fnd_user fu ON fu.user_id = fcr.requested_by
WHERE  fcr.concurrent_program_id = 241796
ORDER  BY fcr.request_id DESC;


SELECT mtrh.request_number      pedido_mov,
       mtrh.creation_date,
       we.wip_entity_name       ot,
       msib.segment1            articulo,
       mtrl.quantity,
       mtrl.line_status,
       mtrl.from_subinventory_code
FROM   mtl_txn_request_headers mtrh
JOIN   mtl_txn_request_lines   mtrl ON mtrl.header_id = mtrh.header_id
JOIN   wip_entities            we   ON we.wip_entity_id = mtrl.txn_source_id
                                   AND we.organization_id = mtrl.organization_id
JOIN   mtl_system_items_b      msib ON msib.inventory_item_id = mtrl.inventory_item_id
                                   AND msib.organization_id   = mtrl.organization_id
WHERE  mtrh.organization_id = 103
AND    mtrl.request_id IN (132824992, 132824443, 132834520)
ORDER  BY mtrh.request_number, we.wip_entity_name;


-- 1) Estado de la OT y sus requerimientos
SELECT we.wip_entity_name, wdj.status_type, wdj.date_released,
       wro.operation_seq_num, msib.segment1 articulo,
       wro.wip_supply_type, wro.auto_request_material,
       wro.required_quantity, wro.quantity_issued, wro.quantity_allocated,
       wro.date_required, wro.supply_subinventory, wro.supply_locator_id
FROM   wip_entities we
JOIN   wip_discrete_jobs wdj          ON wdj.wip_entity_id = we.wip_entity_id
JOIN   wip_requirement_operations wro ON wro.wip_entity_id = we.wip_entity_id
JOIN   mtl_system_items_b msib        ON msib.inventory_item_id = wro.inventory_item_id
                                     AND msib.organization_id   = wro.organization_id
WHERE  we.organization_id = 103
AND    we.wip_entity_name = 'PSL-94770';

-- 2) Disponible y reservas de esos artículos en PSL
SELECT msib.segment1, moqd.subinventory_code, moqd.locator_id,
       SUM(moqd.primary_transaction_quantity) onhand,
       (SELECT NVL(SUM(mr.primary_reservation_quantity),0)
        FROM   mtl_reservations mr
        WHERE  mr.organization_id   = 103
        AND    mr.inventory_item_id = moqd.inventory_item_id
        AND    mr.subinventory_code = moqd.subinventory_code) reservado
FROM   mtl_onhand_quantities_detail moqd
JOIN   mtl_system_items_b msib ON msib.inventory_item_id = moqd.inventory_item_id
                              AND msib.organization_id   = moqd.organization_id
WHERE  moqd.organization_id = 103
AND    moqd.inventory_item_id IN (SELECT wro.inventory_item_id
                                  FROM   wip_requirement_operations wro
                                  JOIN   wip_entities we ON we.wip_entity_id = wro.wip_entity_id
                                  WHERE  we.wip_entity_name = 'PSL-94770'
                                  AND    we.organization_id = 103)
GROUP  BY msib.segment1, moqd.inventory_item_id, moqd.subinventory_code, moqd.locator_id;

-- 3) Pedidos de movimiento ya existentes para la OT
SELECT mtrh.request_number, mtrl.line_number, msib.segment1, mtrl.quantity,
       mtrl.quantity_detailed, mtrl.quantity_delivered, mtrl.line_status,
       mtrl.from_subinventory_code, mtrl.creation_date
FROM   mtl_txn_request_lines mtrl
JOIN   mtl_txn_request_headers mtrh ON mtrh.header_id = mtrl.header_id
JOIN   wip_entities we              ON we.wip_entity_id = mtrl.txn_source_id
JOIN   mtl_system_items_b msib      ON msib.inventory_item_id = mtrl.inventory_item_id
                                   AND msib.organization_id   = mtrl.organization_id
WHERE  we.wip_entity_name = 'PSL-94770'
AND    we.organization_id = 103;


SELECT mtrh.request_number, mtrh.creation_date, fu.user_name creado_por,
       mtrh.move_order_type, mtrh.transaction_type_id,
       mtrh.request_id, mtrh.program_id, mtrh.program_application_id,
       fcpt.user_concurrent_program_name,
       fcr.argument_text
FROM   mtl_txn_request_headers mtrh
JOIN   fnd_user fu ON fu.user_id = mtrh.created_by
LEFT JOIN fnd_concurrent_requests fcr     ON fcr.request_id = mtrh.request_id
LEFT JOIN fnd_concurrent_programs_tl fcpt ON fcpt.concurrent_program_id = fcr.concurrent_program_id
                                         AND fcpt.application_id        = fcr.program_application_id
                                         AND fcpt.language              = 'ESA'
WHERE  mtrh.organization_id = 103
AND    mtrh.request_number IN ('5576084','5576085','5576086','5576087','5576088','5576152');


SELECT TRUNC(mtrh.creation_date, 'MM')        mes,
       fu.user_name,
       NVL2(mtrh.request_id, 'CONC', 'ONLINE') origen,
       COUNT(DISTINCT mtrh.header_id)         pdm
FROM   mtl_txn_request_headers mtrh
JOIN   mtl_txn_request_lines   mtrl ON mtrl.header_id = mtrh.header_id
JOIN   wip_entities            we   ON we.wip_entity_id = mtrl.txn_source_id
                                   AND we.entity_type   = 6
JOIN   fnd_user fu ON fu.user_id = mtrh.created_by
WHERE  mtrh.organization_id   = 103
AND    mtrh.move_order_type   = 5
AND    mtrh.creation_date    >= ADD_MONTHS(TRUNC(SYSDATE,'MM'), -12)
GROUP  BY TRUNC(mtrh.creation_date, 'MM'), fu.user_name, NVL2(mtrh.request_id, 'CONC', 'ONLINE')
ORDER  BY 1, 2;


SELECT CASE
         WHEN mtrh.creation_date - wdj.date_released <= 5/1440 THEN '1. <= 5 min (al liberar)'
         WHEN mtrh.creation_date - wdj.date_released <= 1      THEN '2. mismo dia'
         ELSE '3. dias despues (manual)'
       END tramo,
       COUNT(DISTINCT mtrh.header_id) pdm,
       COUNT(DISTINCT we.wip_entity_id) ots
FROM   mtl_txn_request_headers mtrh
JOIN   mtl_txn_request_lines   mtrl ON mtrl.header_id = mtrh.header_id
JOIN   wip_entities            we   ON we.wip_entity_id = mtrl.txn_source_id AND we.entity_type = 6
JOIN   wip_discrete_jobs       wdj  ON wdj.wip_entity_id = we.wip_entity_id
WHERE  mtrh.organization_id = 103
AND    mtrh.move_order_type = 5
AND    mtrh.creation_date  >= ADD_MONTHS(SYSDATE, -3)
GROUP  BY CASE
         WHEN mtrh.creation_date - wdj.date_released <= 5/1440 THEN '1. <= 5 min (al liberar)'
         WHEN mtrh.creation_date - wdj.date_released <= 1      THEN '2. mismo dia'
         ELSE '3. dias despues (manual)'
       END
ORDER  BY 1;


SELECT CASE
         WHEN mtrh.creation_date - wdj.date_released <= 5/1440 THEN '1. al liberar'
         WHEN mtrh.creation_date - wdj.date_released <= 1      THEN '2. mismo dia'
         ELSE '3. dias despues'
       END tramo,
       CASE
         WHEN wro.creation_date > wdj.date_released + 5/1440 THEN 'REQ CARGADO DESPUES DE LIBERAR'
         ELSE 'REQ YA EXISTIA AL LIBERAR'
       END origen_req,
       COUNT(DISTINCT mtrl.line_id) lineas_pdm
FROM   mtl_txn_request_headers    mtrh
JOIN   mtl_txn_request_lines      mtrl ON mtrl.header_id = mtrh.header_id
JOIN   wip_entities               we   ON we.wip_entity_id = mtrl.txn_source_id AND we.entity_type = 6
JOIN   wip_discrete_jobs          wdj  ON wdj.wip_entity_id = we.wip_entity_id
JOIN   wip_requirement_operations wro  ON wro.wip_entity_id     = mtrl.txn_source_id
                                      AND wro.inventory_item_id = mtrl.inventory_item_id
                                      AND wro.operation_seq_num = mtrl.txn_source_line_id
WHERE  mtrh.organization_id = 103
AND    mtrh.move_order_type = 5
AND    mtrh.creation_date  >= ADD_MONTHS(SYSDATE, -3)
GROUP  BY CASE
         WHEN mtrh.creation_date - wdj.date_released <= 5/1440 THEN '1. al liberar'
         WHEN mtrh.creation_date - wdj.date_released <= 1      THEN '2. mismo dia'
         ELSE '3. dias despues'
       END,
       CASE
         WHEN wro.creation_date > wdj.date_released + 5/1440 THEN 'REQ CARGADO DESPUES DE LIBERAR'
         ELSE 'REQ YA EXISTIA AL LIBERAR'
       END
ORDER  BY 1, 2;


SELECT CASE
         WHEN mtrh.creation_date - wro.creation_date <= 5/1440 THEN '1. al cargar el req (automatico)'
         WHEN mtrh.creation_date - wro.creation_date <= 1      THEN '2. mismo dia'
         ELSE '3. dias despues (manual)'
       END tramo,
       COUNT(DISTINCT mtrl.line_id) lineas_pdm
FROM   mtl_txn_request_headers    mtrh
JOIN   mtl_txn_request_lines      mtrl ON mtrl.header_id = mtrh.header_id
JOIN   wip_entities               we   ON we.wip_entity_id = mtrl.txn_source_id AND we.entity_type = 6
JOIN   wip_discrete_jobs          wdj  ON wdj.wip_entity_id = we.wip_entity_id
JOIN   wip_requirement_operations wro  ON wro.wip_entity_id     = mtrl.txn_source_id
                                      AND wro.inventory_item_id = mtrl.inventory_item_id
                                      AND wro.operation_seq_num = mtrl.txn_source_line_id
WHERE  mtrh.organization_id = 103
AND    mtrh.move_order_type = 5
AND    mtrh.creation_date  >= ADD_MONTHS(SYSDATE, -3)
AND    wro.creation_date    > wdj.date_released + 5/1440
GROUP  BY CASE
         WHEN mtrh.creation_date - wro.creation_date <= 5/1440 THEN '1. al cargar el req (automatico)'
         WHEN mtrh.creation_date - wro.creation_date <= 1      THEN '2. mismo dia'
         ELSE '3. dias despues (manual)'
       END
ORDER  BY 1;


SELECT msib.segment1, wro.operation_seq_num, wro.creation_date, fu.user_name
FROM   wip_requirement_operations wro
JOIN   wip_entities we        ON we.wip_entity_id = wro.wip_entity_id
JOIN   mtl_system_items_b msib ON msib.inventory_item_id = wro.inventory_item_id
                              AND msib.organization_id   = wro.organization_id
JOIN   fnd_user fu            ON fu.user_id = wro.created_by
WHERE  we.wip_entity_name = 'PSL-94770'
AND    we.organization_id = 103
ORDER  BY wro.creation_date;


SELECT fu.user_name                                   cargado_por,
       NVL2(wro.request_id, 'CONC/API', 'ONLINE')     canal,
       COUNT(*)                                       reqs,
       SUM(CASE WHEN EXISTS (SELECT 1
                             FROM   mtl_txn_request_lines mtrl
                             WHERE  mtrl.txn_source_id      = wro.wip_entity_id
                             AND    mtrl.inventory_item_id  = wro.inventory_item_id
                             AND    mtrl.txn_source_line_id = wro.operation_seq_num
                             AND    mtrl.creation_date BETWEEN wro.creation_date
                                                           AND wro.creation_date + 5/1440)
                THEN 1 ELSE 0 END)                    con_pdm_auto
FROM   wip_requirement_operations wro
JOIN   wip_entities  we ON we.wip_entity_id = wro.wip_entity_id AND we.entity_type = 6
JOIN   wip_discrete_jobs wdj ON wdj.wip_entity_id = wro.wip_entity_id
JOIN   fnd_user fu ON fu.user_id = wro.created_by
WHERE  wro.organization_id      = 103
AND    wro.auto_request_material = 'Y'
AND    wro.wip_supply_type       = 1
AND    wro.creation_date        >= ADD_MONTHS(SYSDATE, -3)
AND    wro.creation_date         > wdj.date_released
GROUP  BY fu.user_name, NVL2(wro.request_id, 'CONC/API', 'ONLINE')
ORDER  BY reqs DESC;

SELECT fu.user_name,
       fcpt.user_concurrent_program_name programa,
       frt.responsibility_name,
       COUNT(*) reqs
FROM   wip_requirement_operations wro
JOIN   wip_entities we        ON we.wip_entity_id = wro.wip_entity_id AND we.entity_type = 6
JOIN   fnd_user fu            ON fu.user_id = wro.created_by
LEFT JOIN fnd_concurrent_requests fcr     ON fcr.request_id = wro.request_id
LEFT JOIN fnd_concurrent_programs_tl fcpt ON fcpt.concurrent_program_id = fcr.concurrent_program_id
                                         AND fcpt.application_id        = fcr.program_application_id
                                         AND fcpt.language              = 'ESA'
LEFT JOIN fnd_responsibility_tl frt       ON frt.responsibility_id = fcr.responsibility_id
                                         AND frt.application_id    = fcr.responsibility_application_id
                                         AND frt.language          = 'ESA'
WHERE  wro.organization_id = 103
AND    wro.request_id IS NOT NULL
AND    wro.creation_date >= ADD_MONTHS(SYSDATE, -3)
AND    fu.user_name IN ('VICOFPEDIDOS','ABERNAL','TALLERSL')
GROUP  BY fu.user_name, fcpt.user_concurrent_program_name, frt.responsibility_name
ORDER  BY 1, 4 DESC;

-- Y el request_id de los 5 materiales de PSL-94770
SELECT msib.segment1, wro.request_id, wro.program_id, wro.program_application_id, wro.last_update_login
FROM   wip_requirement_operations wro
JOIN   wip_entities we         ON we.wip_entity_id = wro.wip_entity_id
JOIN   mtl_system_items_b msib ON msib.inventory_item_id = wro.inventory_item_id
                              AND msib.organization_id   = wro.organization_id
WHERE  we.wip_entity_name = 'PSL-94770' AND we.organization_id = 103;


-- 1) ¿Quién es VICOFPEDIDOS?
SELECT user_id, user_name, description, employee_id, email_address,
       start_date, end_date, last_logon_date
FROM   fnd_user
WHERE  user_name = 'VICOFPEDIDOS';

-- 2) Código que usa ese usuario o carga materiales por API
SELECT owner, name, type, line, TRIM(text) text
FROM   all_source
WHERE  owner IN ('BOLINF','APPS')
AND    name LIKE 'XX%'
AND    (   UPPER(text) LIKE '%VICOFPEDIDOS%'
        OR UPPER(text) LIKE '%EAM_PROCESS_WO_PUB%'
        OR UPPER(text) LIKE '%EAM_PROCESS_WO_PVT%'
        OR UPPER(text) LIKE '%MATERIAL_REQ%')
ORDER  BY owner, name, line;

-- 1) Responsabilidades activas de cada uno
SELECT fu.user_name, frt.responsibility_name, fr.responsibility_key, furg.start_date, furg.end_date
FROM   fnd_user fu
JOIN   fnd_user_resp_groups_direct furg ON furg.user_id = fu.user_id
JOIN   fnd_responsibility fr            ON fr.responsibility_id = furg.responsibility_id
                                       AND fr.application_id    = furg.responsibility_application_id
JOIN   fnd_responsibility_tl frt        ON frt.responsibility_id = fr.responsibility_id
                                       AND frt.application_id    = fr.application_id
                                       AND frt.language          = 'ESA'
WHERE  fu.user_name IN ('VICOFPEDIDOS','ABERNAL')
AND    NVL(furg.end_date, SYSDATE+1) > SYSDATE
AND    fr.application_id IN (SELECT application_id FROM fnd_application
                             WHERE application_short_name IN ('EAM','INV','WIP','XBOL'))
ORDER  BY 1, 2;

-- 2) Perfiles EAM/INV/WIP seteados a nivel usuario o responsabilidad para ellos
SELECT fu.user_name,
       DECODE(fpov.level_id, 10003, 'RESP', 10004, 'USER') nivel,
       NVL(frt.responsibility_name, fu2.user_name)         en,
       fpot.user_profile_option_name, fpov.profile_option_value
FROM   fnd_profile_option_values fpov
JOIN   fnd_profile_options fpo     ON fpo.profile_option_id = fpov.profile_option_id
                                  AND fpo.application_id    = fpov.application_id
JOIN   fnd_profile_options_tl fpot ON fpot.profile_option_name = fpo.profile_option_name
                                  AND fpot.language = 'ESA'
JOIN   fnd_user fu ON fu.user_name IN ('VICOFPEDIDOS','ABERNAL')
LEFT JOIN fnd_responsibility_tl frt ON fpov.level_id = 10003
                                   AND frt.responsibility_id = fpov.level_value
                                   AND frt.application_id    = fpov.level_value_application_id
                                   AND frt.language = 'ESA'
LEFT JOIN fnd_user fu2 ON fpov.level_id = 10004 AND fu2.user_id = fpov.level_value
WHERE  (   (fpov.level_id = 10004 AND fpov.level_value = fu.user_id)
        OR (fpov.level_id = 10003 AND fpov.level_value IN
              (SELECT responsibility_id FROM fnd_user_resp_groups_direct
               WHERE  user_id = fu.user_id AND NVL(end_date, SYSDATE+1) > SYSDATE)))
AND    (   fpo.profile_option_name LIKE 'EAM%'
        OR fpo.profile_option_name LIKE 'INV%'
        OR fpo.profile_option_name LIKE 'WIP%'
        OR fpo.profile_option_name LIKE 'MFG%')
ORDER  BY fpot.user_profile_option_name, fu.user_name;



-- 1) De qué subinventario salió el material de los PDM del 15/9
SELECT mtrh.request_number, msib.segment1, mmt.transaction_date,
       mmt.subinventory_code, mmt.locator_id, mmt.transfer_subinventory,
       mmt.primary_quantity, mmt.transaction_type_id
FROM   mtl_material_transactions mmt
JOIN   mtl_txn_request_lines   mtrl ON mtrl.line_id   = mmt.move_order_line_id
JOIN   mtl_txn_request_headers mtrh ON mtrh.header_id = mtrl.header_id
JOIN   mtl_system_items_b      msib ON msib.inventory_item_id = mmt.inventory_item_id
                                   AND msib.organization_id   = mmt.organization_id
WHERE  mtrh.request_number IN ('5576084','5576085','5576086','5576087','5576088')
AND    mtrh.organization_id = 103
ORDER  BY 1, mmt.transaction_id;

-- 2) Stock reconstruido al 04/09/2026 13:56 (momento de la carga) por subinventario
SELECT msib.segment1, x.subinventory_code,
       SUM(x.qty) stock_al_04_09
FROM  (SELECT moqd.inventory_item_id, moqd.subinventory_code, moqd.primary_transaction_quantity qty
       FROM   mtl_onhand_quantities_detail moqd
       WHERE  moqd.organization_id = 103
       UNION ALL
       SELECT mmt.inventory_item_id, mmt.subinventory_code, -mmt.primary_quantity
       FROM   mtl_material_transactions mmt
       WHERE  mmt.organization_id  = 103
       AND    mmt.transaction_date > TO_DATE('04/09/2026 13:56:25','DD/MM/YYYY HH24:MI:SS')) x
JOIN   mtl_system_items_b msib ON msib.inventory_item_id = x.inventory_item_id
                              AND msib.organization_id   = 103
WHERE  msib.segment1 IN ('CAJA  _11_0101','MANGUI_11_0074','RODAMI_11_0562',
                         'CORREA_11_0930','JUEGO _11_0177')
GROUP  BY msib.segment1, x.subinventory_code
HAVING SUM(x.qty) <> 0
ORDER  BY 1, 2;

SELECT msib.segment1, wro.auto_request_material,
       wro.creation_date,    fu1.user_name creado_por,
       wro.last_update_date, fu2.user_name modificado_por,
       wro.date_required, wro.supply_subinventory
FROM   wip_requirement_operations wro
JOIN   wip_entities we         ON we.wip_entity_id = wro.wip_entity_id
JOIN   mtl_system_items_b msib ON msib.inventory_item_id = wro.inventory_item_id
                              AND msib.organization_id   = wro.organization_id
JOIN   fnd_user fu1 ON fu1.user_id = wro.created_by
JOIN   fnd_user fu2 ON fu2.user_id = wro.last_updated_by
WHERE  we.wip_entity_name = 'PSL-94770' AND we.organization_id = 103
ORDER  BY wro.creation_date;

-- Sesiones OAF (self-service) de Duilio alrededor de la carga
SELECT s.creation_date, s.last_connect, frt.responsibility_name,
       fff.user_function_name, fff.function_name
FROM   icx_sessions s
LEFT JOIN fnd_responsibility_tl frt ON frt.responsibility_id = s.responsibility_id
                                   AND frt.application_id    = s.responsibility_application_id
                                   AND frt.language = 'ESA'
LEFT JOIN fnd_form_functions_vl fff ON fff.function_id = s.function_id
WHERE  s.user_id = 1580
AND    s.creation_date BETWEEN TO_DATE('04/09/2026 12:00','DD/MM/YYYY HH24:MI')
                           AND TO_DATE('04/09/2026 14:00','DD/MM/YYYY HH24:MI')
ORDER  BY s.creation_date;

-- Sesiones Forms (si Sign-On Audit está en nivel Form)
SELECT fl.start_time, frt.responsibility_name, ff.user_form_name, flrf.start_time form_start
FROM   fnd_logins fl
JOIN   fnd_login_responsibilities flr ON flr.login_id = fl.login_id
JOIN   fnd_responsibility_tl frt      ON frt.responsibility_id = flr.responsibility_id
                                     AND frt.application_id    = flr.resp_appl_id
                                     AND frt.language = 'ESA'
LEFT JOIN fnd_login_resp_forms flrf   ON flrf.login_id      = flr.login_id
                                     AND flrf.login_resp_id = flr.login_resp_id
LEFT JOIN fnd_form_vl ff              ON ff.form_id        = flrf.form_id
                                     AND ff.application_id = flrf.form_appl_id
WHERE  fl.user_id = 1580
AND    fl.start_time BETWEEN TO_DATE('04/09/2026 12:00','DD/MM/YYYY HH24:MI')
                         AND TO_DATE('04/09/2026 14:00','DD/MM/YYYY HH24:MI')
ORDER  BY fl.start_time, flrf.start_time;

SELECT LPAD(' ', 2*(LEVEL-1)) || NVL(fme.prompt, fff.user_function_name) opcion,
       fff.function_name, ff.form_name
FROM   fnd_menu_entries_vl fme
LEFT JOIN fnd_form_functions_vl fff ON fff.function_id = fme.function_id
LEFT JOIN fnd_form ff               ON ff.form_id = fff.form_id
                                   AND ff.application_id = fff.application_id
START WITH fme.menu_id = (SELECT fr.menu_id
                          FROM   fnd_responsibility fr
                          WHERE  fr.responsibility_key = 'XX_VIC_INV_SOLIC')
CONNECT BY PRIOR fme.sub_menu_id = fme.menu_id
ORDER SIBLINGS BY fme.entry_sequence;

-- 1) ¿El custom deja marca en los PDM de PSL-94770?
SELECT request_number, description, header_status, transaction_type_id,
       attribute_category, attribute1, attribute2, attribute3, attribute4, attribute5,
       attribute6, attribute7, attribute8, attribute9, attribute10
FROM   mtl_txn_request_headers
WHERE  organization_id = 103
AND    request_number IN ('5576084','5576085','5576152');

-- 2) Procedimientos del paquete y dónde crea pedidos de movimiento
SELECT line, TRIM(text) text
FROM   all_source
WHERE  owner = 'BOLINF'
AND    name  = 'XX_INV_PEDMOV_MP9_PK'
AND    type  = 'PACKAGE BODY'
AND    (   REGEXP_LIKE(text, '^\s*(PROCEDURE|FUNCTION)\s', 'i')
        OR UPPER(text) LIKE '%MOVE_ORDER%'
        OR UPPER(text) LIKE '%MTL_TXN_REQUEST%'
        OR UPPER(text) LIKE '%WIP%'
        OR UPPER(text) LIKE '%MOVE_ORDER_TYPE%')
ORDER  BY line;

-- 3) Qué ejecuta el concurrente "Procesar Vales MP9"
SELECT fcp.concurrent_program_name, fcpt.user_concurrent_program_name, fe.execution_file_name
FROM   fnd_form_functions ff
JOIN   fnd_concurrent_programs fcp     ON fcp.concurrent_program_name =
                                          REGEXP_SUBSTR(ff.parameters, 'PROGRAM_NAME="?([A-Z0-9_]+)', 1, 1, 'i', 1)
JOIN   fnd_concurrent_programs_tl fcpt ON fcpt.concurrent_program_id = fcp.concurrent_program_id
                                      AND fcpt.application_id = fcp.application_id
                                      AND fcpt.language = 'ESA'
JOIN   fnd_executables fe              ON fe.executable_id = fcp.executable_id
                                      AND fe.application_id = fcp.executable_application_id
WHERE  ff.function_name = 'XX_FNDRDRUN_MP9';

SELECT frt.responsibility_name, fr.responsibility_key
FROM   fnd_user fu
JOIN   fnd_user_resp_groups_direct furg ON furg.user_id = fu.user_id
JOIN   fnd_responsibility fr            ON fr.responsibility_id = furg.responsibility_id
                                       AND fr.application_id    = furg.responsibility_application_id
JOIN   fnd_responsibility_tl frt        ON frt.responsibility_id = fr.responsibility_id
                                       AND frt.application_id    = fr.application_id
                                       AND frt.language = 'ESA'
WHERE  fu.user_name = 'TALLERSL'
AND    NVL(furg.end_date, SYSDATE+1) > SYSDATE;


SELECT fu.user_name                          cargado_por,
       wro.auto_request_material             flag_hoy,
       CASE WHEN wro.last_updated_by = wro.created_by
            THEN 'NO TOCADO POR OTRO' ELSE 'MODIFICADO POR OTRO' END modif,
       COUNT(*)                              reqs,
       SUM(CASE WHEN EXISTS (SELECT 1 FROM mtl_txn_request_lines mtrl
                             WHERE  mtrl.txn_source_id      = wro.wip_entity_id
                             AND    mtrl.inventory_item_id  = wro.inventory_item_id
                             AND    mtrl.txn_source_line_id = wro.operation_seq_num
                             AND    mtrl.creation_date BETWEEN wro.creation_date
                                                           AND wro.creation_date + 5/1440)
                THEN 1 ELSE 0 END)           pdm_auto
FROM   wip_requirement_operations wro
JOIN   wip_entities      we  ON we.wip_entity_id  = wro.wip_entity_id AND we.entity_type = 6
JOIN   wip_discrete_jobs wdj ON wdj.wip_entity_id = wro.wip_entity_id
JOIN   fnd_user fu ON fu.user_id = wro.created_by
WHERE  wro.organization_id = 103
AND    wro.wip_supply_type = 1
AND    wro.creation_date  >= ADD_MONTHS(SYSDATE, -3)
AND    wro.creation_date   > wdj.date_released
AND    fu.user_name IN ('VICOFPEDIDOS','TALLERSL','ABERNAL')
GROUP  BY fu.user_name, wro.auto_request_material,
          CASE WHEN wro.last_updated_by = wro.created_by
               THEN 'NO TOCADO POR OTRO' ELSE 'MODIFICADO POR OTRO' END
ORDER  BY 1, 2, 3;


SELECT we.wip_entity_name ot, wdj.status_type, fu.user_name cargado_por,
       msib.segment1 articulo, wro.operation_seq_num,
       wro.required_quantity, wro.quantity_issued, wro.creation_date
FROM   wip_requirement_operations wro
JOIN   wip_entities       we   ON we.wip_entity_id  = wro.wip_entity_id AND we.entity_type = 6
JOIN   wip_discrete_jobs  wdj  ON wdj.wip_entity_id = wro.wip_entity_id
JOIN   mtl_system_items_b msib ON msib.inventory_item_id = wro.inventory_item_id
                              AND msib.organization_id   = wro.organization_id
JOIN   fnd_user fu ON fu.user_id = wro.created_by
WHERE  wro.organization_id       = 103
AND    wro.wip_supply_type       = 1
AND    wro.auto_request_material = 'N'
AND    wro.creation_date        >= ADD_MONTHS(SYSDATE, -3)
ORDER  BY CASE WHEN wdj.status_type = 3
                AND wro.required_quantity > NVL(wro.quantity_issued,0) THEN 0 ELSE 1 END,
          wro.creation_date DESC
FETCH FIRST 10 ROWS ONLY;


SELECT TRUNC(wro.creation_date,'MM') mes,
       SUM(CASE WHEN wro.auto_request_material = 'Y' THEN 1 ELSE 0 END) en_si,
       SUM(CASE WHEN wro.auto_request_material = 'N' THEN 1 ELSE 0 END) en_no
FROM   wip_requirement_operations wro
JOIN   wip_entities we ON we.wip_entity_id = wro.wip_entity_id AND we.entity_type = 6
WHERE  wro.organization_id = 103
AND    wro.wip_supply_type = 1
AND    wro.creation_date  >= ADD_MONTHS(TRUNC(SYSDATE,'MM'), -12)
AND    wro.last_updated_by = wro.created_by
AND    wro.last_update_date - wro.creation_date < 1/1440
GROUP  BY TRUNC(wro.creation_date,'MM')
ORDER  BY 1;


SELECT jdr_mds_internal.getDocumentName(p.path_docid) documento,
       p.creation_date, p.last_update_date, fu.user_name
FROM   jdr_paths p
LEFT JOIN fnd_user fu ON fu.user_id = p.last_updated_by
WHERE  jdr_mds_internal.getDocumentName(p.path_docid) LIKE '/oracle/apps/eam/%/customizations/%'
ORDER  BY p.last_update_date DESC;


SELECT jdr_mds_internal.getDocumentName(c.comp_docid) documento,
       c.comp_id, a.att_name, a.att_value
FROM   jdr_components c
JOIN   jdr_attributes a ON a.att_comp_docid = c.comp_docid
                       AND a.att_comp_seq   = c.comp_seq
WHERE  jdr_mds_internal.getDocumentName(c.comp_docid) LIKE '/oracle/apps/eam/%/customizations/%'
AND    (   UPPER(c.comp_id)  LIKE '%AUTO%'
        OR UPPER(a.att_value) LIKE '%AUTOREQUEST%'
        OR a.att_name IN ('initialValue','defaultValue'));
        
        
        -- 1) Perfiles que podrían controlarlo
SELECT fpo.profile_option_name, fpot.user_profile_option_name,
       fnd_profile.value(fpo.profile_option_name) valor_actual
FROM   fnd_profile_options fpo
JOIN   fnd_profile_options_tl fpot ON fpot.profile_option_name = fpo.profile_option_name
                                  AND fpot.language = 'ESA'
WHERE  (fpo.profile_option_name LIKE 'EAM%' OR fpo.profile_option_name LIKE 'WIP%')
AND    (   UPPER(fpot.user_profile_option_name) LIKE '%SOLICITUD%'
        OR UPPER(fpot.user_profile_option_name) LIKE '%AUTOM%'
        OR UPPER(fpo.profile_option_name)       LIKE '%AUTO%REQ%'
        OR UPPER(fpo.profile_option_name)       LIKE '%MATERIAL%');

-- 2) Parámetros de EAM de la organización (columnas con AUTO o MAT)
SELECT column_name
FROM   all_tab_columns
WHERE  owner = 'EAM' AND table_name = 'WIP_EAM_PARAMETERS'
AND    (column_name LIKE '%AUTO%' OR column_name LIKE '%MAT%' OR column_name LIKE '%REQ%');

SELECT name, type, line, TRIM(text) text
FROM   all_source
WHERE  owner = 'APPS'
AND    name LIKE 'EAM%'
AND    UPPER(text) LIKE '%AUTO_REQUEST_MATERIAL%'
AND    (UPPER(text) LIKE '%:=%' OR UPPER(text) LIKE '%NVL%' OR UPPER(text) LIKE '%DEFAULT%')
ORDER  BY name, line;


SELECT name, line, text
FROM   all_source
WHERE  owner = 'APPS' AND type = 'PACKAGE BODY'
AND  (   (name = 'EAM_MAT_REQ_DEFAULT_PVT' AND line BETWEEN 128 AND 140)
      OR (name = 'EAM_PROCESS_WO_PVT'      AND line BETWEEN 3585 AND 3615)
      OR (name = 'EAM_MTL_TXN_PROCESS'     AND line BETWEEN 1650 AND 1680)
      OR (name = 'EAM_COPY_BOM_PKG'        AND line BETWEEN 100 AND 152))
ORDER  BY name, line;


SELECT DECODE(msib_a.eam_item_type, 1, 'GRUPO ACTIVO', 2, 'ACTIVIDAD', msib_a.eam_item_type) tipo,
       NVL(bic.auto_request_material, 'N') flag,
       COUNT(*) componentes,
       COUNT(DISTINCT bsb.assembly_item_id) boms
FROM   bom_structures_b bsb
JOIN   bom_components_b bic      ON bic.bill_sequence_id = bsb.bill_sequence_id
JOIN   mtl_system_items_b msib_a ON msib_a.inventory_item_id = bsb.assembly_item_id
                                AND msib_a.organization_id   = bsb.organization_id
WHERE  bsb.organization_id = 103
AND    msib_a.eam_item_type IN (1, 2)
AND    NVL(bic.disable_date, SYSDATE+1) > SYSDATE
GROUP  BY DECODE(msib_a.eam_item_type, 1, 'GRUPO ACTIVO', 2, 'ACTIVIDAD', msib_a.eam_item_type),
          NVL(bic.auto_request_material, 'N')
ORDER  BY 1, 2;


SELECT CASE WHEN bic.component_item_id IS NOT NULL THEN 'ESTA EN BOM (' || NVL(bic.auto_request_material,'N') || ')'
            ELSE 'NO ESTA EN BOM (carga manual)' END origen,
       COUNT(*) reqs_en_no
FROM   wip_requirement_operations wro
JOIN   wip_entities      we  ON we.wip_entity_id  = wro.wip_entity_id AND we.entity_type = 6
JOIN   wip_discrete_jobs wdj ON wdj.wip_entity_id = wro.wip_entity_id
LEFT JOIN bom_structures_b bsb ON bsb.organization_id  = wdj.organization_id
                              AND bsb.assembly_item_id = wdj.asset_group_id
                              AND bsb.alternate_bom_designator IS NULL
LEFT JOIN bom_components_b bic ON bic.bill_sequence_id  = bsb.bill_sequence_id
                              AND bic.component_item_id = wro.inventory_item_id
                              AND NVL(bic.disable_date, SYSDATE+1) > SYSDATE
WHERE  wro.organization_id       = 103
AND    wro.auto_request_material = 'N'
AND    wro.wip_supply_type       = 1
AND    wro.creation_date        >= ADD_MONTHS(SYSDATE, -3)
AND    wro.last_updated_by       = wro.created_by
GROUP  BY CASE WHEN bic.component_item_id IS NOT NULL THEN 'ESTA EN BOM (' || NVL(bic.auto_request_material,'N') || ')'
               ELSE 'NO ESTA EN BOM (carga manual)' END;