-- =====================================================================
-- diag_precio_oc_229930_229952.sql
-- Vicentin PAAA1I - org 83
-- Gaston: al cambiar la Fecha de Necesidad la OC repone otro precio.
-- 229930 (cancelada, tenia el problema) / 229952 (reemplazo, precio a mano)
-- Objetivo: ver de donde sale el precio (documento origen, tramos,
-- cotizaciones/acuerdos del proveedor, Precios Avanzados).
-- Solo SELECTs. Ejecutar con F5 en TOAD (conectado a PAAA1I).
-- =====================================================================
SET ECHO OFF
SET FEEDBACK OFF
SET VERIFY OFF
SET DEFINE OFF
SET TIMING OFF
SET SQLBLANKLINES ON
SET TRIMSPOOL ON
SET LINESIZE 500
SET PAGESIZE 50000
WHENEVER SQLERROR CONTINUE

SPOOL "D:\soporte_ebs\VICENTIN\PO\Error en periodo contable\salidas\diag_precio_oc_229930_229952.txt"

PROMPT >>> 0. Base conectada
SELECT SYS_CONTEXT('USERENV','DB_NAME') db_name, TO_CHAR(SYSDATE,'DD/MM/YYYY HH24:MI') fecha FROM dual;

PROMPT >>> 1. Cabeceras
SELECT ph.po_header_id, ph.segment1, ph.type_lookup_code, ph.authorization_status,
       ph.cancel_flag, ph.revision_num, ph.vendor_id, pv.vendor_name, ph.vendor_site_id,
       ph.currency_code, ph.rate_type, ph.rate,
       TO_CHAR(ph.creation_date,'DD/MM/YYYY HH24:MI') creada,
       ph.created_by, ph.interface_source_code
  FROM po_headers_all ph, po_vendors pv
 WHERE ph.segment1 IN ('229930','229952')
   AND ph.org_id = 83
   AND pv.vendor_id = ph.vendor_id
 ORDER BY ph.segment1;

PROMPT >>> 2. Lineas: precio y documento origen
SELECT ph.segment1, pl.line_num, pl.po_line_id, msi.segment1 articulo, pl.item_id,
       pl.unit_price, pl.base_unit_price, pl.list_price_per_unit, pl.market_price,
       pl.quantity, pl.unit_meas_lookup_code uom,
       pl.from_header_id, fh.segment1 doc_origen, fh.type_lookup_code tipo_origen,
       pl.from_line_id, pl.contract_id, ch.segment1 contrato,
       pl.price_break_lookup_code, pl.allow_price_override_flag, pl.not_to_exceed_price,
       pl.cancel_flag,
       TO_CHAR(pl.creation_date,'DD/MM/YYYY HH24:MI') creada,
       TO_CHAR(pl.last_update_date,'DD/MM/YYYY HH24:MI') ult_modif
  FROM po_headers_all ph, po_lines_all pl, mtl_system_items_b msi,
       po_headers_all fh, po_headers_all ch
 WHERE ph.segment1 IN ('229930','229952')
   AND ph.org_id = 83
   AND pl.po_header_id = ph.po_header_id
   AND msi.inventory_item_id (+) = pl.item_id
   AND msi.organization_id (+) = 103
   AND fh.po_header_id (+) = pl.from_header_id
   AND ch.po_header_id (+) = pl.contract_id
 ORDER BY ph.segment1, pl.line_num;

PROMPT >>> 3. Entregas: fechas y precio por entrega
SELECT ph.segment1, pl.line_num, pll.shipment_num,
       TO_CHAR(pll.need_by_date ,'DD/MM/YYYY') need_by,
       TO_CHAR(pll.promised_date,'DD/MM/YYYY') promised,
       pll.price_override, pll.quantity, pll.ship_to_organization_id,
       pll.cancel_flag,
       TO_CHAR(pll.last_update_date,'DD/MM/YYYY HH24:MI') ult_modif
  FROM po_headers_all ph, po_lines_all pl, po_line_locations_all pll
 WHERE ph.segment1 IN ('229930','229952')
   AND ph.org_id = 83
   AND pl.po_header_id = ph.po_header_id
   AND pll.po_line_id = pl.po_line_id
 ORDER BY ph.segment1, pl.line_num, pll.shipment_num;

