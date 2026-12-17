-- =====================================================================
-- diag_mail_aprob_sic.sql  (ALGODONERA AV - PO)
-- Diagnóstico: notificación de aprobación de SIC generada en WF
--              (MAIL_STATUS = SENT) pero no recibida por correo.
-- Ejecutar con F5 en TOAD (usuario APPS). Solo lectura.
-- Antes de correr: cargar el número de SIC en :p_req.
--                  :p_org es opcional (dejar NULL si el número es único).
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

SPOOL "D:\soporte_ebs\ALGODONERA AV\PO\problema en aprobacion\diag_mail_aprob_sic.txt"

VARIABLE p_req VARCHAR2(30)
VARIABLE p_org NUMBER
EXEC :p_req := '50015';
EXEC :p_org := 84;

PROMPT >>> 1. SIC y clave de workflow
SELECT prh.requisition_header_id, prh.segment1, prh.org_id,
       prh.authorization_status, prh.wf_item_type, prh.wf_item_key,
       prh.creation_date
  FROM po_requisition_headers_all prh
 WHERE prh.segment1 = :p_req
   AND prh.org_id   = NVL(:p_org, prh.org_id);

PROMPT >>> 2. Notificaciones de la SIC (MAIL_STATUS es la clave)
SELECT n.notification_id, n.recipient_role, n.original_recipient,
       n.status, n.mail_status, n.message_type, n.message_name,
       TO_CHAR(n.begin_date,'DD/MM/YYYY HH24:MI:SS') begin_date,
       SUBSTR(n.subject,1,120) subject
  FROM wf_notifications n, po_requisition_headers_all prh
 WHERE prh.segment1 = :p_req
   AND prh.org_id   = NVL(:p_org, prh.org_id)
   AND n.context LIKE prh.wf_item_type || ':' || prh.wf_item_key || ':%'
 ORDER BY n.begin_date;

PROMPT >>> 3. Rol destinatario en WF_ROLES (email y preferencia de notificación)
SELECT r.name, r.display_name, r.orig_system, r.orig_system_id,
       r.email_address, r.notification_preference, r.status,
       TO_CHAR(r.expiration_date,'DD/MM/YYYY') expiration_date
  FROM wf_roles r
 WHERE r.name IN (SELECT n.recipient_role
                    FROM wf_notifications n, po_requisition_headers_all prh
                   WHERE prh.segment1 = :p_req
                     AND prh.org_id   = NVL(:p_org, prh.org_id)
                     AND n.context LIKE prh.wf_item_type || ':' || prh.wf_item_key || ':%');

PROMPT >>> 4. Usuario FND y empleado (email en FND_USER vs HR)
SELECT fu.user_name, fu.user_id, fu.email_address fnd_email,
       TO_CHAR(fu.end_date,'DD/MM/YYYY') fnd_end_date,
       fu.employee_id, papf.full_name, papf.email_address per_email
  FROM fnd_user fu, per_all_people_f papf
 WHERE papf.person_id(+) = fu.employee_id
   AND SYSDATE BETWEEN papf.effective_start_date(+) AND papf.effective_end_date(+)
   AND fu.user_name IN (SELECT n.recipient_role
                          FROM wf_notifications n, po_requisition_headers_all prh
                         WHERE prh.segment1 = :p_req
                           AND prh.org_id   = NVL(:p_org, prh.org_id)
                           AND n.context LIKE prh.wf_item_type || ':' || prh.wf_item_key || ':%');

PROMPT >>> 5. Preferencia de correo del usuario y default del sistema (MAILTYPE)
SELECT p.user_name, p.preference_value
  FROM fnd_user_preferences p
 WHERE p.module_name     = 'WF'
   AND p.preference_name = 'MAILTYPE'
   AND (p.user_name = '-WF_DEFAULT-'
        OR p.user_name IN (SELECT n.recipient_role
                             FROM wf_notifications n, po_requisition_headers_all prh
                            WHERE prh.segment1 = :p_req
                              AND prh.org_id   = NVL(:p_org, prh.org_id)
                              AND n.context LIKE prh.wf_item_type || ':' || prh.wf_item_key || ':%'));

PROMPT >>> 6. Estado del Mailer y de los Agent Listeners
SELECT c.component_id, c.component_name, c.component_type,
       c.component_status, c.startup_mode
  FROM fnd_svc_components c
 WHERE c.component_type IN ('WF_MAILER','WF_AGENT_LISTENER')
 ORDER BY c.component_type, c.component_name;

PROMPT >>> 7. Parámetros del Mailer (TEST_ADDRESS = dirección de override)
SELECT c.component_name, p.parameter_name, v.parameter_value
  FROM fnd_svc_comp_param_vals v, fnd_svc_comp_params_b p, fnd_svc_components c
 WHERE v.component_id = c.component_id
   AND v.parameter_id = p.parameter_id
   AND c.component_type = 'WF_MAILER'
   AND p.parameter_name IN ('TEST_ADDRESS','OUTBOUND_SERVER','FROM','REPLYTO',
                            'ACCOUNT','INBOUND_SERVER')
 ORDER BY p.parameter_name;

PROMPT >>> 8. Cola de salida del Mailer para estas notificaciones
/*SELECT q.msg_state, q.user_data.event_key notification_id,
       TO_CHAR(q.enq_time,'DD/MM/YYYY HH24:MI:SS') enq_time,
       TO_CHAR(q.deq_time,'DD/MM/YYYY HH24:MI:SS') deq_time
  FROM applsys.aq$wf_notification_out q
 WHERE q.user_data.event_key IN (SELECT TO_CHAR(n.notification_id)
                                   FROM wf_notifications n, po_requisition_headers_all prh
                                  WHERE prh.segment1 = :p_req
                                    AND prh.org_id   = NVL(:p_org, prh.org_id)
                                    AND n.context LIKE prh.wf_item_type || ':' || prh.wf_item_key || ':%');

PROMPT >>> 9. Volumen en colas WF_NOTIFICATION_OUT y WF_DEFERRED por estado
SELECT 'WF_NOTIFICATION_OUT' cola, msg_state, COUNT(*) cant
  FROM applsys.aq$wf_notification_out
 GROUP BY msg_state
UNION ALL
SELECT 'WF_DEFERRED' cola, msg_state, COUNT(*) cant
  FROM applsys.aq$wf_deferred
 GROUP BY msg_state;
*/
PROMPT ===== FIN =====
SPOOL OFF
