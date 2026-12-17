/* SIRCIP - PASO 12b: Linea real de la factura modelo A-0056-00137269 (articulo / memo / impuestos). Solo SELECT. */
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
SPOOL D:\soporte_ebs\VICENTIN\AR\SIRCIP\salidas\sircip_paso12b_factura_modelo.txt

PROMPT >>> 1. Lineas LINE de la factura modelo
SELECT l.line_number, l.inventory_item_id, l.warehouse_id, l.memo_line_id, l.description, l.quantity_invoiced,
       l.unit_selling_price, l.extended_amount, l.uom_code, l.tax_classification_code, l.vat_tax_id,
       l.global_attribute_category, l.global_attribute2, l.global_attribute3, l.interface_line_context
  FROM ra_customer_trx_all t, ra_customer_trx_lines_all l
 WHERE t.org_id = 83 AND t.trx_number = 'A-0056-00137269'
   AND l.customer_trx_id = t.customer_trx_id AND l.line_type = 'LINE'
 ORDER BY l.line_number;

PROMPT >>> 2. Articulo (cualquier organizacion) / memo de esas lineas
SELECT DISTINCT msi.inventory_item_id, msi.segment1 articulo, msi.description
  FROM ra_customer_trx_all t, ra_customer_trx_lines_all l, mtl_system_items_b msi
 WHERE t.org_id = 83 AND t.trx_number = 'A-0056-00137269'
   AND l.customer_trx_id = t.customer_trx_id AND l.line_type = 'LINE'
   AND msi.inventory_item_id = l.inventory_item_id AND ROWNUM <= 5;
SELECT ml.memo_line_id, ml.name, ml.description, ml.language
  FROM ra_customer_trx_all t, ra_customer_trx_lines_all l, ar_memo_lines_all_tl ml
 WHERE t.org_id = 83 AND t.trx_number = 'A-0056-00137269'
   AND l.customer_trx_id = t.customer_trx_id AND l.line_type = 'LINE'
   AND ml.memo_line_id = l.memo_line_id;

PROMPT >>> 3. Lineas de impuesto de la factura modelo
SELECT v.tax_code, tx.extended_amount, tx.taxable_amount
  FROM ra_customer_trx_all t, ra_customer_trx_lines_all tx, ar_vat_tax_all_b v
 WHERE t.org_id = 83 AND t.trx_number = 'A-0056-00137269'
   AND tx.customer_trx_id = t.customer_trx_id AND tx.line_type = 'TAX'
   AND v.vat_tax_id = tx.vat_tax_id
 ORDER BY 1;

PROMPT ===== FIN =====
SPOOL OFF
