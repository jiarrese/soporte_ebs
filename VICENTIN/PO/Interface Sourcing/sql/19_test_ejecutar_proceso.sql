-- =====================================================================
-- 19_test_ejecutar_proceso.sql   (APPS, SOLO TAAA1I)  -- F5 en Toad
-- Integración Sourced: ejecuta el proceso (XX_SRC_PO_IMP_PKG.MAIN) desde Toad sobre las OC
-- cargadas con 18_test_cargar_oc_prueba.sql y muestra el resultado completo.
-- Reprocesa las OC en ERROR (p_reprocesar_errores = Y); las ya CREADO no se tocan.
-- Contexto EBS: usuario ORACLE + una responsabilidad de Compras (aplicación PO) con acceso a la
-- OU 83 (por "MO: Unidad operativa" o por "MO: Perfil de seguridad"). APROBAR = N: las OC quedan Incompletas.
-- Salida: D:\soporte_ebs\VICENTIN\PO\Interface Sourcing\salidas\19_test_ejecutar_proceso.txt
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
COLUMN responsibility_name FORMAT A50
COLUMN code                FORMAT A12
COLUMN error_message       FORMAT A120
COLUMN ext                 FORMAT A14
COLUMN oc                  FORMAT A10
COLUMN sc                  FORMAT A10
COLUMN termino             FORMAT A20
COLUMN comprador           FORMAT A30
COLUMN proveedor           FORMAT A35
COLUMN item_description    FORMAT A40
WHENEVER SQLERROR CONTINUE
SPOOL "D:\soporte_ebs\VICENTIN\PO\Interface Sourcing\salidas\19_test_ejecutar_proceso.txt"

PROMPT >>> 1. Contexto: responsabilidades de Compras (PO) con acceso a la OU 83
SELECT responsibility_id, responsibility_name, acceso FROM (
SELECT r.responsibility_id, rt.responsibility_name, 'MO: Unidad operativa = 83' acceso
  FROM fnd_responsibility r, fnd_responsibility_tl rt, fnd_profile_options o, fnd_profile_option_values v
 WHERE r.application_id = 201
   AND NVL(r.end_date, SYSDATE + 1) > SYSDATE
   AND rt.responsibility_id = r.responsibility_id AND rt.application_id = r.application_id
   AND rt.language = 'US'
   AND o.profile_option_name = 'ORG_ID'
   AND v.profile_option_id = o.profile_option_id AND v.application_id = o.application_id
   AND v.level_id = 10003 AND v.level_value = r.responsibility_id
   AND v.profile_option_value = '83'
UNION
SELECT r.responsibility_id, rt.responsibility_name, 'MO: Perfil de seguridad con org 83'
  FROM fnd_responsibility r, fnd_responsibility_tl rt, fnd_profile_options o, fnd_profile_option_values v,
       per_organization_list ol
 WHERE r.application_id = 201
   AND NVL(r.end_date, SYSDATE + 1) > SYSDATE
   AND rt.responsibility_id = r.responsibility_id AND rt.application_id = r.application_id
   AND rt.language = 'US'
   AND o.profile_option_name = 'XLA_MO_SECURITY_PROFILE_LEVEL'
   AND v.profile_option_id = o.profile_option_id AND v.application_id = o.application_id
   AND v.level_id = 10003 AND v.level_value = r.responsibility_id
   AND ol.security_profile_id = TO_NUMBER(v.profile_option_value)
   AND ol.organization_id = 83
) ORDER BY acceso, responsibility_id;

PROMPT >>> 1b. Perfiles MO que ve ORACLE + responsabilidad elegida (sitio / aplicación PO / responsabilidad / usuario)
SELECT o.profile_option_name perfil,
       DECODE(v.level_id, 10001, 'SITIO', 10002, 'APLICACION', 10003, 'RESPONSABILIDAD', 10004, 'USUARIO') nivel,
       v.level_value, v.profile_option_value valor
  FROM fnd_profile_options o, fnd_profile_option_values v
 WHERE o.profile_option_name IN ('XLA_MO_SECURITY_PROFILE_LEVEL', 'ORG_ID', 'DEFAULT_ORG_ID')
   AND v.profile_option_id = o.profile_option_id AND v.application_id = o.application_id
   AND (   v.level_id = 10001
        OR (v.level_id = 10002 AND v.level_value = 201)
        OR (v.level_id = 10003 AND v.level_value = 50258)
        OR (v.level_id = 10004 AND v.level_value = (SELECT user_id FROM fnd_user WHERE user_name = 'ORACLE')))
 ORDER BY 1, v.level_id;

