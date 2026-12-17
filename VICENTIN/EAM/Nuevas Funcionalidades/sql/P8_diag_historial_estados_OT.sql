-- =====================================================================
-- P8_diag_historial_estados_OT.sql
-- EAM Vicentin - Existe historial de cambios de estado de las OTs?
-- Solo lectura. Correr con F5 en TOAD (PROD o TEST). Salida en salidas.
-- =====================================================================
SET ECHO OFF
SET FEEDBACK OFF
SET VERIFY OFF
SET DEFINE OFF
SET TIMING OFF
SET SQLBLANKLINES ON
SET TRIMSPOOL ON
SET LINESIZE 300
SET PAGESIZE 5000
SET SERVEROUTPUT ON SIZE UNLIMITED
WHENEVER SQLERROR CONTINUE
SPOOL "D:\soporte_ebs\VICENTIN\EAM\Nuevas Funcionalidades\salidas\P8_diag_historial_estados_OT.txt"

PROMPT >>> 1. Tablas EAM/WIP con columnas de estado (candidatas a historial)
SELECT owner, table_name, column_name
  FROM all_tab_columns
 WHERE owner IN ('EAM','WIP')
   AND column_name IN ('USER_DEFINED_STATUS_ID','STATUS_TYPE','NEW_STATUS','OLD_STATUS',
                       'FROM_STATUS','TO_STATUS','NEW_SYSTEM_STATUS','OLD_SYSTEM_STATUS')
   AND table_name NOT LIKE '%INTERFACE%'
   AND table_name NOT LIKE '%\_TMP%' ESCAPE '\'
 ORDER BY 1, 2, 3;

PROMPT >>> 2. Tablas EAM/WIP con nombre de historial/auditoria
SELECT owner, table_name, num_rows, TO_CHAR(last_analyzed,'DD/MM/YYYY') analizada
  FROM all_tables
 WHERE owner IN ('EAM','WIP')
   AND (table_name LIKE '%HIST%' OR table_name LIKE '%AUDIT%' OR table_name LIKE '%STATUS%'
        OR table_name LIKE '%\_A' ESCAPE '\')
 ORDER BY 1, 2;

PROMPT >>> 3. Filas por tabla candidata con USER_DEFINED_STATUS_ID o STATUS_TYPE
DECLARE
  v NUMBER;
BEGIN
  FOR r IN (SELECT DISTINCT owner, table_name
              FROM all_tab_columns
             WHERE owner IN ('EAM','WIP')
               AND column_name IN ('USER_DEFINED_STATUS_ID','NEW_STATUS','OLD_STATUS',
                                   'FROM_STATUS','TO_STATUS','NEW_SYSTEM_STATUS','OLD_SYSTEM_STATUS')
               AND table_name NOT LIKE '%INTERFACE%'
             ORDER BY 1, 2) LOOP
    BEGIN
      EXECUTE IMMEDIATE 'SELECT COUNT(*) FROM '||r.owner||'.'||r.table_name INTO v;
      DBMS_OUTPUT.PUT_LINE(RPAD(r.owner||'.'||r.table_name,50)||' filas: '||v);
    EXCEPTION WHEN OTHERS THEN
      DBMS_OUTPUT.PUT_LINE(RPAD(r.owner||'.'||r.table_name,50)||' error: '||SQLERRM);
    END;
  END LOOP;
END;
/

PROMPT >>> 4. AuditTrail de FND: perfil y tablas EAM/WIP auditadas
SELECT fpo.profile_option_name, fpov.level_id, fpov.profile_option_value
  FROM fnd_profile_options fpo, fnd_profile_option_values fpov
 WHERE fpo.profile_option_id = fpov.profile_option_id
   AND fpo.application_id    = fpov.application_id
   AND fpo.profile_option_name = 'AUDITTRAIL:ACTIVATE';

SELECT fat.table_name, fat.state
  FROM fnd_audit_tables fat
 WHERE fat.table_name IN ('WIP_DISCRETE_JOBS','EAM_WORK_ORDER_DETAILS','WIP_ENTITIES');

PROMPT >>> 5. Fechas que guarda la OT (ejemplo: 5 OTs cerradas recientes de PSL)
SELECT we.wip_entity_name ot, wdj.status_type cod_sist, ewod.user_defined_status_id estado_usr,
       TO_CHAR(wdj.creation_date,'DD/MM/YYYY HH24:MI')  creada,
       TO_CHAR(wdj.date_released,'DD/MM/YYYY HH24:MI')  liberada,
       TO_CHAR(wdj.date_completed,'DD/MM/YYYY HH24:MI') finalizada,
       TO_CHAR(wdj.date_closed,'DD/MM/YYYY HH24:MI')    cerrada,
       TO_CHAR(ewod.last_update_date,'DD/MM/YYYY HH24:MI') ult_act_detalle
  FROM wip_discrete_jobs wdj, wip_entities we, eam_work_order_details ewod, mtl_parameters mp
 WHERE we.wip_entity_id   = wdj.wip_entity_id
   AND ewod.wip_entity_id = wdj.wip_entity_id
   AND mp.organization_id = wdj.organization_id
   AND mp.organization_code = 'PSL'
   AND wdj.date_closed IS NOT NULL
   AND ROWNUM <= 5;

PROMPT >>> 6. Transacciones de finalizacion/desfinalizacion (ejemplo PSL-97205 en TEST)
SELECT ejct.transaction_type, TO_CHAR(ejct.transaction_date,'DD/MM/YYYY HH24:MI') fecha,
       TO_CHAR(ejct.actual_start_date,'DD/MM/YYYY HH24:MI') inicio_real,
       TO_CHAR(ejct.actual_end_date,'DD/MM/YYYY HH24:MI') fin_real, ejct.created_by
  FROM eam_job_completion_txns ejct, wip_entities we
 WHERE we.wip_entity_id = ejct.wip_entity_id
   AND we.wip_entity_name = 'PSL-97205';

PROMPT ===== FIN =====
SPOOL OFF
