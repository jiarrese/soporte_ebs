BEGIN
    dbms_session.set_nls ('NLS_TERRITORY', '"ARGENTINA"');
    dbms_session.set_nls ('NLS_LANGUAGE', '"LATIN AMERICAN SPANISH"');
    mo_global.set_policy_context ('S', 896);
    fnd_global.apps_initialize(6545,56339,7004);  -- AR   
END;



select user_name, role_name, start_date, expiration_date
from apps.wf_user_roles
where user_name = 'ASADMIN'
and role_name like '%SCHEMA_CONNECT%';


set pagesize 0
set linesize 300
set trimspool on

select 'INVOICE_ID=' || ai.invoice_id
    || ' | INVOICE_NUM=' || ai.invoice_num
    || ' | INVOICE_DATE=' || to_char(ai.invoice_date,'YYYY-MM-DD')
    || ' | AMOUNT=' || ai.invoice_amount
    || ' | CURRENCY=' || ai.invoice_currency_code
    || ' | ORG_ID=' || ai.org_id
    || ' | VENDOR_ID=' || ai.vendor_id
    || ' | VENDOR_NAME=' || pv.vendor_name
    || ' | VENDOR_PARTY_ID=' || pv.party_id
    || ' | VENDOR_SITE_ID=' || ai.vendor_site_id
    || ' | VENDOR_SITE_CODE=' || pvs.vendor_site_code
    || ' | VENDOR_SITE_PARTY_SITE_ID=' || pvs.party_site_id
from apps.ap_invoices_all ai
join apps.po_vendors pv on pv.vendor_id = ai.vendor_id
join apps.po_vendor_sites_all pvs on pvs.vendor_site_id = ai.vendor_site_id
where rownum <= 1
and ai.creation_date >=  sysdate -60
and ai.org_id = 896
order by ai.creation_date desc;

select 'LINE_NUM=' || line_number
    || ' | AMOUNT=' || amount
    || ' | LINE_TYPE=' || line_type_lookup_code
    || ' | DESCRIPTION=' || description
from apps.ap_invoice_lines_all
where invoice_id = (12664687)
and rownum <= 1;


select *
from hr_operating_units


select 'LINE_NUM=' || line_number
    || ' | AMOUNT=' || amount
    || ' | LINE_TYPE=' || line_type_lookup_code
    || ' | DESCRIPTION=' || description
from apps.ap_invoice_lines_all
where invoice_id = 12664687
order by line_number;

select *--user_concurrent_program_name, running, pending_normal
from apps.fnd_concurrent_requests fcr, apps.fnd_concurrent_programs_tl fcpt
where fcr.concurrent_program_id = fcpt.concurrent_program_id
and fcpt.user_concurrent_program_name like '%Workflow Background%'
and fcr.status_code in ('R','I')
order by fcr.request_id desc
fetch first 5 rows only;


select 'AP_INVOICES_INTERFACE' as tabla, count(*) as cantidad from apps.ap_invoices_interface where invoice_num = 'API-TEST-001';

select 'AP_INVOICES_ALL' as tabla, count(*) as cantidad from apps.ap_invoices_all where invoice_num = 'API-TEST-001';

select transaction_type, transaction_subtype, direction, status, creation_date
from apps.ecx_document
where creation_date > sysdate - 1
order by creation_date desc
fetch first 10 rows only;


select table_name from all_tables
where owner = 'APPS' and table_name like 'ECX%'
order by table_name;


select owner, table_name from all_tables where table_name like 'ECX%' order by owner, table_name;

select owner, synonym_name, table_owner, table_name from all_synonyms where synonym_name like 'ECX%' and rownum <= 20;


select * from apps.ecx_doclogs 
order by time_stamp desc

where creation_date > sysdate - 1 order by creation_date desc fetch first 10 rows only;


select * from apps.ecx_inbound_logs 
order by time_stamp desc

where creation_date > sysdate - 1 order by creation_date desc fetch first 10 rows only;


begin
  fnd_profile.save(
    x_name => 'AFLOG_ENABLED',
    x_value => 'Y',
    x_level_name => 'SITE'
  );
  commit;
end;
/

select fnd_profile.value('AFLOG_ENABLED') from dual;


FND: Nivel Registro Depuración

set pagesize 0
set linesize 300
set trimspool on
set long 5000

