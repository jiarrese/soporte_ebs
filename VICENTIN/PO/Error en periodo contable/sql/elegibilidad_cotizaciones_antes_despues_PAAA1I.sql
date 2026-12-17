-- =====================================================================
-- elegibilidad_cotizaciones_antes_despues_PAAA1I.sql
-- Vicentin PAAA1I - org 83
-- Compara las cotizaciones disponibles en los casos ANTES del parche que no se
-- vincularon (229862/229864/229867/229618/229530/228386/228150/223122) contra
-- las que SI se vincularon despues (69968/70360/70949/99222) y la 229730 (02/12).
-- Si son igual de elegibles -> el cambio de comportamiento viene del parche.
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

SPOOL "D:\soporte_ebs\VICENTIN\PO\Error en periodo contable\salidas\elegibilidad_cotizaciones_antes_despues_PAAA1I.txt"

PROMPT >>> 1. Por cada linea de OC: cotizaciones del mismo proveedor/articulo y su elegibilidad para sourcing
SELECT ph.segment1 oc, pl.line_num, CASE WHEN pl.from_header_id IS NULL THEN 'NO' ELSE 'SI' END vinculada,
       TO_CHAR(pl.creation_date,'DD/MM HH24:MI') linea_creada,
       qh.segment1 cotiz, ql.line_num q_lin, ql.unit_price q_precio,
       NVL(qh.approval_required_flag,'N') req_aprob,
       (SELECT COUNT(*) FROM po_line_locations_all qll, po_quotation_approvals_all pqa
         WHERE qll.po_line_id = ql.po_line_id AND pqa.line_location_id = qll.line_location_id) aprobaciones,
       qh.quotation_class_code clase, qh.status_lookup_code estado,
       qh.vendor_site_id q_site, ph.vendor_site_id oc_site,
       (SELECT MIN(qll.ship_to_organization_id) FROM po_line_locations_all qll WHERE qll.po_line_id = ql.po_line_id) q_org_envio,
       (SELECT MIN(pll.ship_to_organization_id) FROM po_line_locations_all pll WHERE pll.po_line_id = pl.po_line_id) oc_org_envio,
       ql.unit_meas_lookup_code q_uom, pl.unit_meas_lookup_code oc_uom,
       qh.currency_code q_moneda, ph.currency_code oc_moneda,
       TO_CHAR(qh.creation_date,'DD/MM/YYYY') q_creada
  FROM po_headers_all ph, po_lines_all pl, po_headers_all qh, po_lines_all ql
 WHERE ph.org_id = 83
   AND ph.segment1 IN ('229862','229864','229867','229618','229530','228386','228150','223122',
                       '229730','229902','229924','229926','229952','229976')
   AND pl.po_header_id = ph.po_header_id
   AND qh.org_id = 83
   AND qh.type_lookup_code = 'QUOTATION'
   AND NVL(qh.cancel_flag,'N') = 'N'
   AND qh.vendor_id = ph.vendor_id
   AND ql.po_header_id = qh.po_header_id
   AND ql.item_id = pl.item_id
 ORDER BY pl.creation_date, ph.segment1, pl.line_num, qh.creation_date DESC;

PROMPT ===== FIN =====
SPOOL OFF
