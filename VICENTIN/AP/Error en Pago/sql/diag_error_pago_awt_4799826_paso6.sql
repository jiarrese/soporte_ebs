-- =====================================================================
-- Diagnóstico error pago Vicentin - PASO 6
-- AP_AWT_BUCKETS_ALL (sin seguridad MO) + fuente de XX_AP_CALC_AWT_PKG (modificado 05/12/2026)
-- Solo SELECTs. Correr con F5 en TOAD.
-- =====================================================================
SET ECHO OFF
SET FEEDBACK OFF
SET VERIFY OFF
SET DEFINE OFF
SET TIMING OFF
SET SQLBLANKLINES ON
SET TRIMSPOOL ON
SET LINESIZE 400
SET PAGESIZE 5000
WHENEVER SQLERROR CONTINUE
SPOOL "D:\soporte_ebs\VICENTIN\AP\Error en Pago\salidas\diag_error_pago_awt_4799826_paso6.txt"

PROMPT >>> 1. Columnas de AP_AWT_BUCKETS_ALL
SELECT column_name, data_type, nullable
  FROM dba_tab_columns
 WHERE table_name = 'AP_AWT_BUCKETS_ALL'
   AND owner = 'AP'
 ORDER BY column_id;

PROMPT >>> 2. Buckets del proveedor 3478318
SELECT *
  FROM ap_awt_buckets_all
 WHERE vendor_id = 3478318
 ORDER BY period_name, tax_name;

PROMPT >>> 3. Buckets org 83 con importes NULL - resumen por periodo e impuesto
SELECT period_name, tax_name, COUNT(*) cant,
       SUM(CASE WHEN gross_amount_to_date IS NULL THEN 1 ELSE 0 END) gross_null,
       SUM(CASE WHEN withheld_amount_to_date IS NULL THEN 1 ELSE 0 END) withheld_null
  FROM ap_awt_buckets_all
 WHERE org_id = 83
   AND (gross_amount_to_date IS NULL OR withheld_amount_to_date IS NULL)
 GROUP BY period_name, tax_name
 ORDER BY period_name, tax_name;

PROMPT >>> 4. Detalle buckets org 83 con NULL en NOV-26 / DIC-26
SELECT b.period_name, b.tax_name, b.vendor_id, v.segment1, v.vendor_name,
       b.gross_amount_to_date, b.withheld_amount_to_date, b.last_update_date, b.last_updated_by
  FROM ap_awt_buckets_all b
  JOIN ap_suppliers v ON v.vendor_id = b.vendor_id
 WHERE b.org_id = 83
   AND (b.gross_amount_to_date IS NULL OR b.withheld_amount_to_date IS NULL)
   AND b.period_name IN ('NOV-26','DIC-26')
 ORDER BY b.last_update_date DESC;

PROMPT >>> 5. Buckets DIC-26 org 83 actualizados por dia y usuario
SELECT TRUNC(last_update_date) dia, last_updated_by, COUNT(*) cant
  FROM ap_awt_buckets_all
 WHERE org_id = 83
   AND period_name = 'DIC-26'
 GROUP BY TRUNC(last_update_date), last_updated_by
 ORDER BY 1;

PROMPT >>> 6. Quien referencia a XX_AP_CALC_AWT_PKG (como se engancha)
SELECT owner, name, type
  FROM dba_dependencies
 WHERE referenced_name = 'XX_AP_CALC_AWT_PKG';

SELECT owner, name, type, line, TRIM(text) text
  FROM dba_source
 WHERE UPPER(text) LIKE '%XX_AP_CALC_AWT_PKG%'
   AND name <> 'XX_AP_CALC_AWT_PKG'
 ORDER BY owner, name, line;

PROMPT >>> 7. Fuente XX_AP_CALC_AWT_PKG (spec y body)
SELECT type || ':' || line || ': ' || RTRIM(text, CHR(10)) txt
  FROM dba_source
 WHERE name = 'XX_AP_CALC_AWT_PKG'
   AND owner = 'BOLINF'
 ORDER BY type, line;

PROMPT ===== FIN =====
SPOOL OFF
