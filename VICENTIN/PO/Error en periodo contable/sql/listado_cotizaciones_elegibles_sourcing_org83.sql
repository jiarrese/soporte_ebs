-- =====================================================================
-- listado_cotizaciones_elegibles_sourcing_org83.sql
-- Vicentin PAAA1I - org 83
-- Cotizaciones y acuerdos ELEGIBLES para el sourcing automatico (los que el
-- formulario de OC vincula solo y cuyo precio pisa al cambiar la Fecha de
-- Necesidad): cotizaciones sin aprobacion requerida o con aprobacion vigente,
-- y acuerdos aprobados. Activos y sin vencer.
-- Salida en formato ; (una fila por linea de documento) para pasar a Excel.
-- Solo SELECTs. Ejecutar con F5 en TOAD conectado a PAAA1I.
-- =====================================================================
SET ECHO OFF
SET FEEDBACK OFF
SET VERIFY OFF
SET DEFINE OFF
SET TIMING OFF
SET SQLBLANKLINES ON
SET TRIMSPOOL ON
SET LINESIZE 2000
SET PAGESIZE 0
SET HEADING OFF
WHENEVER SQLERROR CONTINUE

SPOOL "D:\soporte_ebs\VICENTIN\PO\Error en periodo contable\salidas\listado_cotizaciones_elegibles_sourcing_org83.txt"

PROMPT >>> 1. Lineas ELEGIBLES para sourcing: cotizaciones sin aprobacion requerida o aprobadas, y acuerdos aprobados (org 83 o globales habilitados)
PROMPT TIPO;DOCUMENTO;REQ_APROB;APROBADA;GLOBAL;ORG_ID;ESTADO_APROB;PROVEEDOR;SUCURSAL;MONEDA;FECHA_DOC;CAB_DESDE;CAB_HASTA;LINEA;ARTICULO;DESCRIPCION;UOM;PRECIO_LINEA;LIN_VENCE;TRAMO;TRAMO_CANT;TRAMO_PRECIO;TRAMO_DESDE;TRAMO_HASTA;COMPRADOR;CREADO;ULT_MODIF;USOS_OC_12M;ULTIMO_USO
WITH usos AS (
  SELECT pl.from_header_id, pl.from_line_id,
         COUNT(*) usos, MAX(pl.creation_date) ultimo
    FROM po_lines_all pl
   WHERE pl.org_id = 83
     AND pl.from_header_id IS NOT NULL
     AND pl.creation_date >= ADD_MONTHS(SYSDATE, -12)
   GROUP BY pl.from_header_id, pl.from_line_id)
