-- =====================================================================
-- Vicentin PROD - Comparacion de objetos invalidos contra TEST (TAIA)
-- Solo lectura. Ejecutar con F5 en TOAD conectado a PRODUCCION.
-- La lista de objetos sale de la corrida en TAIA del 24/11/2026 (108 invalidos).
-- Salida: D:\soporte_ebs\VICENTIN\OBJETOS INVALIDOS\salidas\objetos_invalidos_PROD_vs_TEST.txt
-- =====================================================================
SET ECHO OFF
SET FEEDBACK OFF
SET VERIFY OFF
SET DEFINE OFF
SET TIMING OFF
SET SQLBLANKLINES ON
SET TRIMSPOOL ON
SET LINESIZE 300
SET PAGESIZE 50000
WHENEVER SQLERROR CONTINUE

SPOOL "D:\soporte_ebs\VICENTIN\OBJETOS INVALIDOS\salidas\objetos_invalidos_PROD_vs_TEST.txt"

COLUMN owner          FORMAT A15
COLUMN object_name    FORMAT A40
COLUMN object_type    FORMAT A20
COLUMN estado_prod    FORMAT A10
COLUMN patch_name     FORMAT A15
COLUMN patch_type     FORMAT A12
COLUMN bug_number     FORMAT A12
COLUMN trigger_name   FORMAT A40
COLUMN table_owner    FORMAT A12
COLUMN table_name     FORMAT A35
COLUMN index_name     FORMAT A35
COLUMN column_name    FORMAT A30
COLUMN status         FORMAT A10

PROMPT >>> 1. Instancia y fecha de ejecucion
SELECT name base, TO_CHAR(SYSDATE,'DD/MM/YYYY HH24:MI:SS') fecha_ejecucion FROM v$database;

PROMPT
PROMPT >>> 2. Parches aplicados en TAIA el 19/11: estan en PROD?
SELECT b.bug_number, TO_CHAR(b.creation_date,'DD/MM/YYYY HH24:MI') aplicado
  FROM ad_bugs b
 WHERE b.bug_number IN ('22384200','22350639','22899060','29304594','30506001')
 ORDER BY b.bug_number;

PROMPT
PROMPT >>> 3. Ultimos 10 parches aplicados en PROD
SELECT * FROM (
  SELECT ap.patch_name, ap.patch_type,
         TO_CHAR(pr.start_date,'DD/MM/YYYY HH24:MI') inicio,
         TO_CHAR(pr.end_date,'DD/MM/YYYY HH24:MI')   fin,
         pr.success_flag
    FROM ad_applied_patches ap, ad_patch_drivers pd, ad_patch_runs pr
   WHERE pd.applied_patch_id = ap.applied_patch_id
     AND pr.patch_driver_id  = pd.patch_driver_id
   ORDER BY pr.start_date DESC)
 WHERE ROWNUM <= 10;

PROMPT
PROMPT >>> 4. Resumen de invalidos en PROD por owner / tipo
SELECT owner, object_type, COUNT(*) cantidad
  FROM dba_objects
 WHERE status = 'INVALID'
 GROUP BY owner, object_type
 ORDER BY owner, object_type;

PROMPT
PROMPT >>> 5. Total de invalidos en PROD
SELECT COUNT(*) total_invalidos FROM dba_objects WHERE status = 'INVALID';

