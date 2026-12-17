-- =====================================================================
-- 16_test_compilar_in_pkg.sql   (BOLINF o DBA, TAAA1I)  -- F5 en Toad
-- Recompila BOLINF.XX_SRC_PO_IN_PKG, que quedó INVALID por el cambio de columnas
-- del 14_test_tipo_cambio.sql (no usa esas columnas; solo depende de la tabla).
-- Salida: D:\soporte_ebs\VICENTIN\PO\Interface Sourcing\salidas\16_test_compilar_in_pkg.txt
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
WHENEVER SQLERROR CONTINUE
SPOOL "D:\soporte_ebs\VICENTIN\PO\Interface Sourcing\salidas\16_test_compilar_in_pkg.txt"

PROMPT >>> 1. Recompilación
ALTER PACKAGE bolinf.xx_src_po_in_pkg COMPILE BODY;

PROMPT >>> 2. Objetos XX_SRC no válidos (debe volver vacío)
SELECT owner, object_name, object_type, status
  FROM dba_objects
 WHERE object_name LIKE 'XX_SRC%' AND status <> 'VALID';

PROMPT ===== FIN =====
SPOOL OFF