PROMPT >>> 1c. Versión del paquete compilado en la base (deben salir 2 filas: MO_GLOBAL.INIT y moneda funcional)
SELECT line, TRIM(text) text
  FROM dba_source
 WHERE owner = 'APPS' AND name = 'XX_SRC_PO_IMP_PKG' AND type = 'PACKAGE BODY'
   AND (text LIKE '%No se llama a MO_GLOBAL.INIT%'
        OR text LIKE '%La moneda funcional siempre%');

VARIABLE init_msg VARCHAR2(4000)
VARIABLE diag     VARCHAR2(4000)
VARIABLE retcode VARCHAR2(10)
VARIABLE errbuf  VARCHAR2(4000)
VARIABLE resp_id NUMBER
VARIABLE lang_antes VARCHAR2(10)

PROMPT >>> 2. Ejecución de XX_SRC_PO_IMP_PKG.MAIN
DECLARE
  l_user_id NUMBER;
  l_resp_id NUMBER;
  l_errbuf  VARCHAR2(4000);
  l_retcode VARCHAR2(10);
BEGIN
  SELECT user_id INTO l_user_id FROM fnd_user WHERE user_name = 'ORACLE';
  SELECT MIN(responsibility_id) INTO l_resp_id FROM (
SELECT r.responsibility_id, rt.responsibility_name, 'MO: Unidad operativa = 83' acceso
  FROM fnd_responsibility r, fnd_responsibility_tl rt, fnd_profile_options o, fnd_profile_option_values v
 WHERE r.application_id = 201
   AND NVL(r.end_date, SYSDATE + 1) > SYSDATE
   AND rt.responsibility_id = r.responsibility_id AND rt.application_id = r.application_id
   AND rt.language = 'US'
   AND o.profile_option_name = 'ORG_ID'
   AND v.profile_option_id = o.profile_option_id AND v.application_id = o.application_id
   AND v.level_id = 10003 AND v.level_value = r.responsibility_id
   AND v.profile_option_value = '83'
UNION
SELECT r.responsibility_id, rt.responsibility_name, 'MO: Perfil de seguridad con org 83'
  FROM fnd_responsibility r, fnd_responsibility_tl rt, fnd_profile_options o, fnd_profile_option_values v,
       per_organization_list ol
 WHERE r.application_id = 201
   AND NVL(r.end_date, SYSDATE + 1) > SYSDATE
   AND rt.responsibility_id = r.responsibility_id AND rt.application_id = r.application_id
   AND rt.language = 'US'
   AND o.profile_option_name = 'XLA_MO_SECURITY_PROFILE_LEVEL'
   AND v.profile_option_id = o.profile_option_id AND v.application_id = o.application_id
   AND v.level_id = 10003 AND v.level_value = r.responsibility_id
   AND ol.security_profile_id = TO_NUMBER(v.profile_option_value)
   AND ol.organization_id = 83
  );
  IF l_resp_id IS NULL THEN
    :errbuf  := 'No hay responsabilidad de Compras con acceso a la OU 83 (ver sección 1)';
    :retcode := '2';
    RETURN;
  END IF;
  :resp_id := l_resp_id;
  -- Idioma de sesión instalado en EBS (igual que la inicialización de Pepe en Toad). Sin esto Toad
  -- toma el idioma del cliente Windows, que no está instalado, y las vistas _TL (tipos de documento,
  -- términos de pago) devuelven vacío: el workflow de aprobación falla con ORA-01403.
  :lang_antes := USERENV('LANG');
  dbms_session.set_nls('NLS_LANGUAGE',  '"LATIN AMERICAN SPANISH"');
  dbms_session.set_nls('NLS_TERRITORY', '"ARGENTINA"');
  -- La inicialización de producto de PO llama a MO_GLOBAL.INIT; si falla por el perfil de
  -- seguridad, el contexto FND (usuario/responsabilidad) ya quedó cargado: se registra y se sigue.
  BEGIN
    fnd_global.apps_initialize(user_id => l_user_id, resp_id => l_resp_id, resp_appl_id => 201);
  EXCEPTION WHEN OTHERS THEN
    :init_msg := SUBSTR(SQLERRM, 1, 4000);
  END;
  -- Diagnóstico de contexto MO
  DECLARE
    l_d VARCHAR2(4000);
  BEGIN
    l_d := 'lang antes=' || :lang_antes || ' ahora=' || USERENV('LANG') || ' | user_id=' || fnd_global.user_id || ' resp_id=' || fnd_global.resp_id ||
           ' ORG_ID=' || fnd_profile.value('ORG_ID') ||
           ' SEC_PROFILE=' || fnd_profile.value('XLA_MO_SECURITY_PROFILE_LEVEL');
    BEGIN
      mo_global.set_policy_context('S', 83);
      l_d := l_d || ' | set_policy_context=OK current_org=' || mo_global.get_current_org_id;
    EXCEPTION WHEN OTHERS THEN
      l_d := l_d || ' | set_policy_context=' || SUBSTR(SQLERRM, 1, 300);
    END;
    :diag := l_d;
  END;
  apps.xx_src_po_imp_pkg.main(l_errbuf, l_retcode, p_sourced_po_id => NULL,
                              p_reprocesar_errores => 'Y', p_aprobar => NULL);  -- NULL = toma APROBAR de la lookup
  :errbuf  := l_errbuf;
  :retcode := l_retcode;