PROMPT
PROMPT >>> 6. Estado en PROD de los 108 invalidos de TAIA (primero los VALID / NO EXISTE = nuevos en TEST)
WITH test_inv AS (
 SELECT 'APPS' owner, 'MSD_DEM_COLLECT_HISTORY_DATA' object_name, 'PACKAGE BODY' object_type FROM dual
 UNION ALL SELECT 'APPS' owner, 'PAY_ARCHIVE_CHEQUEWRITER' object_name, 'PACKAGE BODY' object_type FROM dual
 UNION ALL SELECT 'APPS' owner, 'PAY_IE_PAYFILE_SEPA' object_name, 'PACKAGE BODY' object_type FROM dual
 UNION ALL SELECT 'APPS' owner, 'PAY_US_SPWL_UTILS' object_name, 'PACKAGE BODY' object_type FROM dual
 UNION ALL SELECT 'APPS' owner, 'PAY_US_SPWL_UTILS' object_name, 'PACKAGE' object_type FROM dual
 UNION ALL SELECT 'SQLTXPLAIN' owner, 'TRCA$_RESPONSE_TIME_SUMMARY_VF' object_name, 'VIEW' object_type FROM dual
 UNION ALL SELECT 'SQLTXPLAIN' owner, 'TRCA$_RESPONSE_TIME_SUMMARY_V' object_name, 'VIEW' object_type FROM dual
 UNION ALL SELECT 'SQLTXPLAIN' owner, 'TRCA$_TRC_OVERALL_TIME_VF' object_name, 'VIEW' object_type FROM dual
 UNION ALL SELECT 'BOLINF' owner, 'XX_EX_COMPONENTES_PRECIO_PK' object_name, 'PACKAGE BODY' object_type FROM dual
 UNION ALL SELECT 'BOLINF' owner, 'GMI_MOVE_ALLOCATIONS_V' object_name, 'SYNONYM' object_type FROM dual
 UNION ALL SELECT 'BOLINF' owner, 'XX_OM_OEXIT_PK' object_name, 'PACKAGE BODY' object_type FROM dual
 UNION ALL SELECT 'SQLTXADMIN' owner, 'SQLT$A' object_name, 'PACKAGE BODY' object_type FROM dual
 UNION ALL SELECT 'SQLTXADMIN' owner, 'SQLT$D' object_name, 'PACKAGE BODY' object_type FROM dual
 UNION ALL SELECT 'SQLTXADMIN' owner, 'SQLT$I' object_name, 'PACKAGE BODY' object_type FROM dual
 UNION ALL SELECT 'SQLTXADMIN' owner, 'SQLT$M' object_name, 'PACKAGE BODY' object_type FROM dual
 UNION ALL SELECT 'SQLTXPLAIN' owner, 'TRCA$_EXEC_VF' object_name, 'VIEW' object_type FROM dual
 UNION ALL SELECT 'SQLTXPLAIN' owner, 'TRCA$_NON_RECURSIVE_VF' object_name, 'VIEW' object_type FROM dual
 UNION ALL SELECT 'SQLTXPLAIN' owner, 'TRCA$_SQL_EXEC_TIME_VF' object_name, 'VIEW' object_type FROM dual
 UNION ALL SELECT 'SQLTXPLAIN' owner, 'TRCA$_SQL_GENEALOGY_VF' object_name, 'VIEW' object_type FROM dual
 UNION ALL SELECT 'SQLTXPLAIN' owner, 'TRCA$_SQL_RECU_TIME_VF' object_name, 'VIEW' object_type FROM dual
 UNION ALL SELECT 'SQLTXPLAIN' owner, 'TRCA$_SQL_SELF_TIME_VF' object_name, 'VIEW' object_type FROM dual
 UNION ALL SELECT 'SQLTXPLAIN' owner, 'TRCA$_SQL_VF' object_name, 'VIEW' object_type FROM dual
 UNION ALL SELECT 'SQLTXPLAIN' owner, 'TRCA$_SQL_WAIT_SEG_CONS_VF' object_name, 'VIEW' object_type FROM dual
 UNION ALL SELECT 'SQLTXPLAIN' owner, 'TRCA$_SQL_WAIT_SEGMENT_VF' object_name, 'VIEW' object_type FROM dual
 UNION ALL SELECT 'SQLTXPLAIN' owner, 'TRCA$_TRC_NON_RECU_TIME_VF' object_name, 'VIEW' object_type FROM dual
 UNION ALL SELECT 'SQLTXPLAIN' owner, 'TRCA$_TRC_OVERALL_TIME_V' object_name, 'VIEW' object_type FROM dual
 UNION ALL SELECT 'SQLTXPLAIN' owner, 'TRCA$_TRC_RECU_TIME_VF' object_name, 'VIEW' object_type FROM dual
 UNION ALL SELECT 'SQLTXPLAIN' owner, 'TRCA$_TRC_WAIT_SEGMENT_VF' object_name, 'VIEW' object_type FROM dual
 UNION ALL SELECT 'OLAPSYS' owner, 'CWM2_OLAP_EXPORT' object_name, 'PACKAGE BODY' object_type FROM dual
 UNION ALL SELECT 'OLAPSYS' owner, 'DBMS_ODM' object_name, 'PACKAGE BODY' object_type FROM dual
 UNION ALL SELECT 'OHS_ACCNT' owner, 'GMI_MOVE_ALLOCATIONS_V' object_name, 'SYNONYM' object_type FROM dual
 UNION ALL SELECT 'RAC_ACCNT' owner, 'GMI_MOVE_ALLOCATIONS_V' object_name, 'SYNONYM' object_type FROM dual
 UNION ALL SELECT 'APPS' owner, 'XX_AR_NC_RETORNO_PK' object_name, 'PACKAGE BODY' object_type FROM dual
 UNION ALL SELECT 'SQLTXADMIN' owner, 'SQLT$A' object_name, 'PACKAGE' object_type FROM dual
 UNION ALL SELECT 'SQLTXADMIN' owner, 'SQLT$S' object_name, 'PACKAGE BODY' object_type FROM dual
 UNION ALL SELECT 'SQLTXADMIN' owner, 'TRCA$G' object_name, 'PACKAGE BODY' object_type FROM dual
 UNION ALL SELECT 'SQLTXPLAIN' owner, 'SQLT$_PLAN_HEADER_V' object_name, 'VIEW' object_type FROM dual
 UNION ALL SELECT 'SQLTXPLAIN' owner, 'TRCA$_CALL_VF' object_name, 'VIEW' object_type FROM dual
 UNION ALL SELECT 'SQLTXPLAIN' owner, 'TRCA$_DBA_SEGMENTS' object_name, 'VIEW' object_type FROM dual
 UNION ALL SELECT 'SQLTXPLAIN' owner, 'TRCA$_DBA_SEGMENTS_P' object_name, 'VIEW' object_type FROM dual
 UNION ALL SELECT 'SQLTXPLAIN' owner, 'TRCA$_ERROR_VF' object_name, 'VIEW' object_type FROM dual
 UNION ALL SELECT 'SQLTXPLAIN' owner, 'TRCA$_EXEC_V' object_name, 'VIEW' object_type FROM dual
 UNION ALL SELECT 'SQLTXPLAIN' owner, 'TRCA$_GAP_CALL_VF' object_name, 'VIEW' object_type FROM dual
 UNION ALL SELECT 'SQLTXPLAIN' owner, 'TRCA$_GAP_VF' object_name, 'VIEW' object_type FROM dual
 UNION ALL SELECT 'SQLTXPLAIN' owner, 'TRCA$_HOT_BLOCK_SEGMENT_VF' object_name, 'VIEW' object_type FROM dual
 UNION ALL SELECT 'SQLTXPLAIN' owner, 'TRCA$_PLAN_TABLE_VF' object_name, 'VIEW' object_type FROM dual
 UNION ALL SELECT 'SQLTXPLAIN' owner, 'TRCA$_ROW_SOURCE_PLAN_SESS_VF' object_name, 'VIEW' object_type FROM dual
 UNION ALL SELECT 'SQLTXPLAIN' owner, 'TRCA$_ROW_SOURCE_PLAN_VF' object_name, 'VIEW' object_type FROM dual
 UNION ALL SELECT 'SQLTXPLAIN' owner, 'TRCA$_SESSION_VF' object_name, 'VIEW' object_type FROM dual
 UNION ALL SELECT 'SQLTXPLAIN' owner, 'TRCA$_SQL_EXEC_TIME_V' object_name, 'VIEW' object_type FROM dual
 UNION ALL SELECT 'SQLTXPLAIN' owner, 'TRCA$_SQL_EXEC_TOTAL_V' object_name, 'VIEW' object_type FROM dual
 UNION ALL SELECT 'SQLTXPLAIN' owner, 'TRCA$_SQL_EXEC_WAIT_VF' object_name, 'VIEW' object_type FROM dual
 UNION ALL SELECT 'SQLTXPLAIN' owner, 'TRCA$_SQL_RECU_TIME_V' object_name, 'VIEW' object_type FROM dual
 UNION ALL SELECT 'SQLTXPLAIN' owner, 'TRCA$_SQL_RECU_TOTAL_V' object_name, 'VIEW' object_type FROM dual
 UNION ALL SELECT 'SQLTXPLAIN' owner, 'TRCA$_SQL_SELF_WAIT_VF' object_name, 'VIEW' object_type FROM dual
 UNION ALL SELECT 'SQLTXPLAIN' owner, 'TRCA$_SQL_WAIT_SEG_CONS_V' object_name, 'VIEW' object_type FROM dual
 UNION ALL SELECT 'SQLTXPLAIN' owner, 'TRCA$_SQL_WAIT_SEGMENT_V' object_name, 'VIEW' object_type FROM dual
 UNION ALL SELECT 'SQLTXPLAIN' owner, 'TRCA$_TRC_NON_RECU_TIME_V' object_name, 'VIEW' object_type FROM dual
 UNION ALL SELECT 'SQLTXPLAIN' owner, 'TRCA$_TRC_NON_RECU_TOTAL_V' object_name, 'VIEW' object_type FROM dual
 UNION ALL SELECT 'SQLTXPLAIN' owner, 'TRCA$_TRC_NON_RECU_WAIT_VF' object_name, 'VIEW' object_type FROM dual
 UNION ALL SELECT 'SQLTXPLAIN' owner, 'TRCA$_TRC_OVERALL_TOTAL_V' object_name, 'VIEW' object_type FROM dual
 UNION ALL SELECT 'SQLTXPLAIN' owner, 'TRCA$_TRC_OVERALL_WAIT_VF' object_name, 'VIEW' object_type FROM dual
 UNION ALL SELECT 'SQLTXPLAIN' owner, 'TRCA$_TRC_RECU_TIME_V' object_name, 'VIEW' object_type FROM dual
 UNION ALL SELECT 'SQLTXPLAIN' owner, 'TRCA$_TRC_RECU_TOTAL_V' object_name, 'VIEW' object_type FROM dual
 UNION ALL SELECT 'SQLTXPLAIN' owner, 'TRCA$_TRC_WAIT_SEGMENT_V' object_name, 'VIEW' object_type FROM dual
 UNION ALL SELECT 'BOLINF' owner, 'XX_AP_ARSA_DETALLE_FACT_PBI' object_name, 'PACKAGE BODY' object_type FROM dual
 UNION ALL SELECT 'OLAPSYS' owner, 'ALL$OLAPMR_FACTTBLFCTMAPS' object_name, 'VIEW' object_type FROM dual
 UNION ALL SELECT 'OLAPSYS' owner, 'ALL$OLAP2_FACTTBLFCTMAPS' object_name, 'VIEW' object_type FROM dual
 UNION ALL SELECT 'OLAPSYS' owner, 'ALL$OLAP2UFACT_LEVEL_USES' object_name, 'VIEW' object_type FROM dual
 UNION ALL SELECT 'OLAPSYS' owner, 'CWM$EXPORT' object_name, 'PACKAGE BODY' object_type FROM dual
 UNION ALL SELECT 'OLAPSYS' owner, 'CWM2_OLAP_DELETE' object_name, 'PACKAGE BODY' object_type FROM dual
 UNION ALL SELECT 'OLAPSYS' owner, 'CWM2_OLAP_METADATA_REFRESH' object_name, 'PACKAGE BODY' object_type FROM dual
 UNION ALL SELECT 'OLAPSYS' owner, 'CWM2_OLAP_MR_SECURITY_INIT' object_name, 'PACKAGE BODY' object_type FROM dual
 UNION ALL SELECT 'OLAPSYS' owner, 'CWM2_OLAP_VERIFY_ACCESS' object_name, 'PACKAGE BODY' object_type FROM dual
 UNION ALL SELECT 'OLAPSYS' owner, 'DBA$OLAPMR_FACTTBLFCTMAPS' object_name, 'VIEW' object_type FROM dual
 UNION ALL SELECT 'OLAPSYS' owner, 'DBA$OLAP2_FACTTBLFCTMAPS' object_name, 'VIEW' object_type FROM dual
 UNION ALL SELECT 'OLAPSYS' owner, 'DBA$OLAP2UFACT_LEVEL_USES' object_name, 'VIEW' object_type FROM dual
 UNION ALL SELECT 'OLAPSYS' owner, 'DBMS_AWM' object_name, 'PACKAGE BODY' object_type FROM dual
 UNION ALL SELECT 'OLAPSYS' owner, 'ODM$OLAP2UFACT_LEVEL_USES' object_name, 'VIEW' object_type FROM dual
 UNION ALL SELECT 'OLAPSYS' owner, 'OLAPDIMVIEW' object_name, 'PACKAGE BODY' object_type FROM dual
 UNION ALL SELECT 'OLAPSYS' owner, 'OLAPFACTVIEW' object_name, 'PACKAGE BODY' object_type FROM dual
 UNION ALL SELECT 'SQLTXPLAIN' owner, 'TRCA$_NON_RECURSIVE_V' object_name, 'VIEW' object_type FROM dual
 UNION ALL SELECT 'SQLTXPLAIN' owner, 'TRCA$_SQL_GENEALOGY_V' object_name, 'VIEW' object_type FROM dual
 UNION ALL SELECT 'SQLTXPLAIN' owner, 'TRCA$_SQL_SELF_TIME_V' object_name, 'VIEW' object_type FROM dual
 UNION ALL SELECT 'SQLTXPLAIN' owner, 'TRCA$_SQL_SELF_TOTAL_V' object_name, 'VIEW' object_type FROM dual
 UNION ALL SELECT 'SQLTXPLAIN' owner, 'TRCA$_SQL_V' object_name, 'VIEW' object_type FROM dual
 UNION ALL SELECT 'SQLTXPLAIN' owner, 'TRCA$_TRC_RECU_WAIT_VF' object_name, 'VIEW' object_type FROM dual
 UNION ALL SELECT 'BOLINF' owner, 'XX_AR_ARSACMG_PKG' object_name, 'PACKAGE BODY' object_type FROM dual
 UNION ALL SELECT 'BOLINF' owner, 'XX_AR_CAMBIAR_FACT_CRED_PK' object_name, 'PACKAGE BODY' object_type FROM dual
 UNION ALL SELECT 'BOLINF' owner, 'XX_INV_CAMBIAR_NRO_REMITO_PK' object_name, 'PACKAGE BODY' object_type FROM dual
 UNION ALL SELECT 'BOLINF' owner, 'CALCULAR_DV' object_name, 'PROCEDURE' object_type FROM dual
 UNION ALL SELECT 'BOLINF' owner, 'XX_ECX_TP_TRANSACTION_DETAIL' object_name, 'TYPE BODY' object_type FROM dual
 UNION ALL SELECT 'BOLINF' owner, 'XX_AP_CREATE_ND_AR_PK' object_name, 'PACKAGE BODY' object_type FROM dual
 UNION ALL SELECT 'BOLINF' owner, 'XX_AP_CREATE_ND_DC_PK' object_name, 'PACKAGE BODY' object_type FROM dual
 UNION ALL SELECT 'BOLINF' owner, 'XX_AR_GRCNDNC_PK' object_name, 'PACKAGE BODY' object_type FROM dual
 UNION ALL SELECT 'APPS' owner, 'XX_AP_MAIL_PAGOS_PROV_PK' object_name, 'PACKAGE BODY' object_type FROM dual
 UNION ALL SELECT 'APPS' owner, 'AP_PAYMENT_EVENT_WF_PKG' object_name, 'PACKAGE BODY' object_type FROM dual
 UNION ALL SELECT 'APPS' owner, 'XX_INSERTA_REC_PEND_PRC' object_name, 'PROCEDURE' object_type FROM dual
 UNION ALL SELECT 'APPS' owner, 'XX_INV_ALERTAS_PK' object_name, 'PACKAGE BODY' object_type FROM dual
 UNION ALL SELECT 'APPS' owner, 'XX_XTR_REDONDEO_PK' object_name, 'PACKAGE BODY' object_type FROM dual
 UNION ALL SELECT 'APPS' owner, 'ZPB_BUILD_METADATA' object_name, 'PACKAGE BODY' object_type FROM dual
 UNION ALL SELECT 'APPS' owner, 'GMF_TRANSFER_PRICE' object_name, 'PACKAGE BODY' object_type FROM dual
 UNION ALL SELECT 'APPS' owner, 'GMI_MOVE_ALLOCATIONS_V' object_name, 'VIEW' object_type FROM dual
 UNION ALL SELECT 'APPS' owner, 'GML_CREATE_BATCH_FOR_SO_PVT' object_name, 'PACKAGE BODY' object_type FROM dual
 UNION ALL SELECT 'APPS' owner, 'HCHECK' object_name, 'PACKAGE BODY' object_type FROM dual
 UNION ALL SELECT 'APPS' owner, 'FND_DOCUMENTS_LT_PO_UAS' object_name, 'TRIGGER' object_type FROM dual
 UNION ALL SELECT 'APPS' owner, 'FND_DOCUMENTS_LT_PO_UBR' object_name, 'TRIGGER' object_type FROM dual
 UNION ALL SELECT 'BOLINF' owner, 'XX_VXPROD_MVIEW' object_name, 'MATERIALIZED VIEW' object_type FROM dual
)
SELECT t.owner, t.object_name, t.object_type,
       NVL(o.status,'NO EXISTE') estado_prod,
       TO_CHAR(o.last_ddl_time,'DD/MM/YYYY HH24:MI') ultimo_ddl_prod
  FROM test_inv t, dba_objects o
 WHERE o.owner(+)       = t.owner
   AND o.object_name(+) = t.object_name
   AND o.object_type(+) = t.object_type
 ORDER BY DECODE(NVL(o.status,'NO EXISTE'),'VALID',1,'NO EXISTE',2,3), t.owner, t.object_type, t.object_name;

