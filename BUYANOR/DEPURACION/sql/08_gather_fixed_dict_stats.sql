-- =============================================================================
-- 08_gather_fixed_dict_stats.sql
-- Estadisticas de objetos fijos (X$) y del diccionario. Las vistas DBA_EXTENTS y
-- DBA_FREE_SPACE son lentas si faltan. Recomendado por Oracle, seguro de correr.
-- *** SOLO TEST por ahora *** (en PROD, coordinar). Tarda de 10 a 30 minutos.
-- Conectado como: SYSTEM (o usuario con rol DBA)
-- Salida: D:\soporte_ebs\BUYANOR\DEPURACION\salidas\08_gather_fixed_dict_stats.txt
-- =============================================================================
SET ECHO OFF
SET FEEDBACK OFF
SET VERIFY OFF
SET DEFINE OFF
SET TIMING OFF
SET SQLBLANKLINES ON
SET TRIMSPOOL ON
SET LINESIZE 250
SET PAGESIZE 5000
WHENEVER SQLERROR CONTINUE
SPOOL D:\soporte_ebs\BUYANOR\DEPURACION\salidas\08_gather_fixed_dict_stats.txt

PROMPT >>> 1. Ultima vez que se juntaron estadisticas de objetos fijos
SELECT MAX(last_analyzed) ultima_fixed FROM dba_tab_statistics WHERE object_type = 'FIXED TABLE';
SELECT TO_CHAR(SYSDATE,'DD/MM/YYYY HH24:MI:SS') inicio FROM dual;

PROMPT >>> 2. Estadisticas de objetos fijos
BEGIN DBMS_STATS.GATHER_FIXED_OBJECTS_STATS; END;
/
SELECT TO_CHAR(SYSDATE,'DD/MM/YYYY HH24:MI:SS') fin_fixed FROM dual;

PROMPT >>> 3. Estadisticas del diccionario
BEGIN DBMS_STATS.GATHER_DICTIONARY_STATS; END;
/
SELECT TO_CHAR(SYSDATE,'DD/MM/YYYY HH24:MI:SS') fin_dict FROM dual;

PROMPT ===== FIN =====
SPOOL OFF
