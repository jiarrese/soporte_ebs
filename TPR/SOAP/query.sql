select fnd_web_sec.validate_login('ASADMIN','Tpr2026!') from dual;


SELECT bug_number, creation_date 
FROM ad_bugs 
WHERE bug_number IN ('13602850','9004712','23645824','29555671','28785455','9668283')
ORDER BY bug_number;

SELECT *--transaction_type, transaction_subtype, standard_code, party_type, enabled_flag
FROM apps.ecx_transactions_b
WHERE transaction_id = 169;

SELECT *--h.party_type, d.transaction_type, d.transaction_subtype, d.map_id, d.source_tp_location_code, d.status
FROM apps.ecx_tp_headers h, apps.ecx_tp_details d
WHERE h.tp_header_id = d.tp_header_id

AND d.transaction_type = 'INI';


SELECT component_name, component_status, component_type
FROM apps.fnd_svc_components
WHERE UPPER(component_name) LIKE '%WEB SERVICE%' OR UPPER(component_name) LIKE '%ECX%';

SELECT tp_detail_id, source_tp_location_code, external_tp_location_code
FROM apps.ecx_tp_details
WHERE tp_header_id = 41 AND map_id = 63;


SELECT owner, table_name, column_name
FROM all_tab_columns
WHERE column_name = 'EXT_PROCESS_ID'
AND owner IN ('APPS','APPLSYS')
ORDER BY table_name;

SELECT owner, table_name, column_name
FROM all_tab_columns
WHERE owner IN ('APPS','APPLSYS')
AND (UPPER(table_name) LIKE '%ECX%EXT%' OR UPPER(column_name) LIKE '%EXTERNAL%TRANS%')
ORDER BY table_name, column_name;


SELECT text FROM all_views WHERE owner='APPS' AND view_name='ECX_TP_DETAILS_V';


SELECT ep.ext_process_id, ep.transaction_id, et.transaction_type, et.transaction_subtype,
       ep.standard_id, es.standard_code, ep.ext_type, ep.ext_subtype, ep.direction
FROM apps.ecx_ext_processes ep, apps.ecx_transactions_b et, apps.ecx_standards_b es
WHERE ep.transaction_id = et.transaction_id
AND ep.standard_id = es.standard_id
AND ep.ext_process_id IN (111,221,222,223,224)
ORDER BY ep.ext_process_id;