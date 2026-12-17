-- =====================================================================
-- 08_pdf_bolinf.sql   (BOLINF, TAAA1I / PAAA1I)  -- F5 en Toad
-- Integración Sourced: PDF de la OC aprobada para subir al legajo de Sourced.
-- ACTUALIZA un ambiente donde ya se corrió el 01 (en una instalación nueva no hace falta:
-- el 01 ya trae estas columnas y vistas).
--   - columnas PDF_* y NOTIF_PDF_DATE en XX_SRC_PO_HEADERS
--   - XX_SRC_PO_RESULT_V con PDF_PENDIENTE
--   - nueva vista XX_SRC_PO_PDF_V (el conector lee el BLOB de acá)
-- ORDEN: 08 (BOLINF) -> 03_lookups (APPS) -> 04 (BOLINF) -> 05 (APPS, crea el sinónimo)
-- Salida: D:\soporte_ebs\VICENTIN\PO\Interface Sourcing\salidas\08_pdf_bolinf.txt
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
COLUMN column_name FORMAT A25
COLUMN object_name FORMAT A30
WHENEVER SQLERROR CONTINUE
SPOOL "D:\soporte_ebs\VICENTIN\PO\Interface Sourcing\salidas\08_pdf_bolinf.txt"

PROMPT >>> 1. Columnas PDF en XX_SRC_PO_HEADERS
ALTER TABLE bolinf.xx_src_po_headers ADD (
  pdf_request_id   NUMBER,
  pdf_status       VARCHAR2(20),
  pdf_error        VARCHAR2(4000),
  pdf_file_name    VARCHAR2(200),
  pdf_blob         BLOB,
  notif_pdf_date   DATE
);
-- pdf_request_id: solicitud XXPOCSTD | pdf_status: PENDIENTE / GENERADO / ERROR
-- notif_pdf_date: el conector subió el PDF a Sourced

PROMPT >>> 2. Vistas
CREATE OR REPLACE VIEW bolinf.xx_src_po_result_v AS
SELECT h.sourced_po_id,
       h.code                 sourced_code,
       h.process_status,
       h.ebs_po_header_id,
       h.ebs_segment1,
       h.ebs_auth_status,
       CASE
         WHEN h.process_status = 'CREADO' AND h.ebs_auth_status = 'APPROVED'
              AND h.notif_confirmed_date IS NULL                         THEN 'CONFIRMED'
         WHEN h.process_status = 'CREADO' AND h.notif_created_date IS NULL THEN 'CREATED'
       END                    accion_pendiente,
       -- PDF de la OC aprobada listo para subir a Sourced (leer de XX_SRC_PO_PDF_V)
       CASE
         WHEN h.pdf_status = 'GENERADO' AND h.notif_pdf_date IS NULL THEN 'Y' ELSE 'N'
       END                    pdf_pendiente,
       h.pdf_status,
       h.pdf_error,
       h.error_message,
       h.notif_created_date,
       h.notif_confirmed_date,
       h.notif_pdf_date,
       h.last_update_date
  FROM bolinf.xx_src_po_headers h;

-- PDF de la OC aprobada pendiente de subir a Sourced
-- (PUT /api/v1/purchase-orders/{sourced_po_id}/attachments/erp_po_pdf, campo "file")
CREATE OR REPLACE VIEW bolinf.xx_src_po_pdf_v AS
SELECT h.sourced_po_id,
       h.code            sourced_code,
       h.ebs_segment1,
       h.pdf_file_name,
       h.pdf_blob,
       DBMS_LOB.getlength(h.pdf_blob) pdf_bytes
  FROM bolinf.xx_src_po_headers h
 WHERE h.pdf_status = 'GENERADO'
   AND h.notif_pdf_date IS NULL;

GRANT SELECT ON bolinf.xx_src_po_result_v TO apps;
GRANT SELECT ON bolinf.xx_src_po_pdf_v    TO apps;

PROMPT >>> 3. Columnas nuevas (deben ser 6)
SELECT column_name, data_type
  FROM all_tab_columns
 WHERE owner = 'BOLINF' AND table_name = 'XX_SRC_PO_HEADERS'
   AND (column_name LIKE 'PDF%' OR column_name = 'NOTIF_PDF_DATE')
 ORDER BY column_name;

PROMPT >>> 4. Objetos XX_SRC de BOLINF no válidos (debe volver vacío, los paquetes se recompilan con el 04 y el 05)
SELECT object_name, object_type, status
  FROM all_objects
 WHERE owner = 'BOLINF' AND object_name LIKE 'XX_SRC%' AND status <> 'VALID';

PROMPT ===== FIN =====
SPOOL OFF