EXCEPTION WHEN OTHERS THEN
  :errbuf  := SQLERRM;
  :retcode := '2';
END;
/
PRINT resp_id
PRINT init_msg
PRINT diag
PRINT retcode
PRINT errbuf

PROMPT >>> 2b. Moneda funcional ARS en FND_CURRENCIES (por qué fallaba la validación)
SELECT currency_code, enabled_flag, start_date_active, end_date_active
  FROM fnd_currencies WHERE currency_code IN ('ARS', 'USD', 'EUR');

PROMPT >>> 2c. Moneda funcional del ledger de la OU 83 (PES, Sourced manda ARS: lookup XX_SRC_MONEDAS)
SELECT fsp.org_id, gl.name ledger, '[' || gl.currency_code || ']' moneda_funcional
  FROM financials_system_params_all fsp, gl_ledgers gl
 WHERE fsp.org_id = 83 AND gl.ledger_id = fsp.set_of_books_id;

PROMPT >>> 3. Recepción (XX_SRC_PO_IN)
SELECT in_id, sourced_po_id, sourced_code code, status, error_message
  FROM bolinf.xx_src_po_in
 WHERE sourced_po_id IS NOT NULL
 ORDER BY in_id;

PROMPT >>> 4. Resultado por OC (XX_SRC_PO_HEADERS)
SELECT h.code, h.sourced_po_id, h.process_status, h.ebs_segment1 oc, h.ebs_auth_status,
       h.currency, h.rate_type, h.rate, h.rate_date, h.src_rate,
       h.vendor_id, h.vendor_site_id, h.terms_id, h.agent_id, h.error_message
  FROM bolinf.xx_src_po_headers h
 WHERE h.sourced_po_id IS NOT NULL
 ORDER BY h.process_status, h.code;

PROMPT >>> 5. Líneas (XX_SRC_PO_LINES): match con la SC
SELECT h.code, l.line_num, l.external_line_id ext, l.requisition_line_id, l.quantity, l.req_quantity,
       l.unit_price, l.process_status, l.error_message
  FROM bolinf.xx_src_po_lines l, bolinf.xx_src_po_headers h
 WHERE h.sourced_po_id = l.sourced_po_id
   AND l.sourced_po_id IS NOT NULL
 ORDER BY h.code, l.line_num;

PROMPT >>> 6. OC creadas en EBS: cabecera
SELECT x.code, ph.segment1 oc, ph.authorization_status, ph.currency_code, ph.rate_type, ph.rate, ph.rate_date,
       t.name termino, pv.vendor_name proveedor, pvs.vendor_site_code, p.full_name comprador, ph.comments
  FROM bolinf.xx_src_po_headers x, po_headers_all ph, ap_terms_tl t, ap_suppliers pv,
       ap_supplier_sites_all pvs, per_all_people_f p, fnd_languages lg
 WHERE x.sourced_po_id IS NOT NULL
   AND ph.po_header_id = x.ebs_po_header_id
   AND lg.installed_flag = 'B'
   AND t.term_id(+) = ph.terms_id
   AND t.language(+) = lg.language_code
   AND pv.vendor_id = ph.vendor_id
   AND pvs.vendor_site_id = ph.vendor_site_id
   AND p.person_id(+) = ph.agent_id
   AND TRUNC(SYSDATE) BETWEEN p.effective_start_date(+) AND p.effective_end_date(+)
 ORDER BY ph.segment1;

