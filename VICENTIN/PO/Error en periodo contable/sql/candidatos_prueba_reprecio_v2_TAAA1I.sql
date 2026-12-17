-- =====================================================================
-- candidatos_prueba_reprecio_v2_TAAA1I.sql
-- Instancia TEST Vicentin (TAAA1I) - org 83 - v2: solo cotizaciones visibles en el Catalogo
-- Cotizaciones activas cuyo proveedor y sucursal estan habilitados para
-- compras en la org 83 (se pueden elegir en la OC). Para la prueba de
-- cambio de Fecha de Necesidad.
-- Solo SELECTs. Ejecutar con F5 en TOAD conectado a TAAA1I.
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

SPOOL "D:\soporte_ebs\VICENTIN\PO\Error en periodo contable\salidas\candidatos_prueba_reprecio_v2_TAAA1I.txt"

PROMPT >>> 0. Base conectada
SELECT SYS_CONTEXT('USERENV','DB_NAME') db_name, TO_CHAR(SYSDATE,'DD/MM/YYYY HH24:MI') fecha FROM dual;

PROMPT >>> 1. Cotizaciones de org 83 visibles en el Catalogo (aprobadas o sin aprobacion requerida, tramo vigente) - las 40 mas nuevas
SELECT * FROM (
SELECT bh.segment1 cotizacion, TO_CHAR(bh.creation_date,'DD/MM/YYYY') creada,
       pv.segment1 nro_prov, pv.vendor_name proveedor, pvs.vendor_site_code sucursal,
       bl.line_num, msi.segment1 articulo, bl.unit_price precio,
       bll.ship_to_organization_id org_envio,
       TO_CHAR(bh.end_date,'DD/MM/YYYY') cab_hasta, TO_CHAR(bl.expiration_date,'DD/MM/YYYY') lin_vence,
       NVL(bh.approval_required_flag,'N') req_aprob, bh.quotation_class_code clase
  FROM po_headers_all bh, po_lines_all bl, po_line_locations_all bll,
       po_vendors pv, po_vendor_sites_all pvs, mtl_system_items_b msi,
       financials_system_params_all fsp
 WHERE bh.org_id = 83
   AND bh.type_lookup_code = 'QUOTATION'
   AND NVL(bh.status_lookup_code,'A') = 'A'
   AND NVL(bh.cancel_flag,'N') = 'N'
   AND NVL(bh.end_date, SYSDATE + 1) >= TRUNC(SYSDATE)
   AND bl.po_header_id = bh.po_header_id
   AND NVL(bl.cancel_flag,'N') = 'N'
   AND NVL(bl.expiration_date, SYSDATE + 1) >= TRUNC(SYSDATE)
   AND bl.item_id IS NOT NULL
   AND bl.unit_price > 0
   AND bll.po_line_id (+) = bl.po_line_id
   AND bll.shipment_num (+) = 1
   AND pv.vendor_id = bh.vendor_id
   AND NVL(pv.enabled_flag,'Y') = 'Y'
   AND NVL(pv.end_date_active, SYSDATE + 1) > SYSDATE
   AND NVL(pv.hold_flag,'N') = 'N'
   AND pvs.vendor_site_id = bh.vendor_site_id
   AND pvs.org_id = 83
   AND NVL(pvs.purchasing_site_flag,'N') = 'Y'
   AND NVL(pvs.inactive_date, SYSDATE + 1) > SYSDATE
   AND fsp.org_id = bh.org_id
   AND msi.inventory_item_id = bl.item_id
   AND msi.organization_id = fsp.inventory_organization_id
   AND msi.purchasing_enabled_flag = 'Y'
   AND msi.enabled_flag = 'Y'
   AND bll.line_location_id IS NOT NULL
   AND (NVL(bh.approval_required_flag,'N') = 'N'
        OR EXISTS (SELECT 1 FROM po_quotation_approvals_all pqa
                    WHERE pqa.line_location_id = bll.line_location_id
                      AND TRUNC(SYSDATE) BETWEEN NVL(pqa.start_date_active, TRUNC(SYSDATE))
                                             AND NVL(pqa.end_date_active, TRUNC(SYSDATE))))
   AND NVL(bll.end_date, SYSDATE + 1) >= TRUNC(SYSDATE)
   AND NVL(bll.start_date, SYSDATE - 1) <= SYSDATE
 ORDER BY bh.creation_date DESC, bl.line_num)
 WHERE ROWNUM <= 40;

PROMPT ===== FIN =====
SPOOL OFF
