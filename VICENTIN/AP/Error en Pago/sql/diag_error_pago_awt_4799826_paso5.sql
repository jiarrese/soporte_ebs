-- =====================================================================
-- Diagnóstico error pago Vicentin - PASO 5
-- Hipótesis: AP_AWT_BUCKETS (acumulado mensual Ganancias) con GROSS/WITHHELD en NULL
-- -> JL_ZZ_AP_WITHHOLDING_PKG.Process_Withholding_Name arrastra el NULL al importe retenido.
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
SPOOL "D:\soporte_ebs\VICENTIN\AP\Error en Pago\salidas\diag_error_pago_awt_4799826_paso5.txt"

PROMPT >>> 1. Tipo de periodo AWT de RG SERV RI y flag acumulativo
SELECT tax_id, name, awt_period_type, awt_period_limit, range_amount_basis, range_period_basis,
       global_attribute1, global_attribute2, global_attribute3, global_attribute4, global_attribute5
  FROM ap_tax_codes_all
 WHERE tax_id = 10012;

PROMPT >>> 2. Periodos AWT (AP_OTHER_PERIODS) oct-26 a ene-27
SELECT period_type, period_name, period_year, period_num, start_date, end_date
  FROM ap_other_periods
 WHERE application_id = 200
   AND module = 'AWT'
   AND end_date >= TO_DATE('01/10/2026','DD/MM/YYYY')
   AND start_date <= TO_DATE('31/01/2027','DD/MM/YYYY')
 ORDER BY period_type, start_date;

PROMPT >>> 3. Buckets del proveedor 3478318
SELECT *
  FROM ap_awt_buckets
 WHERE vendor_id = 3478318
 ORDER BY period_name, tax_name;

PROMPT >>> 4. Buckets con importes NULL (todos los proveedores) - resumen por periodo e impuesto
SELECT period_name, tax_name, COUNT(*) cant,
       SUM(CASE WHEN gross_amount_to_date IS NULL THEN 1 ELSE 0 END) gross_null,
       SUM(CASE WHEN withheld_amount_to_date IS NULL THEN 1 ELSE 0 END) withheld_null
  FROM ap_awt_buckets
 WHERE gross_amount_to_date IS NULL
    OR withheld_amount_to_date IS NULL
 GROUP BY period_name, tax_name
 ORDER BY period_name, tax_name;

PROMPT >>> 5. Detalle buckets con NULL en periodos de nov/dic 2026
SELECT b.*, v.vendor_name, v.segment1
  FROM ap_awt_buckets b
  JOIN ap_suppliers v ON v.vendor_id = b.vendor_id
 WHERE (b.gross_amount_to_date IS NULL OR b.withheld_amount_to_date IS NULL)
   AND b.period_name IN (SELECT period_name FROM ap_other_periods
                          WHERE application_id = 200 AND module = 'AWT'
                            AND start_date >= TO_DATE('01/11/2026','DD/MM/YYYY')
                            AND start_date <  TO_DATE('01/01/2027','DD/MM/YYYY'))
 ORDER BY b.last_update_date DESC;

PROMPT >>> 6. Columnas de AP_AWT_BUCKETS (por si el SELECT * no alcanza)
SELECT column_name, data_type, nullable
  FROM dba_tab_columns
 WHERE table_name = 'AP_AWT_BUCKETS'
 ORDER BY column_id;

PROMPT >>> 7. Objetos custom que tocan AP_AWT_BUCKETS
SELECT owner, name, type, line, TRIM(text) text
  FROM dba_source
 WHERE UPPER(text) LIKE '%AP_AWT_BUCKETS%'
   AND (name LIKE 'XX%' OR owner = 'BOLINF')
 ORDER BY owner, name, line;

PROMPT >>> 8. Cumulative flag a nivel tipo de retencion
SELECT awt_type_code, cumulative_payment_flag, min_tax_amount_level, min_wh_amount_level
  FROM jl_zz_ap_awt_types
 WHERE awt_type_code = 'RET_GCIAS';

PROMPT ===== FIN =====
SPOOL OFF
