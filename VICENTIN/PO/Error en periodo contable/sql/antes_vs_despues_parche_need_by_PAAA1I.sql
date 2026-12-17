-- =====================================================================
-- antes_vs_despues_parche_need_by_PAAA1I.sql
-- Vicentin PAAA1I - org 83
-- Lineas de OC por AutoCreate donde el comprador cambio la Fecha de Necesidad
-- respecto de la solicitud, y que ademas tienen cotizacion vigente del mismo
-- proveedor/articulo (o sea: caso "sourceable"). Por semana: cuantas quedaron
-- vinculadas a la cotizacion. Si antes del 05/12 hay muchas y 0 vinculadas,
-- y despues se vinculan -> cambio de comportamiento con el parche.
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

SPOOL "D:\soporte_ebs\VICENTIN\PO\Error en periodo contable\salidas\antes_vs_despues_parche_need_by_PAAA1I.txt"

PROMPT >>> 1. Por semana (desde 01/08/2026): lineas AutoCreate con Fecha de Necesidad cambiada vs la SC
PROMPT     y con cotizacion activa del mismo proveedor/articulo -> cuantas quedaron vinculadas
WITH base AS (
  SELECT DISTINCT pl.po_line_id, pl.creation_date, pl.from_header_id, ph.vendor_id, pl.item_id,
         TRUNC(pll.need_by_date) nb_oc, TRUNC(prl.need_by_date) nb_sc
    FROM po_headers_all ph, po_lines_all pl, po_line_locations_all pll, po_distributions_all pd,
         po_req_distributions_all prd, po_requisition_lines_all prl
   WHERE ph.org_id = 83
     AND ph.type_lookup_code = 'STANDARD'
     AND ph.document_creation_method = 'AUTOCREATE'
     AND pl.po_header_id = ph.po_header_id
     AND pl.creation_date >= TO_DATE('01/08/2026','DD/MM/YYYY')
     AND pl.item_id IS NOT NULL
     AND pll.po_line_id = pl.po_line_id
     AND pd.line_location_id = pll.line_location_id
     AND prd.distribution_id = pd.req_distribution_id
     AND prl.requisition_line_id = prd.requisition_line_id),
marcada AS (
  SELECT b.*,
         CASE WHEN b.nb_oc <> b.nb_sc THEN 1 ELSE 0 END nb_cambiada,
         CASE WHEN EXISTS (SELECT 1 FROM po_headers_all qh, po_lines_all ql
                            WHERE qh.org_id = 83
                              AND qh.type_lookup_code = 'QUOTATION'
                              AND NVL(qh.status_lookup_code,'A') = 'A'
                              AND NVL(qh.cancel_flag,'N') = 'N'
                              AND qh.vendor_id = b.vendor_id
                              AND ql.po_header_id = qh.po_header_id
                              AND ql.item_id = b.item_id
                              AND NVL(qh.end_date, b.creation_date + 1) >= TRUNC(b.creation_date)
                              AND NVL(ql.expiration_date, b.creation_date + 1) >= TRUNC(b.creation_date)
                              AND qh.creation_date <= b.creation_date)
              THEN 1 ELSE 0 END hay_cotiz
    FROM base b)
SELECT TO_CHAR(TRUNC(creation_date,'IW'),'DD/MM/YYYY') semana,
       COUNT(*) lineas_autocreate,
       SUM(nb_cambiada) need_by_cambiada,
       SUM(hay_cotiz) con_cotiz_disponible,
       SUM(CASE WHEN nb_cambiada = 1 AND hay_cotiz = 1 THEN 1 ELSE 0 END) cambiada_y_con_cotiz,
       SUM(CASE WHEN nb_cambiada = 1 AND hay_cotiz = 1 AND from_header_id IS NOT NULL THEN 1 ELSE 0 END) de_esas_vinculadas,
       SUM(CASE WHEN from_header_id IS NOT NULL THEN 1 ELSE 0 END) vinculadas_total
  FROM marcada
 GROUP BY TRUNC(creation_date,'IW')
 ORDER BY TRUNC(creation_date,'IW');

PROMPT >>> 2. Detalle antes del parche: lineas con Fecha de Necesidad cambiada y cotizacion disponible que NO se vincularon (ultimas 30 antes del 05/12)
SELECT * FROM (
SELECT ph.segment1 oc, pl.line_num, msi.segment1 articulo, pl.unit_price,
       TO_CHAR(prl.need_by_date,'DD/MM/YYYY') nb_sc, TO_CHAR(pll.need_by_date,'DD/MM/YYYY') nb_oc,
       TO_CHAR(pl.creation_date,'DD/MM/YYYY HH24:MI') creada, u.user_name
  FROM po_headers_all ph, po_lines_all pl, po_line_locations_all pll, po_distributions_all pd,
       po_req_distributions_all prd, po_requisition_lines_all prl, mtl_system_items_b msi, fnd_user u
 WHERE ph.org_id = 83
   AND ph.type_lookup_code = 'STANDARD'
   AND ph.document_creation_method = 'AUTOCREATE'
   AND pl.po_header_id = ph.po_header_id
   AND pl.creation_date BETWEEN TO_DATE('01/10/2026','DD/MM/YYYY') AND TO_DATE('05/12/2026','DD/MM/YYYY')
   AND pl.from_header_id IS NULL
   AND pll.po_line_id = pl.po_line_id
   AND pd.line_location_id = pll.line_location_id
   AND prd.distribution_id = pd.req_distribution_id
   AND prl.requisition_line_id = prd.requisition_line_id
   AND TRUNC(pll.need_by_date) <> TRUNC(prl.need_by_date)
   AND EXISTS (SELECT 1 FROM po_headers_all qh, po_lines_all ql
                WHERE qh.org_id = 83 AND qh.type_lookup_code = 'QUOTATION'
                  AND NVL(qh.status_lookup_code,'A') = 'A' AND NVL(qh.cancel_flag,'N') = 'N'
                  AND qh.vendor_id = ph.vendor_id
                  AND ql.po_header_id = qh.po_header_id AND ql.item_id = pl.item_id
                  AND qh.creation_date <= pl.creation_date)
   AND msi.inventory_item_id = pl.item_id AND msi.organization_id = 103
   AND u.user_id = pl.created_by
 ORDER BY pl.creation_date DESC)
 WHERE ROWNUM <= 30;

PROMPT ===== FIN =====
SPOOL OFF
