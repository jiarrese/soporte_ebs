BEGIN
    dbms_session.set_nls ('NLS_TERRITORY', '"ARGENTINA"');
    dbms_session.set_nls ('NLS_LANGUAGE', '"LATIN AMERICAN SPANISH"');
    mo_global.set_policy_context ('S', 83);
    fnd_global.apps_initialize(6545,56339,7004);  -- AR   
END;


    SELECT msib.inventory_item_id,
       msib.segment1,
       msib.purchasing_enabled_flag,
       msib.outside_operation_flag,
       msib.list_price_per_unit,
       msib.primary_uom_code,
       msib.purchasing_item_flag
FROM   mtl_system_items_b msib
WHERE  msib.inventory_item_id = 12030
AND    msib.organization_id   = (
    SELECT wdj.organization_id 
    FROM   wip_discrete_jobs wdj
    JOIN   wip_entities      we ON we.wip_entity_id = wdj.wip_entity_id
    WHERE  we.wip_entity_name = 'PSL-92440');
    
   SELECT *
    FROM   wip_entities    
    
    
SELECT mic.inventory_item_id,
       mcs.category_set_name,
       mc.segment1,
       mc.segment2
FROM   mtl_item_categories    mic
JOIN   mtl_categories_b       mc  ON mc.category_id      = mic.category_id
JOIN   mtl_category_sets_b    mcs ON mcs.category_set_id = mic.category_set_id
WHERE  mic.inventory_item_id = 12030
AND    mic.organization_id   = (
    SELECT organization_id 
    FROM   wip_discrete_jobs wdj
    JOIN   wip_entities      we ON we.wip_entity_id = wdj.wip_entity_id
    WHERE  we.wip_entity_name = 'PSL-92440');
    
    
SELECT mic.inventory_item_id,
       mcs.category_set_id,
       mcs.category_set_name,
       mc.segment1,
       mc.segment2
FROM   mtl_item_categories    mic
JOIN   mtl_categories_b       mc  ON mc.category_id      = mic.category_id
JOIN   mtl_category_sets_tl   mcs ON mcs.category_set_id = mic.category_set_id
WHERE  mic.inventory_item_id = 12030
AND    mcs.language          = 'ESA'
AND    mic.organization_id   = (
    SELECT wdj.organization_id 
    FROM   wip_discrete_jobs wdj
    JOIN   wip_entities      we ON we.wip_entity_id = wdj.wip_entity_id
    WHERE  we.wip_entity_name = 'PSL-92440');    
    
    
    
SELECT pri.interface_source_line_id,
       pri.item_id,
       pri.process_flag,      -- 'ERROR' = quedó afuera
       pri.quantity,
       pri.destination_type_code,
       pri.creation_date
FROM   po_requisitions_interface_all pri
WHERE  pri.item_id = 12030
ORDER  BY pri.creation_date DESC;

SELECT pie.column_name,
       pie.error_message,
       pie.interface_line_id
FROM   po_interface_errors pie
WHERE  pie.interface_type = 'REQIMPORT'
ORDER  BY pie.creation_date DESC;
    


91861


-- =========================================================
-- 1) Qué corrió realmente el sistema en la última hora/2 horas
--    (para ver si además del Workflow Background se disparó
--     algo más al liberar la OT)
-- =========================================================
SELECT fcr.request_id,
       fcpt.user_concurrent_program_name programa,
       fcr.phase_code,
       fcr.status_code,
       fcr.actual_start_date,
       fcr.actual_completion_date
FROM   fnd_concurrent_requests fcr
       JOIN fnd_concurrent_programs_tl fcpt
         ON fcpt.concurrent_program_id = fcr.concurrent_program_id
        AND fcpt.language = 'US'
WHERE  fcr.request_date >= SYSDATE - (2/24)
ORDER  BY fcr.request_id DESC;


-- =========================================================
-- 2) Buscar la SIC sin filtrar por ítem, por si se creó pero
--    quedó "Incompleta" o sin poder relacionarla al ítem
-- =========================================================
SELECT prh.requisition_header_id,
       prh.segment1            numero_sic,
       prh.authorization_status,
       prh.creation_date,
       prh.preparer_id,
       prl.item_id,
       prl.line_num
FROM   po_requisition_headers_all prh
       JOIN po_requisition_lines_all prl
         ON prl.requisition_header_id = prh.requisition_header_id
WHERE  prh.creation_date >= TRUNC(SYSDATE)
ORDER  BY prh.creation_date DESC;


-- =========================================================
-- 3) Si el paso 2 devuelve un requisition_header_id, revisá en
--    qué paso del workflow de aprobación (REQAPPRV) quedó
-- =========================================================
SELECT wi.item_type,
       wi.item_key,
       wi.begin_date,
       wi.end_date,
       wias.activity_status,
       wpa.activity_name
FROM   wf_items wi
       JOIN wf_item_activity_statuses wias
         ON wias.item_type = wi.item_type AND wias.item_key = wi.item_key
       JOIN wf_process_activities wpa
         ON wpa.instance_id = wias.process_activity
WHERE  wi.item_type = 'REQAPPRV'
       AND wi.item_key = TO_CHAR(&REQUISITION_HEADER_ID)   -- del paso 2
ORDER  BY wias.begin_date DESC;


-- =========================================================
-- 4) Notificaciones abiertas de esa SIC (si quedó esperando
--    que alguien la apruebe, va a aparecer acá)
-- =========================================================
SELECT wn.notification_id,
       wn.subject,
       wn.status,
       wn.recipient_role,
       wn.begin_date
