-- =====================================================================
-- 01_ddl_bolinf.sql
-- Integración Sourced -> EBS (OC desde SIC)  |  Ejecutar como BOLINF en TAAA1I / PAAA1I
-- Objetos: entrada JSON, staging cabecera/líneas y vista de resultados para Cisb.
-- Parámetros y equivalencias van en lookups FND (03_lookups.sql), no en tablas.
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
COLUMN object_name FORMAT A30
COLUMN text        FORMAT A100
WHENEVER SQLERROR CONTINUE
SPOOL "D:\soporte_ebs\VICENTIN\PO\Interface Sourcing\salidas\01_ddl_bolinf.txt"

PROMPT >>> 1. Creación de tablas, vista, grants y sinónimos

-- ---------------------------------------------------------------------
-- 1. Entrada: una fila por OC recibida (JSON tal cual lo devuelve Sourced)
-- ---------------------------------------------------------------------
CREATE TABLE bolinf.xx_src_po_in (
  in_id            NUMBER         NOT NULL,
  sourced_po_id    NUMBER         NOT NULL,
  sourced_code     VARCHAR2(50),
  src_updated_at   VARCHAR2(40),
  payload          CLOB           NOT NULL,
  status           VARCHAR2(20)   DEFAULT 'RECIBIDO' NOT NULL,  -- RECIBIDO/PARSEADO/IGNORADO/ERROR
  error_message    VARCHAR2(4000),
  received_date    DATE           DEFAULT SYSDATE NOT NULL,
  received_by      VARCHAR2(30)   DEFAULT USER NOT NULL,
  parsed_date      DATE,
  CONSTRAINT xx_src_po_in_pk   PRIMARY KEY (in_id),
  CONSTRAINT xx_src_po_in_json CHECK (payload IS JSON)
);
CREATE INDEX bolinf.xx_src_po_in_n1 ON bolinf.xx_src_po_in (status);
CREATE INDEX bolinf.xx_src_po_in_n2 ON bolinf.xx_src_po_in (sourced_po_id);
CREATE SEQUENCE bolinf.xx_src_po_in_s START WITH 1 NOCACHE;

-- ---------------------------------------------------------------------
-- 2. Staging cabecera (una fila por OC Sourced; la última versión recibida)
-- ---------------------------------------------------------------------
CREATE TABLE bolinf.xx_src_po_headers (
  sourced_po_id            NUMBER         NOT NULL,
  in_id                    NUMBER,
  code                     VARCHAR2(50),
  status                   VARCHAR2(20),          -- estado en Sourced al recibirla
  award_type               VARCHAR2(20),
  supplier_external_id     VARCHAR2(100),
  supplier_tax_id          VARCHAR2(30),
  supplier_name            VARCHAR2(360),
  total_price              NUMBER,
  currency                 VARCHAR2(15),
  payment_terms_code       VARCHAR2(50),
  observations             VARCHAR2(4000),
  expected_delivery_date   DATE,
  awarded_by_email         VARCHAR2(240),
  requisition_external_id  VARCHAR2(100),
  src_rate                 NUMBER,          -- tipo de cambio Sourced moneda OC -> ARS
  src_rate_date            DATE,            -- fecha de ese tipo de cambio
  src_updated_at           VARCHAR2(40),
  -- resuelto contra EBS
  org_id                   NUMBER,
  vendor_id                NUMBER,
  vendor_site_id           NUMBER,
  terms_id                 NUMBER,
  agent_id                 NUMBER,
  rate_type                VARCHAR2(30),
  rate_date                DATE,
  rate                     NUMBER,
  -- resultado
  process_status           VARCHAR2(20)   DEFAULT 'PENDIENTE' NOT NULL,  -- PENDIENTE/ERROR/CREADO
  error_message            VARCHAR2(4000),
  ebs_po_header_id         NUMBER,
  ebs_segment1             VARCHAR2(20),
  ebs_auth_status          VARCHAR2(25),
  wf_item_key              VARCHAR2(240),
  request_id               NUMBER,
  notif_created_date       DATE,
  notif_confirmed_date     DATE,
  pdf_request_id           NUMBER,          -- solicitud XXPOCSTD (XX PO Impresion de Orden De Compra)
  pdf_status               VARCHAR2(20),    -- PENDIENTE / GENERADO / ERROR
  pdf_error                VARCHAR2(4000),
  pdf_file_name            VARCHAR2(200),
  pdf_blob                 BLOB,
  notif_pdf_date           DATE,            -- el conector subió el PDF a Sourced
  creation_date            DATE DEFAULT SYSDATE NOT NULL,
  last_update_date         DATE DEFAULT SYSDATE NOT NULL,
  CONSTRAINT xx_src_po_headers_pk PRIMARY KEY (sourced_po_id)
);
CREATE INDEX bolinf.xx_src_po_headers_n1 ON bolinf.xx_src_po_headers (process_status);