PROMPT >>> 4. Requisicion de origen de cada linea (precio de la SC)
SELECT ph.segment1, pl.line_num, prh.segment1 sc, prl.line_num sc_linea,
       prl.unit_price sc_precio, prl.currency_unit_price, prl.currency_code,
       TO_CHAR(prl.need_by_date,'DD/MM/YYYY') sc_need_by,
       prl.document_type_code, prl.blanket_po_header_id, prl.blanket_po_line_num,
       prl.suggested_vendor_name
  FROM po_headers_all ph, po_lines_all pl, po_distributions_all pd,
       po_req_distributions_all prd, po_requisition_lines_all prl, po_requisition_headers_all prh
 WHERE ph.segment1 IN ('229930','229952')
   AND ph.org_id = 83
   AND pl.po_header_id = ph.po_header_id
   AND pd.po_line_id = pl.po_line_id
   AND prd.distribution_id = pd.req_distribution_id
   AND prl.requisition_line_id = prd.requisition_line_id
   AND prh.requisition_header_id = prl.requisition_header_id
 ORDER BY ph.segment1, pl.line_num;

PROMPT >>> 5. Historico de precios archivados (si las OC tuvieron revisiones aprobadas)
SELECT ph.segment1, pla.line_num, pla.revision_num, pla.unit_price,
       pla.from_header_id, pla.contract_id,
       TO_CHAR(pla.last_update_date,'DD/MM/YYYY HH24:MI') fecha
  FROM po_headers_all ph, po_lines_archive_all pla
 WHERE ph.segment1 IN ('229930','229952')
   AND ph.org_id = 83
   AND pla.po_header_id = ph.po_header_id
 ORDER BY ph.segment1, pla.line_num, pla.revision_num;

PROMPT >>> 6. Acuerdos / cotizaciones / contratos vigentes del mismo proveedor y articulos
SELECT bh.segment1 doc, bh.type_lookup_code tipo, bh.authorization_status, bh.status_lookup_code,
       NVL(bh.global_agreement_flag,'N') global, bl.line_num, bl.item_id, bl.unit_price,
       TO_CHAR(bh.start_date,'DD/MM/YYYY') hdr_desde, TO_CHAR(bh.end_date,'DD/MM/YYYY') hdr_hasta,
       TO_CHAR(bl.expiration_date,'DD/MM/YYYY') lin_vence,
       bh.vendor_site_id, bh.org_id
  FROM po_headers_all bh, po_lines_all bl
 WHERE bh.type_lookup_code IN ('BLANKET','QUOTATION','CONTRACT')
   AND bl.po_header_id (+) = bh.po_header_id
   AND bh.vendor_id IN (SELECT ph.vendor_id FROM po_headers_all ph
                         WHERE ph.segment1 IN ('229930','229952') AND ph.org_id = 83)
   AND (bh.type_lookup_code = 'CONTRACT'
        OR bl.item_id IN (SELECT pl.item_id FROM po_headers_all ph, po_lines_all pl
                           WHERE ph.segment1 IN ('229930','229952') AND ph.org_id = 83
                             AND pl.po_header_id = ph.po_header_id))
   AND NVL(bh.cancel_flag,'N') = 'N'
 ORDER BY bh.type_lookup_code, bh.segment1, bl.line_num;

