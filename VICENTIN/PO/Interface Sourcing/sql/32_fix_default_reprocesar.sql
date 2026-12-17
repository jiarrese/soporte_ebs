-- =====================================================================
-- 32_fix_default_reprocesar.sql   (APPS, TAAA1I / PAAA1I)  -- F5 en Toad
-- Concurrente XX_SRC_PO_IMP: el valor por defecto del parámetro "Reprocesar errores" quedó en
-- 'N' y el juego de valores Yes_No espera el valor visible ('No'). Error APP-FND-00806 al lanzarlo.
-- (El 06 ya quedó corregido para instalaciones nuevas.)
-- Salida: D:\soporte_ebs\VICENTIN\PO\Interface Sourcing\salidas\32_fix_default_reprocesar.txt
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
SPOOL "D:\soporte_ebs\VICENTIN\PO\Interface Sourcing\salidas\32_fix_default_reprocesar.txt"

PROMPT >>> 1. Antes
SELECT end_user_column_name, default_type, default_value
  FROM fnd_descr_flex_column_usages
 WHERE descriptive_flexfield_name = '$SRS$.XX_SRC_PO_IMP'
 ORDER BY column_seq_num;

PROMPT >>> 2. Corrección
UPDATE fnd_descr_flex_column_usages
   SET default_value = 'No', last_update_date = SYSDATE
 WHERE descriptive_flexfield_name = '$SRS$.XX_SRC_PO_IMP'
   AND end_user_column_name = 'P_REPROCESAR_ERRORES';
COMMIT;

PROMPT >>> 3. Después (P_REPROCESAR_ERRORES debe quedar en No)
SELECT end_user_column_name, default_type, default_value
  FROM fnd_descr_flex_column_usages
 WHERE descriptive_flexfield_name = '$SRS$.XX_SRC_PO_IMP'
 ORDER BY column_seq_num;

PROMPT ===== FIN =====
SPOOL OFF
