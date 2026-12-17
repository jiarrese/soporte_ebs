-- diag2_top_sql_xxaraplic.sql
-- Custom Dif. de Cambio -> cuentas de ingreso de las facturas aplicadas (Vicentin, org 83)
-- Correr en TAAA1I con F5 (Ejecutar secuencia de comandos) en TOAD.
-- SQL mas costosos ejecutados por el form XXARAPLIC en los ultimos 60 min (usar el form 5 min y despues correr esto).
SET ECHO OFF
SET FEEDBACK OFF
SET VERIFY OFF
SET DEFINE OFF
SET TIMING OFF
SET SQLBLANKLINES ON
SET TRIMSPOOL ON
SET LINESIZE 300
SET PAGESIZE 5000
SET LONG 4000
SET LONGCHUNKSIZE 4000
WHENEVER SQLERROR CONTINUE
SPOOL "D:\soporte_ebs\VICENTIN\AR\Custom Dif de Cambio\salidas\diag2_top_sql_xxaraplic.txt"

BEGIN
  dbms_session.set_nls('NLS_TERRITORY','"ARGENTINA"');
  dbms_session.set_nls('NLS_LANGUAGE','"LATIN AMERICAN SPANISH"');
  mo_global.set_policy_context('S', 83);
END;
/

PROMPT >>> 1. Modulos de las sesiones del form (para confirmar como se identifica)
SELECT DISTINCT s.inst_id, s.module, s.action, s.username
FROM   gv$session s
WHERE  UPPER(s.module) LIKE '%XXARAPLIC%' OR UPPER(s.action) LIKE '%XXARAPLIC%';

PROMPT >>> 2. Top 15 SQL del form por tiempo total (ultimos 60 min)
SELECT * FROM (
  SELECT q.inst_id, q.sql_id, q.child_number, q.executions,
         ROUND(q.elapsed_time/1e6,1) seg_total,
         ROUND(q.elapsed_time/1e6/NULLIF(q.executions,0),2) seg_x_ejec,
         q.buffer_gets, ROUND(q.buffer_gets/NULLIF(q.executions,0)) gets_x_ejec,
         q.rows_processed, TO_CHAR(q.last_active_time,'HH24:MI:SS') ultimo, q.module,
         DBMS_LOB.SUBSTR(q.sql_fulltext, 1500, 1) texto
  FROM   gv$sql q
  WHERE  (UPPER(q.module) LIKE '%XXARAPLIC%' OR UPPER(q.action) LIKE '%XXARAPLIC%')
  AND    q.last_active_time >= SYSDATE - 60/1440
  ORDER  BY q.elapsed_time DESC)
WHERE ROWNUM <= 15;

PROMPT >>> 3. Planes de los 5 SQL mas costosos
SELECT p.plan_table_output
FROM  (SELECT sql_id, child_number, inst_id FROM (
         SELECT q.sql_id, q.child_number, q.inst_id
         FROM   gv$sql q
         WHERE  (UPPER(q.module) LIKE '%XXARAPLIC%' OR UPPER(q.action) LIKE '%XXARAPLIC%')
         AND    q.last_active_time >= SYSDATE - 60/1440
         ORDER  BY q.elapsed_time DESC)
       WHERE ROWNUM <= 5) x,
       TABLE(DBMS_XPLAN.DISPLAY_CURSOR(x.sql_id, x.child_number, 'TYPICAL')) p;

PROMPT >>> 4. Vistas y funciones que usa el form
SELECT name, type, referenced_owner, referenced_name, referenced_type
FROM   dba_dependencies
WHERE  name IN ('XX_AR_TRANS_TO_APPLY_V','XX_AR_TRX_TO_APPLY_V','XX_AR_TRX_RECEIPTS_TO_APPLY_V','XX_AR_RECEIPTS_TO_APPLY_V','XX_AR_BATCHES_TO_APPLY_V','XX_AR_CPTE_DIF_CBIO_V')
AND    referenced_type IN ('VIEW','FUNCTION','PACKAGE')
ORDER  BY name, referenced_name;

PROMPT ===== FIN =====
SPOOL OFF
