-- =====================================================================
-- diag_cotizacion_12487_catalogo_TPR.sql
-- Instancia TPR - org 896. Por que la cotizacion 12487 no aparece en el
-- Catalogo de Proveedores (aprobacion requerida, vigencias, org de envio).
-- Solo SELECTs. Ejecutar con F5 en TOAD conectado a la base de TPR.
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

SPOOL "D:\soporte_ebs\VICENTIN\PO\Error en periodo contable\salidas\diag_cotizacion_12487_catalogo_TPR.txt"

PROMPT >>> 1. Cabecera de la cotizacion
SELECT ph.segment1, ph.quote_type_lookup_code tipo_cotiz, ph.quotation_class_code clase,
       ph.status_lookup_code estado, ph.approval_required_flag requiere_aprob,
       TO_CHAR(ph.start_date,'DD/MM/YYYY') desde, TO_CHAR(ph.end_date,'DD/MM/YYYY') hasta,
       ph.vendor_id, ph.vendor_site_id, ph.currency_code, ph.org_id
  FROM po_headers_all ph
 WHERE ph.segment1 = '12487' AND ph.org_id = 896 AND ph.type_lookup_code = 'QUOTATION';

PROMPT >>> 2. Lineas y entregas (org de envio, vigencias por tramo)
SELECT pl.line_num, pl.item_id, pl.unit_price, pl.line_type_id,
       pll.shipment_num, pll.ship_to_organization_id, pll.ship_to_location_id,
       pll.price_override, pll.quantity,
       TO_CHAR(pll.start_date,'DD/MM/YYYY') desde, TO_CHAR(pll.end_date,'DD/MM/YYYY') hasta
  FROM po_headers_all ph, po_lines_all pl, po_line_locations_all pll
 WHERE ph.segment1 = '12487' AND ph.org_id = 896 AND ph.type_lookup_code = 'QUOTATION'
   AND pl.po_header_id = ph.po_header_id
   AND pll.po_line_id (+) = pl.po_line_id;

PROMPT >>> 3. Aprobaciones de la cotizacion (si requiere aprobacion y no tiene, no sale en el catalogo)
SELECT pqa.line_location_id, pqa.approval_type, pqa.approval_reason,
       TO_CHAR(pqa.start_date_active,'DD/MM/YYYY') desde, TO_CHAR(pqa.end_date_active,'DD/MM/YYYY') hasta
  FROM po_headers_all ph, po_line_locations_all pll, po_quotation_approvals_all pqa
 WHERE ph.segment1 = '12487' AND ph.org_id = 896 AND ph.type_lookup_code = 'QUOTATION'
   AND pll.po_header_id = ph.po_header_id
   AND pqa.line_location_id = pll.line_location_id;

PROMPT >>> 4. Org de envio de la OC de prueba 62760
SELECT ph.segment1, pll.ship_to_organization_id, pll.ship_to_location_id
  FROM po_headers_all ph, po_line_locations_all pll
 WHERE ph.segment1 = '62760' AND ph.org_id = 896
   AND pll.po_header_id = ph.po_header_id;

PROMPT ===== FIN =====
SPOOL OFF
