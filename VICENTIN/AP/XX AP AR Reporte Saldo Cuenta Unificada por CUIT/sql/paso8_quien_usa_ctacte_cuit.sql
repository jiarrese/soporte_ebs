-- =====================================================================
-- paso8_quien_usa_ctacte_cuit.sql  (SOLO LECTURA)
-- Que concurrentes ejecutan los procedimientos de carga (via MODULE de la sesion)
-- Tipo de SQL:
--   INS_CTACTE_UNI  = INSERT XX_AP_AR_CTACTE_CUIT con IMP_ORIG_EUR  (cargar_t_ctacte_cuit_uni_cuit)
--   INS_CTACTE      = INSERT XX_AP_AR_CTACTE_CUIT sin IMP_ORIG_EUR  (cargar_t_ctacte_cuit)
--   INS_FID_UNI / INS_FID = idem XX_AP_AR_FID_CTACTE_CUIT
--   INS_AUX         = INSERT XX_AP_AR_AUX (cargar_t_ap_ar_aux)
-- Salida: salidas\paso8_quien_usa_ctacte_cuit.txt
-- =====================================================================
SET ECHO OFF
SET FEEDBACK OFF
SET VERIFY OFF
SET DEFINE OFF
SET TIMING OFF
SET SQLBLANKLINES ON
SET TRIMSPOOL ON
SET PAGESIZE 50000
SET LINESIZE 400
WHENEVER SQLERROR CONTINUE
SPOOL "D:\soporte_ebs\VICENTIN\AP\XX AP AR Reporte Saldo Cuenta Unificada por CUIT\salidas\paso8_quien_usa_ctacte_cuit.txt"

PROMPT >>> 1. Cache de SQL actual (gv$sql)
SELECT CASE
         WHEN UPPER(sql_text) LIKE 'INSERT INTO BOLINF.XX_AP_AR_FID_CTACTE_CUIT%' AND UPPER(sql_fulltext) LIKE '%IMP_ORIG_EUR%' THEN 'INS_FID_UNI'
         WHEN UPPER(sql_text) LIKE 'INSERT INTO BOLINF.XX_AP_AR_FID_CTACTE_CUIT%' THEN 'INS_FID'
         WHEN UPPER(sql_text) LIKE 'INSERT INTO BOLINF.XX_AP_AR_CTACTE_CUIT%'     AND UPPER(sql_fulltext) LIKE '%IMP_ORIG_EUR%' THEN 'INS_CTACTE_UNI'
         WHEN UPPER(sql_text) LIKE 'INSERT INTO BOLINF.XX_AP_AR_CTACTE_CUIT%'     THEN 'INS_CTACTE'
         WHEN UPPER(sql_text) LIKE 'INSERT INTO BOLINF.XX_AP_AR_AUX%'             THEN 'INS_AUX'
       END tipo,
       module, action, SUM(executions) ejecuciones, TO_CHAR(MAX(TO_DATE(last_load_time,'YYYY-MM-DD/HH24:MI:SS')),'DD-MM-YYYY HH24:MI') ult_carga
  FROM gv$sql
 WHERE UPPER(sql_text) LIKE 'INSERT INTO BOLINF.XX_AP_AR_%CTACTE_CUIT%'
    OR UPPER(sql_text) LIKE 'INSERT INTO BOLINF.XX_AP_AR_AUX%'
 GROUP BY CASE
         WHEN UPPER(sql_text) LIKE 'INSERT INTO BOLINF.XX_AP_AR_FID_CTACTE_CUIT%' AND UPPER(sql_fulltext) LIKE '%IMP_ORIG_EUR%' THEN 'INS_FID_UNI'
         WHEN UPPER(sql_text) LIKE 'INSERT INTO BOLINF.XX_AP_AR_FID_CTACTE_CUIT%' THEN 'INS_FID'
         WHEN UPPER(sql_text) LIKE 'INSERT INTO BOLINF.XX_AP_AR_CTACTE_CUIT%'     AND UPPER(sql_fulltext) LIKE '%IMP_ORIG_EUR%' THEN 'INS_CTACTE_UNI'
         WHEN UPPER(sql_text) LIKE 'INSERT INTO BOLINF.XX_AP_AR_CTACTE_CUIT%'     THEN 'INS_CTACTE'
         WHEN UPPER(sql_text) LIKE 'INSERT INTO BOLINF.XX_AP_AR_AUX%'             THEN 'INS_AUX'
       END, module, action
 ORDER BY 1,2;

