-- =====================================================================
-- casos_elegibles_antes_parche_PAAA1I.sql
-- Vicentin PAAA1I - org 83
-- Lineas de OC por AutoCreate con Fecha de Necesidad cambiada respecto de la SC
-- y con cotizacion ELEGIBLE (sin aprobacion requerida o aprobada) del mismo
-- proveedor/articulo, creada antes que la linea. Por mes desde 01/2026:
-- cuantas se vincularon y cuantas no. Si antes del 05/12 hay casos elegibles
-- que NO se vincularon -> el comportamiento cambio con el parche.
-- Nota: la elegibilidad se evalua con el estado ACTUAL de la cotizacion.
-- Solo SELECTs. Ejecutar con F5 en TOAD conectado a PAAA1I.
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

SPOOL "D:\soporte_ebs\VICENTIN\PO\Error en periodo contable\salidas\casos_elegibles_antes_parche_PAAA1I.txt"

PROMPT >>> 1. Por mes: lineas AutoCreate con Need-by cambiada y cotizacion elegible -> vinculadas / no vinculadas
WITH base AS (
  SELECT DISTINCT ph.segment1 oc, pl.line_num, pl.po_line_id, pl.creation_date, pl.from_header_id,
         ph.vendor_id, ph.vendor_site_id, pl.item_id, pl.unit_price, pl.created_by,
         TRUNC(pll.need_by_date) nb_oc, TRUNC(prl.need_by_date) nb_sc
    FROM po_headers_all ph, po_lines_all pl, po_line_locations_all pll, po_distributions_all pd,
         po_req_distributions_all prd, po_requisition_lines_all prl
   WHERE ph.org_id = 83
     AND ph.type_lookup_code = 'STANDARD'
     AND ph.document_creation_method = 'AUTOCREATE'
     AND pl.po_header_id = ph.po_header_id
     AND pl.creation_date >= TO_DATE('01/01/2026','DD/MM/YYYY')
     AND pl.item_id IS NOT NULL
     AND pll.po_line_id = pl.po_line_id
     AND pd.line_location_id = pll.line_location_id
     AND prd.distribution_id = pd.req_distribution_id
     AND prl.requisition_line_id = prd.requisition_line_id
     AND TRUNC(pll.need_by_date) <> TRUNC(prl.need_by_date)),
eleg AS (
  SELECT b.*,
         (SELECT MAX(qh.segment1) KEEP (DENSE_RANK LAST ORDER BY qh.creation_date)
            FROM po_headers_all qh, po_lines_all ql, po_line_locations_all qll
           WHERE qh.org_id = 83 AND qh.type_lookup_code = 'QUOTATION'
             AND NVL(qh.status_lookup_code,'A') = 'A' AND NVL(qh.cancel_flag,'N') = 'N'
             AND qh.vendor_id = b.vendor_id
             AND ql.po_header_id = qh.po_header_id AND ql.item_id = b.item_id
             AND qll.po_line_id (+) = ql.po_line_id
             AND qh.creation_date <= b.creation_date
             AND (NVL(qh.approval_required_flag,'N') = 'N'
                  OR EXISTS (SELECT 1 FROM po_quotation_approvals_all pqa
                              WHERE pqa.line_location_id = qll.line_location_id))) cotiz_elegible
    FROM base b)
SELECT TO_CHAR(TRUNC(creation_date,'MM'),'MM/YYYY') mes,
       COUNT(*) need_by_cambiada,
       SUM(CASE WHEN cotiz_elegible IS NOT NULL THEN 1 ELSE 0 END) con_cotiz_elegible,
       SUM(CASE WHEN cotiz_elegible IS NOT NULL AND from_header_id IS NOT NULL THEN 1 ELSE 0 END) vinculadas,
       SUM(CASE WHEN cotiz_elegible IS NOT NULL AND from_header_id IS NULL THEN 1 ELSE 0 END) no_vinculadas
  FROM eleg
 GROUP BY TRUNC(creation_date,'MM')
 ORDER BY TRUNC(creation_date,'MM');

PROMPT >>> 2. Detalle: todos los casos con cotizacion elegible (antes y despues del parche)
WITH base AS (
  SELECT DISTINCT ph.segment1 oc, pl.line_num, pl.po_line_id, pl.creation_date, pl.from_header_id,
         ph.vendor_id, pl.item_id, pl.unit_price, pl.created_by,
         TRUNC(pll.need_by_date) nb_oc, TRUNC(prl.need_by_date) nb_sc
    FROM po_headers_all ph, po_lines_all pl, po_line_locations_all pll, po_distributions_all pd,
         po_req_distributions_all prd, po_requisition_lines_all prl
   WHERE ph.org_id = 83
     AND ph.type_lookup_code = 'STANDARD'
     AND ph.document_creation_method = 'AUTOCREATE'
     AND pl.po_header_id = ph.po_header_id
     AND pl.creation_date >= TO_DATE('01/01/2026','DD/MM/YYYY')
     AND pl.item_id IS NOT NULL
     AND pll.po_line_id = pl.po_line_id
     AND pd.line_location_id = pll.line_location_id
     AND prd.distribution_id = pd.req_distribution_id
     AND prl.requisition_line_id = prd.requisition_line_id
     AND TRUNC(pll.need_by_date) <> TRUNC(prl.need_by_date))
SELECT b.oc, b.line_num, msi.segment1 articulo,
       CASE WHEN b.from_header_id IS NULL THEN 'NO' ELSE 'SI' END vinculada,
       (SELECT h.segment1 FROM po_headers_all h WHERE h.po_header_id = b.from_header_id) doc_vinculado,
       qh.segment1 cotiz_elegible, ql.unit_price precio_cotiz, b.unit_price precio_oc,
       TO_CHAR(b.nb_sc,'DD/MM/YYYY') nb_sc, TO_CHAR(b.nb_oc,'DD/MM/YYYY') nb_oc,
       TO_CHAR(b.creation_date,'DD/MM/YYYY HH24:MI') creada, u.user_name
  FROM base b, po_headers_all qh, po_lines_all ql, mtl_system_items_b msi, fnd_user u
 WHERE qh.org_id = 83 AND qh.type_lookup_code = 'QUOTATION'
   AND NVL(qh.status_lookup_code,'A') = 'A' AND NVL(qh.cancel_flag,'N') = 'N'
   AND qh.vendor_id = b.vendor_id
   AND ql.po_header_id = qh.po_header_id AND ql.item_id = b.item_id
   AND qh.creation_date <= b.creation_date
   AND (NVL(qh.approval_required_flag,'N') = 'N'
        OR EXISTS (SELECT 1 FROM po_line_locations_all qll, po_quotation_approvals_all pqa
                    WHERE qll.po_line_id = ql.po_line_id
                      AND pqa.line_location_id = qll.line_location_id))
   AND msi.inventory_item_id = b.item_id AND msi.organization_id = 103
   AND u.user_id (+) = b.created_by
 ORDER BY b.creation_date, b.oc, b.line_num;

PROMPT ===== FIN =====
SPOOL OFF
