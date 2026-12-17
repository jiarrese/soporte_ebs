-- =====================================================================
-- oc_con_cotizacion_para_prueba_TAAA1I.sql
-- TEST Vicentin - org 83. OC existentes con linea ya vinculada a cotizacion
-- (para la prueba: cambiar precio a mano y despues la Fecha de Necesidad).
-- Solo SELECTs. Ejecutar con F5 en TOAD conectado a TAAA1I.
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

SPOOL "D:\soporte_ebs\VICENTIN\PO\Error en periodo contable\salidas\oc_con_cotizacion_para_prueba_TAAA1I.txt"

PROMPT >>> 1. OC de org 83 con linea vinculada a cotizacion o acuerdo, ultimos 400 dias (las 20 mas nuevas, incompletas primero)
SELECT * FROM (
SELECT ph.segment1 oc, NVL(ph.authorization_status,'INCOMPLETE') estado, pl.line_num,
       msi.segment1 articulo, pl.unit_price precio_oc, bl.unit_price precio_cotiz,
       bh.segment1 doc_origen, bh.type_lookup_code tipo_origen, NVL(pll.quantity_received,0) recibido, TO_CHAR(pll.need_by_date,'DD/MM/YYYY') need_by,
       TO_CHAR(ph.creation_date,'DD/MM/YYYY') creada
  FROM po_headers_all ph, po_lines_all pl, po_line_locations_all pll,
       po_headers_all bh, po_lines_all bl, mtl_system_items_b msi
 WHERE ph.org_id = 83
   AND ph.type_lookup_code = 'STANDARD'
   AND ph.creation_date >= SYSDATE - 400
   AND NVL(ph.cancel_flag,'N') = 'N'
   AND NVL(ph.closed_code,'OPEN') = 'OPEN'
   AND pl.po_header_id = ph.po_header_id
   AND bh.po_header_id = pl.from_header_id
   AND bh.type_lookup_code IN ('QUOTATION','BLANKET')
   AND bl.po_line_id = pl.from_line_id
   AND pll.po_line_id = pl.po_line_id
   AND msi.inventory_item_id = pl.item_id
   AND msi.organization_id = 103
 ORDER BY DECODE(NVL(ph.authorization_status,'INCOMPLETE'),'INCOMPLETE',0,1), ph.creation_date DESC)
 WHERE ROWNUM <= 20;

PROMPT ===== FIN =====
SPOOL OFF