PROMPT >>> 7. OC creadas en EBS: líneas, distribución y vínculo con la SC
SELECT ph.segment1 oc, pl.line_num, SUBSTR(pl.item_description, 1, 40) item_description,
       pl.unit_meas_lookup_code uom, pl.quantity, pl.unit_price,
       prh.segment1 sc, prl.line_num sc_linea, pd.destination_type_code destino, pd.code_combination_id ccid
  FROM bolinf.xx_src_po_headers x, po_headers_all ph, po_lines_all pl, po_line_locations_all pll,
       po_distributions_all pd, po_requisition_lines_all prl, po_requisition_headers_all prh
 WHERE x.sourced_po_id IS NOT NULL
   AND ph.po_header_id = x.ebs_po_header_id
   AND pl.po_header_id = ph.po_header_id
   AND pll.po_line_id = pl.po_line_id
   AND pd.line_location_id = pll.line_location_id
   AND prl.line_location_id(+) = pll.line_location_id
   AND prh.requisition_header_id(+) = prl.requisition_header_id
 ORDER BY ph.segment1, pl.line_num;

PROMPT >>> 8. Lo que vería Cisb (XX_SRC_PO_RESULT_V)
SELECT sourced_po_id, sourced_code code, process_status, ebs_segment1 oc, ebs_auth_status, accion_pendiente, error_message
  FROM bolinf.xx_src_po_result_v
 WHERE sourced_po_id IS NOT NULL
 ORDER BY sourced_po_id;

PROMPT >>> 9. Aprobación: estado de la OC y del workflow POAPPRV (con APROBAR = Y la OC debe quedar IN PROCESS o APPROVED)
SELECT x.code, x.ebs_segment1 oc, ph.authorization_status, x.wf_item_key, w.begin_date, w.end_date,
       SUBSTR(x.error_message, 1, 120) error_message
  FROM bolinf.xx_src_po_headers x, po_headers_all ph, wf_items w
 WHERE x.ebs_po_header_id IS NOT NULL
   AND ph.po_header_id = x.ebs_po_header_id
   AND w.item_type(+) = 'POAPPRV'
   AND w.item_key(+)  = x.wf_item_key
 ORDER BY x.ebs_segment1;

PROMPT >>> 10. Aprobación: errores del workflow (debe volver vacío)
SELECT s.item_key, a.process_name, a.activity_name, s.activity_status, SUBSTR(s.error_message, 1, 200) error_message
  FROM bolinf.xx_src_po_headers x, wf_item_activity_statuses s, wf_process_activities a
 WHERE s.item_type = 'POAPPRV'
   AND s.item_key  = x.wf_item_key
   AND s.activity_status = 'ERROR'
   AND a.instance_id = s.process_activity;

PROMPT >>> 11. Aprobación: a quién le llegó la notificación
SELECT x.ebs_segment1 oc, n.recipient_role, n.status, n.begin_date, SUBSTR(n.subject, 1, 120) asunto
  FROM bolinf.xx_src_po_headers x, wf_item_activity_statuses s, wf_notifications n
 WHERE s.item_type = 'POAPPRV'
   AND s.item_key  = x.wf_item_key
   AND n.notification_id = s.notification_id
 ORDER BY n.begin_date;

PROMPT >>> 12. PDF de las OC aprobadas (XXPOCSTD -> XX_SRC_PO_PDF_V)
SELECT h.code, h.ebs_segment1 oc, h.ebs_auth_status, h.pdf_status, h.pdf_request_id,
       cr.phase_code, cr.status_code, h.pdf_file_name, DBMS_LOB.getlength(h.pdf_blob) pdf_bytes,
       SUBSTR(h.pdf_error, 1, 120) pdf_error
  FROM bolinf.xx_src_po_headers h, fnd_concurrent_requests cr
 WHERE h.ebs_po_header_id IS NOT NULL
   AND cr.request_id(+) = h.pdf_request_id
 ORDER BY h.ebs_segment1;

PROMPT ===== FIN =====
SPOOL OFF
