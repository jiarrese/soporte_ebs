/* 1. Create Tuning Task*/

DECLARE
l_sql_tune_task_id VARCHAR2(100);
BEGIN
l_sql_tune_task_id := DBMS_SQLTUNE.create_tuning_task (
sql_id => 'fz82a2bf9f24x',
scope => DBMS_SQLTUNE.scope_comprehensive,
time_limit => 50000,
task_name => 'fz82a2bf9f24x_tuning',
description => 'Tuning task1 for statement axuj2u7mv3y85');
DBMS_OUTPUT.put_line('l_sql_tune_task_id: ' || l_sql_tune_task_id);
END;
/

/*2. Execute Tuning task: */

EXEC DBMS_SQLTUNE.execute_tuning_task(task_name => 'fz82a2bf9f24x_tuning');


/* 3. Get the Tuning advisor report.*/

select dbms_sqltune.report_tuning_task('fz82a2bf9f24x_tuning') from dual;


/* 4. Get list of tuning task present in database: */

SELECT *--TASK_NAME, STATUS 
FROM DBA_ADVISOR_LOG 
WHERE TASK_NAME = 'fz82a2bf9f24x_tuning';


execute dbms_sqltune.accept_sql_profile(task_name => 'axuj2u7mv3y85_tuning', task_owner => 'SYSTEM', replace => TRUE);

execute dbms_sqltune.accept_sql_profile(task_name => 'axuj2u7mv3y85_tuning', task_owner => 'SYSTEM', replace => TRUE, profile_type => DBMS_SQLTUNE.PX_PROFILE);


create index INV.IDX$$_1B1130001 on INV.MTL_ITEM_CATEGORIES("CATEGORY_ID");

create index AR.IDX$$_1B1130002 on AR.RA_CUSTOMER_TRX_LINES_ALL("INVENTORY_ITEM_ID");

create index INV.IDX$$_1B1130003 on INV.MTL_CATEGORY_SETS_TL("CATEGORY_SET_NAME","LANGUAGE");


/* 5. Drop a tuning task: */

execute dbms_sqltune.drop_tuning_task('axuj2u7mv3y85_tuning');


execute dbms_stats.gather_table_stats(ownname => 'BOLINF', tabname => 'XX_JL_AP_IBSF_CONT_TEMP', estimate_percent => DBMS_STATS.AUTO_SAMPLE_SIZE, method_opt => 'FOR ALL COLUMNS SIZE AUTO');


execute dbms_sqltune.accept_sql_profile(task_name => '82gy5dcr6sa2r_tuning', task_owner => 'APPS', replace => TRUE);


SELECT *
FROM V$SQL_PLAN
WHERE SQL_ID = '46ht0z1zmar8c'  --'36g3b30mhcrbh'
ORDER BY ID;

SELECT * FROM dba_sys_privs X 
WHERE 1=1
--AND grantee = 'APPS'
AND privilege = 'ADMINISTER SQL MANAGEMENT OBJECT';

SELECT *
FROM DBA_USERS
ORDER BY LAST_LOGIN DESC

GRANT ADMINISTER SQL MANAGEMENT OBJECT TO BOLINF;


BEGIN
  dbms_sqltune.accept_sql_profile(
    task_name   => '36g3b30mhcrbh_tuning_task11',
    task_owner  => 'APPS',
    replace     => TRUE
  );
END;
/

SELECT * FROM dba_sql_profiles 
order by created desc

 WHERE name = '46ht0z1zmar8c_tuning';


execute dbms_stats.gather_table_stats(ownname => 'BOLINF', tabname => 'XX_INTOUT_TRXS_TEMP', estimate_percent => DBMS_STATS.AUTO_SAMPLE_SIZE, method_opt => 'FOR ALL COLUMNS SIZE AUTO');





-------------------------------------------------------------------------------
ADDITIONAL INFORMATION SECTION
-------------------------------------------------------------------------------
- Existe el perfil SQL "SYS_SQLPROF_019c915ef11e0001" para esta sentencia y
  se ha ignorado durante el proceso de ajuste.
  
BEGIN
  DBMS_SQLTUNE.DROP_SQL_PROFILE(
    name => 'SYS_SQLPROF_019c915ef11e0001',
    ignore => FALSE -- Set to TRUE to ignore errors if the profile does not exist
  );
END;
/

DECLARE
  baselines_dropped PLS_INTEGER;
BEGIN
  baselines_dropped := DBMS_SPM.DROP_SQL_PLAN_BASELINE (
    sql_id => '46ht0z1zmar8c' -- Replace with the actual SQL ID
  );
  DBMS_OUTPUT.PUT_LINE(baselines_dropped || ' plan baselines dropped.');
END;
/