PROMPT
PROMPT >>> 7. Resumen del punto 6
WITH test_inv AS (
 SELECT 'APPS' owner, 'MSD_DEM_COLLECT_HISTORY_DATA' object_name, 'PACKAGE BODY' object_type FROM dual
 UNION ALL SELECT 'APPS' owner, 'PAY_ARCHIVE_CHEQUEWRITER' object_name, 'PACKAGE BODY' object_type FROM dual
 UNION ALL SELECT 'APPS' owner, 'PAY_IE_PAYFILE_SEPA' object_name, 'PACKAGE BODY' object_type FROM dual
 UNION ALL SELECT 'APPS' owner, 'PAY_US_SPWL_UTILS' object_name, 'PACKAGE BODY' object_type FROM dual
 UNION ALL SELECT 'APPS' owner, 'PAY_US_SPWL_UTILS' object_name, 'PACKAGE' object_type FROM dual
 UNION ALL SELECT 'SQLTXPLAIN' owner, 'TRCA$_RESPONSE_TIME_SUMMARY_VF' object_name, 'VIEW' object_type FROM dual
 UNION ALL SELECT 'SQLTXPLAIN' owner, 'TRCA$_RESPONSE_TIME_SUMMARY_V' object_name, 'VIEW' object_type FROM dual
 UNION ALL SELECT 'SQLTXPLAIN' owner, 'TRCA$_TRC_OVERALL_TIME_VF' object_name, 'VIEW' object_type FROM dual
 UNION ALL SELECT 'BOLINF' owner, 'XX_EX_COMPONENTES_PRECIO_PK' object_name, 'PACKAGE BODY' object_type FROM dual
 UNION ALL SELECT 'BOLINF' owner, 'GMI_MOVE_ALLOCATIONS_V' object_name, 'SYNONYM' object_type FROM dual
 UNION ALL SELECT 'BOLINF' owner, 'XX_OM_OEXIT_PK' object_name, 'PACKAGE BODY' object_type FROM dual
 UNION ALL SELECT 'SQLTXADMIN' owner, 'SQLT$A' object_name, 'PACKAGE BODY' object_type FROM dual
 UNION ALL SELECT 'SQLTXADMIN' owner, 'SQLT$D' object_name, 'PACKAGE BODY' object_type FROM dual
 UNION ALL SELECT 'SQLTXADMIN' owner, 'SQLT$I' object_name, 'PACKAGE BODY' object_type FROM dual
 UNION ALL SELECT 'SQLTXADMIN' owner, 'SQLT$M' object_name, 'PACKAGE BODY' object_type FROM dual
 UNION ALL SELECT 'SQLTXPLAIN' owner, 'TRCA$_EXEC_VF' object_name, 'VIEW' object_type FROM dual
 UNION ALL SELECT 'SQLTXPLAIN' owner, 'TRCA$_NON_RECURSIVE_VF' object_name, 'VIEW' object_type FROM dual
 UNION ALL SELECT 'SQLTXPLAIN' owner, 'TRCA$_SQL_EXEC_TIME_VF' object_name, 'VIEW' object_type FROM dual
 UNION ALL SELECT 'SQLTXPLAIN' owner, 'TRCA$_SQL_GENEALOGY_VF' object_name, 'VIEW' object_type FROM dual
 UNION ALL SELECT 'SQLTXPLAIN' owner, 'TRCA$_SQL_RECU_TIME_VF' object_name, 'VIEW' object_type FROM dual
 UNION ALL SELECT 'SQLTXPLAIN' owner, 'TRCA$_SQL_SELF_TIME_VF' object_name, 'VIEW' object_type FROM dual
 UNION ALL SELECT 'SQLTXPLAIN' owner, 'TRCA$_SQL_VF' object_name, 'VIEW' object_type FROM dual
 UNION ALL SELECT 'SQLTXPLAIN' owner, 'TRCA$_SQL_WAIT_SEG_CONS_VF' object_name, 'VIEW' object_type FROM dual
 UNION ALL SELECT 'SQLTXPLAIN' owner, 'TRCA$_SQL_WAIT_SEGMENT_VF' object_name, 'VIEW' object_type FROM dual
 UNION ALL SELECT 'SQLTXPLAIN' owner, 'TRCA$_TRC_NON_RECU_TIME_VF' object_name, 'VIEW' object_type FROM dual
 UNION ALL SELECT 'SQLTXPLAIN' owner, 'TRCA$_TRC_OVERALL_TIME_V' object_name, 'VIEW' object_type FROM dual
 UNION ALL SELECT 'SQLTXPLAIN' owner, 'TRCA$_TRC_RECU_TIME_VF' object_name, 'VIEW' object_type FROM dual
 UNION ALL SELECT 'SQLTXPLAIN' owner, 'TRCA$_TRC_WAIT_SEGMENT_VF' object_name, 'VIEW' object_type FROM dual
 UNION ALL SELECT 'OLAPSYS' owner, 'CWM2_OLAP_EXPORT' object_name, 'PACKAGE BODY' object_type FROM dual
 UNION ALL SELECT 'OLAPSYS' owner, 'DBMS_ODM' object_name, 'PACKAGE BODY' object_type FROM dual
 UNION ALL SELECT 'OHS_ACCNT' owner, 'GMI_MOVE_ALLOCATIONS_V' object_name, 'SYNONYM' object_type FROM dual
 UNION ALL SELECT 'RAC_ACCNT' owner, 'GMI_MOVE_ALLOCATIONS_V' object_name, 'SYNONYM' object_type FROM dual
 UNION ALL SELECT 'APPS' owner, 'XX_AR_NC_RETORNO_PK' object_name, 'PACKAGE BODY' object_type FROM dual
 UNION ALL SELECT 'SQLTXADMIN' owner, 'SQLT$A' object_name, 'PACKAGE' object_type FROM dual
 UNION ALL SELECT 'SQLTXADMIN' owner, 'SQLT$S' object_name, 'PACKAGE BODY' object_type FROM dual
 UNION ALL SELECT 'SQLTXADMIN' owner, 'TRCA$G' object_name, 'PACKAGE BODY' object_type FROM dual
 UNION ALL SELECT 'SQLTXPLAIN' owner, 'SQLT$_PLAN_HEADER_V' object_name, 'VIEW' object_type FROM dual
 UNION ALL SELECT 'SQLTXPLAIN' owner, 'TRCA$_CALL_VF' object_name, 'VIEW' object_type FROM dual
 UNION ALL SELECT 'SQLTXPLAIN' owner, 'TRCA$_DBA_SEGMENTS' object_name, 'VIEW' object_type FROM dual
 UNION ALL SELECT 'SQLTXPLAIN' owner, 'TRCA$_DBA_SEGMENTS_P' object_name, 'VIEW' object_type FROM dual
 UNION ALL SELECT 'SQLTXPLAIN' owner, 'TRCA$_ERROR_VF' object_name, 'VIEW' object_type FROM dual
 UNION ALL SELECT 'SQLTXPLAIN' owner, 'TRCA$_EXEC_V' object_name, 'VIEW' object_type FROM dual
 UNION ALL SELECT 'SQLTXPLAIN' owner, 'TRCA$_GAP_CALL_VF' object_name, 'VIEW' object_type FROM dual
 UNION ALL SELECT 'SQLTXPLAIN' owner, 'TRCA$_GAP_VF' object_name, 'VIEW' object_type FROM dual
 UNION ALL SELECT 'SQLTXPLAIN' owner, 'TRCA$_HOT_BLOCK_SEGMENT_VF' object_name, 'VIEW' object_type FROM dual
 UNION ALL SELECT 'SQLTXPLAIN' owner, 'TRCA$_PLAN_TABLE_VF' object_name, 'VIEW' object_type FROM dual
 UNION ALL SELECT 'SQLTXPLAIN' owner, 'TRCA$_ROW_SOURCE_PLAN_SESS_VF' object_name, 'VIEW' object_type FROM dual
 UNION ALL SELECT 'SQLTXPLAIN' owner, 'TRCA$_ROW_SOURCE_PLAN_VF' object_name, 'VIEW' object_type FROM dual
 UNION ALL SELECT 'SQLTXPLAIN' owner, 'TRCA$_SESSION_VF' object_name, 'VIEW' object_type FROM dual
 UNION ALL SELECT 'SQLTXPLAIN' owner, 'TRCA$_SQL_EXEC_TIME_V' object_name, 'VIEW' object_type FROM dual
 UNION ALL SELECT 'SQLTXPLAIN' owner, 'TRCA$_SQL_EXEC_TOTAL_V' object_name, 'VIEW' object_type FROM dual
 UNION ALL SELECT 'SQLTXPLAIN' owner, 'TRCA$_SQL_EXEC_WAIT_VF' object_name, 'VIEW' object_type FROM dual
 UNION ALL SELECT 'SQLTXPLAIN' owner, 'TRCA$_SQL_RECU_TIME_V' object_name, 'VIEW' object_type FROM dual
 UNION ALL SELECT 'SQLTXPLAIN' owner, 'TRCA$_SQL_RECU_TOTAL_V' object_name, 'VIEW' object_type FROM dual
 UNION ALL SELECT 'SQLTXPLAIN' owner, 'TRCA$_SQL_SELF_WAIT_VF' object_name, 'VIEW' object_type FROM dual
 UNION ALL SELECT 'SQLTXPLAIN' owner, 'TRCA$_SQL_WAIT_SEG_CONS_V' object_name, 'VIEW' object_type FROM dual
 UNION ALL SELECT 'SQLTXPLAIN' owner, 'TRCA$_SQL_WAIT_SEGMENT_V' object_name, 'VIEW' object_type FROM dual
 UNION ALL SELECT 'SQLTXPLAIN' owner, 'TRCA$_TRC_NON_RECU_TIME_V' object_name, 'VIEW' object_type FROM dual
 UNION ALL SELECT 'SQLTXPLAIN' owner, 'TRCA$_TRC_NON_RECU_TOTAL_V' object_name, 'VIEW' object_type FROM dual
 UNION ALL SELECT 'SQLTXPLAIN' owner, 'TRCA$_TRC_NON_RECU_WAIT_VF' object_name, 'VIEW' object_type FROM dual
 UNION ALL SELECT 'SQLTXPLAIN' owner, 'TRCA$_TRC_OVERALL_TOTAL_V' object_name, 'VIEW' object_type FROM dual
 UNION ALL SELECT 'SQLTXPLAIN' owner, 'TRCA$_TRC_OVERALL_WAIT_VF' object_name, 'VIEW' object_type FROM dual
 UNION ALL SELECT 'SQLTXPLAIN' owner, 'TRCA$_TRC_RECU_TIME_V' object_name, 'VIEW' object_type FROM dual
 UNION ALL SELECT 'SQLTXPLAIN' owner, 'TRCA$_TRC_RECU_TOTAL_V' object_name, 'VIEW' object_type FROM dual
 UNION ALL SELECT 'SQLTXPLAIN' owner, 'TRCA$_TRC_WAIT_SEGMENT_V' object_name, 'VIEW' object_type FROM dual
 UNION ALL SELECT 'BOLINF' owner, 'XX_AP_ARSA_DETALLE_FACT_PBI' object_name, 'PACKAGE BODY' object_type FROM dual
 UNION ALL SELECT 'OLAPSYS' owner, 'ALL$OLAPMR_FACTTBLFCTMAPS' object_name, 'VIEW' object_type FROM dual
 UNION ALL SELECT 'OLAPSYS' owner, 'ALL$OLAP2_FACTTBLFCTMAPS' object_name, 'VIEW' object_type FROM dual
 UNION ALL SELECT 'OLAPSYS' owner, 'ALL$OLAP2UFACT_LEVEL_USES' object_name, 'VIEW' object_type FROM dual
 UNION ALL SELECT 'OLAPSYS' owner, 'CWM$EXPORT' object_name, 'PACKAGE BODY' object_type FROM dual
 UNION ALL SELECT 'OLAPSYS' owner, 'CWM2_OLAP_DELETE' object_name, 'PACKAGE BODY' object_type FROM dual
 UNION ALL SELECT 'OLAPSYS' owner, 'CWM2_OLAP_METADATA_REFRESH' object_name, 'PACKAGE BODY' object_type FROM dual
 UNION ALL SELECT 'OLAPSYS' owner, 'CWM2_OLAP_MR_SECURITY_INIT' object_name, 'PACKAGE BODY' object_type FROM dual
 UNION ALL SELECT 'OLAPSYS' owner, 'CWM2_OLAP_VERIFY_ACCESS' object_name, 'PACKAGE BODY' object_type FROM dual
 UNION ALL SELECT 'OLAPSYS' owner, 'DBA$OLAPMR_FACTTBLFCTMAPS' object_name, 'VIEW' object_type FROM dual
 UNION ALL SELECT 'OLAPSYS' owner, 'DBA$OLAP2_FACTTBLFCTMAPS' object_name, 'VIEW' object_type FROM dual
 UNION ALL SELECT 'OLAPSYS' owner, 'DBA$OLAP2UFACT_LEVEL_USES' object_name, 'VIEW' object_type FROM dual
 UNION ALL SELECT 'OLAPSYS' owner, 'DBMS_AWM' object_name, 'PACKAGE BODY' object_type FROM dual
 UNION ALL SELECT 'OLAPSYS' owner, 'ODM$OLAP2UFACT_LEVEL_USES' object_name, 'VIEW' object_type FROM dual
 UNION ALL SELECT 'OLAPSYS' owner, 'OLAPDIMVIEW' object_name, 'PACKAGE BODY' object_type FROM dual
 UNION ALL SELECT 'OLAPSYS' owner, 'OLAPFACTVIEW' object_name, 'PACKAGE BODY' object_type FROM dual
 UNION ALL SELECT 'SQLTXPLAIN' owner, 'TRCA$_NON_RECURSIVE_V' object_name, 'VIEW' object_type FROM dual
 UNION ALL SELECT 'SQLTXPLAIN' owner, 'TRCA$_SQL_GENEALOGY_V' object_name, 'VIEW' object_type FROM dual
 UNION ALL SELECT 'SQLTXPLAIN' owner, 'TRCA$_SQL_SELF_TIME_V' object_name, 'VIEW' object_type FROM dual
 UNION ALL SELECT 'SQLTXPLAIN' owner, 'TRCA$_SQL_SELF_TOTAL_V' object_name, 'VIEW' object_type FROM dual
 UNION ALL SELECT 'SQLTXPLAIN' owner, 'TRCA$_SQL_V' object_name, 'VIEW' object_type FROM dual
 UNION ALL SELECT 'SQLTXPLAIN' owner, 'TRCA$_TRC_RECU_WAIT_VF' object_name, 'VIEW' object_type FROM dual
 UNION ALL SELECT 'BOLINF' owner, 'XX_AR_ARSACMG_PKG' object_name, 'PACKAGE BODY' object_type FROM dual
 UNION ALL SELECT 'BOLINF' owner, 'XX_AR_CAMBIAR_FACT_CRED_PK' object_name, 'PACKAGE BODY' object_type FROM dual
 UNION ALL SELECT 'BOLINF' owner, 'XX_INV_CAMBIAR_NRO_REMITO_PK' object_name, 'PACKAGE BODY' object_type FROM dual
 UNION ALL SELECT 'BOLINF' owner, 'CALCULAR_DV' object_name, 'PROCEDURE' object_type FROM dual
 UNION ALL SELECT 'BOLINF' owner, 'XX_ECX_TP_TRANSACTION_DETAIL' object_name, 'TYPE BODY' object_type FROM dual
 UNION ALL SELECT 'BOLINF' owner, 'XX_AP_CREATE_ND_AR_PK' object_name, 'PACKAGE BODY' object_type FROM dual
 UNION ALL SELECT 'BOLINF' owner, 'XX_AP_CREATE_ND_DC_PK' object_name, 'PACKAGE BODY' object_type FROM dual
 UNION ALL SELECT 'BOLINF' owner, 'XX_AR_GRCNDNC_PK' object_name, 'PACKAGE BODY' object_type FROM dual
 UNION ALL SELECT 'APPS' owner, 'XX_AP_MAIL_PAGOS_PROV_PK' object_name, 'PACKAGE BODY' object_type FROM dual
 UNION ALL SELECT 'APPS' owner, 'AP_PAYMENT_EVENT_WF_PKG' object_name, 'PACKAGE BODY' object_type FROM dual
 UNION ALL SELECT 'APPS' owner, 'XX_INSERTA_REC_PEND_PRC' object_name, 'PROCEDURE' object_type FROM dual
 UNION ALL SELECT 'APPS' owner, 'XX_INV_ALERTAS_PK' object_name, 'PACKAGE BODY' object_type FROM dual
 UNION ALL SELECT 'APPS' owner, 'XX_XTR_REDONDEO_PK' object_name, 'PACKAGE BODY' object_type FROM dual
 UNION ALL SELECT 'APPS' owner, 'ZPB_BUILD_METADATA' object_name, 'PACKAGE BODY' object_type FROM dual
 UNION ALL SELECT 'APPS' owner, 'GMF_TRANSFER_PRICE' object_name, 'PACKAGE BODY' object_type FROM dual
 UNION ALL SELECT 'APPS' owner, 'GMI_MOVE_ALLOCATIONS_V' object_name, 'VIEW' object_type FROM dual
 UNION ALL SELECT 'APPS' owner, 'GML_CREATE_BATCH_FOR_SO_PVT' object_name, 'PACKAGE BODY' object_type FROM dual
 UNION ALL SELECT 'APPS' owner, 'HCHECK' object_name, 'PACKAGE BODY' object_type FROM dual
 UNION ALL SELECT 'APPS' owner, 'FND_DOCUMENTS_LT_PO_UAS' object_name, 'TRIGGER' object_type FROM dual
 UNION ALL SELECT 'APPS' owner, 'FND_DOCUMENTS_LT_PO_UBR' object_name, 'TRIGGER' object_type FROM dual
 UNION ALL SELECT 'BOLINF' owner, 'XX_VXPROD_MVIEW' object_name, 'MATERIALIZED VIEW' object_type FROM dual
)
SELECT NVL(o.status,'NO EXISTE') estado_prod, COUNT(*) cantidad
  FROM test_inv t, dba_objects o
 WHERE o.owner(+)       = t.owner
   AND o.object_name(+) = t.object_name
   AND o.object_type(+) = t.object_type
 GROUP BY NVL(o.status,'NO EXISTE')
 ORDER BY 1;

