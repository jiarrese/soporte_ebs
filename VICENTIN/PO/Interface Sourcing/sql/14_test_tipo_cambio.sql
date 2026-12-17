-- =====================================================================
-- 14_test_tipo_cambio.sql   (BOLINF o DBA, SOLO TAAA1I)  -- F5 en Toad
-- Integración Sourced: el tipo de cambio real viene en exchange_rate_data.rates
-- (base USD; usdToArs solo aparece en algunas OC). Se reemplaza la columna USD_TO_ARS
-- por SRC_RATE (moneda de la OC -> ARS, sirve para USD, EUR, BRL, GBP) + SRC_RATE_DATE.
-- En PROD no se usa: 01_ddl_bolinf.sql ya crea las columnas nuevas.
--
-- ORDEN EN TAAA1I:
--   1. este script
--   2. v2_concurrente\05_XX_SRC_PO_IMP_PKG.sql   (APPS)  recompila el paquete
--
-- Salida: D:\soporte_ebs\VICENTIN\PO\Interface Sourcing\salidas\14_test_tipo_cambio.txt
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
COLUMN column_name FORMAT A30
COLUMN object_name FORMAT A30
WHENEVER SQLERROR CONTINUE
SPOOL "D:\soporte_ebs\VICENTIN\PO\Interface Sourcing\salidas\14_test_tipo_cambio.txt"

PROMPT >>> 1. Cambio de columnas en BOLINF.XX_SRC_PO_HEADERS
ALTER TABLE bolinf.xx_src_po_headers RENAME COLUMN usd_to_ars TO src_rate;
ALTER TABLE bolinf.xx_src_po_headers ADD (src_rate_date DATE);

PROMPT >>> 2. Columnas de tipo de cambio (deben figurar SRC_RATE y SRC_RATE_DATE, no USD_TO_ARS)
SELECT column_name, data_type
  FROM all_tab_columns
 WHERE owner = 'BOLINF' AND table_name = 'XX_SRC_PO_HEADERS'
   AND column_name IN ('SRC_RATE', 'SRC_RATE_DATE', 'USD_TO_ARS', 'RATE', 'RATE_DATE', 'RATE_TYPE')
 ORDER BY column_name;

PROMPT >>> 3. Objetos que quedaron inválidos (se recompilan con el 05)
SELECT owner, object_name, object_type, status
  FROM dba_objects
 WHERE object_name LIKE 'XX_SRC%' AND status <> 'VALID';

PROMPT ===== FIN =====
SPOOL OFF
