-- =====================================================================
-- TPR (TPR UO, org_id 896) - Termino de pago vacio en OC aprobada por mail
-- Paso 1: diagnostico (solo lectura). Correr en TOAD con F5, usuario APPS.
-- Salida: "D:\soporte_ebs\TPR\PO\Medio pago en OC\salidas\tpr_paso1_diag_termino_oc.txt"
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
SPOOL "D:\soporte_ebs\TPR\PO\Medio pago en OC\salidas\tpr_paso1_diag_termino_oc.txt"

PROMPT >>> 1. Idiomas instalados
SELECT language_code, nls_language, installed_flag
  FROM fnd_languages
 WHERE installed_flag IN ('B','I')
 ORDER BY installed_flag;

PROMPT >>> 2. OC de ejemplo (64943 por mail / 64864 desde la aplicacion)
SELECT ph.segment1, ph.po_header_id, ph.terms_id, ph.authorization_status,
       ph.approved_date, ph.creation_date, ph.agent_id
  FROM po_headers_all ph
 WHERE ph.org_id = 896
   AND ph.segment1 IN ('64943','64864');

PROMPT >>> 3. Filas por idioma del termino de esas OC (AP_TERMS_TL)
SELECT t.term_id, t.language, t.source_lang, t.name, t.description,
       t.enabled_flag, t.start_date_active, t.end_date_active,
       t.creation_date, t.last_update_date
  FROM ap_terms_tl t
 WHERE t.term_id IN (SELECT ph.terms_id FROM po_headers_all ph
                      WHERE ph.org_id = 896 AND ph.segment1 IN ('64943','64864'))
 ORDER BY t.term_id, t.language;

PROMPT >>> 4. Terminos activos sin fila en algun idioma instalado
SELECT d.term_id,
       (SELECT MAX(x.name) FROM ap_terms_tl x WHERE x.term_id = d.term_id) nombre,
       l.language_code idioma_faltante
  FROM (SELECT DISTINCT term_id FROM ap_terms_tl
         WHERE NVL(end_date_active, SYSDATE + 1) > SYSDATE) d,
       fnd_languages l
 WHERE l.installed_flag IN ('B','I')
   AND NOT EXISTS (SELECT 1 FROM ap_terms_tl t
                    WHERE t.term_id = d.term_id AND t.language = l.language_code)
 ORDER BY 2, 3;

PROMPT >>> 5. Terminos activos con nombre distinto entre idiomas
SELECT t.term_id, t.language, t.source_lang, t.name
  FROM ap_terms_tl t
 WHERE t.term_id IN (SELECT term_id FROM ap_terms_tl
                      GROUP BY term_id HAVING COUNT(DISTINCT NVL(name,'#')) > 1)
 ORDER BY t.term_id, t.language;

PROMPT >>> 6. Concurrentes de impresion de las OC (NLS con que corrio cada uno)
SELECT r.request_id, p.user_concurrent_program_name programa, p.concurrent_program_name corto,
       u.user_name solicitante, r.nls_language, r.nls_territory,
       r.request_date, r.actual_completion_date, r.status_code, r.argument_text
  FROM fnd_concurrent_requests r,
       fnd_concurrent_programs_vl p,
       fnd_user u
 WHERE p.concurrent_program_id = r.concurrent_program_id
   AND p.application_id        = r.program_application_id
   AND u.user_id               = r.requested_by
   AND r.request_date >= TO_DATE('01/11/2026','DD/MM/YYYY')
   AND (r.argument_text LIKE '%64943%' OR r.argument_text LIKE '%64864%')
 ORDER BY r.request_date;

PROMPT >>> 7. Notificaciones de aprobacion de las OC y quien respondio
SELECT n.notification_id, n.message_type, n.message_name, n.recipient_role,
       n.status, n.responder, n.language, n.begin_date, n.end_date,
       (SELECT r.language FROM wf_local_roles r
         WHERE r.name = n.recipient_role AND ROWNUM = 1) idioma_rol
  FROM wf_notifications n
 WHERE n.message_type = 'POAPPRV'
   AND n.begin_date >= TO_DATE('01/11/2026','DD/MM/YYYY')
   AND (n.subject LIKE '%64943%' OR n.subject LIKE '%64864%')
 ORDER BY n.begin_date;

PROMPT >>> 8. Item de workflow POAPPRV de cada OC
SELECT i.item_type, i.item_key, i.user_key, i.begin_date, i.end_date, i.owner_role
  FROM wf_items i
 WHERE i.item_type = 'POAPPRV'
   AND i.begin_date >= TO_DATE('01/11/2026','DD/MM/YYYY')
   AND EXISTS (SELECT 1 FROM wf_item_attribute_values v
                WHERE v.item_type = i.item_type AND v.item_key = i.item_key
                  AND v.name = 'DOCUMENT_NUMBER' AND v.text_value IN ('64943','64864'));

PROMPT >>> 9. Actividades custom en POAPPRV (quien dispara la impresion)
SELECT a.item_type, a.name, a.function, a.function_type, a.begin_date
  FROM wf_activities a
 WHERE a.item_type = 'POAPPRV'
   AND a.end_date IS NULL
   AND (UPPER(a.function) LIKE '%XX%' OR UPPER(a.name) LIKE '%XX%');

PROMPT >>> 10. Codigo custom que lanza la impresion o lee AP_TERMS
SELECT owner, name, type, line, TRIM(text) text
  FROM dba_source
 WHERE owner IN ('APPS','BOLINF')
   AND name LIKE 'XX%'
   AND (UPPER(text) LIKE '%SUBMIT_REQUEST%XXPO%'
        OR UPPER(text) LIKE '%AP_TERMS%')
   AND (UPPER(name) LIKE '%PO%')
 ORDER BY owner, name, line;

PROMPT >>> 11. Idioma por defecto del sitio y de los aprobadores (perfil ICX_LANGUAGE)
SELECT o.profile_option_name, v.level_id, v.level_value,
       (SELECT user_name FROM fnd_user WHERE user_id = v.level_value AND v.level_id = 10004) usuario,
       v.profile_option_value
  FROM fnd_profile_options o, fnd_profile_option_values v
 WHERE o.profile_option_id   = v.profile_option_id
   AND o.application_id      = v.application_id
   AND o.profile_option_name = 'ICX_LANGUAGE'
   AND v.level_id IN (10001, 10004)
 ORDER BY v.level_id, usuario;

PROMPT ===== FIN =====
SPOOL OFF
