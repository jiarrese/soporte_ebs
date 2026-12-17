-- =====================================================================
-- 23_diag_aprobacion.sql   (APPS, TAAA1I)  -- F5 en Toad. Solo lectura.
-- Integración Sourced: el inicio de la aprobación de las OC 227685/86/87 falló con ORA-01403.
-- Revisa la configuración que usa el workflow de aprobación de OC.
-- Salida: D:\soporte_ebs\VICENTIN\PO\Interface Sourcing\salidas\23_diag_aprobacion.txt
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
WHENEVER SQLERROR CONTINUE
SPOOL "D:\soporte_ebs\VICENTIN\PO\Interface Sourcing\salidas\23_diag_aprobacion.txt"

PROMPT >>> 0. Idioma de la sesión (debe ser un idioma instalado: US o ESA)
SELECT USERENV('LANG') lang_sesion,
       (SELECT LISTAGG(language_code || '=' || installed_flag, ', ') WITHIN GROUP (ORDER BY language_code)
          FROM fnd_languages WHERE installed_flag IN ('B', 'I')) instalados
  FROM dual;

PROMPT >>> 1. Tipo de documento OC estándar en la OU 83 (tabla base, sin idioma)
SELECT org_id, document_type_code, document_subtype, wf_approval_itemtype, wf_approval_process,
       default_approval_path_id, can_preparer_approve_flag, forwarding_mode_code, security_level_code
  FROM po_document_types_all_b
 WHERE document_type_code = 'PO' AND document_subtype = 'STANDARD' AND org_id = 83;

PROMPT >>> 1b. Traducciones del tipo de documento (la vista PO_DOCUMENT_TYPES_ALL filtra por idioma de sesión)
SELECT t.language, t.type_name
  FROM po_document_types_all_tl t
 WHERE t.document_type_code = 'PO' AND t.document_subtype = 'STANDARD' AND t.org_id = 83;

PROMPT >>> 1c. Línea donde falla PO_REQAPPROVAL_INIT1 (1897) y su contexto
SELECT line, TRIM(text) text
  FROM dba_source
 WHERE owner = 'APPS' AND name = 'PO_REQAPPROVAL_INIT1' AND type = 'PACKAGE BODY'
   AND line BETWEEN 1880 AND 1900
 ORDER BY line;

PROMPT >>> 2. Jerarquía por defecto (si hay)
SELECT p.position_structure_id, p.name
  FROM per_position_structures p, po_document_types_all_b d
 WHERE d.document_type_code = 'PO' AND d.document_subtype = 'STANDARD' AND d.org_id = 83
   AND p.position_structure_id = d.default_approval_path_id;

PROMPT >>> 3. Usa jerarquía de posiciones o de supervisor (PO_SYSTEM_PARAMETERS de la OU 83)
SELECT org_id, NVL(use_positions_flag, 'N') use_positions_flag
  FROM financials_system_params_all
 WHERE org_id = 83;

PROMPT >>> 4. Compradores de las OC: usuario FND, supervisor y posición
SELECT x.ebs_segment1 oc, x.agent_id, pe.full_name comprador, u.user_name usuario_fnd,
       a.supervisor_id, sup.full_name supervisor, pos.name posicion, a.assignment_type, a.primary_flag
  FROM bolinf.xx_src_po_headers x, per_all_people_f pe, fnd_user u, per_all_assignments_f a,
       per_all_people_f sup, per_all_positions pos
 WHERE x.ebs_po_header_id IS NOT NULL
   AND pe.person_id = x.agent_id
   AND TRUNC(SYSDATE) BETWEEN pe.effective_start_date AND pe.effective_end_date
   AND u.employee_id(+) = x.agent_id
   AND a.person_id(+) = x.agent_id
   AND a.primary_flag(+) = 'Y'
   AND TRUNC(SYSDATE) BETWEEN a.effective_start_date(+) AND a.effective_end_date(+)
   AND sup.person_id(+) = a.supervisor_id
   AND TRUNC(SYSDATE) BETWEEN sup.effective_start_date(+) AND sup.effective_end_date(+)
   AND pos.position_id(+) = a.position_id
 ORDER BY x.ebs_segment1;

PROMPT >>> 5. Usuario con el que corre la prueba (ORACLE): empleado asociado
SELECT u.user_id, u.user_name, u.employee_id, pe.full_name
  FROM fnd_user u, per_all_people_f pe
 WHERE u.user_name = 'ORACLE'
   AND pe.person_id(+) = u.employee_id
   AND TRUNC(SYSDATE) BETWEEN pe.effective_start_date(+) AND pe.effective_end_date(+);

PROMPT >>> 6. Últimas OC aprobadas por el circuito normal en la OU 83 (item type / clave de workflow que usan)
SELECT *
  FROM (SELECT ph.segment1, ph.authorization_status, ph.wf_item_type, ph.wf_item_key, ph.approved_date
          FROM po_headers_all ph
         WHERE ph.org_id = 83 AND ph.type_lookup_code = 'STANDARD' AND ph.wf_item_key IS NOT NULL
         ORDER BY ph.creation_date DESC)
 WHERE ROWNUM <= 5;

PROMPT ===== FIN =====
SPOOL OFF