SELECT bh.type_lookup_code || ';' ||
       bh.segment1 || ';' ||
       NVL(bh.approval_required_flag,'N') || ';' ||
       CASE WHEN bh.type_lookup_code = 'QUOTATION' AND EXISTS
              (SELECT 1 FROM po_quotation_approvals_all pqa
                WHERE pqa.line_location_id = bll.line_location_id
                  AND TRUNC(SYSDATE) BETWEEN NVL(pqa.start_date_active, TRUNC(SYSDATE))
                                         AND NVL(pqa.end_date_active, TRUNC(SYSDATE)))
            THEN 'S' ELSE 'N' END || ';' ||
       NVL(bh.global_agreement_flag,'N') || ';' ||
       bh.org_id || ';' ||
       NVL(bh.authorization_status, bh.status_lookup_code) || ';' ||
       REPLACE(pv.vendor_name,';',',') || ';' ||
       pvs.vendor_site_code || ';' ||
       bh.currency_code || ';' ||
       TO_CHAR(bh.creation_date,'DD/MM/YYYY') || ';' ||
       TO_CHAR(bh.start_date,'DD/MM/YYYY') || ';' ||
       TO_CHAR(bh.end_date,'DD/MM/YYYY') || ';' ||
       bl.line_num || ';' ||
       msi.segment1 || ';' ||
       REPLACE(REPLACE(SUBSTR(bl.item_description,1,80),';',','),CHR(10),' ') || ';' ||
       bl.unit_meas_lookup_code || ';' ||
       TRIM(TO_CHAR(bl.unit_price,'999999999990D99','NLS_NUMERIC_CHARACTERS='',.''')) || ';' ||
       TO_CHAR(bl.expiration_date,'DD/MM/YYYY') || ';' ||
       bll.shipment_num || ';' ||
       bll.quantity || ';' ||
       TRIM(TO_CHAR(bll.price_override,'999999999990D99','NLS_NUMERIC_CHARACTERS='',.''')) || ';' ||
       TO_CHAR(bll.start_date,'DD/MM/YYYY') || ';' ||
       TO_CHAR(bll.end_date,'DD/MM/YYYY') || ';' ||
       REPLACE(ppf.full_name,';',',') || ';' ||
       TO_CHAR(bh.creation_date,'DD/MM/YYYY') || ';' ||
       TO_CHAR(GREATEST(bh.last_update_date, bl.last_update_date),'DD/MM/YYYY') || ';' ||
       NVL(u.usos,0) || ';' ||
       TO_CHAR(u.ultimo,'DD/MM/YYYY')
  FROM po_headers_all bh,
       po_lines_all bl,
       po_line_locations_all bll,
       po_vendors pv,
       po_vendor_sites_all pvs,
       mtl_system_items_b msi,
       per_all_people_f ppf,
       usos u
 WHERE bh.type_lookup_code IN ('QUOTATION','BLANKET')
   AND (bh.org_id = 83
        OR (NVL(bh.global_agreement_flag,'N') = 'Y'
            AND EXISTS (SELECT 1 FROM po_ga_org_assignments ga
                         WHERE ga.po_header_id = bh.po_header_id
                           AND ga.purchasing_org_id = 83
                           AND ga.enabled_flag = 'Y')))
   AND NVL(bh.cancel_flag,'N') = 'N'
   AND NVL(bh.closed_code,'OPEN') NOT IN ('CLOSED','FINALLY CLOSED')
   AND (bh.type_lookup_code = 'BLANKET' AND NVL(bh.authorization_status,'X') = 'APPROVED'
        OR bh.type_lookup_code = 'QUOTATION' AND NVL(bh.status_lookup_code,'A') = 'A')
   AND NVL(bh.end_date, SYSDATE + 1) >= TRUNC(SYSDATE)
   AND bl.po_header_id = bh.po_header_id
   AND NVL(bl.cancel_flag,'N') = 'N'
   AND NVL(bl.closed_code,'OPEN') NOT IN ('CLOSED','FINALLY CLOSED')
   AND NVL(bl.expiration_date, SYSDATE + 1) >= TRUNC(SYSDATE)
   AND bll.po_line_id (+) = bl.po_line_id
   AND bll.shipment_type (+) IN ('QUOTATION','PRICE BREAK')
   AND (bh.type_lookup_code = 'BLANKET'
        OR NVL(bh.approval_required_flag,'N') = 'N'
        OR EXISTS (SELECT 1 FROM po_quotation_approvals_all pqa
                    WHERE pqa.line_location_id = bll.line_location_id
                      AND TRUNC(SYSDATE) BETWEEN NVL(pqa.start_date_active, TRUNC(SYSDATE))
                                             AND NVL(pqa.end_date_active, TRUNC(SYSDATE))))
   AND pv.vendor_id = bh.vendor_id
   AND pvs.vendor_site_id (+) = bh.vendor_site_id
   AND msi.inventory_item_id (+) = bl.item_id
   AND msi.organization_id (+) = 103
   AND ppf.person_id (+) = bh.agent_id
   AND TRUNC(SYSDATE) BETWEEN NVL(ppf.effective_start_date (+), TRUNC(SYSDATE))
                          AND NVL(ppf.effective_end_date (+), TRUNC(SYSDATE))
   AND u.from_header_id (+) = bh.po_header_id
   AND u.from_line_id (+) = bl.po_line_id
 ORDER BY bh.type_lookup_code, pv.vendor_name, bh.segment1, bl.line_num, bll.shipment_num;

PROMPT
PROMPT >>> 2. Resumen de elegibles por tipo / sin vencimiento
SET HEADING ON
SET PAGESIZE 500
SELECT bh.type_lookup_code tipo,
       CASE WHEN bh.end_date IS NULL THEN 'SIN FECHA HASTA' ELSE 'CON FECHA HASTA' END vigencia_cab,
       COUNT(DISTINCT bh.po_header_id) documentos,
       COUNT(*) lineas,
       TO_CHAR(MIN(bh.creation_date),'DD/MM/YYYY') mas_viejo
  FROM po_headers_all bh, po_lines_all bl
 WHERE bh.type_lookup_code IN ('QUOTATION','BLANKET')
   AND bh.org_id = 83
   AND NVL(bh.cancel_flag,'N') = 'N'
   AND NVL(bh.closed_code,'OPEN') NOT IN ('CLOSED','FINALLY CLOSED')
   AND (bh.type_lookup_code = 'BLANKET' AND NVL(bh.authorization_status,'X') = 'APPROVED'
        OR bh.type_lookup_code = 'QUOTATION' AND NVL(bh.status_lookup_code,'A') = 'A')
   AND NVL(bh.end_date, SYSDATE + 1) >= TRUNC(SYSDATE)
   AND bl.po_header_id = bh.po_header_id
   AND NVL(bl.cancel_flag,'N') = 'N'
   AND NVL(bl.expiration_date, SYSDATE + 1) >= TRUNC(SYSDATE)
   AND (bh.type_lookup_code = 'BLANKET'
        OR NVL(bh.approval_required_flag,'N') = 'N'
        OR EXISTS (SELECT 1 FROM po_line_locations_all qll, po_quotation_approvals_all pqa
                    WHERE qll.po_line_id = bl.po_line_id
                      AND pqa.line_location_id = qll.line_location_id
                      AND TRUNC(SYSDATE) BETWEEN NVL(pqa.start_date_active, TRUNC(SYSDATE))
                                             AND NVL(pqa.end_date_active, TRUNC(SYSDATE))))
 GROUP BY bh.type_lookup_code, CASE WHEN bh.end_date IS NULL THEN 'SIN FECHA HASTA' ELSE 'CON FECHA HASTA' END
 ORDER BY 1, 2;

PROMPT ===== FIN =====
SPOOL OFF
