-- =====================================================================
-- 34_test_exportar_pdf.sql   (APPS, TAAA1I)  -- F5 en Toad. Solo lectura.
-- Prueba punta a punta (paso 4): exporta los PDF pendientes de XX_SRC_PO_PDF_V en base64
-- para armar el archivo en la PC (lo hace Claude) y subirlo a Sourced como lo haría el conector.
-- Salida: D:\soporte_ebs\VICENTIN\PO\Interface Sourcing\salidas\34_test_exportar_pdf.txt
-- =====================================================================
SET ECHO OFF
SET FEEDBACK OFF
SET VERIFY OFF
SET DEFINE OFF
SET TIMING OFF
SET SQLBLANKLINES ON
SET TRIMSPOOL ON
SET HEADING OFF
SET PAGESIZE 0
SET LINESIZE 4000
WHENEVER SQLERROR CONTINUE
SPOOL "D:\soporte_ebs\VICENTIN\PO\Interface Sourcing\salidas\34_test_exportar_pdf.txt"

PROMPT >>> 1. PDF pendientes (sourced_po_id|oc|archivo|bytes)
SELECT '#PDF|' || sourced_po_id || '|' || ebs_segment1 || '|' || pdf_file_name || '|' || pdf_bytes
  FROM bolinf.xx_src_po_pdf_v
 ORDER BY sourced_po_id;

PROMPT >>> 2. Contenido en base64 (bloques de 1200 bytes)
SELECT '#B64|' || p.sourced_po_id || '|' || LPAD(c.n, 5, '0') || '|' ||
       REPLACE(REPLACE(UTL_RAW.cast_to_varchar2(
         UTL_ENCODE.base64_encode(DBMS_LOB.substr(p.pdf_blob, 1200, (c.n - 1) * 1200 + 1))), CHR(13)), CHR(10))
  FROM bolinf.xx_src_po_pdf_v p,
       (SELECT LEVEL n FROM dual CONNECT BY LEVEL <= 2000) c
 WHERE c.n <= CEIL(p.pdf_bytes / 1200)
 ORDER BY p.sourced_po_id, c.n;

PROMPT ===== FIN =====
SPOOL OFF
