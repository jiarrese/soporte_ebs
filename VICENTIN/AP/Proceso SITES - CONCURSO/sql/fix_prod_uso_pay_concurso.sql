-- FIX PROD: crea el uso PAY en el party site de los sites de concurso que quedaron sin uso PAY activo (G722).
-- Correr en la MISMA pestana de TOAD del paso 2, antes del COMMIT. Sin COMMIT: revisar la salida y confirmar a mano.
-- Salida: salidas\fix_prod_uso_pay_concurso.txt
SET ECHO OFF
SET FEEDBACK OFF
SET VERIFY OFF
SET DEFINE OFF
SET TIMING OFF
SET SQLBLANKLINES ON
SET TRIMSPOOL ON
SET LINESIZE 300
SET PAGESIZE 5000
SET HEADING ON
SET COLSEP ";"
SET SERVEROUTPUT ON SIZE UNLIMITED
WHENEVER SQLERROR CONTINUE
SPOOL "D:\soporte_ebs\VICENTIN\AP\Proceso SITES - CONCURSO\salidas\fix_prod_uso_pay_concurso.txt"

PROMPT >>> 1) Crear uso PAY
DECLARE
  c_org_id       CONSTANT NUMBER := 83;
  c_user_id      CONSTANT NUMBER := 1095;
  c_resp_id      CONSTANT NUMBER := 50264;
  c_resp_appl_id CONSTANT NUMBER := 7004;
  l_use_rec  hz_party_site_v2pub.party_site_use_rec_type;
  l_use_id   NUMBER;
  l_ret      VARCHAR2(1);
  l_cnt      NUMBER;
  l_msg      VARCHAR2(2000);
  l_n        NUMBER := 0;
BEGIN
  dbms_session.set_nls ('NLS_TERRITORY', '"ARGENTINA"');
  dbms_session.set_nls ('NLS_LANGUAGE', '"LATIN AMERICAN SPANISH"');
  mo_global.init('SQLAP');
  mo_global.set_policy_context('S', c_org_id);
  fnd_global.apps_initialize(user_id => c_user_id, resp_id => c_resp_id, resp_appl_id => c_resp_appl_id);

  FOR r IN (SELECT x.segment1, x.new_site_code, s.party_site_id
              FROM bolinf.xx_concurso_vic_sites x, ap_supplier_sites_all s
             WHERE s.vendor_site_id = x.vendor_site_id_creado
               AND NOT EXISTS (SELECT 1 FROM hz_party_site_uses u
                                WHERE u.party_site_id = s.party_site_id AND u.site_use_type = 'PAY' AND u.status = 'A')) LOOP
    l_use_rec := NULL;
    l_use_rec.party_site_id     := r.party_site_id;
    l_use_rec.site_use_type     := 'PAY';
    l_use_rec.created_by_module := 'AP_SUPPLIERS_API';
    hz_party_site_v2pub.create_party_site_use(
        p_init_msg_list      => fnd_api.g_true,
        p_party_site_use_rec => l_use_rec,
        x_party_site_use_id  => l_use_id,
        x_return_status      => l_ret,
        x_msg_count          => l_cnt,
        x_msg_data           => l_msg);
    l_n := l_n + 1;
    DBMS_OUTPUT.PUT_LINE(r.segment1 || ' / ' || r.new_site_code || ' uso PAY: ' ||
                         CASE WHEN l_ret = fnd_api.g_ret_sts_success THEN 'OK' ELSE 'ERROR ' || l_msg END);
  END LOOP;
  DBMS_OUTPUT.PUT_LINE('Sites procesados: ' || l_n);
END;
/

PROMPT >>> 2) Verificacion: sites de concurso SIN uso PAY activo (debe salir vacio)
SELECT x.segment1, x.new_site_code, s.vendor_site_id, s.party_site_id
  FROM bolinf.xx_concurso_vic_sites x, ap_supplier_sites_all s
 WHERE s.vendor_site_id = x.vendor_site_id_creado
   AND NOT EXISTS (SELECT 1 FROM hz_party_site_uses u WHERE u.party_site_id = s.party_site_id AND u.site_use_type = 'PAY' AND u.status = 'A');

PROMPT >>> 3) Usos de G722
SELECT u.party_site_id, u.site_use_type, u.status, u.primary_per_type FROM hz_party_site_uses u WHERE u.party_site_id = 4216514;

PROMPT ===== FIN =====
SPOOL OFF
