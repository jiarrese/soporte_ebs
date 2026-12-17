/* =====================================================================
   SIRCIP - BUYANOR (org 824) - PASO 12: Que facturar en la prueba
   Lineas reales con percepcion IIBB SF > 0 en los ultimos 90 dias:
   articulo / memo line, tipo de transaccion, origen, clasificacion fiscal.
   Solo SELECT. Salida: D:\soporte_ebs\BUYANOR\AR\SIRCIP\salidas\sircip_paso12_que_facturar.txt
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
SPOOL D:\soporte_ebs\BUYANOR\AR\SIRCIP\salidas\sircip_paso12_que_facturar.txt

PROMPT >>> 1. Combinaciones usadas en lineas con percepcion IIBB SF (tasa > 0), ultimos 90 dias
SELECT tt.name tipo_trx, bs.name origen, NVL(msi.segment1, ml.name) articulo_o_memo,
       SUBSTR(NVL(msi.description, ln.description), 1, 60) descripcion,
       ln.tax_classification_code clasif_fiscal, ln.global_attribute2 clase_trx_lte,
       COUNT(DISTINCT t.customer_trx_id) facturas, MAX(t.trx_number) ultima_factura, MAX(t.trx_date) ultima_fecha
  FROM ra_customer_trx_all t, ra_cust_trx_types_all tt, ra_batch_sources_all bs,
       ra_customer_trx_lines_all ln, ra_customer_trx_lines_all tx, ar_vat_tax_all_b v,
       mtl_system_items_b msi, ar_memo_lines_all_vl ml
 WHERE t.org_id = 824 AND t.trx_date >= TRUNC(SYSDATE) - 90 AND t.complete_flag = 'Y'
   AND tt.cust_trx_type_id = t.cust_trx_type_id AND tt.org_id = t.org_id AND tt.type = 'INV'
   AND bs.batch_source_id = t.batch_source_id AND bs.org_id = t.org_id
   AND ln.customer_trx_id = t.customer_trx_id AND ln.line_type = 'LINE'
   AND tx.link_to_cust_trx_line_id = ln.customer_trx_line_id AND tx.line_type = 'TAX'
   AND v.vat_tax_id = tx.vat_tax_id AND v.tax_code LIKE 'IIBB SF%' AND v.tax_rate > 0
   AND msi.inventory_item_id (+) = ln.inventory_item_id AND msi.organization_id (+) = ln.warehouse_id
   AND ml.memo_line_id (+) = ln.memo_line_id AND ml.org_id (+) = ln.org_id
 GROUP BY tt.name, bs.name, NVL(msi.segment1, ml.name), SUBSTR(NVL(msi.description, ln.description), 1, 60),
          ln.tax_classification_code, ln.global_attribute2
 ORDER BY facturas DESC;

PROMPT >>> 2. Ultimas 10 facturas con percepcion IIBB SF > 0 (para copiar en la prueba)
SELECT * FROM (
SELECT t.trx_number, t.trx_date, tt.name tipo_trx, bs.name origen, hp.party_name cliente, v.tax_code,
       tx.extended_amount percepcion, t.customer_trx_id
  FROM ra_customer_trx_all t, ra_cust_trx_types_all tt, ra_batch_sources_all bs,
       ra_customer_trx_lines_all tx, ar_vat_tax_all_b v, hz_cust_accounts_all hca, hz_parties hp
 WHERE t.org_id = 824 AND t.trx_date >= TRUNC(SYSDATE) - 90 AND t.complete_flag = 'Y'
   AND tt.cust_trx_type_id = t.cust_trx_type_id AND tt.org_id = t.org_id AND tt.type = 'INV'
   AND bs.batch_source_id = t.batch_source_id AND bs.org_id = t.org_id
   AND tx.customer_trx_id = t.customer_trx_id AND tx.line_type = 'TAX'
   AND v.vat_tax_id = tx.vat_tax_id AND v.tax_code LIKE 'IIBB SF%' AND v.tax_rate > 0
   AND hca.cust_account_id = t.bill_to_customer_id AND hp.party_id = hca.party_id
 ORDER BY t.trx_date DESC, t.customer_trx_id DESC)
 WHERE ROWNUM <= 10;

PROMPT ===== FIN =====
SPOOL OFF
