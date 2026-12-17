/*==============================================================================
  Script: xx_fix_g2_party_site_concurso_vic.sql
  Objetivo: Reparar el site G2 (vendor_site_id 1863825) del CUIT 20128712543, creado
            sin party site (party_site_id NULL) pero con location propia (320903).
  Hace: 1) crea el party site sobre la location existente
        2) copia los usos (PAY / PURCHASING) del domicilio del site de origen (1819942)
        3) enlaza el site (ap_supplier_sites_all) y su payee IBY con el party site nuevo
  OJO: el paso 3 es un UPDATE directo (no hay API para enlazar un party site a un site
       ya creado). Es una reparacion puntual para TEST; el flujo normal (v2) ya crea
       el party site antes de crear el site. Sin COMMIT: revisar y confirmar a mano.
==============================================================================*/
-- Estado ANTES
SELECT vendor_site_id, vendor_site_code, party_site_id, location_id FROM ap_supplier_sites_all WHERE vendor_site_id = 1863825;
SELECT ext_payee_id, supplier_site_id, party_site_id, payee_party_id, payment_function FROM iby_external_payees_all WHERE supplier_site_id = 1863825;

SET SERVEROUTPUT ON SIZE UNLIMITED;

DECLARE
  c_org_id       CONSTANT NUMBER := 83;
  c_user_id      CONSTANT NUMBER := &&p_user_id;
  c_resp_id      CONSTANT NUMBER := 50264;
  c_resp_appl_id CONSTANT NUMBER := 7004;
  c_site_id      CONSTANT NUMBER := 1863825;   -- G2 a reparar
  c_site_origen  CONSTANT NUMBER := 1819942;   -- 25002007 (origen de los usos)

  l_site         ap_supplier_sites_all%ROWTYPE;
  l_origen       ap_supplier_sites_all%ROWTYPE;
  l_party_id     ap_suppliers.party_id%TYPE;
  l_ps_rec       hz_party_site_v2pub.party_site_rec_type;
  l_use_rec      hz_party_site_v2pub.party_site_use_rec_type;
  l_ps_id        NUMBER;
  l_ps_number    VARCHAR2(60);
  l_use_id       NUMBER;
  l_ret          VARCHAR2(1);
  l_cnt          NUMBER;
  l_msg          VARCHAR2(2000);
BEGIN
  dbms_session.set_nls ('NLS_TERRITORY', '"ARGENTINA"');
  dbms_session.set_nls ('NLS_LANGUAGE', '"LATIN AMERICAN SPANISH"');
  mo_global.init('SQLAP');
  mo_global.set_policy_context('S', c_org_id);
  fnd_global.apps_initialize(user_id => c_user_id, resp_id => c_resp_id, resp_appl_id => c_resp_appl_id);

  SELECT * INTO l_site   FROM ap_supplier_sites_all WHERE vendor_site_id = c_site_id;
  SELECT * INTO l_origen FROM ap_supplier_sites_all WHERE vendor_site_id = c_site_origen;

  IF l_site.party_site_id IS NOT NULL THEN
    DBMS_OUTPUT.PUT_LINE('El site ya tiene party_site_id=' || l_site.party_site_id || ' -- no se hace nada');
    RETURN;
  END IF;

  SELECT party_id INTO l_party_id FROM ap_suppliers WHERE vendor_id = l_site.vendor_id;

  -- 1) party site sobre la location existente
  l_ps_rec.party_id                 := l_party_id;
  l_ps_rec.location_id              := l_site.location_id;
  l_ps_rec.party_site_name          := l_site.vendor_site_code;
  l_ps_rec.identifying_address_flag := 'N';
  l_ps_rec.created_by_module        := 'AP_SUPPLIERS_API';
  hz_party_site_v2pub.create_party_site(
      p_init_msg_list     => fnd_api.g_true,
      p_party_site_rec    => l_ps_rec,
      x_party_site_id     => l_ps_id,
      x_party_site_number => l_ps_number,
      x_return_status     => l_ret,
      x_msg_count         => l_cnt,
      x_msg_data          => l_msg);
  IF l_ret <> fnd_api.g_ret_sts_success THEN
    DBMS_OUTPUT.PUT_LINE('ERROR creando party site: ' || l_msg);
    RETURN;
  END IF;
  DBMS_OUTPUT.PUT_LINE('Party site creado: ' || l_ps_id);

  -- 2) usos copiados del domicilio de origen
  FOR u IN (SELECT site_use_type, primary_per_type FROM hz_party_site_uses
             WHERE party_site_id = l_origen.party_site_id AND status = 'A') LOOP
    l_use_rec := NULL;
    l_use_rec.party_site_id     := l_ps_id;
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
    DBMS_OUTPUT.PUT_LINE('Uso ' || u.site_use_type || ': ' ||
                         CASE WHEN l_ret = fnd_api.g_ret_sts_success THEN 'OK' ELSE 'ERROR ' || l_msg END);
  END LOOP;

  -- 3) enlazar el site y su payee IBY con el party site nuevo
  UPDATE ap_supplier_sites_all
     SET party_site_id = l_ps_id,
         last_update_date = SYSDATE,
         last_updated_by = c_user_id
   WHERE vendor_site_id = c_site_id AND party_site_id IS NULL;

  UPDATE iby_external_payees_all
     SET party_site_id = l_ps_id,
         last_update_date = SYSDATE,
         last_updated_by = c_user_id
   WHERE supplier_site_id = c_site_id AND party_site_id IS NULL;

  DBMS_OUTPUT.PUT_LINE('Site y payee enlazados al party site ' || l_ps_id || ' (sin COMMIT)');
  -- COMMIT;   -- confirmar a mano, en esta misma sesion
END;
/

-- Estado DESPUES
SELECT s.vendor_site_id, s.vendor_site_code, s.party_site_id, s.location_id, ps.party_site_name, ps.status,
       (SELECT LISTAGG(u.site_use_type, ',') WITHIN GROUP (ORDER BY u.site_use_type)
          FROM hz_party_site_uses u WHERE u.party_site_id = s.party_site_id AND u.status = 'A') usos
  FROM ap_supplier_sites_all s, hz_party_sites ps
 WHERE ps.party_site_id(+) = s.party_site_id AND s.vendor_site_id = 1863825;
SELECT ext_payee_id, supplier_site_id, party_site_id FROM iby_external_payees_all WHERE supplier_site_id = 1863825;