select to_char(timestamp,'HH24:MI:SS') || ' | ' || module || ' | ' || message_text
from apps.fnd_log_messages
where timestamp > sysdate - (10/1440)
order by log_sequence desc
fetch first 100 rows only;


select owner, name, queue_table, enqueue_enabled, dequeue_enabled, queue_type
from dba_queues
where name like '%ECX_INBOUND%' or name like '%ECX_IN%';

select privilege, grantee
from dba_tab_privs
where table_name = 'ECX_INQUEUE'
and grantee in ('APPLSYS','PUBLIC');


select privilege, grantee, table_name
from dba_tab_privs
where table_name in ('ECX_INQUEUE','ECX_IN_OAG_Q_TABLE')
order by grantee;


begin
  dbms_aqadm.grant_queue_privilege(
    privilege    => 'ENQUEUE',
    queue_name   => 'APPLSYS.ECX_INBOUND',
    grantee      => 'APPS',
    grant_option => FALSE
  );
end;
/
commit;

select msgid, corrid, queue, state, enq_time
from apps.aq$ecx_inqueue
where enq_time > sysdate - (1/24)
order by enq_time desc;

select count(*) from applsys.ecx_inqueue;

select msgid, enq_time, state from applsys.ecx_inqueue where enq_time > sysdate - (1/24) order by enq_time desc;

select count(*) from applsys.ecx_inqueue;
select count(*) from apps.ap_invoices_interface where invoice_num = 'API-TEST-001';
select count(*) from apps.ap_invoices_all where invoice_num = 'API-TEST-001';


select *
from FND_SOA_RUNTIME 

select bug_number, creation_date from ad_bugs where bug_number in ('15914125','22839153') order by bug_number;

select *
from apps.ecx_doclogs
order by time_stamp desc

where creation_date > sysdate - (1/24)

order by creation_date desc
fetch first 10 rows only;


select sysdate from dual;

select count(*) from apps.ap_invoices_interface where invoice_num = 'API-TEST-001';
select count(*) from apps.ap_invoices_all where invoice_num = 'API-TEST-001';
select count(*) from applsys.ecx_inqueue;

select transaction_type, transaction_subtype, direction, status, time_stamp
from apps.ecx_doclogs
order by time_stamp desc
fetch first 5 rows only;

select * from apps.ecx_error_msgs

where creation_date > to_date('23/07/2026 15:29:00','DD/MM/YYYY HH24:MI:SS')
order by creation_date desc
fetch first 10 rows only;


select to_char(timestamp,'HH24:MI:SS') || ' | ' || module || ' | ' || message_text
from apps.fnd_log_messages
where timestamp between to_date('23/07/2026 15:29:00','DD/MM/YYYY HH24:MI:SS')
                     and to_date('23/07/2026 15:30:30','DD/MM/YYYY HH24:MI:SS')
order by log_sequence
fetch first 100 rows only;

select column_name from all_tab_columns where owner='ECX' and table_name='ECX_ERROR_MSGS' order by column_id;


select invoice_id, invoice_num, vendor_id, creation_date, invoice_amount, invoice_currency_code
from apps.ap_invoices_all
where vendor_id = 3460505
and creation_date > sysdate - (2/24)
order by creation_date desc;


select invoice_id, invoice_num, vendor_id, source, creation_date, status
from apps.ap_invoices_interface
where creation_date > sysdate - (2/24)
order by creation_date desc;

select invoice_id, invoice_num, vendor_id, source, creation_date, status
from apps.ap_invoices_interface
where creation_date > sysdate - (2/24)
order by creation_date desc;


select invoice_id, invoice_num, vendor_id, source, creation_date, status
from apps.ap_invoices_interface
where creation_date > sysdate - (2/24)
order by creation_date desc;


AP_XML_INVOICE_INBOUND_PKG


select h.invoice_id, h.vendor_id
    from   ap_invoices_interface h
    where  h.source like 'XML GATEWAY'
    
    
select count(*) from applsys.ecx_inqueue;

select msgid, enq_time, state from applsys.ecx_inqueue order by enq_time desc fetch first 5 rows only;

select invoice_id, invoice_num, vendor_id, creation_date from apps.ap_invoices_interface where creation_date > sysdate - (1/24) order by creation_date desc;

