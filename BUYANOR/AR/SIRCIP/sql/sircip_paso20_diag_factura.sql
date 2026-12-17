/* =====================================================================
   SIRCIP - BUYANOR (org 824) - PASO 20: Factura de prueba sin impuestos calculados
   Transaccion 405 (origen FC A-0033 MAN DTC) vs factura modelo A-0033-00058790. Solo SELECT.
   Salida: D:\soporte_ebs\BUYANOR\AR\SIRCIP\salidas\sircip_paso20_diag_factura.txt
   ===================================================================== */
SET ECHO OFF
SET FEEDBACK OFF
SET VERIFY OFF
SET DEFINE OFF
SET TIMING OFF
SET SQLBLANKLINES ON
SET TRIMSPOOL ON
SET LINESIZE 32767
SET PAGESIZE 50000
WHENEVER SQLERROR CONTINUE
SPOOL D:\soporte_ebs\BUYANOR\AR\SIRCIP\salidas\sircip_paso20_diag_factura.txt

PROMPT >>> 1. Cabecera: prueba (405) vs modelo
SELECT t.customer_trx_id, t.trx_number, t.trx_date, tt.name tipo, tt.tax_calculation_flag calc_imp, bs.name origen,
       t.ship_to_site_use_id, t.bill_to_site_use_id, t.global_attribute_category, t.global_attribute1, t.global_attribute2,
       t.global_attribute3, t.global_attribute4, t.complete_flag
  FROM ra_customer_trx_all t, ra_cust_trx_types_all tt, ra_batch_sources_all bs
 WHERE t.org_id = 824 AND (t.trx_number IN ('405', 'A-0033-00058790') OR t.customer_trx_id =
       (SELECT MAX(customer_trx_id) FROM ra_customer_trx_all WHERE org_id = 824 AND trx_number = '405'))
   AND tt.cust_trx_type_id = t.cust_trx_type_id AND tt.org_id = t.org_id
   AND bs.batch_source_id = t.batch_source_id AND bs.org_id = t.org_id;

PROMPT >>> 2. Lineas LINE: prueba vs modelo (clasificacion, DFF global, deposito)
SELECT t.trx_number, l.line_number, l.inventory_item_id, l.warehouse_id, l.tax_classification_code, l.vat_tax_id,
       l.global_attribute_category, l.global_attribute1, l.global_attribute2, l.global_attribute3, l.global_attribute4,
       l.global_attribute5, l.global_attribute6, l.interface_line_context, l.ship_to_site_use_id, l.extended_amount
  FROM ra_customer_trx_all t, ra_customer_trx_lines_all l
 WHERE t.org_id = 824 AND t.trx_number IN ('405', 'A-0033-00058790')
   AND l.customer_trx_id = t.customer_trx_id AND l.line_type = 'LINE' AND l.line_number <= 2
 ORDER BY 1, 2;

PROMPT >>> 3. Lineas de impuesto generadas (AR y ZX)
SELECT t.trx_number, v.tax_code, tx.extended_amount, tx.taxable_amount
  FROM ra_customer_trx_all t, ra_customer_trx_lines_all tx, ar_vat_tax_all_b v
 WHERE t.org_id = 824 AND t.trx_number IN ('405', 'A-0033-00058790')
   AND tx.customer_trx_id = t.customer_trx_id AND tx.line_type = 'TAX' AND v.vat_tax_id (+) = tx.vat_tax_id
 ORDER BY 1, 2;
SELECT t.trx_number, z.tax, z.tax_rate_code, z.tax_rate, z.tax_amt, z.taxable_amt
  FROM ra_customer_trx_all t, zx_lines z
 WHERE t.org_id = 824 AND t.trx_number IN ('405', 'A-0033-00058790')
   AND z.application_id = 222 AND z.entity_code = 'TRANSACTIONS' AND z.trx_id = t.customer_trx_id
 ORDER BY 1, 2;

PROMPT >>> 4. Origen manual: configuracion de impuestos
SELECT bs.name, bs.batch_source_type, bs.global_attribute_category, bs.global_attribute1, bs.global_attribute2,
       bs.global_attribute3, bs.global_attribute4, bs.global_attribute5
  FROM ra_batch_sources_all bs
 WHERE bs.org_id = 824 AND bs.name IN ('FC A-0033 MAN DTC', 'FC A-0033 IMP DTC');

PROMPT ===== FIN =====
SPOOL OFF
