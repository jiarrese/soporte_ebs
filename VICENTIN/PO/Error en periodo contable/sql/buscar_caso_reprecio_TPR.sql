-- =====================================================================
-- buscar_caso_reprecio_TPR.sql
-- Instancia TPR (formulario de OC .111, sin los parches de Vicentin) - org 896
-- Buscar evidencia/caso para probar si al cambiar la Fecha de Necesidad
-- la OC vuelve a tomar el precio de la cotizacion/acuerdo origen.
--   1. Cotizaciones/acuerdos activos sin vencer (para armar la prueba)
--   2. Lineas de OC con documento origen y precio distinto al del origen
--   3. Historico: revisiones donde cambio la Fecha de Necesidad y que paso con el precio
-- Solo SELECTs. Ejecutar con F5 en TOAD conectado a la base de TPR.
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

SPOOL "D:\soporte_ebs\VICENTIN\PO\Error en periodo contable\salidas\buscar_caso_reprecio_TPR.txt"

PROMPT >>> 0. Base conectada
SELECT SYS_CONTEXT('USERENV','DB_NAME') db_name, TO_CHAR(SYSDATE,'DD/MM/YYYY HH24:MI') fecha FROM dual;

PROMPT >>> 1. Cotizaciones / acuerdos activos sin vencer en org 896 (candidatos para la prueba)
SELECT bh.type_lookup_code tipo, bh.segment1 doc, pv.vendor_name proveedor, bh.vendor_site_id,
       bl.line_num, msi.segment1 articulo, bl.item_id, bl.unit_price precio_doc,
       TO_CHAR(bh.end_date,'DD/MM/YYYY') cab_hasta, TO_CHAR(bl.expiration_date,'DD/MM/YYYY') lin_vence,
       TO_CHAR(bh.creation_date,'DD/MM/YYYY') creado,
       (SELECT COUNT(*) FROM po_lines_all pl
         WHERE pl.from_header_id = bh.po_header_id AND pl.from_line_id = bl.po_line_id) usos_oc
  FROM po_headers_all bh, po_lines_all bl, po_vendors pv, mtl_system_items_b msi,
       financials_system_params_all fsp
 WHERE bh.org_id = 896
   AND bh.type_lookup_code IN ('QUOTATION','BLANKET')
   AND NVL(bh.cancel_flag,'N') = 'N'
   AND NVL(bh.closed_code,'OPEN') NOT IN ('CLOSED','FINALLY CLOSED')
   AND (bh.type_lookup_code = 'BLANKET' AND NVL(bh.authorization_status,'X') = 'APPROVED'
        OR bh.type_lookup_code = 'QUOTATION' AND NVL(bh.status_lookup_code,'A') = 'A')
   AND NVL(bh.end_date, SYSDATE + 1) >= TRUNC(SYSDATE)
   AND bl.po_header_id = bh.po_header_id
   AND NVL(bl.cancel_flag,'N') = 'N'
   AND NVL(bl.expiration_date, SYSDATE + 1) >= TRUNC(SYSDATE)
   AND bl.item_id IS NOT NULL
   AND pv.vendor_id = bh.vendor_id
   AND fsp.org_id = bh.org_id
   AND msi.inventory_item_id = bl.item_id
   AND msi.organization_id = fsp.inventory_organization_id
 ORDER BY usos_oc DESC, bh.creation_date DESC;

PROMPT >>> 2. Lineas de OC estandar (ultimos 24 meses) con documento origen y precio DISTINTO al del origen
SELECT ph.segment1 oc, ph.authorization_status estado, pl.line_num, msi.segment1 articulo,
       pl.unit_price precio_oc, bl.unit_price precio_origen,
       bh.segment1 doc_origen, bh.type_lookup_code tipo_origen,
       TO_CHAR(pll.need_by_date,'DD/MM/YYYY') need_by, ph.revision_num rev,
       TO_CHAR(ph.creation_date,'DD/MM/YYYY') creada,
       TO_CHAR(pl.last_update_date,'DD/MM/YYYY HH24:MI') ult_modif_linea
  FROM po_headers_all ph, po_lines_all pl, po_line_locations_all pll,
       po_headers_all bh, po_lines_all bl, mtl_system_items_b msi,
       financials_system_params_all fsp
 WHERE ph.org_id = 896
   AND ph.type_lookup_code = 'STANDARD'
   AND ph.creation_date >= ADD_MONTHS(SYSDATE, -24)
   AND pl.po_header_id = ph.po_header_id
   AND pl.from_header_id IS NOT NULL
   AND bh.po_header_id = pl.from_header_id
   AND bl.po_line_id = pl.from_line_id
   AND pl.unit_price <> bl.unit_price
   AND pll.po_line_id = pl.po_line_id
   AND pll.shipment_num = 1
   AND fsp.org_id = ph.org_id
   AND msi.inventory_item_id (+) = pl.item_id
   AND msi.organization_id (+) = fsp.inventory_organization_id
 ORDER BY ph.creation_date DESC;

PROMPT >>> 3. Revisiones de OC con documento origen donde cambio la Fecha de Necesidad: precio antes y despues
SELECT ph.segment1 oc, pl.line_num, a1.revision_num rev_ant, a2.revision_num rev_nueva,
       TO_CHAR(a1.need_by_date,'DD/MM/YYYY') need_by_ant, TO_CHAR(a2.need_by_date,'DD/MM/YYYY') need_by_nueva,
       a1.price_override precio_ant, a2.price_override precio_nuevo,
       bl.unit_price precio_origen, bh.segment1 doc_origen,
       CASE WHEN a1.price_override <> a2.price_override AND a2.price_override = bl.unit_price
            THEN 'VOLVIO AL PRECIO DEL ORIGEN'
            WHEN a1.price_override <> a2.price_override THEN 'CAMBIO PRECIO'
            ELSE 'MISMO PRECIO' END resultado
  FROM po_headers_all ph, po_lines_all pl,
       po_line_locations_archive_all a1, po_line_locations_archive_all a2,
       po_headers_all bh, po_lines_all bl
 WHERE ph.org_id = 896
   AND ph.type_lookup_code = 'STANDARD'
   AND ph.creation_date >= ADD_MONTHS(SYSDATE, -36)
   AND pl.po_header_id = ph.po_header_id
   AND pl.from_header_id IS NOT NULL
   AND bh.po_header_id = pl.from_header_id
   AND bl.po_line_id = pl.from_line_id
   AND a1.po_line_id = pl.po_line_id
   AND a2.line_location_id = a1.line_location_id
   AND a2.revision_num = (SELECT MIN(a3.revision_num) FROM po_line_locations_archive_all a3
                           WHERE a3.line_location_id = a1.line_location_id
                             AND a3.revision_num > a1.revision_num)
   AND TRUNC(NVL(a1.need_by_date, SYSDATE)) <> TRUNC(NVL(a2.need_by_date, SYSDATE))
 ORDER BY ph.creation_date DESC, pl.line_num, a1.revision_num;

PROMPT ===== FIN =====
SPOOL OFF