PROMPT >>> 2. Historia AWR (dba_hist_sqlstat) - modulos que ejecutaron esos INSERT
SELECT CASE
         WHEN UPPER(DBMS_LOB.SUBSTR(t.sql_text,200,1)) LIKE 'INSERT INTO BOLINF.XX_AP_AR_FID_CTACTE_CUIT%' AND DBMS_LOB.INSTR(UPPER(t.sql_text),'IMP_ORIG_EUR') > 0 THEN 'INS_FID_UNI'
         WHEN UPPER(DBMS_LOB.SUBSTR(t.sql_text,200,1)) LIKE 'INSERT INTO BOLINF.XX_AP_AR_FID_CTACTE_CUIT%' THEN 'INS_FID'
         WHEN UPPER(DBMS_LOB.SUBSTR(t.sql_text,200,1)) LIKE 'INSERT INTO BOLINF.XX_AP_AR_CTACTE_CUIT%' AND DBMS_LOB.INSTR(UPPER(t.sql_text),'IMP_ORIG_EUR') > 0 THEN 'INS_CTACTE_UNI'
         WHEN UPPER(DBMS_LOB.SUBSTR(t.sql_text,200,1)) LIKE 'INSERT INTO BOLINF.XX_AP_AR_CTACTE_CUIT%' THEN 'INS_CTACTE'
       END tipo,
       s.module, COUNT(DISTINCT s.snap_id) snaps, SUM(s.executions_delta) ejecuciones,
       TO_CHAR(MIN(sn.begin_interval_time),'DD-MM-YYYY') desde, TO_CHAR(MAX(sn.end_interval_time),'DD-MM-YYYY') hasta
  FROM dba_hist_sqltext t, dba_hist_sqlstat s, dba_hist_snapshot sn
 WHERE s.sql_id = t.sql_id AND s.dbid = t.dbid
   AND sn.snap_id = s.snap_id AND sn.dbid = s.dbid AND sn.instance_number = s.instance_number
   AND UPPER(DBMS_LOB.SUBSTR(t.sql_text,200,1)) LIKE 'INSERT INTO BOLINF.XX_AP_AR_%CTACTE_CUIT%'
 GROUP BY CASE
         WHEN UPPER(DBMS_LOB.SUBSTR(t.sql_text,200,1)) LIKE 'INSERT INTO BOLINF.XX_AP_AR_FID_CTACTE_CUIT%' AND DBMS_LOB.INSTR(UPPER(t.sql_text),'IMP_ORIG_EUR') > 0 THEN 'INS_FID_UNI'
         WHEN UPPER(DBMS_LOB.SUBSTR(t.sql_text,200,1)) LIKE 'INSERT INTO BOLINF.XX_AP_AR_FID_CTACTE_CUIT%' THEN 'INS_FID'
         WHEN UPPER(DBMS_LOB.SUBSTR(t.sql_text,200,1)) LIKE 'INSERT INTO BOLINF.XX_AP_AR_CTACTE_CUIT%' AND DBMS_LOB.INSTR(UPPER(t.sql_text),'IMP_ORIG_EUR') > 0 THEN 'INS_CTACTE_UNI'
         WHEN UPPER(DBMS_LOB.SUBSTR(t.sql_text,200,1)) LIKE 'INSERT INTO BOLINF.XX_AP_AR_CTACTE_CUIT%' THEN 'INS_CTACTE'
       END, s.module
 ORDER BY 1,2;

PROMPT >>> 3. Uso de los concurrentes XXAPAR candidatos (ultimos 180 dias)
SELECT fcp.concurrent_program_name, COUNT(*) ejecuciones, TO_CHAR(MAX(fcr.actual_start_date),'DD-MM-YYYY') ultima
  FROM fnd_concurrent_requests fcr, fnd_concurrent_programs fcp
 WHERE fcr.concurrent_program_id = fcp.concurrent_program_id
   AND fcr.program_application_id = fcp.application_id
   AND fcp.concurrent_program_name IN ('XXAPARSR','XXAPARST','XXAPARDE','XXAPARSA','XXAPARSC','XXAPARCY','XXAPARCX','XXAPARDC','XXAPARCI','XXAPARDD','XXAPARCD')
   AND fcr.actual_start_date >= SYSDATE - 180
 GROUP BY fcp.concurrent_program_name
 ORDER BY 1;

PROMPT ===== FIN =====
SPOOL OFF
