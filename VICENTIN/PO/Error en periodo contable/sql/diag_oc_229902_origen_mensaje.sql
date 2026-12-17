-- =====================================================================
-- diag_oc_229902_origen_mensaje.sql
-- Vicentin PAAA1I - OC 229902 (org 83 / ledger 1001)
-- Periodos 101 y 201 de DIC-26 estan abiertos: se busca de donde sale el
-- mensaje (seeded o custom) y si otras OC de diciembre aprobaron.
-- Solo SELECTs. Ejecutar con F5 en TOAD.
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
SET LONG 4000
WHENEVER SQLERROR CONTINUE

SPOOL "D:\soporte_ebs\VICENTIN\PO\Error en periodo contable\salidas\diag_oc_229902_origen_mensaje.txt"

PROMPT >>> 1. Mensaje del error en FND_NEW_MESSAGES
SELECT m.application_id,
       m.message_name,
       m.language_code,
       TO_CHAR(m.last_update_date,'DD/MM/YYYY HH24:MI') ult_modif,
       m.last_updated_by,
       SUBSTR(m.message_text,1,250) message_text
  FROM fnd_new_messages m
 WHERE (UPPER(m.message_text) LIKE '%PERIODO CONTABLE DE COMPRA ABIERTO%'
     OR UPPER(m.message_text) LIKE '%PERÍODO CONTABLE DE COMPRA ABIERTO%'
     OR UPPER(m.message_text) LIKE '%NOT IN AN OPEN PURCHASING PERIOD%'
     OR UPPER(m.message_text) LIKE '%OPEN PURCHASING PERIOD%')
 ORDER BY m.message_name, m.language_code;

PROMPT >>> 2. Usuarios que modificaron los periodos (1119, 1135, 1636, 3331)
SELECT u.user_id, u.user_name, u.description
  FROM fnd_user u
 WHERE u.user_id IN (1119, 1135, 1636, 3331)
 ORDER BY u.user_id;

PROMPT >>> 3. Customizacion de submission check (PO_CUSTOM_SUBMISSION_CHECK_PVT) - estado y fecha
SELECT o.owner, o.object_name, o.object_type, o.status,
       TO_CHAR(o.last_ddl_time,'DD/MM/YYYY HH24:MI') last_ddl
  FROM all_objects o
 WHERE o.object_name IN ('PO_CUSTOM_SUBMISSION_CHECK_PVT','PO_DOCUMENT_CHECKS_PVT','PO_DOCUMENT_CHECKS_GRP')
 ORDER BY o.object_name, o.object_type;

PROMPT >>> 4. Triggers custom habilitados sobre tablas PO
SELECT t.owner, t.trigger_name, t.table_name, t.status,
       TO_CHAR(o.last_ddl_time,'DD/MM/YYYY HH24:MI') last_ddl
  FROM all_triggers t, all_objects o
 WHERE t.table_name IN ('PO_HEADERS_ALL','PO_LINES_ALL','PO_LINE_LOCATIONS_ALL','PO_DISTRIBUTIONS_ALL')
   AND o.owner = t.owner AND o.object_name = t.trigger_name AND o.object_type = 'TRIGGER'
   AND (t.owner = 'BOLINF' OR t.trigger_name LIKE 'XX%' OR t.trigger_name LIKE 'BOL%')
 ORDER BY t.table_name, t.trigger_name;

PROMPT >>> 5. OC org 83 aprobadas desde 01/12/2026 (si hay, el problema es puntual de esta OC)
SELECT ph.segment1,
       ph.authorization_status,
       TO_CHAR(ph.approved_date,'DD/MM/YYYY HH24:MI') approved_date,
       ph.created_by
  FROM po_headers_all ph
 WHERE ph.org_id = 83
   AND ph.approved_date >= TO_DATE('01/12/2026','DD/MM/YYYY')
 ORDER BY ph.approved_date DESC;

PROMPT >>> 6. OC org 83 creadas desde 01/12/2026 no aprobadas
SELECT ph.segment1,
       NVL(ph.authorization_status,'INCOMPLETE') estado,
       TO_CHAR(ph.creation_date,'DD/MM/YYYY HH24:MI') creada,
       ph.created_by
  FROM po_headers_all ph
 WHERE ph.org_id = 83
   AND ph.creation_date >= TO_DATE('01/12/2026','DD/MM/YYYY')
   AND NVL(ph.authorization_status,'INCOMPLETE') <> 'APPROVED'
 ORDER BY ph.creation_date DESC;

PROMPT >>> 7. Distribuciones de la OC 229902 (fecha GL / proyectos)
SELECT pl.line_num, pd.distribution_num,
       TO_CHAR(pd.gl_encumbered_date,'DD/MM/YYYY') gl_encumbered_date,
       pd.gl_encumbered_period_name,
       pd.project_id,
       TO_CHAR(pd.expenditure_item_date,'DD/MM/YYYY') expenditure_item_date,
       pd.destination_type_code,
       pd.destination_organization_id
  FROM po_headers_all ph, po_lines_all pl, po_distributions_all pd
 WHERE ph.segment1 = '229902' AND ph.org_id = 83
   AND pl.po_header_id = ph.po_header_id
   AND pd.po_line_id = pl.po_line_id
 ORDER BY pl.line_num, pd.distribution_num;

PROMPT ===== FIN =====
SPOOL OFF
