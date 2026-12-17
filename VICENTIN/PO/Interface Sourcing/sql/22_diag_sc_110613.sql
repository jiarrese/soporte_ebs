-- =====================================================================
-- 22_diag_sc_110613.sql   (APPS, TAAA1I)  -- F5 en Toad. Solo lectura.
-- La OC PO-64F3DE83 que cargó Cisb se rechazó: no encuentra la SC 110613 línea 1.
-- Verifica si la SC existe en TEST (en cualquier OU) y hasta qué número de SC llega el clon.
-- Salida: D:\soporte_ebs\VICENTIN\PO\Interface Sourcing\salidas\22_diag_sc_110613.txt
-- =====================================================================
SET ECHO OFF
SET FEEDBACK OFF
SET VERIFY OFF
SET DEFINE OFF
SET TIMING OFF
SET SQLBLANKLINES ON
SET TRIMSPOOL ON
SET LINESIZE 300
SET PAGESIZE 50000
WHENEVER SQLERROR CONTINUE
SPOOL "D:\soporte_ebs\VICENTIN\PO\Interface Sourcing\salidas\22_diag_sc_110613.txt"

PROMPT >>> 1. SC 110613 en cualquier unidad operativa
SELECT h.org_id, h.segment1, h.authorization_status, h.creation_date, h.approved_date,
       l.line_num, l.quantity, l.line_location_id, l.reqs_in_pool_flag, l.cancel_flag, l.closed_code
  FROM po_requisition_headers_all h, po_requisition_lines_all l
 WHERE h.segment1 LIKE '110613%'
   AND l.requisition_header_id(+) = h.requisition_header_id
 ORDER BY h.org_id, h.segment1, l.line_num;

PROMPT >>> 2. Últimas SC de la OU 83 en TEST (hasta dónde llega el clon)
SELECT *
  FROM (SELECT h.segment1, h.authorization_status, h.creation_date
          FROM po_requisition_headers_all h
         WHERE h.org_id = 83
         ORDER BY h.creation_date DESC)
 WHERE ROWNUM <= 5;

PROMPT >>> 3. Fecha de la OC en Sourced
SELECT code, sourced_po_id, requisition_external_id, src_updated_at, creation_date
  FROM bolinf.xx_src_po_headers
 WHERE sourced_po_id = 4888;

PROMPT ===== FIN =====
SPOOL OFF