select invoice_id, invoice_num, vendor_id, creation_date from apps.ap_invoices_all where creation_date > sysdate - (1/24) order by creation_date desc;    


select component_name, component_status
from apps.fnd_svc_components
where component_name like '%ECX%' or component_name like '%Inbound%' or component_name like '%Transaction Agent%';


select column_name from all_tab_columns where owner='APPLSYS' and table_name='ECX_INQUEUE' order by column_id;


select count(*) from applsys.ecx_inqueue;
select count(*) from table(dbms_aqadm.get_queue_table_objects('ECX_INQUEUE'));

select count(*) from applsys.wf_error;

select mail_status, count(*) from apps.ecx_tran_stage_data
where creation_date > sysdate - (2/24)




select count(*) from applsys.wf_error;

select * from apps.ecx_tran_stage_data
where rownum < 10


where creation_date > sysdate - (2/24)
group by mail_status;


select invoice_id, invoice_num, vendor_id, vendor_site_id, source, group_id, status, creation_date
from apps.ap_invoices_interface
where creation_date > sysdate - (1/24)
order by creation_date desc;


select invoice_id, invoice_num, vendor_id, creation_date, invoice_amount
from apps.ap_invoices_all
where creation_date > sysdate - (1/24)
order by creation_date desc
fetch first 20 rows only;


select fu.user_name, frr.responsibility_name, fa.application_short_name, furg.start_date, furg.end_date
from apps.fnd_user_resp_groups_all furg
join apps.fnd_user fu on fu.user_id = furg.user_id
join apps.fnd_responsibility_tl frr on frr.responsibility_id = furg.responsibility_id and frr.language = 'US'
join apps.fnd_application fa on fa.application_id = furg.responsibility_application_id
where fu.user_name = 'JARRESE';


select responsibility_name, application_short_name
from apps.fnd_responsibility_tl frt, apps.fnd_responsibility fr, apps.fnd_application fa
where frt.responsibility_id = fr.responsibility_id
and fr.application_id = fa.application_id
and frt.language = 'US'
and fa.application_short_name = 'SQLAP'
and rownum <= 10;


select fr.responsibility_key, frt.responsibility_name, fa.application_short_name, fr.responsibility_id, fr.application_id
from apps.fnd_responsibility fr, apps.fnd_responsibility_tl frt, apps.fnd_application fa
where fr.responsibility_id = frt.responsibility_id
and fr.application_id = fa.application_id
and frt.language = 'US'
and frt.responsibility_name = 'TPR AP Super Usuario';


select column_name from all_tab_columns where owner='ECX' and table_name='ECX_TP_HEADERS' order by column_id;

select column_name from all_tab_columns where owner='ECX' and table_name='ECX_TP_DETAILS' order by column_id;


select h.tp_header_id, h.party_id, h.party_site_id, d.tp_detail_id, d.map_id, d.source_tp_location_code, d.external_tp_location_code, d.protocol_type
from apps.ecx_tp_headers h, apps.ecx_tp_details d
where h.tp_header_id = d.tp_header_id
and h.party_id = 4146252;


select * from apps.ecx_tp_headers;

select * from apps.ecx_tp_details;


select h.tp_header_id, h.party_type, h.party_id, h.party_site_id
from apps.ecx_tp_headers h;


select tp_detail_id, tp_header_id, map_id, connection_type, protocol_type, source_tp_location_code, external_tp_location_code
from apps.ecx_tp_details;

select ecx.map_id, ecx.transaction_type, ecx.transaction_subtype, ecx.std_id
from apps.ecx_transactions_b ecx
where ecx.transaction_type = 'AP' and ecx.transaction_subtype = 'INI';

select column_name from all_tab_columns where owner='ECX' and table_name='ECX_TRANSACTIONS_B' order by column_id;


select transaction_id, transaction_type, transaction_subtype, party_type, enabled, application_id
from apps.ecx_transactions_b
where transaction_type = 'AP' and transaction_subtype = 'INI';

select column_name from all_tab_columns where owner='ECX' and table_name='ECX_MAPPINGS' order by column_id;

select map_id, map_code, description, enabled
from apps.ecx_mappings
where upper(map_code) like '%AP%INI%'
or upper(map_code) like '%INVOICE%'
or upper(description) like '%INVOICE%'
or upper(description) like '%PROCESS_INVOICE%';

