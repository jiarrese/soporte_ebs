-- paso4a_check_lov_lotes_remesas.sql
-- Custom Dif. de Cambio -> cuentas de ingreso de las facturas aplicadas (Vicentin, org 83)
-- Correr en TAAA1I con F5 (Ejecutar secuencia de comandos) en TOAD.
-- Verifica si la vista de la LOV de lotes (BOLINF.XX_AR_REC_A_APLIC_V, record group XX_AR_BATCHES2 del form XXARAPLIC)
-- ya excluye remesas (cambio hecho el 15/12/2026 para SIR COTTON). Solo SELECT. Correr en TAAA1I y en PAAA1I.
SET ECHO OFF
SET FEEDBACK OFF
SET VERIFY OFF
SET DEFINE OFF
SET TIMING OFF
SET SQLBLANKLINES ON
SET TRIMSPOOL ON
SET LINESIZE 300
SET PAGESIZE 5000
SET LONG 200000
SET LONGCHUNKSIZE 200000
WHENEVER SQLERROR CONTINUE
SPOOL "D:\soporte_ebs\VICENTIN\AR\Custom Dif de Cambio\salidas\paso4a_check_lov_lotes_remesas.txt"

BEGIN
  dbms_session.set_nls('NLS_TERRITORY','"ARGENTINA"');
  dbms_session.set_nls('NLS_LANGUAGE','"LATIN AMERICAN SPANISH"');
  mo_global.set_policy_context('S', 83);
END;
/

PROMPT >>> 1. Base e instancia
SELECT name db_name, (SELECT instance_name FROM v$instance) instancia, (SELECT host_name FROM v$instance) host FROM v$database;

PROMPT >>> 2. Estado de la vista
SELECT owner, object_name, object_type, status, TO_CHAR(last_ddl_time,'DD/MM/YYYY HH24:MI') last_ddl
FROM   dba_objects
WHERE  object_name = 'XX_AR_REC_A_APLIC_V'
ORDER  BY owner;

PROMPT >>> 3. La vista ya excluye remesas? (YA_EXCLUYE = S)
SELECT CASE WHEN INSTR(UPPER(DBMS_METADATA.GET_DDL('VIEW','XX_AR_REC_A_APLIC_V','BOLINF')),'REMITTANCE') > 0 THEN 'S' ELSE 'N' END ya_excluye
FROM   dual;

PROMPT >>> 4. Backups del DDL de la vista
SELECT owner, table_name, TO_CHAR(created,'DD/MM/YYYY HH24:MI') creada
FROM   dba_tables t, dba_objects o
WHERE  t.table_name LIKE 'BKP_XX_REC_A_APLIC_V%'
AND    o.owner = t.owner AND o.object_name = t.table_name AND o.object_type = 'TABLE';

PROMPT >>> 5. Texto actual de la vista
SELECT DBMS_METADATA.GET_DDL('VIEW','XX_AR_REC_A_APLIC_V','BOLINF') ddl FROM dual;

PROMPT >>> 6. Vicentin (org 83): nombres de lote que comparten numero con una remesa/compensacion (ultimos 24 meses)
SELECT r.name lote, r.type tipo_repetido, TO_CHAR(r.batch_date,'DD/MM/YYYY') fecha_remesa,
       COUNT(DISTINCT m.batch_id) lotes_recibos_mismo_nombre
FROM   ar_batches_all r, ar_batches_all m
WHERE  r.org_id = 83
AND    r.type IN ('REMITTANCE','CLEARANCE')
AND    r.batch_date >= ADD_MONTHS(TRUNC(SYSDATE), -24)
AND    m.org_id = r.org_id
AND    m.name = r.name
AND    m.type NOT IN ('REMITTANCE','CLEARANCE')
GROUP  BY r.name, r.type, r.batch_date
ORDER  BY r.batch_date DESC;

PROMPT ===== FIN =====
SPOOL OFF
