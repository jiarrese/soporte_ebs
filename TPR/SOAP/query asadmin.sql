set pagesize 200
set linesize 200

select count(*) as intentos_fallidos_asadmin
from apps.fnd_unsuccessful_logins
where user_id = 3871;

select max(start_time) as ultimo_intento_fallido
from apps.fnd_unsuccessful_logins
where user_id = 3871;

select profile_option_name, user_id, level_value, level_value_application_id
from apps.fnd_profile_option_values pov, apps.fnd_profile_options po
where po.profile_option_id = pov.profile_option_id
and po.profile_option_name in ('SIGNON_PASSWORD_FAILURE_LIMIT','SIGNONPASSWORDFAILURELIMIT')
and rownum < 20;


set pagesize 0
set linesize 200
set trimspool on

select line || ': ' || text
from all_source
where owner = 'APPS' and name = 'FND_SECURITY_PKG' and type = 'PACKAGE BODY'
and line between 570 and 630
order by line;

UMX|APPS_SCHEMA_CONNECT


set pagesize 200
set linesize 200
col role_name for a30
col user_name for a15
col start_date for a12
col end_date for a12

select *--wur.user_name, wur.role_name, wur.start_date, wur.end_date
from apps.wf_user_roles wur
where wur.user_name = 'ASADMIN'

and wur.role_name like '%APPS_SCHEMA_CONNECT%';


set pagesize 200
set linesize 200
col role_name for a30
col display_name for a40

echo "=== el rol existe como definicion? ==="

select *--name, display_name, description
from apps.wf_roles
where name like '%APPS_SCHEMA_CONNECT%' or upper(display_name) like '%SCHEMA CONNECT%';

echo "=== todos los roles actuales de ASADMIN ==="

select *--role_name, start_date, end_date
from apps.wf_user_roles
where user_name = 'ASADMIN';

echo "=== el usuario ASADMIN existe en wf_users? ==="

select name, status, orig_system, orig_system_id
from apps.wf_users
where name = 'ASADMIN';


update (
select CONCURRENT_QUEUE_NAME, target_node, control_code, x.rowid
from FND_CONCURRENT_QUEUES x
where control_code = 'N'
) set control_code = null , target_node = 'EBSAPPTEST'

select *--user_name, role_name, start_date, end_date
from apps.wf_user_roles
where user_name = 'ASADMIN'
and role_name like '%APPS_SCHEMA_CONNECT%';


select *--user_name, role_name, start_date
from apps.wf_user_roles
where user_name = 'ASADMIN'


select user_name, role_name, start_date, expiration_date
from apps.wf_user_roles
where user_name = 'ASADMIN'

and role_name like '%SCHEMA_CONNECT%';
and role_name like '%SCHEMA_CONNECT%';