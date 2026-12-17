-- paso9_rollback.sql
-- Custom Dif. de Cambio -> cuentas de ingreso de las facturas aplicadas (Vicentin, org 83)
-- Correr en TAAA1I con F5 (Ejecutar secuencia de comandos) en TOAD.
-- Vuelve a compilar el body original (backup) de XX_AR_DIF_CBIO_PK.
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
SPOOL "D:\soporte_ebs\VICENTIN\AR\Custom Dif de Cambio\salidas\paso9_rollback.txt"

BEGIN
  dbms_session.set_nls('NLS_TERRITORY','"ARGENTINA"');
  dbms_session.set_nls('NLS_LANGUAGE','"LATIN AMERICAN SPANISH"');
  mo_global.set_policy_context('S', 83);
END;
/

PROMPT >>> 1. Compilacion del body original
@"D:\soporte_ebs\VICENTIN\AR\Custom Dif de Cambio\backup\XX_AR_DIF_CBIO_PK.pkb"

PROMPT >>> 2. Estado y errores
SELECT object_type, status, TO_CHAR(last_ddl_time,'DD/MM/YYYY HH24:MI') last_ddl
FROM   dba_objects WHERE owner = 'BOLINF' AND object_name = 'XX_AR_DIF_CBIO_PK';
SELECT type, line, position, text
FROM   dba_errors WHERE owner = 'BOLINF' AND name = 'XX_AR_DIF_CBIO_PK'
ORDER  BY type, sequence;

PROMPT ===== FIN =====
SPOOL OFF
