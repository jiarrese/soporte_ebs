/* =====================================================================
   Vicentin - Error GDF valor 39 en JLAR_AP_DGI_CODE - PASO 2 (solo lectura)
   JLAR_AP_DGI_CODE valida contra JL_AR_AP_TRX_DGI_CODES
     WHERE trx_category = categoria legal AND trx_letter = letra
   Ejecutar con F5 en TOAD.
   ===================================================================== */
SET ECHO OFF
SET FEEDBACK OFF
SET VERIFY OFF
SET DEFINE OFF
SET TIMING OFF
SET SQLBLANKLINES ON
SET TRIMSPOOL ON
SET LINESIZE 400
SET PAGESIZE 50000
SET LONG 4000
WHENEVER SQLERROR CONTINUE
SPOOL "D:\soporte_ebs\VICENTIN\AP\Error al buscar Comprobante\salidas\diag_dgi_code_39_paso2.txt"

PROMPT >>> 1. Segmentos del GDF de factura AR (contexto JL.AR.APXINWKB.INVOICES)
SELECT u.application_column_name col, u.end_user_column_name segmento, s.flex_value_set_name juego_valores, u.column_seq_num
  FROM fnd_descr_flex_column_usages u, fnd_flex_value_sets s
 WHERE u.flex_value_set_id = s.flex_value_set_id(+)
   AND u.application_id = 7003
   AND u.descriptive_flexfield_name = 'JG_AP_INVOICES'
   AND u.descriptive_flex_context_code = 'JL.AR.APXINWKB.INVOICES'
 ORDER BY u.column_seq_num;

PROMPT >>> 2. Comprobantes 3301-% del 01/11/2026 al 30/11/2026 (GA10 a GA19)
SELECT i.invoice_id, i.org_id, i.invoice_num, i.invoice_type_lookup_code tipo,
       SUBSTR(v.vendor_name,1,30) proveedor, TO_CHAR(i.invoice_date,'DD/MM/YYYY') fecha,
       i.source, TO_CHAR(i.creation_date,'DD/MM/YYYY HH24:MI') creado, fu.user_name creado_por,
       i.global_attribute_category ctx,
       i.global_attribute10 ga10, i.global_attribute11 ga11, i.global_attribute12 ga12,
       i.global_attribute13 ga13, i.global_attribute14 ga14, i.global_attribute15 ga15,
       i.global_attribute16 ga16, i.global_attribute17 ga17, i.global_attribute18 ga18,
       i.global_attribute19 ga19
  FROM ap_invoices_all i, ap_suppliers v, fnd_user fu
 WHERE i.vendor_id = v.vendor_id
   AND i.created_by = fu.user_id(+)
   AND i.invoice_num LIKE '3301-%'
   AND i.invoice_date BETWEEN DATE '2026-11-01' AND DATE '2026-11-30'
 ORDER BY i.invoice_date, i.invoice_num;

PROMPT >>> 3. Combinaciones usadas en 3301-% durante 2026 (GA10..GA13) y origen
SELECT i.org_id, i.source, i.global_attribute10 ga10, i.global_attribute11 ga11,
       i.global_attribute12 ga12, i.global_attribute13 ga13, COUNT(*) cant,
       TO_CHAR(MIN(i.invoice_date),'DD/MM/YYYY') desde, TO_CHAR(MAX(i.invoice_date),'DD/MM/YYYY') hasta
  FROM ap_invoices_all i
 WHERE i.invoice_num LIKE '3301-%'
   AND i.invoice_date >= DATE '2026-01-01'
 GROUP BY i.org_id, i.source, i.global_attribute10, i.global_attribute11, i.global_attribute12, i.global_attribute13
 ORDER BY 1,2,3,4,5,6;

PROMPT >>> 4. Columnas de JL_AR_AP_TRX_DGI_CODES
SELECT column_name, data_type, data_length, nullable
  FROM all_tab_columns
 WHERE table_name = 'JL_AR_AP_TRX_DGI_CODES'
 ORDER BY column_id;

PROMPT >>> 5. JL_AR_AP_TRX_DGI_CODES - filas con DGI 39 o categorias LPG Final (757/758/720/721)
SELECT *
  FROM jl_ar_ap_trx_dgi_codes
 WHERE dgi_code = '39'
    OR trx_category LIKE '757%'
    OR trx_category LIKE '758%'
    OR trx_category LIKE '720%'
    OR trx_category LIKE '721%'
 ORDER BY trx_category, trx_letter, dgi_code;

PROMPT >>> 6. Otras facturas (no 3301) con categoria 757% en 2026: que codigo DGI usan
SELECT i.global_attribute10 ga10, i.global_attribute11 ga11, i.global_attribute12 ga12,
       i.global_attribute13 ga13, i.source, COUNT(*) cant
  FROM ap_invoices_all i
 WHERE i.invoice_date >= DATE '2026-01-01'
   AND i.global_attribute_category = 'JL.AR.APXINWKB.INVOICES'
   AND (i.global_attribute10 LIKE '757%' OR i.global_attribute11 LIKE '757%' OR i.global_attribute12 LIKE '757%')
 GROUP BY i.global_attribute10, i.global_attribute11, i.global_attribute12, i.global_attribute13, i.source
 ORDER BY 1,2,3,4;

PROMPT >>> 7. Interface AP con GA13 = 39
SELECT source, NVL(status,'<null>') status, global_attribute10 ga10, global_attribute11 ga11,
       global_attribute12 ga12, COUNT(*) cant,
       TO_CHAR(MIN(creation_date),'DD/MM/YYYY') desde, TO_CHAR(MAX(creation_date),'DD/MM/YYYY') hasta
  FROM ap_invoices_interface
 WHERE global_attribute13 = '39'
 GROUP BY source, status, global_attribute10, global_attribute11, global_attribute12
 ORDER BY 1,2;

PROMPT ===== FIN =====
SPOOL OFF
