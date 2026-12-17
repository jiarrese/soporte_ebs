-- paso1b_recompila_grcndnc.sql
-- Custom Dif. de Cambio -> cuentas de ingreso de las facturas aplicadas (Vicentin, org 83)
-- Correr en TAAA1I con F5 (Ejecutar secuencia de comandos) en TOAD.
-- Revisa XX_AR_GRCNDNC_PK (quedo INVALID): dependencia, recompilacion y errores.
SET ECHO OFF
SET FEEDBACK OFF
SET VERIFY OFF
SET DEFINE OFF
SET TIMING OFF
SET SQLBLANKLINES ON
SET TRIMSPOOL ON
SET LINESIZE 300
SET PAGESIZE 5000
WHENEVER SQLERROR CONTINUE
SPOOL "D:\soporte_ebs\VICENTIN\AR\Custom Dif de Cambio\salidas\paso1b_recompila_grcndnc.txt"

BEGIN
  dbms_session.set_nls('NLS_TERRITORY','"ARGENTINA"');
  dbms_session.set_nls('NLS_LANGUAGE','"LATIN AMERICAN SPANISH"');
  mo_global.set_policy_context('S', 83);
END;
/

PROMPT >>> 1. Estado y fechas de XX_AR_GRCNDNC_PK
SELECT owner, object_type, status, TO_CHAR(created,'DD/MM/YYYY HH24:MI') creado, TO_CHAR(last_ddl_time,'DD/MM/YYYY HH24:MI') last_ddl
FROM   dba_objects WHERE object_name = 'XX_AR_GRCNDNC_PK';

PROMPT >>> 2. Lineas donde referencia a XX_AR_DIF_CBIO_PK
SELECT type, line, TRIM(text) texto
FROM   dba_source
WHERE  owner = 'BOLINF' AND name = 'XX_AR_GRCNDNC_PK'
AND    UPPER(text) LIKE '%XX_AR_DIF_CBIO_PK%'
ORDER  BY type, line;

PROMPT >>> 3. Recompilacion del body
ALTER PACKAGE BOLINF.XX_AR_GRCNDNC_PK COMPILE BODY;

PROMPT >>> 4. Estado despues
SELECT object_type, status, TO_CHAR(last_ddl_time,'DD/MM/YYYY HH24:MI') last_ddl
FROM   dba_objects WHERE owner = 'BOLINF' AND object_name = 'XX_AR_GRCNDNC_PK';

PROMPT >>> 5. Errores de compilacion
SELECT type, line, position, text
FROM   dba_errors WHERE owner = 'BOLINF' AND name = 'XX_AR_GRCNDNC_PK'
ORDER  BY type, sequence;

PROMPT ===== FIN =====
SPOOL OFF
