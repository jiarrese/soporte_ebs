-- paso1_compila_package.sql
-- Custom Dif. de Cambio -> cuentas de ingreso de las facturas aplicadas (Vicentin, org 83)
-- Correr en TAAA1I con F5 (Ejecutar secuencia de comandos) en TOAD.
-- Compila la version nueva de XX_AR_DIF_CBIO_PK (spec sin cambios) y muestra errores.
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
SPOOL "D:\soporte_ebs\VICENTIN\AR\Custom Dif de Cambio\salidas\paso1_compila_package.txt"

BEGIN
  dbms_session.set_nls('NLS_TERRITORY','"ARGENTINA"');
  dbms_session.set_nls('NLS_LANGUAGE','"LATIN AMERICAN SPANISH"');
  mo_global.set_policy_context('S', 83);
END;
/

PROMPT >>> 1. Estado ANTES
SELECT object_type, status, TO_CHAR(last_ddl_time,'DD/MM/YYYY HH24:MI') last_ddl
FROM   dba_objects WHERE owner = 'BOLINF' AND object_name = 'XX_AR_DIF_CBIO_PK';

PROMPT >>> 2. Compilacion del body nuevo
@"D:\soporte_ebs\VICENTIN\AR\Custom Dif de Cambio\desarrollo\XX_AR_DIF_CBIO_PK.pkb"

PROMPT >>> 3. Estado DESPUES (debe quedar VALID)
SELECT object_type, status, TO_CHAR(last_ddl_time,'DD/MM/YYYY HH24:MI') last_ddl
FROM   dba_objects WHERE owner = 'BOLINF' AND object_name = 'XX_AR_DIF_CBIO_PK';

PROMPT >>> 4. Errores de compilacion (no debe devolver filas)
SELECT type, line, position, text
FROM   dba_errors WHERE owner = 'BOLINF' AND name = 'XX_AR_DIF_CBIO_PK'
ORDER  BY type, sequence;

PROMPT >>> 5. Objetos invalidos que dependen del package
SELECT d.owner, d.name, d.type, o.status
FROM   dba_dependencies d, dba_objects o
WHERE  d.referenced_name = 'XX_AR_DIF_CBIO_PK'
AND    o.owner = d.owner AND o.object_name = d.name AND o.object_type = d.type
AND    o.status <> 'VALID';

PROMPT ===== FIN =====
SPOOL OFF
