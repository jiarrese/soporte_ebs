-- =============================================================================
-- 03b_adjuntos_por_org_PROD.sql   (correr en PROD)
-- Adjuntos OK / ROTOS (documento sin archivo en FND_LOBS) por entidad y unidad operativa
-- Solo lectura. Comparar la salida TEST vs PROD: si en PROD no hay rotos, los genero la purga de test.
-- Conectado como: APPS
-- Salida: D:\soporte_ebs\BUYANOR\DEPURACION\salidas\03b_adjuntos_por_org_PROD.txt
-- =============================================================================
SET ECHO OFF
SET FEEDBACK OFF
SET VERIFY OFF
SET DEFINE OFF
SET TIMING OFF
SET SQLBLANKLINES ON
SET TRIMSPOOL ON
SET LINESIZE 250
SET PAGESIZE 5000
WHENEVER SQLERROR CONTINUE
SPOOL D:\soporte_ebs\BUYANOR\DEPURACION\salidas\03b_adjuntos_por_org_PROD.txt

PROMPT >>> 1. Total documentos tipo archivo: OK vs ROTOS
SELECT CASE WHEN l.file_id IS NULL THEN 'ROTO' ELSE 'OK' END estado, COUNT(*) cant_docs
FROM applsys.fnd_documents d
LEFT JOIN applsys.fnd_lobs l ON l.file_id = d.media_id
WHERE d.datatype_id = 6
GROUP BY CASE WHEN l.file_id IS NULL THEN 'ROTO' ELSE 'OK' END;

PROMPT >>> 2. Adjuntos por entidad, unidad operativa y estado (OK / ROTO)
WITH adj AS (
  SELECT fad.entity_name, d.creation_date,
         CASE WHEN l.file_id IS NULL THEN 'ROTO' ELSE 'OK' END estado,
         CASE WHEN REGEXP_LIKE(fad.pk1_value,'^[0-9]+$') THEN TO_NUMBER(fad.pk1_value) END pk1
  FROM applsys.fnd_attached_documents fad
  JOIN applsys.fnd_documents d ON d.document_id = fad.document_id
  LEFT JOIN applsys.fnd_lobs l ON l.file_id = d.media_id
  WHERE d.datatype_id = 6
)
SELECT a.entity_name,
       COALESCE(ai.org_id, ph.org_id, pl.org_id, rh.org_id, rl.org_id, pah.org_id) org_id,
       a.estado, COUNT(*) cant,
       TO_CHAR(MIN(a.creation_date),'DD/MM/YYYY') desde, TO_CHAR(MAX(a.creation_date),'DD/MM/YYYY') hasta
FROM adj a
LEFT JOIN ap.ap_invoices_all ai            ON a.entity_name = 'AP_INVOICES'             AND ai.invoice_id = a.pk1
LEFT JOIN po.po_headers_all ph             ON a.entity_name = 'PO_HEADERS'              AND ph.po_header_id = a.pk1
LEFT JOIN po.po_lines_all pl               ON a.entity_name = 'PO_LINES'                AND pl.po_line_id = a.pk1
LEFT JOIN po.po_requisition_headers_all rh ON a.entity_name = 'REQ_HEADERS'             AND rh.requisition_header_id = a.pk1
LEFT JOIN po.po_requisition_lines_all rl   ON a.entity_name = 'REQ_LINES'               AND rl.requisition_line_id = a.pk1
LEFT JOIN pon.pon_auction_headers_all pah  ON a.entity_name = 'PON_AUCTION_HEADERS_ALL' AND pah.auction_header_id = a.pk1
GROUP BY a.entity_name, COALESCE(ai.org_id, ph.org_id, pl.org_id, rh.org_id, rl.org_id, pah.org_id), a.estado
ORDER BY a.entity_name, org_id, a.estado;

PROMPT ===== FIN =====
SPOOL OFF