FROM   wf_notifications wn
WHERE  wn.item_type = 'REQAPPRV'
       AND wn.item_key = TO_CHAR(&REQUISITION_HEADER_ID)
ORDER  BY wn.begin_date DESC;


SELECT prh.requisition_header_id,
       prh.segment1            numero_sic,
       prh.authorization_status,
       prh.creation_date,
       prh.preparer_id,
       prl.item_id,
       prl.line_num
FROM   po_requisition_headers_all prh
       JOIN po_requisition_lines_all prl
         ON prl.requisition_header_id = prh.requisition_header_id
WHERE  prh.creation_date >= TRUNC(SYSDATE)
ORDER  BY prh.creation_date DESC;


SELECT fpot.user_profile_option_name,
       fpov.level_id,
       DECODE(fpov.level_id,
              10001, 'Site',
              10002, 'Application',
              10003, 'Responsibility',
              10004, 'User', fpov.level_id) nivel,
       fpov.profile_option_value
FROM   fnd_profile_options fpo
       JOIN fnd_profile_options_tl fpot
         ON fpot.application_id     = fpo.application_id
        AND fpot.profile_option_name = fpo.profile_option_name
        AND fpot.language = USERENV('LANG')
       LEFT JOIN fnd_profile_option_values fpov
         ON fpov.application_id     = fpo.application_id
        AND fpov.profile_option_id  = fpo.profile_option_id
WHERE  fpot.user_profile_option_name LIKE '%Direct Delivery%Shop Floor%'
ORDER  BY fpov.level_id;


SELECT table_name, column_name
FROM   all_tab_columns
WHERE  table_name IN ('FND_PROFILE_OPTIONS', 'FND_PROFILE_OPTIONS_B', 'FND_PROFILE_OPTIONS_TL', 'FND_PROFILE_OPTION_VALUES')
ORDER  BY table_name, column_id;


SELECT fpot.user_profile_option_name,
       fpov.level_id,
       DECODE(fpov.level_id,
              10001, 'Site',
              10002, 'Application',
              10003, 'Responsibility',
              10004, 'User', fpov.level_id) nivel,
       fpov.level_value,
       fpov.profile_option_value
FROM   fnd_profile_options fpo
       JOIN fnd_profile_options_tl fpot
         ON fpot.profile_option_name = fpo.profile_option_name
        AND fpot.language = USERENV('LANG')
       LEFT JOIN fnd_profile_option_values fpov
         ON fpov.application_id    = fpo.application_id
        AND fpov.profile_option_id = fpo.profile_option_id
WHERE  fpot.user_profile_option_name LIKE '%Direct Delivery%Shop Floor%'
ORDER  BY fpov.level_id;


SELECT fpot.user_profile_option_name,
       fpo.profile_option_name,
       fpo.application_id
FROM   fnd_profile_options fpo
       JOIN fnd_profile_options_tl fpot
         ON fpot.profile_option_name = fpo.profile_option_name
        AND fpot.language = USERENV('LANG')
WHERE  UPPER(fpot.user_profile_option_name) LIKE '%SHOP FLOOR%'
   OR  UPPER(fpo.profile_option_name) LIKE '%SHOP_FLOOR%'
   OR  UPPER(fpo.profile_option_name) LIKE '%SHOPFLOOR%'
   OR  UPPER(fpot.user_profile_option_name) LIKE '%DIRECT DELIVERY%'
ORDER  BY fpot.user_profile_option_name;


SELECT prh.requisition_header_id,
       prh.segment1            numero_sic,
       prh.authorization_status,
       prh.creation_date,
       prl.item_id,
       prl.line_num
FROM   po_requisition_headers_all prh
       JOIN po_requisition_lines_all prl
         ON prl.requisition_header_id = prh.requisition_header_id
WHERE  prh.creation_date >= TRUNC(SYSDATE)
ORDER  BY prh.creation_date DESC;


SELECT fpot.user_profile_option_name,
       DECODE(fpov.level_id,
              10001, 'Site',
              10002, 'Application',
              10003, 'Responsibility',
              10004, 'User', fpov.level_id) nivel,
       fpov.level_value,
       fpov.profile_option_value
FROM   fnd_profile_options fpo
       JOIN fnd_profile_options_tl fpot
         ON fpot.profile_option_name = fpo.profile_option_name
        AND fpot.language = USERENV('LANG')
       JOIN fnd_profile_option_values fpov
         ON fpov.application_id    = fpo.application_id
        AND fpov.profile_option_id = fpo.profile_option_id
WHERE  UPPER(fpot.user_profile_option_name) LIKE '%SHOP FLOOR%'
ORDER  BY fpov.level_id;


-- Preparer asignado a las SIC generadas por EAM y su límite de aprobación
SELECT prh.segment1              numero_sic,
       prh.authorization_status,
       papf.full_name            preparer,
       pap.approval_group_id,
       pag.amount_limit
FROM   po_requisition_headers_all prh
       JOIN per_all_people_f papf ON papf.person_id = prh.preparer_id
       LEFT JOIN po_position_controls_all_v pap ON pap.job_id = papf.person_id  -- ajustar según si usan Job o Position
       LEFT JOIN po_approval_groups pag ON pag.approval_group_id = pap.approval_group_id
WHERE  prh.creation_date >= TRUNC(SYSDATE) - 7
ORDER  BY prh.creation_date DESC;


SELECT table_name
FROM   all_tables
WHERE  table_name LIKE 'PO%APPROV%'
ORDER  BY table_name;