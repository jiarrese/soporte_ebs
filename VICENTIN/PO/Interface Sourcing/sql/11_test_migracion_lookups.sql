-- =====================================================================
-- 11_test_migracion_lookups.sql   (usuario DBA, SOLO TAAA1I)  -- F5 en Toad
-- Integración Sourced: pasa la configuración de tablas a lookups en TEST,
-- que ya tiene instalada la versión anterior (tablas XX_SRC_EQUIV / XX_SRC_PARAMS).
-- En PROD no se usa: allí se instala directo la versión con lookups.
--
-- ORDEN EN TAAA1I:
--   1. v2_concurrente\03_lookups.sql             (APPS)  crea las lookups
--   2. v2_concurrente\05_XX_SRC_PO_IMP_PKG.sql   (APPS)  recompila el paquete que lee las lookups
--   3. este script                               (DBA)   borra las tablas viejas y verifica
--
-- Salida: D:\soporte_ebs\VICENTIN\PO\Interface Sourcing\salidas\11_test_migracion_lookups.txt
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
COLUMN owner       FORMAT A10
COLUMN object_name FORMAT A30
COLUMN text        FORMAT A100
WHENEVER SQLERROR CONTINUE
SPOOL "D:\soporte_ebs\VICENTIN\PO\Interface Sourcing\salidas\11_test_migracion_lookups.txt"

PROMPT >>> 1. Backup de la configuración vieja (por si hace falta consultarla)
CREATE TABLE bolinf.bkp_xx_src_params_20261015 AS SELECT * FROM bolinf.xx_src_params;
CREATE TABLE bolinf.bkp_xx_src_equiv_20261015  AS SELECT * FROM bolinf.xx_src_equiv;

PROMPT >>> 2. Borrado de tablas y sinónimos de configuración
DROP SYNONYM apps.xx_src_equiv;
DROP SYNONYM apps.xx_src_params;
DROP TABLE bolinf.xx_src_equiv;
DROP TABLE bolinf.xx_src_params;

PROMPT >>> 3. Estado de los objetos XX_SRC (todo VALID, sin XX_SRC_EQUIV / XX_SRC_PARAMS)
SELECT owner, object_name, object_type, status
  FROM dba_objects
 WHERE object_name LIKE 'XX_SRC%'
 ORDER BY owner, object_type, object_name;

PROMPT >>> 4. Errores de compilación (debe volver vacío)
SELECT owner, name, type, line, position, text
  FROM dba_errors
 WHERE name LIKE 'XX_SRC%'
 ORDER BY owner, name, type, sequence;

PROMPT >>> 5. Lookups y valores
SELECT v.lookup_type, v.lookup_code, v.meaning, v.description
  FROM fnd_lookup_values v
 WHERE v.lookup_type LIKE 'XX_SRC%'
   AND v.language = (SELECT language_code FROM fnd_languages WHERE installed_flag = 'B')
 ORDER BY 1, 2;

PROMPT ===== FIN =====
SPOOL OFF
