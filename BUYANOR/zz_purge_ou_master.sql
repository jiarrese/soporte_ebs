-- =====================================================================
-- Script: zz_purge_ou_master.sql
-- Propósito: Reducir datos de Oracle EBS R12.1.3 dejando SOLO una UO (ORG_ID)
-- Autor: ChatGPT (DBA)
-- Compatibilidad: Oracle 11g (R12.1.3)
-- Modo: Report Only (conteo) o Execute (borrado real)
-- =====================================================================
-- Uso recomendado (SQL*Plus):
--   SQL> SET DEFINE ON
--   SQL> DEFINE ORG_ID_TO_KEEP = 123   -- <<--- REEMPLAZAR por la UO a conservar
--   SQL> DEFINE OWNER_LIST = 'AP,AR,PO,ONT,WSH,INV,XLA,GL,IBY,CST,BOM,WIP,MRP,PA'
--   SQL> DEFINE REPORT_ONLY = 'Y'       -- 'Y' => solo conteo; 'N' => ejecuta DELETE
--   SQL> @zz_purge_ou_master.sql
--
-- Sugerencias:
--   - Ejecutar primero en un CLON de Prod.
--   - Asegurar backup y ventana de mantenimiento.
--   - Habilitar PARALLEL DML si aplica (ALTER SESSION ENABLE PARALLEL DML;).
--   - Revisar y ampliar OWNER_LIST según módulos instalados.
-- =====================================================================

SET SERVEROUTPUT ON SIZE UNLIMITED
SET PAGESIZE 5000 LINESIZE 300 TRIMSPOOL ON
COLUMN ts NEW_VALUE v_ts
SELECT TO_CHAR(SYSDATE,'YYYYMMDD_HH24MISS') ts FROM dual;

SPOOL zz_purge_ou_&&v_ts..log

PROMPT ### Parámetros
PROMPT ORG_ID_TO_KEEP = &&ORG_ID_TO_KEEP
PROMPT OWNER_LIST     = &&OWNER_LIST
PROMPT REPORT_ONLY    = &&REPORT_ONLY

-- =====================================================================
-- 1) Tablas auxiliares para el plan de borrado y log
-- =====================================================================
BEGIN
  EXECUTE IMMEDIATE 'CREATE TABLE zz_purge_ou_plan (
    owner           VARCHAR2(30),
    table_name      VARCHAR2(30),
    has_orgid       CHAR(1),
    depth_level     NUMBER,
    delete_sql      CLOB,
    est_rows        NUMBER,
    del_rows        NUMBER,
    status          VARCHAR2(30),
    last_update     DATE
  )';
EXCEPTION WHEN OTHERS THEN IF SQLCODE != -955 THEN RAISE; END IF;
END;
/
BEGIN
  EXECUTE IMMEDIATE 'CREATE TABLE zz_purge_ou_log (
    log_ts          DATE,
    owner           VARCHAR2(30),
    table_name      VARCHAR2(30),
    action          VARCHAR2(30),
    info            VARCHAR2(4000)
  )';
EXCEPTION WHEN OTHERS THEN IF SQLCODE != -955 THEN RAISE; END IF;
END;
/
TRUNCATE TABLE zz_purge_ou_plan;

-- =====================================================================
-- 2) Poblar plan con tablas que tienen ORG_ID
-- =====================================================================
INSERT INTO zz_purge_ou_plan (owner, table_name, has_orgid, status, last_update)
SELECT c.owner, c.table_name, 'Y', 'NEW', SYSDATE
  FROM all_tab_columns c
 WHERE UPPER(c.column_name) = 'ORG_ID'
   AND c.owner IN (SELECT REGEXP_SUBSTR('&&OWNER_LIST', '[^,]+', 1, LEVEL) FROM dual
                   CONNECT BY REGEXP_SUBSTR('&&OWNER_LIST', '[^,]+', 1, LEVEL) IS NOT NULL);

COMMIT;

-- =====================================================================
-- 3) Generar sentencias DELETE
-- =====================================================================
BEGIN
  FOR r IN (SELECT owner, table_name FROM zz_purge_ou_plan WHERE has_orgid='Y') LOOP
    UPDATE zz_purge_ou_plan
       SET delete_sql = 'DELETE FROM '||r.owner||'.'||r.table_name||' WHERE org_id <> :ORG_ID_TO_KEEP'
     WHERE owner = r.owner AND table_name = r.table_name;
  END LOOP;
  COMMIT;
END;
/

-- =====================================================================
-- 4) Estimar o ejecutar
-- =====================================================================
DECLARE
  v_cnt NUMBER;
  v_exec VARCHAR2(1) := UPPER('&&REPORT_ONLY');
BEGIN
  FOR r IN (SELECT * FROM zz_purge_ou_plan ORDER BY owner, table_name) LOOP
    IF v_exec = 'Y' THEN
      EXECUTE IMMEDIATE REPLACE(r.delete_sql, 'DELETE', 'SELECT COUNT(*) FROM') INTO v_cnt USING &&ORG_ID_TO_KEEP;
      UPDATE zz_purge_ou_plan SET est_rows = v_cnt, status='REPORTED' WHERE owner=r.owner AND table_name=r.table_name;
      DBMS_OUTPUT.PUT_LINE(r.owner||'.'||r.table_name||' -> '||v_cnt||' filas');
    ELSE
      EXECUTE IMMEDIATE r.delete_sql USING &&ORG_ID_TO_KEEP;
      v_cnt := SQL%ROWCOUNT;
      UPDATE zz_purge_ou_plan SET del_rows = v_cnt, status='DELETED' WHERE owner=r.owner AND table_name=r.table_name;
      DBMS_OUTPUT.PUT_LINE(r.owner||'.'||r.table_name||' borradas '||v_cnt||' filas');
      COMMIT;
    END IF;
  END LOOP;
END;
/

PROMPT
PROMPT ### Resumen
SELECT owner, table_name, est_rows, del_rows, status
  FROM zz_purge_ou_plan
 ORDER BY owner, table_name;

SPOOL OFF
PROMPT ### FIN ###