-- ---------------------------------------------------------------------
-- 3. Staging líneas
-- ---------------------------------------------------------------------
CREATE TABLE bolinf.xx_src_po_lines (
  sourced_po_id            NUMBER        NOT NULL,
  line_num                 NUMBER        NOT NULL,
  description              VARCHAR2(4000),
  quantity                 NUMBER,
  unit_price               NUMBER,
  total_price              NUMBER,
  unit_of_measure          VARCHAR2(25),
  currency                 VARCHAR2(15),
  expected_delivery_date   DATE,
  external_line_id         VARCHAR2(100),
  buyer_code               VARCHAR2(100),
  buyer_code_system        VARCHAR2(30),
  -- resuelto contra la SIC
  requisition_header_id    NUMBER,
  requisition_line_id      NUMBER,
  req_quantity             NUMBER,
  item_id                  NUMBER,
  category_id              NUMBER,
  process_status           VARCHAR2(20) DEFAULT 'PENDIENTE' NOT NULL,
  error_message            VARCHAR2(4000),
  CONSTRAINT xx_src_po_lines_pk PRIMARY KEY (sourced_po_id, line_num)
);
CREATE INDEX bolinf.xx_src_po_lines_n1 ON bolinf.xx_src_po_lines (requisition_line_id);

-- ---------------------------------------------------------------------
-- 4. Vista de resultados (la lee Cisb para informar a Sourced)
--    accion_pendiente: CONFIRMED tiene prioridad (Sourced admite DRAFT->CONFIRMED)
-- ---------------------------------------------------------------------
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

-- ---------------------------------------------------------------------
-- 5. Grants y sinónimos para APPS (el concurrente corre en APPS)
-- ---------------------------------------------------------------------
GRANT SELECT, INSERT, UPDATE, DELETE ON bolinf.xx_src_po_in      TO apps;
GRANT SELECT, INSERT, UPDATE, DELETE ON bolinf.xx_src_po_headers TO apps;
GRANT SELECT, INSERT, UPDATE, DELETE ON bolinf.xx_src_po_lines   TO apps;
GRANT SELECT                         ON bolinf.xx_src_po_result_v TO apps;
GRANT SELECT                         ON bolinf.xx_src_po_pdf_v    TO apps;

CREATE OR REPLACE SYNONYM apps.xx_src_po_in       FOR bolinf.xx_src_po_in;
CREATE OR REPLACE SYNONYM apps.xx_src_po_headers  FOR bolinf.xx_src_po_headers;
CREATE OR REPLACE SYNONYM apps.xx_src_po_lines    FOR bolinf.xx_src_po_lines;
CREATE OR REPLACE SYNONYM apps.xx_src_po_result_v FOR bolinf.xx_src_po_result_v;
CREATE OR REPLACE SYNONYM apps.xx_src_po_pdf_v    FOR bolinf.xx_src_po_pdf_v;

PROMPT >>> 2. Objetos BOLINF XX_SRC (todos VALID: 3 tablas, 1 vista, 1 secuencia, índices)
SELECT object_name, object_type, status
  FROM all_objects
 WHERE owner = 'BOLINF' AND object_name LIKE 'XX_SRC%'
 ORDER BY object_type, object_name;

PROMPT >>> 3. Sinónimos en APPS (deben ser 4)
SELECT synonym_name, table_owner, table_name
  FROM all_synonyms
 WHERE owner = 'APPS' AND synonym_name LIKE 'XX_SRC%'
 ORDER BY 1;

PROMPT ===== FIN =====
SPOOL OFF
