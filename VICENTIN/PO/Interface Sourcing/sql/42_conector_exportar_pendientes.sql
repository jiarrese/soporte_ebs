-- =====================================================================
-- 42_conector_exportar_pendientes.sql   (APPS, TAAA1I / PAAA1I)  -- F5 en Toad. Solo lectura.
-- CONECTOR MANUAL (paso 2 de 3): exporta lo que el conector tiene que informar a Sourced,
-- leído de las mismas vistas que usa el conector:
--   #ACC  estado + número de OC pendientes (XX_SRC_PO_RESULT_V.ACCION_PENDIENTE)
--   #PDF / #B64  PDF pendientes de subir (XX_SRC_PO_PDF_V), en base64
-- Después: 43_conector_vuelta.ps1 lee este archivo y hace las llamadas a Sourced.
-- Salida: D:\soporte_ebs\VICENTIN\PO\Interface Sourcing\salidas\42_conector_pendientes.txt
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
SPOOL "D:\soporte_ebs\VICENTIN\PO\Interface Sourcing\salidas\42_conector_pendientes.txt"

PROMPT >>> 0. Instancia
SELECT '#DB|' || SYS_CONTEXT('USERENV', 'DB_NAME') || '|' || TO_CHAR(SYSDATE, 'YYYY-MM-DD HH24:MI') FROM dual;

PROMPT >>> 1. Estado y número de OC pendientes de informar (sourced_po_id|oc|accion)
SELECT '#ACC|' || sourced_po_id || '|' || ebs_segment1 || '|' || accion_pendiente
  FROM bolinf.xx_src_po_result_v
 WHERE accion_pendiente IS NOT NULL
 ORDER BY sourced_po_id;

PROMPT >>> 2. PDF pendientes de subir (sourced_po_id|oc|archivo|bytes)
SELECT '#PDF|' || sourced_po_id || '|' || ebs_segment1 || '|' || pdf_file_name || '|' || pdf_bytes
  FROM bolinf.xx_src_po_pdf_v
 ORDER BY sourced_po_id;

PROMPT >>> 3. Contenido de los PDF en base64 (bloques de 1200 bytes)
SELECT '#B64|' || p.sourced_po_id || '|' || LPAD(c.n, 5, '0') || '|' ||
       REPLACE(REPLACE(UTL_RAW.cast_to_varchar2(
         UTL_ENCODE.base64_encode(DBMS_LOB.substr(p.pdf_blob, 1200, (c.n - 1) * 1200 + 1))), CHR(13)), CHR(10))
  FROM bolinf.xx_src_po_pdf_v p,
       (SELECT LEVEL n FROM dual CONNECT BY LEVEL <= 5000) c
 WHERE c.n <= CEIL(p.pdf_bytes / 1200)
 ORDER BY p.sourced_po_id, c.n;

PROMPT ===== FIN =====
SPOOL OFF