PROMPT
PROMPT >>> 8. Invalidos en PROD que NO estan invalidos en TAIA
WITH test_inv AS (
 SELECT 'APPS' owner, 'MSD_DEM_COLLECT_HISTORY_DATA' object_name, 'PACKAGE BODY' object_type FROM dual
 UNION ALL SELECT 'APPS' owner, 'PAY_ARCHIVE_CHEQUEWRITER' object_name, 'PACKAGE BODY' object_type FROM dual
 UNION ALL SELECT 'APPS' owner, 'PAY_IE_PAYFILE_SEPA' object_name, 'PACKAGE BODY' object_type FROM dual
 UNION ALL SELECT 'APPS' owner, 'PAY_US_SPWL_UTILS' object_name, 'PACKAGE BODY' object_type FROM dual
 UNION ALL SELECT 'APPS' owner, 'PAY_US_SPWL_UTILS' object_name, 'PACKAGE' object_type FROM dual
 UNION ALL SELECT 'SQLTXPLAIN' owner, 'TRCA$_RESPONSE_TIME_SUMMARY_VF' object_name, 'VIEW' object_type FROM dual
 UNION ALL SELECT 'SQLTXPLAIN' owner, 'TRCA$_RESPONSE_TIME_SUMMARY_V' object_name, 'VIEW' object_type FROM dual
 UNION ALL SELECT 'SQLTXPLAIN' owner, 'TRCA$_TRC_OVERALL_TIME_VF' object_name, 'VIEW' object_type FROM dual
 UNION ALL SELECT 'BOLINF' owner, 'XX_EX_COMPONENTES_PRECIO_PK' object_name, 'PACKAGE BODY' object_type FROM dual
 UNION ALL SELECT 'BOLINF' owner, 'GMI_MOVE_ALLOCATIONS_V' object_name, 'SYNONYM' object_type FROM dual
 UNION ALL SELECT 'BOLINF' owner, 'XX_OM_OEXIT_PK' object_name, 'PACKAGE BODY' object_type FROM dual
 UNION ALL SELECT 'SQLTXADMIN' owner, 'SQLT$A' object_name, 'PACKAGE BODY' object_type FROM dual
 UNION ALL SELECT 'SQLTXADMIN' owner, 'SQLT$D' object_name, 'PACKAGE BODY' object_type FROM dual
 UNION ALL SELECT 'SQLTXADMIN' owner, 'SQLT$I' object_name, 'PACKAGE BODY' object_type FROM dual
 UNION ALL SELECT 'SQLTXADMIN' owner, 'SQLT$M' object_name, 'PACKAGE BODY' object_type FROM dual
 UNION ALL SELECT 'SQLTXPLAIN' owner, 'TRCA$_EXEC_VF' object_name, 'VIEW' object_type FROM dual
 UNION ALL SELECT 'SQLTXPLAIN' owner, 'TRCA$_NON_RECURSIVE_VF' object_name, 'VIEW' object_type FROM dual
 UNION ALL SELECT 'SQLTXPLAIN' owner, 'TRCA$_SQL_EXEC_TIME_VF' object_name, 'VIEW' object_type FROM dual
 UNION ALL SELECT 'SQLTXPLAIN' owner, 'TRCA$_SQL_GENEALOGY_VF' object_name, 'VIEW' object_type FROM dual
 UNION ALL SELECT 'SQLTXPLAIN' owner, 'TRCA$_SQL_RECU_TIME_VF' object_name, 'VIEW' object_type FROM dual
 UNION ALL SELECT 'SQLTXPLAIN' owner, 'TRCA$_SQL_SELF_TIME_VF' object_name, 'VIEW' object_type FROM dual
 UNION ALL SELECT 'SQLTXPLAIN' owner, 'TRCA$_SQL_VF' object_name, 'VIEW' object_type FROM dual
 UNION ALL SELECT 'SQLTXPLAIN' owner, 'TRCA$_SQL_WAIT_SEG_CONS_VF' object_name, 'VIEW' object_type FROM dual
 UNION ALL SELECT 'SQLTXPLAIN' owner, 'TRCA$_SQL_WAIT_SEGMENT_VF' object_name, 'VIEW' object_type FROM dual
 UNION ALL SELECT 'SQLTXPLAIN' owner, 'TRCA$_TRC_NON_RECU_TIME_VF' object_name, 'VIEW' object_type FROM dual
 UNION ALL SELECT 'SQLTXPLAIN' owner, 'TRCA$_TRC_OVERALL_TIME_V' object_name, 'VIEW' object_type FROM dual
 UNION ALL SELECT 'SQLTXPLAIN' owner, 'TRCA$_TRC_RECU_TIME_VF' object_name, 'VIEW' object_type FROM dual
 UNION ALL SELECT 'SQLTXPLAIN' owner, 'TRCA$_TRC_WAIT_SEGMENT_VF' object_name, 'VIEW' object_type FROM dual
 UNION ALL SELECT 'OLAPSYS' owner, 'CWM2_OLAP_EXPORT' object_name, 'PACKAGE BODY' object_type FROM dual
 UNION ALL SELECT 'OLAPSYS' owner, 'DBMS_ODM' object_name, 'PACKAGE BODY' object_type FROM dual
 UNION ALL SELECT 'OHS_ACCNT' owner, 'GMI_MOVE_ALLOCATIONS_V' object_name, 'SYNONYM' object_type FROM dual
 UNION ALL SELECT 'RAC_ACCNT' owner, 'GMI_MOVE_ALLOCATIONS_V' object_name, 'SYNONYM' object_type FROM dual
 UNION ALL SELECT 'APPS' owner, 'XX_AR_NC_RETORNO_PK' object_name, 'PACKAGE BODY' object_type FROM dual
 UNION ALL SELECT 'SQLTXADMIN' owner, 'SQLT$A' object_name, 'PACKAGE' object_type FROM dual
 UNION ALL SELECT 'SQLTXADMIN' owner, 'SQLT$S' object_name, 'PACKAGE BODY' object_type FROM dual
 UNION ALL SELECT 'SQLTXADMIN' owner, 'TRCA$G' object_name, 'PACKAGE BODY' object_type FROM dual
 UNION ALL SELECT 'SQLTXPLAIN' owner, 'SQLT$_PLAN_HEADER_V' object_name, 'VIEW' object_type FROM dual
 UNION ALL SELECT 'SQLTXPLAIN' owner, 'TRCA$_CALL_VF' object_name, 'VIEW' object_type FROM dual
 UNION ALL SELECT 'SQLTXPLAIN' owner, 'TRCA$_DBA_SEGMENTS' object_name, 'VIEW' object_type FROM dual
 UNION ALL SELECT 'SQLTXPLAIN' owner, 'TRCA$_DBA_SEGMENTS_P' object_name, 'VIEW' object_type FROM dual
 UNION ALL SELECT 'SQLTXPLAIN' owner, 'TRCA$_ERROR_VF' object_name, 'VIEW' object_type FROM dual
 UNION ALL SELECT 'SQLTXPLAIN' owner, 'TRCA$_EXEC_V' object_name, 'VIEW' object_type FROM dual
 UNION ALL SELECT 'SQLTXPLAIN' owner, 'TRCA$_GAP_CALL_VF' object_name, 'VIEW' object_type FROM dual
 UNION ALL SELECT 'SQLTXPLAIN' owner, 'TRCA$_GAP_VF' object_name, 'VIEW' object_type FROM dual
 UNION ALL SELECT 'SQLTXPLAIN' owner, 'TRCA$_HOT_BLOCK_SEGMENT_VF' object_name, 'VIEW' object_type FROM dual
 UNION ALL SELECT 'SQLTXPLAIN' owner, 'TRCA$_PLAN_TABLE_VF' object_name, 'VIEW' object_type FROM dual
 UNION ALL SELECT 'SQLTXPLAIN' owner, 'TRCA$_ROW_SOURCE_PLAN_SESS_VF' object_name, 'VIEW' object_type FROM dual
 UNION ALL SELECT 'SQLTXPLAIN' owner, 'TRCA$_ROW_SOURCE_PLAN_VF' object_name, 'VIEW' object_type FROM dual
 UNION ALL SELECT 'SQLTXPLAIN' owner, 'TRCA$_SESSION_VF' object_name, 'VIEW' object_type FROM dual
 UNION ALL SELECT 'SQLTXPLAIN' owner, 'TRCA$_SQL_EXEC_TIME_V' object_name, 'VIEW' object_type FROM dual
 UNION ALL SELECT 'SQLTXPLAIN' owner, 'TRCA$_SQL_EXEC_TOTAL_V' object_name, 'VIEW' object_type FROM dual
 UNION ALL SELECT 'SQLTXPLAIN' owner, 'TRCA$_SQL_EXEC_WAIT_VF' object_name, 'VIEW' object_type FROM dual
 UNION ALL SELECT 'SQLTXPLAIN' owner, 'TRCA$_SQL_RECU_TIME_V' object_name, 'VIEW' object_type FROM dual
 UNION ALL SELECT 'SQLTXPLAIN' owner, 'TRCA$_SQL_RECU_TOTAL_V' object_name, 'VIEW' object_type FROM dual
 UNION ALL SELECT 'SQLTXPLAIN' owner, 'TRCA$_SQL_SELF_WAIT_VF' object_name, 'VIEW' object_type FROM dual
 UNION ALL SELECT 'SQLTXPLAIN' owner, 'TRCA$_SQL_WAIT_SEG_CONS_V' object_name, 'VIEW' object_type FROM dual
 UNION ALL SELECT 'SQLTXPLAIN' owner, 'TRCA$_SQL_WAIT_SEGMENT_V' object_name, 'VIEW' object_type FROM dual
 UNION ALL SELECT 'SQLTXPLAIN' owner, 'TRCA$_TRC_NON_RECU_TIME_V' object_name, 'VIEW' object_type FROM dual
 UNION ALL SELECT 'SQLTXPLAIN' owner, 'TRCA$_TRC_NON_RECU_TOTAL_V' object_name, 'VIEW' object_type FROM dual
 UNION ALL SELECT 'SQLTXPLAIN' owner, 'TRCA$_TRC_NON_RECU_WAIT_VF' object_name, 'VIEW' object_type FROM dual
 UNION ALL SELECT 'SQLTXPLAIN' owner, 'TRCA$_TRC_OVERALL_TOTAL_V' object_name, 'VIEW' object_type FROM dual
 UNION ALL SELECT 'SQLTXPLAIN' owner, 'TRCA$_TRC_OVERALL_WAIT_VF' object_name, 'VIEW' object_type FROM dual
 UNION ALL SELECT 'SQLTXPLAIN' owner, 'TRCA$_TRC_RECU_TIME_V' object_name, 'VIEW' object_type FROM dual
 UNION ALL SELECT 'SQLTXPLAIN' owner, 'TRCA$_TRC_RECU_TOTAL_V' object_name, 'VIEW' object_type FROM dual
 UNION ALL SELECT 'SQLTXPLAIN' owner, 'TRCA$_TRC_WAIT_SEGMENT_V' object_name, 'VIEW' object_type FROM dual
 UNION ALL SELECT 'BOLINF' owner, 'XX_AP_ARSA_DETALLE_FACT_PBI' object_name, 'PACKAGE BODY' object_type FROM dual
 UNION ALL SELECT 'OLAPSYS' owner, 'ALL$OLAPMR_FACTTBLFCTMAPS' object_name, 'VIEW' object_type FROM dual
 UNION ALL SELECT 'OLAPSYS' owner, 'ALL$OLAP2_FACTTBLFCTMAPS' object_name, 'VIEW' object_type FROM dual
 UNION ALL SELECT 'OLAPSYS' owner, 'ALL$OLAP2UFACT_LEVEL_USES' object_name, 'VIEW' object_type FROM dual
 UNION ALL SELECT 'OLAPSYS' owner, 'CWM$EXPORT' object_name, 'PACKAGE BODY' object_type FROM dual
 UNION ALL SELECT 'OLAPSYS' owner, 'CWM2_OLAP_DELETE' object_name, 'PACKAGE BODY' object_type FROM dual
 UNION ALL SELECT 'OLAPSYS' owner, 'CWM2_OLAP_METADATA_REFRESH' object_name, 'PACKAGE BODY' object_type FROM dual
 UNION ALL SELECT 'OLAPSYS' owner, 'CWM2_OLAP_MR_SECURITY_INIT' object_name, 'PACKAGE BODY' object_type FROM dual
 UNION ALL SELECT 'OLAPSYS' owner, 'CWM2_OLAP_VERIFY_ACCESS' object_name, 'PACKAGE BODY' object_type FROM dual
 UNION ALL SELECT 'OLAPSYS' owner, 'DBA$OLAPMR_FACTTBLFCTMAPS' object_name, 'VIEW' object_type FROM dual
 UNION ALL SELECT 'OLAPSYS' owner, 'DBA$OLAP2_FACTTBLFCTMAPS' object_name, 'VIEW' object_type FROM dual
 UNION ALL SELECT 'OLAPSYS' owner, 'DBA$OLAP2UFACT_LEVEL_USES' object_name, 'VIEW' object_type FROM dual
 UNION ALL SELECT 'OLAPSYS' owner, 'DBMS_AWM' object_name, 'PACKAGE BODY' object_type FROM dual
 UNION ALL SELECT 'OLAPSYS' owner, 'ODM$OLAP2UFACT_LEVEL_USES' object_name, 'VIEW' object_type FROM dual
 UNION ALL SELECT 'OLAPSYS' owner, 'OLAPDIMVIEW' object_name, 'PACKAGE BODY' object_type FROM dual
 UNION ALL SELECT 'OLAPSYS' owner, 'OLAPFACTVIEW' object_name, 'PACKAGE BODY' object_type FROM dual
 UNION ALL SELECT 'SQLTXPLAIN' owner, 'TRCA$_NON_RECURSIVE_V' object_name, 'VIEW' object_type FROM dual
 UNION ALL SELECT 'SQLTXPLAIN' owner, 'TRCA$_SQL_GENEALOGY_V' object_name, 'VIEW' object_type FROM dual
 UNION ALL SELECT 'SQLTXPLAIN' owner, 'TRCA$_SQL_SELF_TIME_V' object_name, 'VIEW' object_type FROM dual
 UNION ALL SELECT 'SQLTXPLAIN' owner, 'TRCA$_SQL_SELF_TOTAL_V' object_name, 'VIEW' object_type FROM dual
 UNION ALL SELECT 'SQLTXPLAIN' owner, 'TRCA$_SQL_V' object_name, 'VIEW' object_type FROM dual
 UNION ALL SELECT 'SQLTXPLAIN' owner, 'TRCA$_TRC_RECU_WAIT_VF' object_name, 'VIEW' object_type FROM dual
 UNION ALL SELECT 'BOLINF' owner, 'XX_AR_ARSACMG_PKG' object_name, 'PACKAGE BODY' object_type FROM dual
 UNION ALL SELECT 'BOLINF' owner, 'XX_AR_CAMBIAR_FACT_CRED_PK' object_name, 'PACKAGE BODY' object_type FROM dual
 UNION ALL SELECT 'BOLINF' owner, 'XX_INV_CAMBIAR_NRO_REMITO_PK' object_name, 'PACKAGE BODY' object_type FROM dual
 UNION ALL SELECT 'BOLINF' owner, 'CALCULAR_DV' object_name, 'PROCEDURE' object_type FROM dual
 UNION ALL SELECT 'BOLINF' owner, 'XX_ECX_TP_TRANSACTION_DETAIL' object_name, 'TYPE BODY' object_type FROM dual
 UNION ALL SELECT 'BOLINF' owner, 'XX_AP_CREATE_ND_AR_PK' object_name, 'PACKAGE BODY' object_type FROM dual
 UNION ALL SELECT 'BOLINF' owner, 'XX_AP_CREATE_ND_DC_PK' object_name, 'PACKAGE BODY' object_type FROM dual
 UNION ALL SELECT 'BOLINF' owner, 'XX_AR_GRCNDNC_PK' object_name, 'PACKAGE BODY' object_type FROM dual
 UNION ALL SELECT 'APPS' owner, 'XX_AP_MAIL_PAGOS_PROV_PK' object_name, 'PACKAGE BODY' object_type FROM dual
 UNION ALL SELECT 'APPS' owner, 'AP_PAYMENT_EVENT_WF_PKG' object_name, 'PACKAGE BODY' object_type FROM dual
 UNION ALL SELECT 'APPS' owner, 'XX_INSERTA_REC_PEND_PRC' object_name, 'PROCEDURE' object_type FROM dual
 UNION ALL SELECT 'APPS' owner, 'XX_INV_ALERTAS_PK' object_name, 'PACKAGE BODY' object_type FROM dual
 UNION ALL SELECT 'APPS' owner, 'XX_XTR_REDONDEO_PK' object_name, 'PACKAGE BODY' object_type FROM dual
 UNION ALL SELECT 'APPS' owner, 'ZPB_BUILD_METADATA' object_name, 'PACKAGE BODY' object_type FROM dual
 UNION ALL SELECT 'APPS' owner, 'GMF_TRANSFER_PRICE' object_name, 'PACKAGE BODY' object_type FROM dual
 UNION ALL SELECT 'APPS' owner, 'GMI_MOVE_ALLOCATIONS_V' object_name, 'VIEW' object_type FROM dual
 UNION ALL SELECT 'APPS' owner, 'GML_CREATE_BATCH_FOR_SO_PVT' object_name, 'PACKAGE BODY' object_type FROM dual
 UNION ALL SELECT 'APPS' owner, 'HCHECK' object_name, 'PACKAGE BODY' object_type FROM dual
 UNION ALL SELECT 'APPS' owner, 'FND_DOCUMENTS_LT_PO_UAS' object_name, 'TRIGGER' object_type FROM dual
 UNION ALL SELECT 'APPS' owner, 'FND_DOCUMENTS_LT_PO_UBR' object_name, 'TRIGGER' object_type FROM dual
 UNION ALL SELECT 'BOLINF' owner, 'XX_VXPROD_MVIEW' object_name, 'MATERIALIZED VIEW' object_type FROM dual
)
SELECT o.owner, o.object_name, o.object_type,
       TO_CHAR(o.last_ddl_time,'DD/MM/YYYY HH24:MI') ultimo_ddl_prod
  FROM dba_objects o
 WHERE o.status = 'INVALID'
   AND NOT EXISTS (SELECT 1 FROM test_inv t
                    WHERE t.owner = o.owner AND t.object_name = o.object_name
                      AND t.object_type = o.object_type)
 ORDER BY o.owner, o.object_type, o.object_name;

