/* 1. Create Tuning Task*/

DECLARE
l_sql_tune_task_id VARCHAR2(100);
BEGIN
l_sql_tune_task_id := DBMS_SQLTUNE.create_tuning_task (
sql_id => 'abdu57vnqn8r6',
scope => DBMS_SQLTUNE.scope_comprehensive,
time_limit => 50000,
task_name => 'abdu57vnqn8r6_tuning',
description => 'Tuning task1 for statement abdu57vnqn8r6');
DBMS_OUTPUT.put_line('l_sql_tune_task_id: ' || l_sql_tune_task_id);
END;
/

/*2. Execute Tuning task: */

EXEC DBMS_SQLTUNE.execute_tuning_task(task_name => 'abdu57vnqn8r6_tuning');


/* 3. Get the Tuning advisor report.*/

select dbms_sqltune.report_tuning_task('abdu57vnqn8r6_tuning') from dual;


/* 4. Get list of tuning task present in database: */

SELECT *--TASK_NAME, STATUS 
FROM DBA_ADVISOR_LOG 
WHERE TASK_NAME = '7xt226nz7aq38_tuning';



execute dbms_sqltune.accept_sql_profile(task_name =>'dhfn48yyqtf4b_tuning', task_owner => 'SYSTEM', replace => TRUE);


EXEC DBMS_SQLTUNE.DROP_SQL_PROFILE(name => 'ood_axuj2u7mv3y85_367465877');

-- 2) Aceptar el profile recomendado con nombre propio y force_match
BEGIN
  DBMS_SQLTUNE.ACCEPT_SQL_PROFILE(
    task_name   => 'axuj2u7mv3y85_tuning',
    task_owner  => 'SYSTEM',
    name        => 'XX_axuj2u7mv3y85_profile',
    description => 'Estabiliza plan, evita MERGE JOIN CARTESIAN - reporte 25/06/2026',
    force_match => TRUE,   -- cubre variantes de literales si las hubiera
    replace     => TRUE);
END;
/


-- Confirmar que quedó ENABLED y único
SELECT name, status, force_matching, created
FROM   dba_sql_profiles
WHERE  name LIKE '%axuj2u7mv3y85%';

SELECT * FROM TABLE(
  DBMS_XPLAN.DISPLAY_CURSOR('axuj2u7mv3y85', NULL, 'ALLSTATS LAST'));


-- Ejecutar la query / cursor y verificar que toma el profile:
SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY_CURSOR(NULL, NULL, 'ALLSTATS LAST'));
-- En la sección Note debe figurar:
--   - SQL profile XX_axuj2u7mv3y85_profile used for this statement
-- y el Plan hash value debe ser 3730096441 (o 230244088), NO 2899238689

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



1- SQL Profile Finding (see explain plans section below)
--------------------------------------------------------
  Se ha encontrado un plan de ejecución potencialmente mejor para esta
  sentencia.

  Recommendation (estimated benefit: 83.38%)
  ------------------------------------------
  - Puede aceptar el perfil SQL recomendado.
    execute dbms_sqltune.accept_sql_profile(task_name => '7xt226nz7aq38_tuning', task_owner => 'SYSTEM', replace => TRUE);

2- Index Finding (see explain plans section below)
--------------------------------------------------
  El plan de ejecución de esta sentencia se puede mejorar mediante la creación
  de uno o más índices.

  Recommendation (estimated benefit: 66.32%)
  ------------------------------------------
  - Puede ejecutar el Asesor de Acceso para mejorar el diseño del esquema
    físico o crear el índice recomendado.
    create index AP.IDX$$_1B13C0001 on AP.AP_INVOICE_DISTRIBUTIONS_ALL("LINE_TYPE_LOOKUP_CODE","AWT_INVOICE_PAYMENT_ID","WITHHOLDING_TAX_CODE_ID");

  - Puede ejecutar el Asesor de Acceso para mejorar el diseño del esquema
    físico o crear el índice recomendado.
    create index AP.IDX$$_1B13C0008 on AP.AP_INVOICE_DISTRIBUTIONS_ALL("LINE_TYPE_LOOKUP_CODE","WITHHOLDING_TAX_CODE_ID","AWT_INVOICE_PAYMENT_ID");

  - Puede ejecutar el Asesor de Acceso para mejorar el diseño del esquema
    físico o crear el índice recomendado.
    create index APPLSYS.IDX$$_1B13C000C on
    APPLSYS.FND_LOOKUP_VALUES("LANGUAGE","LOOKUP_TYPE","LOOKUP_CODE","MEANING") ;

  - Puede ejecutar el Asesor de Acceso para mejorar el diseño del esquema
    físico o crear el índice recomendado.
    create index AR.IDX$$_1B13C000D on AR.AR_CASH_RECEIPT_HISTORY_ALL("STATUS", "CURRENT_RECORD_FLAG","CASH_RECEIPT_ID");

  - Puede ejecutar el Asesor de Acceso para mejorar el diseño del esquema
    físico o crear el índice recomendado.
    create index APPLSYS.IDX$$_1B13C000F on APPLSYS.FND_LOOKUP_VALUES("LOOKUP_TYPE","LANGUAGE");

  - Puede ejecutar el Asesor de Acceso para mejorar el diseño del esquema
    físico o crear el índice recomendado.
    create index AP.IDX$$_1B13C0010 on AP.AP_INVOICES_ALL("ORG_ID");
    
    -- Ver qué otras queries referencian este índice recientemente
SELECT sql_id, sql_text
FROM v$sql
WHERE sql_text LIKE '%AP_INVOICES_ALL%'
AND sql_text LIKE '%ORG_ID%'
AND parsing_schema_name = 'APPS'
AND rownum <= 20;