select map_id, map_code, description, enabled
from apps.ecx_mappings
where upper(map_code) like '%171_PROCESS_INVOICE%'
or upper(map_code) like '%PROCESS_INVOICE%';

select map_id, map_code, enabled,
       substr(description, 1, 300) as desc_inicio
from apps.ecx_mappings
where upper(description) like '%APXMLINB%'
or upper(description) like '%AP:INI%'
or (upper(description) like '%PRODUCT AP%' and upper(description) like '%INVOICE%')
or upper(map_code) like '%APXMLINB%';


select invoice_id, invoice_num, vendor_id, creation_date, status
from apps.ap_invoices_interface
where creation_date > sysdate - (1/24)
order by creation_date desc;



select * from apps.ecx_tp_headers
where creation_date like sysdate;

select * from apps.ecx_tp_details
where creation_date like sysdate;


select invoice_id, invoice_num, vendor_id, vendor_site_id, source, status, creation_date
from apps.ap_invoices_interface
where creation_date > sysdate - (1/24)
order by creation_date desc;


select invoice_id, invoice_num, vendor_id, creation_date, invoice_amount
from apps.ap_invoices_all
where creation_date > sysdate - (1/24)
order by creation_date desc;



select transaction_type, transaction_subtype, direction, status, time_stamp
from apps.ecx_doclogs
where time_stamp > sysdate - (1/24)
order by time_stamp desc;

select *--transaction_type, transaction_subtype, status, time_stamp
from apps.ecx_inbound_logs
where time_stamp > sysdate - (1/24)
order by time_stamp desc;

select *--error_id, message, message_parameters
from apps.ecx_error_msgs
where error_id in (124314
,124312
);


select X.ROWID, transaction_id, transaction_type, transaction_subtype, party_type, enabled
from apps.ecx_transactions_b X
where transaction_type = 'AP' and transaction_subtype = 'INI';


select h.tp_header_id, h.party_type, h.party_id, h.party_site_id,
       d.tp_detail_id, d.map_id, d.source_tp_location_code, d.external_tp_location_code, d.username
from apps.ecx_tp_headers h, apps.ecx_tp_details d
where h.tp_header_id = d.tp_header_id
and h.party_id = 3460505;

select organization_id, name, business_group_id
from apps.hr_operating_units
where name like '%TPR%';

select org_id from apps.po_vendor_sites_all where vendor_site_id = 3019254;


select transaction_type, transaction_subtype, direction, status, time_stamp
from apps.ecx_doclogs
where time_stamp > sysdate - (10/1440)
order by time_stamp desc;


select trigger_id, msgid, status, error_id, time_stamp
from apps.ecx_inbound_logs
where time_stamp > sysdate - (10/1440)
order by time_stamp desc;

select invoice_id, invoice_num, vendor_id, creation_date
from apps.ap_invoices_interface
where creation_date > sysdate - (10/1440)
order by creation_date desc;

select to_char(sysdate,'DD/MM/YYYY HH24:MI:SS') as ahora from dual;

select count(*) from applsys.ecx_inqueue;

select component_name, component_status
from apps.fnd_svc_components
where component_name like '%ECX%';

select invoice_id, invoice_num, vendor_id, group_id, source, creation_date
from apps.ap_invoices_interface
where creation_date > sysdate - (30/1440)
order by creation_date desc;


select transaction_type, transaction_subtype, direction, status, time_stamp
from apps.ecx_doclogs
where time_stamp > sysdate - (10/1440)
order by time_stamp desc;


select trigger_id, msgid, status, error_id, time_stamp
from apps.ecx_inbound_logs
where time_stamp > sysdate - (10/1440)
order by time_stamp desc;

select invoice_id, invoice_num, vendor_id, group_id, source, creation_date
from apps.ap_invoices_interface
where creation_date > sysdate - (10/1440)
order by creation_date desc;


select invoice_id, invoice_num, vendor_id, creation_date
from apps.ap_invoices_interface
where vendor_id = 3460505
order by creation_date desc
fetch first 5 rows only;


select msgid, enq_time, state
from applsys.ecx_inqueue
order by enq_time desc
fetch first 5 rows only;


select *--error_id, message, message_parameters
from apps.ecx_error_msgs
where error_id in (124318
,124316
);