PROMPT
PROMPT >>> 9. Estado en PROD de los 19 triggers deshabilitados en TAIA
WITH test_trg AS (
 SELECT 'APPS' owner, 'ALR_OE_ORDER_HEA_660_71209_IAR' trigger_name FROM dual
 UNION ALL SELECT 'APPS' owner, 'ITG_IP_LINE_LOCATIONS_ALL_ARU' trigger_name FROM dual
 UNION ALL SELECT 'APPS' owner, 'ITG_IP_RCV_TRANSACTIONS_ARI' trigger_name FROM dual
 UNION ALL SELECT 'APPS' owner, 'ITG_IP_RCV_TRANS_INTERFACE_ASD' trigger_name FROM dual
 UNION ALL SELECT 'APPS' owner, 'ITG_IP_RELEASES_ALL_ARU' trigger_name FROM dual
 UNION ALL SELECT 'APPS' owner, 'ITG_IP_RELEASES_ALL2_ARU' trigger_name FROM dual
 UNION ALL SELECT 'APPS' owner, 'JAI_OE_OHA_ARIUD_T1' trigger_name FROM dual
 UNION ALL SELECT 'APPS' owner, 'JAI_OE_OLA_ARIUD_TRG' trigger_name FROM dual
 UNION ALL SELECT 'APPS' owner, 'JAI_OE_OLA_ARIUD_T1' trigger_name FROM dual
 UNION ALL SELECT 'APPS' owner, 'JAI_OE_OLA_BRIUD_T1' trigger_name FROM dual
 UNION ALL SELECT 'APPS' owner, 'JAI_OM_WDD_ARIUD_T1' trigger_name FROM dual
 UNION ALL SELECT 'APPS' owner, 'JAI_PO_CSGT_BRIUD_T1' trigger_name FROM dual
 UNION ALL SELECT 'APPS' owner, 'JAI_PO_DA_ARIUD_T1' trigger_name FROM dual
 UNION ALL SELECT 'APPS' owner, 'JAI_PO_HA_ARIUD_T1' trigger_name FROM dual
 UNION ALL SELECT 'APPS' owner, 'JAI_PO_LA_ARIUD_T1' trigger_name FROM dual
 UNION ALL SELECT 'APPS' owner, 'JAI_PO_LLA_ARIUD_T1' trigger_name FROM dual
 UNION ALL SELECT 'APPS' owner, 'JAI_PO_RA_ARIUD_T1' trigger_name FROM dual
 UNION ALL SELECT 'APPS' owner, 'JAI_PO_RLA_ARIUD_T1' trigger_name FROM dual
 UNION ALL SELECT 'BOLINF' owner, 'XX_FLE_PO_LINES_TRG' trigger_name FROM dual
)
SELECT t.owner, t.trigger_name, g.table_owner, g.table_name, NVL(g.status,'NO EXISTE') status
  FROM test_trg t, dba_triggers g
 WHERE g.owner(+)        = t.owner
   AND g.trigger_name(+) = t.trigger_name
 ORDER BY DECODE(g.status,'ENABLED',1,2), t.owner, t.trigger_name;

PROMPT
PROMPT >>> 10. Indices UNUSABLE en PROD
SELECT owner, index_name, table_owner, table_name, status
  FROM dba_indexes
 WHERE status = 'UNUSABLE'
UNION ALL
SELECT i.index_owner, i.index_name || ' (P:' || i.partition_name || ')', NULL, NULL, i.status
  FROM dba_ind_partitions i
 WHERE i.status = 'UNUSABLE'
 ORDER BY 1, 2;

PROMPT
PROMPT >>> 11. Columnas que faltan en TAIA segun los errores: existen en PROD?
SELECT owner, table_name, column_name
  FROM dba_tab_columns
 WHERE (table_name = 'AP_INVOICE_DISTRIBUTIONS_ALL' AND column_name IN ('XX_AP_GENERATED_ND_AR','XX_AP_COTIZACION_REF'))
    OR (table_name = 'PAY_MAG_DATA_ELEMENTS'        AND column_name = 'DATA_ELEMENT_ID')
    OR column_name = 'CONSUME_FROM_WHSE_OUTSIDE_COMP'
 ORDER BY owner, table_name, column_name;

PROMPT
PROMPT ===== FIN =====
SPOOL OFF
