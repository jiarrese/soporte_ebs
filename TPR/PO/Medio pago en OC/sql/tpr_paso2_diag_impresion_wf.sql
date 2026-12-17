-- =====================================================================
-- TPR (TPR UO, org_id 896) - Termino de pago vacio en OC aprobada por mail
-- Paso 2: codigo de la impresion disparada por workflow (solo lectura).
-- Correr despues del paso 1. TOAD F5, usuario APPS.
-- Salida: "D:\soporte_ebs\TPR\PO\Medio pago en OC\salidas\tpr_paso2_diag_impresion_wf.txt"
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
SPOOL "D:\soporte_ebs\TPR\PO\Medio pago en OC\salidas\tpr_paso2_diag_impresion_wf.txt"

COLUMN text FORMAT A250
COLUMN argument_text FORMAT A120
COLUMN text_value FORMAT A120

PROMPT >>> 1. Codigo de XX_PO_WF_PRINT_DOC_PK (spec y body)
SELECT owner, type, line, RTRIM(text, CHR(10)) text
  FROM dba_source
 WHERE name = 'XX_PO_WF_PRINT_DOC_PK'
 ORDER BY owner, DECODE(type,'PACKAGE',1,2), line;

PROMPT >>> 2. Definicion de los concurrentes de impresion de OC
SELECT p.concurrent_program_name corto, p.user_concurrent_program_name programa,
       e.executable_name, e.execution_file_name, e.execution_method_code,
       p.output_file_type, p.enabled_flag
  FROM fnd_concurrent_programs_vl p,
       fnd_executables e
 WHERE e.executable_id  = p.executable_id
   AND e.application_id = p.executable_application_id
   AND (p.concurrent_program_name LIKE 'XXPO%'
        OR UPPER(p.user_concurrent_program_name) LIKE '%IMPRESION%ORDEN%COMPRA%')
 ORDER BY p.concurrent_program_name;

PROMPT >>> 3. Ejecuciones de esos concurrentes desde el 01/11/2026 (quien, NLS, argumentos)
SELECT r.request_id, r.parent_request_id, p.concurrent_program_name corto,
       u.user_name solicitante, r.nls_language, r.nls_territory,
       r.request_date, r.status_code, r.argument_text
  FROM fnd_concurrent_requests r,
       fnd_concurrent_programs p,
       fnd_user u
 WHERE p.concurrent_program_id = r.concurrent_program_id
   AND p.application_id        = r.program_application_id
   AND u.user_id               = r.requested_by
   AND r.request_date >= TO_DATE('01/11/2026','DD/MM/YYYY')
   AND (p.concurrent_program_name LIKE 'XXPO%')
 ORDER BY r.request_date DESC;

PROMPT >>> 4. Atributos del workflow de la OC 64943 (POAPPRV 5369682-72145)
SELECT v.name, v.text_value, v.number_value, v.date_value
  FROM wf_item_attribute_values v
 WHERE v.item_type = 'POAPPRV'
   AND v.item_key  = '5369682-72145'
   AND (v.text_value IS NOT NULL OR v.number_value IS NOT NULL OR v.date_value IS NOT NULL)
 ORDER BY v.name;

PROMPT >>> 5. Recorrido del workflow de la OC 64943 (actividades y resultado)
SELECT s.begin_date, s.end_date, a.process_name, a.instance_label,
       s.activity_status, s.activity_result_code, s.assigned_user,
       s.error_name, SUBSTR(s.error_message,1,200) error_message
  FROM wf_item_activity_statuses s,
       wf_process_activities a
 WHERE s.process_activity = a.instance_id
   AND s.item_type = 'POAPPRV'
   AND s.item_key  = '5369682-72145'
 ORDER BY s.begin_date, s.process_activity;

PROMPT >>> 6. Terminos con fecha de fin vencida usados en OC de TPR del ultimo anio
SELECT t.term_id, t.name, t.start_date_active, t.end_date_active, t.enabled_flag,
       COUNT(*) cant_oc, MAX(ph.creation_date) ultima_oc
  FROM po_headers_all ph,
       ap_terms t
 WHERE t.term_id        = ph.terms_id
   AND ph.org_id        = 896
   AND ph.creation_date >= ADD_MONTHS(SYSDATE, -12)
   AND (t.end_date_active < SYSDATE OR t.start_date_active > SYSDATE OR t.enabled_flag <> 'Y')
 GROUP BY t.term_id, t.name, t.start_date_active, t.end_date_active, t.enabled_flag
 ORDER BY cant_oc DESC;

PROMPT >>> 7. Otros objetos custom de impresion de OC que leen terminos
SELECT owner, name, type, line, TRIM(text) text
  FROM dba_source
 WHERE owner IN ('APPS','BOLINF')
   AND name LIKE 'XX%'
   AND (UPPER(name) LIKE '%PRINT%' OR UPPER(name) LIKE '%IMPR%' OR UPPER(name) LIKE '%POCSTD%')
   AND (UPPER(text) LIKE '%TERM%' OR UPPER(text) LIKE '%SUBMIT_REQUEST%'
        OR UPPER(text) LIKE '%SET_NLS%' OR UPPER(text) LIKE '%APPS_INITIALIZE%'
        OR UPPER(text) LIKE '%SET_POLICY_CONTEXT%' OR UPPER(text) LIKE '%SET_OPTIONS%')
 ORDER BY owner, name, type, line;

PROMPT ===== FIN =====
SPOOL OFF