PROMPT >>> 7. Tramos de precio (price breaks) de esos acuerdos/cotizaciones con vigencias
SELECT bh.segment1 doc, bh.type_lookup_code tipo, bl.line_num, bll.shipment_num tramo,
       bll.shipment_type, bll.quantity cant_desde, bll.price_override precio_tramo,
       bll.price_discount, bll.ship_to_organization_id,
       TO_CHAR(bll.start_date,'DD/MM/YYYY') desde, TO_CHAR(bll.end_date,'DD/MM/YYYY') hasta
  FROM po_headers_all bh, po_lines_all bl, po_line_locations_all bll
 WHERE bh.type_lookup_code IN ('BLANKET','QUOTATION')
   AND bl.po_header_id = bh.po_header_id
   AND bll.po_line_id = bl.po_line_id
   AND bll.shipment_type IN ('PRICE BREAK','QUOTATION')
   AND bh.vendor_id IN (SELECT ph.vendor_id FROM po_headers_all ph
                         WHERE ph.segment1 IN ('229930','229952') AND ph.org_id = 83)
   AND bl.item_id IN (SELECT pl.item_id FROM po_headers_all ph, po_lines_all pl
                       WHERE ph.segment1 IN ('229930','229952') AND ph.org_id = 83
                         AND pl.po_header_id = ph.po_header_id)
 ORDER BY bh.segment1, bl.line_num, bll.shipment_num;

PROMPT >>> 8. Lista de proveedores aprobados (ASL) y sourcing de los articulos
SELECT pasl.item_id, pasl.vendor_id, pasl.vendor_site_id, pasl.using_organization_id,
       pasl.disable_flag, pad.purchasing_unit_of_measure,
       pasd.sequence_num, pasd.document_header_id, dh.segment1 doc_asl, dh.type_lookup_code tipo
  FROM po_approved_supplier_list pasl, po_asl_attributes pad, po_asl_documents pasd, po_headers_all dh
 WHERE pasl.item_id IN (SELECT pl.item_id FROM po_headers_all ph, po_lines_all pl
                         WHERE ph.segment1 IN ('229930','229952') AND ph.org_id = 83
                           AND pl.po_header_id = ph.po_header_id)
   AND pad.asl_id (+) = pasl.asl_id
   AND pasd.asl_id (+) = pasl.asl_id
   AND dh.po_header_id (+) = pasd.document_header_id
 ORDER BY pasl.item_id, pasd.sequence_num;

PROMPT >>> 9. Ajustes de Precios Avanzados guardados en las lineas
SELECT ph.segment1, pl.line_num, ppa.list_header_id, qh.name lista_modificador,
       ppa.list_line_type_code, ppa.operand, ppa.arithmetic_operator,
       ppa.adjusted_amount, ppa.applied_flag, ppa.updated_flag
  FROM po_headers_all ph, po_lines_all pl, po_price_adjustments ppa, qp_list_headers_all qh
 WHERE ph.segment1 IN ('229930','229952')
   AND ph.org_id = 83
   AND pl.po_header_id = ph.po_header_id
   AND ppa.po_line_id = pl.po_line_id
   AND qh.list_header_id (+) = ppa.list_header_id
 ORDER BY ph.segment1, pl.line_num;

PROMPT >>> 10. Moneda: cotizaciones del tipo de cambio de la OC (precio en ARS desde USD?)
SELECT gdr.from_currency, gdr.to_currency, gdr.conversion_type,
       TO_CHAR(gdr.conversion_date,'DD/MM/YYYY') fecha, gdr.conversion_rate
  FROM gl_daily_rates gdr
 WHERE gdr.to_currency = 'ARS'
   AND gdr.from_currency = 'USD'
   AND gdr.conversion_date BETWEEN TRUNC(SYSDATE) - 10 AND TRUNC(SYSDATE) + 45
   AND gdr.conversion_type IN (SELECT DISTINCT NVL(ph.rate_type,'Corporate') FROM po_headers_all ph
                                WHERE ph.segment1 IN ('229930','229952') AND ph.org_id = 83)
 ORDER BY gdr.conversion_date;

PROMPT ===== FIN =====
SPOOL OFF
