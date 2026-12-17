-- =====================================================================
-- BUYANOR (ORG_ID 824) - COMEX custom
-- Diagnostico: "El proceso de Apertura de la Liberacion finalizo con Error.
--               Causa: Hay recepciones sin contabilizar"
-- Embarque 1199 / Liberacion 1 / Legajo 1254 / Items MODULO_72_0003, _0004
-- Ejecutar con F5 en TOAD. Solo lectura.
-- =====================================================================
SET ECHO OFF
SET FEEDBACK OFF
SET VERIFY OFF
SET DEFINE OFF
SET TIMING OFF
SET SQLBLANKLINES ON
SET TRIMSPOOL ON
SET LINESIZE 400
SET PAGESIZE 50000
WHENEVER SQLERROR CONTINUE
COLUMN text FORMAT A250
COLUMN message_text FORMAT A200

SPOOL "D:\soporte_ebs\BUYANOR\COMEX\Error revertir operacion\salidas\diag_apertura_liberacion_1199.txt"

PROMPT >>> 1. Mensaje en FND_NEW_MESSAGES
SELECT application_id, message_name, language_code, message_text
  FROM fnd_new_messages
 WHERE UPPER(message_text) LIKE '%SIN CONTABILIZAR%'
    OR UPPER(message_text) LIKE '%APERTURA DE LA LIBERACI%';

PROMPT >>> 2. Codigo PL/SQL que contiene el texto
SELECT owner, name, type, line, TRIM(text) text
  FROM all_source
 WHERE UPPER(text) LIKE '%SIN CONTABILIZAR%'
    OR UPPER(text) LIKE '%APERTURA DE LA LIBERACI%'
 ORDER BY owner, name, type, line;

PROMPT >>> 3. Contexto del codigo (80 lineas antes / 20 despues de cada hit)
WITH hits AS (
  SELECT owner, name, type, line
    FROM all_source
   WHERE UPPER(text) LIKE '%SIN CONTABILIZAR%')
SELECT DISTINCT s.owner, s.name, s.type, s.line, RTRIM(s.text, CHR(10)) text
  FROM all_source s, hits h
 WHERE s.owner = h.owner AND s.name = h.name AND s.type = h.type
   AND s.line BETWEEN h.line - 80 AND h.line + 20
 ORDER BY s.owner, s.name, s.type, s.line;

PROMPT >>> 4. Objetos custom relacionados (embarque / liberacion / legajo / comex)
SELECT owner, object_name, object_type, status, last_ddl_time
  FROM all_objects
 WHERE (object_name LIKE '%EMBARQ%' OR object_name LIKE '%LIBERAC%'
        OR object_name LIKE '%LEGAJO%' OR object_name LIKE '%COMEX%')
   AND object_type IN ('TABLE','VIEW','PACKAGE','PACKAGE BODY','PROCEDURE','FUNCTION','TRIGGER')
 ORDER BY object_type, object_name;

PROMPT >>> 5. Recepciones de MODULO_72_0003 / _0004 en BUYANOR (org_id 824)
SELECT rt.transaction_id, rt.transaction_type, rt.transaction_date, rt.organization_id,
       rsh.receipt_num, ph.segment1 oc, pl.line_num, msi.segment1 item,
       rt.quantity, rt.parent_transaction_id,
       (SELECT COUNT(*) FROM rcv_receiving_sub_ledger r
         WHERE r.rcv_transaction_id = rt.transaction_id) lin_subledger,
       (SELECT COUNT(*) FROM rcv_accounting_events e
         WHERE e.rcv_transaction_id = rt.transaction_id) acc_events
  FROM rcv_transactions rt, rcv_shipment_headers rsh, po_headers_all ph,
       po_lines_all pl, mtl_system_items_b msi
 WHERE rsh.shipment_header_id = rt.shipment_header_id
   AND ph.po_header_id = rt.po_header_id
   AND pl.po_line_id = rt.po_line_id
   AND msi.inventory_item_id = pl.item_id
   AND msi.organization_id = rt.organization_id
   AND ph.org_id = 824
   AND (msi.segment1 LIKE 'MODULO_72_0003%' OR msi.segment1 LIKE 'MODULO_72_0004%')
 ORDER BY rt.transaction_date, rt.transaction_id;

PROMPT >>> 6. Eventos SLA (Cost Management 707) de esas recepciones
SELECT xte.source_id_int_1 rcv_transaction_id, xe.event_id, xe.event_type_code,
       xe.event_date, xe.event_status_code, xe.process_status_code,
       xah.ae_header_id, xah.accounting_entry_status_code, xah.gl_transfer_status_code
  FROM xla.xla_transaction_entities xte, xla_events xe, xla_ae_headers xah
 WHERE xte.application_id = 707
   AND xte.entity_code = 'RCV_ACCOUNTING_EVENTS'
   AND xe.application_id = xte.application_id
   AND xe.entity_id = xte.entity_id
   AND xah.application_id (+) = xe.application_id
   AND xah.event_id (+) = xe.event_id
   AND xte.source_id_int_1 IN (
        SELECT rt.transaction_id
          FROM rcv_transactions rt, po_headers_all ph, po_lines_all pl, mtl_system_items_b msi
         WHERE ph.po_header_id = rt.po_header_id AND pl.po_line_id = rt.po_line_id
           AND msi.inventory_item_id = pl.item_id AND msi.organization_id = rt.organization_id
           AND ph.org_id = 824
           AND (msi.segment1 LIKE 'MODULO_72_0003%' OR msi.segment1 LIKE 'MODULO_72_0004%'))
 ORDER BY xe.event_date, xe.event_id;

PROMPT >>> 7. Errores SLA de esos eventos
SELECT xae.event_id, xae.message_number, xae.encoded_msg
  FROM xla_accounting_errors xae
 WHERE xae.application_id = 707
   AND xae.event_id IN (
        SELECT xe.event_id
          FROM xla.xla_transaction_entities xte, xla_events xe,
               rcv_transactions rt, po_headers_all ph, po_lines_all pl, mtl_system_items_b msi
         WHERE xte.application_id = 707 AND xte.entity_code = 'RCV_ACCOUNTING_EVENTS'
           AND xe.application_id = 707 AND xe.entity_id = xte.entity_id
           AND xte.source_id_int_1 = rt.transaction_id
           AND ph.po_header_id = rt.po_header_id AND pl.po_line_id = rt.po_line_id
           AND msi.inventory_item_id = pl.item_id AND msi.organization_id = rt.organization_id
           AND ph.org_id = 824
           AND (msi.segment1 LIKE 'MODULO_72_0003%' OR msi.segment1 LIKE 'MODULO_72_0004%'));

PROMPT ===== FIN =====
SPOOL OFF
