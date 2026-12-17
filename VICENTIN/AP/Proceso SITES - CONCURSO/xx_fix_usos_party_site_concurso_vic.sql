/*==============================================================================
  Script: xx_fix_usos_party_site_concurso_vic.sql
  Objetivo: Para sites de concurso ya creados (staging estado OK / OK_USO_ERR) cuyo
            domicilio (party site) no tiene usos Pago/Compra, copiarlos del domicilio
            del site de origen (site_primario_usado). Sin COMMIT.
==============================================================================*/
SET SERVEROUTPUT ON SIZE UNLIMITED;

DECLARE
  c_org_id       CONSTANT NUMBER := 83;
  c_user_id      CONSTANT NUMBER := &&p_user_id;
  c_resp_id      CONSTANT NUMBER := 50264;
  c_resp_appl_id CONSTANT NUMBER := 7004;

  l_use_rec  hz_party_site_v2pub.party_site_use_rec_type;
  l_use_id   NUMBER;
  l_ret      VARCHAR2(1);
  l_cnt      NUMBER;
  l_msg      VARCHAR2(2000);
BEGIN
  dbms_session.set_nls ('NLS_TERRITORY', '"ARGENTINA"');
  dbms_session.set_nls ('NLS_LANGUAGE', '"LATIN AMERICAN SPANISH"');
  mo_global.init('SQLAP');
  mo_global.set_policy_context('S', c_org_id);
  fnd_global.apps_initialize(user_id => c_user_id, resp_id => c_resp_id, resp_appl_id => c_resp_appl_id);

  FOR r IN (SELECT x.segment1, x.new_site_code, s.party_site_id new_ps, o.party_site_id org_ps
              FROM bolinf.xx_concurso_vic_sites x,
                   ap_supplier_sites_all s,
                   ap_supplier_sites_all o
             WHERE x.estado IN ('OK', 'OK_USO_ERR')
               AND s.vendor_site_id = x.vendor_site_id_creado
               AND s.party_site_id IS NOT NULL
               AND o.vendor_id = s.vendor_id AND o.org_id = s.org_id
               AND o.vendor_site_code = x.site_primario_usado
               AND o.party_site_id <> s.party_site_id
               AND NOT EXISTS (SELECT 1 FROM hz_party_site_uses u
                                WHERE u.party_site_id = s.party_site_id AND u.status = 'A')) LOOP
    FOR u IN (SELECT site_use_type, primary_per_type FROM hz_party_site_uses
               WHERE party_site_id = r.org_ps AND status = 'A') LOOP
      l_use_rec := NULL;
      l_use_rec.party_site_id     := r.new_ps;
      l_use_rec.site_use_type     := u.site_use_type;
      l_use_rec.primary_per_type  := u.primary_per_type;
      l_use_rec.created_by_module := 'AP_SUPPLIERS_API';
      hz_party_site_v2pub.create_party_site_use(
          p_init_msg_list      => fnd_api.g_true,
          p_party_site_use_rec => l_use_rec,
          x_party_site_use_id  => l_use_id,
          x_return_status      => l_ret,
          x_msg_count          => l_cnt,
          x_msg_data           => l_msg);
      DBMS_OUTPUT.PUT_LINE(r.segment1 || ' / ' || r.new_site_code || ' uso ' || u.site_use_type || ': ' ||
                           CASE WHEN l_ret = fnd_api.g_ret_sts_success THEN 'OK' ELSE 'ERROR ' || l_msg END);
    END LOOP;
  END LOOP;
  -- COMMIT;   -- confirmar a mano, en esta misma sesion
END;
/

SELECT x.segment1, x.new_site_code, s.party_site_id,
       (SELECT LISTAGG(u.site_use_type, ',') WITHIN GROUP (ORDER BY u.site_use_type)
          FROM hz_party_site_uses u WHERE u.party_site_id = s.party_site_id AND u.status = 'A') usos
  FROM bolinf.xx_concurso_vic_sites x, ap_supplier_sites_all s
 WHERE s.vendor_site_id = x.vendor_site_id_creado AND x.estado IN ('OK', 'OK_USO_ERR');
