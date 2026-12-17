/*==============================================================================
  Script: xx_crea_site_concurso_vicentin.sql  (v2)
  Objetivo: Para cada fila PENDIENTE de bolinf.xx_concurso_vic_sites
            (CUIT + legajo), ubicar el site PRIMARIO del proveedor en Vicentin
            (org_id 83), copiar sus atributos a un site nuevo y cambiar:
              - vendor_site_code        = legajo (new_site_code)
              - pay_group_lookup_code   = PROV_CONCURSO
              - accts_pay_code_combination_id = 01.30101014.00.00000.0000.00
              - metodo de pago default  = Electronico (via IBY, paso 2 de cada fila)

  Antes de correr:
  - Tabla staging creada y cargada: xx_crea_tabla_staging_concurso_vic.sql y
    xx_carga_staging_concurso_vic.sql (la tabla debe tener pmt_estado).
  - PROV_CONCURSO cargado en la lookup PAY GROUP.
  - Validar primero en TAAA1I antes de PAAA1I.

  Notas:
  - Solo CREA sites nuevos; no modifica el primario ni ningun site existente.
    No reasigna facturas/pagos.
  - Site primario = primary_pay_site_flag = 'Y' en org 83. Si no hay, fallback
    al pay site mas viejo, marcado "REVISAR" en el mensaje.
  - Sin COMMIT: revisar estado / pmt_estado y confirmar a mano.
  - Domicilio: cada site nuevo recibe una location propia (copia de la direccion
    del site de origen) y la API crea su party site; no queda colgado del domicilio
    del site primario.
  - Estados: OK | OK_PMT_ERR (site creado, fallo metodo de pago: reintentar con
    xx_set_pmt_method_concurso_vic.sql) | OK_USO_ERR (fallo copiar usos del domicilio) |
    ERROR | OMITIDO.
==============================================================================*/
-- 2) Bloque principal --------------------------------------------------------
SET SERVEROUTPUT ON SIZE UNLIMITED;

DECLARE

  c_org_id       CONSTANT NUMBER := 83;      -- Vicentin
  c_user_id      CONSTANT NUMBER := &&p_user_id;
  c_resp_id      CONSTANT NUMBER := 50264;
  c_resp_appl_id CONSTANT NUMBER := 7004;      -- AP
  c_cuenta_gl    CONSTANT VARCHAR2(60) := '01.30101014.00.00000.0000.00';
  c_ledger_id    CONSTANT NUMBER := 7001;     -- PES primario (ver overview del proyecto)

  l_ccid              gl_code_combinations.code_combination_id%TYPE;
  l_vendor_id          ap_suppliers.vendor_id%TYPE;
  l_site_row           ap_supplier_sites_all%ROWTYPE;
  l_es_fallback        VARCHAR2(1) := 'N';  -- 'Y'/'N' en vez de BOOLEAN: BOOLEAN no es valido dentro de sentencias SQL (UPDATE/CASE)

  l_vendor_site_rec    ap_vendor_pub_pkg.r_vendor_site_rec_type;
  l_return_status      VARCHAR2(1);
  l_msg_count          NUMBER;
  l_msg_data           VARCHAR2(2000);
  l_vendor_site_id     NUMBER;
  l_party_site_id      NUMBER;
  l_location_id        NUMBER;

  l_existe             NUMBER;
  l_err_msg            VARCHAR2(2000);

  -- Para el metodo de pago (IBY)
  c_pmt_method         CONSTANT VARCHAR2(30) := 'Electronico';
  l_payee              iby_external_payees_all%ROWTYPE;
  l_pmt_rec            iby_disbursement_setup_pub.external_payee_rec_type;
  l_pmt_tab            iby_disbursement_setup_pub.external_payee_tab_type;
  l_pmt_id_tab         iby_disbursement_setup_pub.ext_payee_id_tab_type;
  l_pmt_status_tab     iby_disbursement_setup_pub.ext_payee_update_tab_type;
  l_pmt_ret            VARCHAR2(10);
  l_pmt_cnt            NUMBER;
  l_pmt_data           VARCHAR2(4000);
  l_pmt_msg            VARCHAR2(500);
  l_pmt_ok             VARCHAR2(1);
  l_vendor_site_rec_vacio ap_vendor_pub_pkg.r_vendor_site_rec_type;

  -- Domicilio nuevo (location propia por cada site de concurso)
  l_loc_src            hz_locations%ROWTYPE;
  l_loc_rec            hz_location_v2pub.location_rec_type;
  l_new_location_id    NUMBER;
  l_loc_ret            VARCHAR2(1);
  l_loc_cnt            NUMBER;
  l_loc_msg            VARCHAR2(2000);
  l_party_id           ap_suppliers.party_id%TYPE;
  l_ps_rec             hz_party_site_v2pub.party_site_rec_type;
  l_new_party_site_id  NUMBER;
  l_ps_number          VARCHAR2(60);
  l_use_rec            hz_party_site_v2pub.party_site_use_rec_type;
  l_use_id             NUMBER;
  l_uso_ok             VARCHAR2(1);
  l_uso_msg            VARCHAR2(2000);

  e_no_vendor          EXCEPTION;
  e_no_site            EXCEPTION;
  e_no_ccid            EXCEPTION;

  -- Cursor: site de ORIGEN = site con Domicilio Legal = 'Y' (global_attribute17) en Vicentin (org_id 83).
  -- Si hay varios: activo primero, luego el de factura mas reciente, luego el mas viejo.
  CURSOR c_site_primario(p_vendor_id NUMBER) IS
    SELECT *
      FROM ap_supplier_sites_all s
     WHERE s.vendor_id = p_vendor_id
       AND s.org_id    = c_org_id
       AND s.global_attribute17 = 'Y'
     ORDER BY CASE WHEN s.inactive_date IS NULL OR s.inactive_date > SYSDATE THEN 0 ELSE 1 END,
              (SELECT MAX(i.invoice_date) FROM ap_invoices_all i
                WHERE i.vendor_site_id = s.vendor_site_id) DESC NULLS LAST,
              s.vendor_site_id
    FETCH FIRST 1 ROW ONLY;

  -- Fallback si ninguno tiene Domicilio Legal = 'Y': primario de pago, si no el pay site activo mas viejo
  CURSOR c_site_fallback(p_vendor_id NUMBER) IS
    SELECT *
      FROM ap_supplier_sites_all
     WHERE vendor_id = p_vendor_id
       AND org_id    = c_org_id
       AND pay_site_flag = 'Y'
       AND (inactive_date IS NULL OR inactive_date > SYSDATE)
     ORDER BY CASE WHEN primary_pay_site_flag = 'Y' THEN 0 ELSE 1 END, vendor_site_id ASC
    FETCH FIRST 1 ROW ONLY;

BEGIN
begin
  dbms_session.set_nls ('NLS_TERRITORY', '"ARGENTINA"');
    dbms_session.set_nls ('NLS_LANGUAGE', '"LATIN AMERICAN SPANISH"');
    mo_global.init('SQLAP');
  mo_global.set_policy_context('S', c_org_id);
  fnd_global.apps_initialize(
      user_id      => c_user_id,
      resp_id      => c_resp_id,
      resp_appl_id => c_resp_appl_id
  );  
end;
  -- CCID de la cuenta contable nueva, una sola vez (es igual para todos)
  BEGIN
    SELECT gcck.code_combination_id
      INTO l_ccid
      FROM gl_code_combinations_kfv gcck
     WHERE gcck.concatenated_segments = c_cuenta_gl
       AND gcck.chart_of_accounts_id = (SELECT chart_of_accounts_id FROM gl_ledgers WHERE ledger_id = c_ledger_id);
  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      RAISE e_no_ccid;
  END;

  FOR r IN (
    SELECT rowid r_rowid, segment1, new_site_code, pay_group_lookup_code
      FROM bolinf.xx_concurso_vic_sites
     WHERE estado = 'PENDIENTE'
  ) LOOP

    BEGIN

      l_es_fallback := 'N';
      l_vendor_site_rec := l_vendor_site_rec_vacio;  -- record limpio en cada fila
      l_new_location_id := NULL;
      l_new_party_site_id := NULL;

      -- Sin codigo de site nuevo o grupo de pago todavia -> se salta
      IF r.new_site_code IS NULL OR r.pay_group_lookup_code IS NULL THEN
        UPDATE bolinf.xx_concurso_vic_sites
           SET mensaje = 'Falta new_site_code y/o pay_group_lookup_code, no se procesa'
         WHERE rowid = r.r_rowid;
        CONTINUE;
      END IF;

      -- Vendor
      BEGIN
        SELECT vendor_id INTO l_vendor_id
          FROM ap_suppliers
         WHERE segment1 = r.segment1;
      EXCEPTION
        WHEN NO_DATA_FOUND THEN RAISE e_no_vendor;
      END;

      -- Site primario (con fallback si no hay ninguno flageado)
      OPEN c_site_primario(l_vendor_id);
      FETCH c_site_primario INTO l_site_row;
      IF c_site_primario%NOTFOUND THEN
        CLOSE c_site_primario;
        OPEN c_site_fallback(l_vendor_id);
        FETCH c_site_fallback INTO l_site_row;
        IF c_site_fallback%NOTFOUND THEN
          CLOSE c_site_fallback;
          RAISE e_no_site;
        END IF;
        CLOSE c_site_fallback;
        l_es_fallback := 'Y';
      ELSE
        CLOSE c_site_primario;
      END IF;

      -- Evitar duplicar si ya se creo antes
      SELECT COUNT(*) INTO l_existe
        FROM ap_supplier_sites_all
       WHERE vendor_id = l_vendor_id
         AND org_id    = c_org_id
         AND vendor_site_code = r.new_site_code;

      IF l_existe > 0 THEN
        UPDATE bolinf.xx_concurso_vic_sites
           SET estado = 'OMITIDO', mensaje = 'Ya existe site ' || r.new_site_code || ' para este vendor'
         WHERE rowid = r.r_rowid;
        CONTINUE;
      END IF;

      -- Armado del record, copiando del site primario y pisando lo que cambia
      l_vendor_site_rec.vendor_id        := l_vendor_id;
      l_vendor_site_rec.vendor_site_code := r.new_site_code;
      l_vendor_site_rec.org_id           := c_org_id;

      -- Direccion / contacto (copiado del site primario)
      l_vendor_site_rec.address_line1    := l_site_row.address_line1;
      l_vendor_site_rec.address_line2    := l_site_row.address_line2;
      l_vendor_site_rec.address_line3    := l_site_row.address_line3;
      l_vendor_site_rec.city             := l_site_row.city;
      l_vendor_site_rec.state            := l_site_row.state;
      l_vendor_site_rec.zip              := l_site_row.zip;
      l_vendor_site_rec.province         := l_site_row.province;
      l_vendor_site_rec.country          := l_site_row.country;
      l_vendor_site_rec.area_code        := l_site_row.area_code;
      l_vendor_site_rec.phone            := l_site_row.phone;
      l_vendor_site_rec.email_address    := l_site_row.email_address;

      -- Terminos / moneda (copiado)
      l_vendor_site_rec.terms_id                  := l_site_row.terms_id;
      -- payment_method_lookup_code no existe en r_vendor_site_rec_type: el metodo
      -- de pago (Electronico) se asigna despues via IBY, ver abajo.
      l_vendor_site_rec.invoice_currency_code      := l_site_row.invoice_currency_code;
      l_vendor_site_rec.payment_currency_code      := l_site_row.payment_currency_code;
      l_vendor_site_rec.terms_date_basis           := l_site_row.terms_date_basis;
      l_vendor_site_rec.pay_date_basis_lookup_code := l_site_row.pay_date_basis_lookup_code;
      l_vendor_site_rec.always_take_disc_flag      := l_site_row.always_take_disc_flag;

      -- FOB / flete (copiado, por si compran algo bajo este site)
      l_vendor_site_rec.freight_terms_lookup_code  := l_site_row.freight_terms_lookup_code;
      l_vendor_site_rec.fob_lookup_code            := l_site_row.fob_lookup_code;
      l_vendor_site_rec.ship_via_lookup_code       := l_site_row.ship_via_lookup_code;

      -- Flags operativos
      l_vendor_site_rec.purchasing_site_flag := 'N';   -- concurso: solo Pago (definido con Nora)
      l_vendor_site_rec.pay_site_flag        := 'Y';

      -- Flexfield global Argentina: Domicilio Legal = 'N' en los sites de concurso
      -- (el contexto se toma del site de origen; el resto de los global_attribute no se copia)
      l_vendor_site_rec.global_attribute_category := l_site_row.global_attribute_category;
      l_vendor_site_rec.global_attribute17        := 'N';
      l_vendor_site_rec.rfq_only_site_flag   := l_site_row.rfq_only_site_flag;

      -- Holds (copiado tal cual esta en el site primario)
      l_vendor_site_rec.hold_all_payments_flag       := l_site_row.hold_all_payments_flag;
      l_vendor_site_rec.hold_unmatched_invoices_flag := l_site_row.hold_unmatched_invoices_flag;
      l_vendor_site_rec.hold_future_payments_flag    := l_site_row.hold_future_payments_flag;

      -- Domicilio NUEVO: se crea una location propia con la misma direccion fisica del
      -- site de origen, para que el site de concurso NO quede colgado del domicilio
      -- (party site) del site que se usa de base. La API crea el party site nuevo.
      BEGIN
        SELECT * INTO l_loc_src FROM hz_locations WHERE location_id = l_site_row.location_id;
      EXCEPTION
        WHEN NO_DATA_FOUND THEN
          UPDATE bolinf.xx_concurso_vic_sites
             SET estado = 'ERROR', mensaje = 'El site de origen no tiene location en hz_locations'
           WHERE rowid = r.r_rowid;
          DBMS_OUTPUT.PUT_LINE(r.segment1 || ': ERROR -> el site de origen no tiene location');
          CONTINUE;
      END;

      l_loc_rec.country        := l_loc_src.country;
      l_loc_rec.address1       := l_loc_src.address1;
      l_loc_rec.address2       := l_loc_src.address2;
      l_loc_rec.address3       := l_loc_src.address3;
      l_loc_rec.address4       := l_loc_src.address4;
      l_loc_rec.city           := l_loc_src.city;
      l_loc_rec.postal_code    := l_loc_src.postal_code;
      l_loc_rec.state          := l_loc_src.state;
      l_loc_rec.province       := l_loc_src.province;
      l_loc_rec.county         := l_loc_src.county;
      l_loc_rec.address_style  := l_loc_src.address_style;
      l_loc_rec.created_by_module := 'AP_SUPPLIERS_API';

      hz_location_v2pub.create_location(
          p_init_msg_list => fnd_api.g_true,
          p_location_rec  => l_loc_rec,
          x_location_id   => l_new_location_id,
          x_return_status => l_loc_ret,
          x_msg_count     => l_loc_cnt,
          x_msg_data      => l_loc_msg);

      IF l_loc_ret <> fnd_api.g_ret_sts_success THEN
        UPDATE bolinf.xx_concurso_vic_sites
           SET estado = 'ERROR', mensaje = SUBSTR('Error creando domicilio nuevo: ' || l_loc_msg, 1, 2000)
         WHERE rowid = r.r_rowid;
        DBMS_OUTPUT.PUT_LINE(r.segment1 || ': ERROR creando domicilio -> ' || l_loc_msg);
        CONTINUE;
      END IF;

      -- Party site (domicilio del proveedor) propio, sobre la location nueva.
      -- Si solo se pasa location_id, la API crea el site SIN party site.
      SELECT party_id INTO l_party_id FROM ap_suppliers WHERE vendor_id = l_vendor_id;

      l_ps_rec.party_id                := l_party_id;
      l_ps_rec.location_id             := l_new_location_id;
      l_ps_rec.party_site_name         := r.new_site_code;
      l_ps_rec.identifying_address_flag := 'N';
      l_ps_rec.created_by_module       := 'AP_SUPPLIERS_API';

      hz_party_site_v2pub.create_party_site(
          p_init_msg_list     => fnd_api.g_true,
          p_party_site_rec    => l_ps_rec,
          x_party_site_id     => l_new_party_site_id,
          x_party_site_number => l_ps_number,
          x_return_status     => l_loc_ret,
          x_msg_count         => l_loc_cnt,
          x_msg_data          => l_loc_msg);

      IF l_loc_ret <> fnd_api.g_ret_sts_success THEN
        UPDATE bolinf.xx_concurso_vic_sites
           SET estado = 'ERROR', mensaje = SUBSTR('Error creando party site nuevo: ' || l_loc_msg, 1, 2000)
         WHERE rowid = r.r_rowid;
        DBMS_OUTPUT.PUT_LINE(r.segment1 || ': ERROR creando party site -> ' || l_loc_msg);
        CONTINUE;
      END IF;

      l_vendor_site_rec.location_id   := l_new_location_id;
      l_vendor_site_rec.party_site_id := l_new_party_site_id;

      -- Lo que CAMBIA respecto al site primario
      l_vendor_site_rec.accts_pay_code_combination_id := l_ccid;
      l_vendor_site_rec.pay_group_lookup_code          := r.pay_group_lookup_code;

      ap_vendor_pub_pkg.create_vendor_site(
          p_api_version      => 1.0,
          p_init_msg_list    => fnd_api.g_true,
          p_commit           => fnd_api.g_false,
          p_validation_level => fnd_api.g_valid_level_full,
          p_vendor_site_rec  => l_vendor_site_rec,
          x_vendor_site_id   => l_vendor_site_id,
          x_party_site_id    => l_party_site_id,
          x_location_id      => l_location_id,
          x_return_status    => l_return_status,
          x_msg_count        => l_msg_count,
          x_msg_data         => l_msg_data
      );

      IF l_return_status = fnd_api.g_ret_sts_success THEN

        -- Paso 1b: uso Pago del domicilio, copiado del domicilio del site de origen
        l_uso_ok := 'Y';
        FOR u IN (SELECT site_use_type, primary_per_type
                    FROM hz_party_site_uses
                   WHERE party_site_id = l_site_row.party_site_id
                     AND site_use_type = 'PAY'   -- solo Pago (definido con Nora)
                     AND status = 'A') LOOP
          l_use_rec := NULL;
          l_use_rec.party_site_id     := l_new_party_site_id;
          l_use_rec.site_use_type     := u.site_use_type;
          l_use_rec.primary_per_type  := u.primary_per_type;
          l_use_rec.created_by_module := 'AP_SUPPLIERS_API';
          hz_party_site_v2pub.create_party_site_use(
              p_init_msg_list       => fnd_api.g_true,
              p_party_site_use_rec  => l_use_rec,
              x_party_site_use_id   => l_use_id,
              x_return_status       => l_loc_ret,
              x_msg_count           => l_loc_cnt,
              x_msg_data            => l_loc_msg);
          IF l_loc_ret <> fnd_api.g_ret_sts_success THEN
            l_uso_ok  := 'N';
            l_uso_msg := SUBSTR('Error creando uso ' || u.site_use_type || ' del domicilio: ' || l_loc_msg, 1, 500);
          END IF;
        END LOOP;

        -- Paso 2: metodo de pago default = Electronico (IBY), mismo payee del site nuevo
        l_pmt_ok := 'N';
        BEGIN
          l_pmt_tab.DELETE; l_pmt_id_tab.DELETE; l_pmt_status_tab.DELETE;

          SELECT * INTO l_payee
            FROM iby_external_payees_all
           WHERE supplier_site_id = l_vendor_site_id
             AND payment_function = 'PAYABLES_DISB';

          l_pmt_rec.payee_party_id      := l_payee.payee_party_id;
          l_pmt_rec.payment_function    := l_payee.payment_function;
          l_pmt_rec.exclusive_pay_flag  := l_payee.exclusive_payment_flag;
          l_pmt_rec.payee_party_site_id := l_payee.party_site_id;
          l_pmt_rec.supplier_site_id    := l_payee.supplier_site_id;
          l_pmt_rec.payer_org_id        := l_payee.org_id;
          l_pmt_rec.payer_org_type      := l_payee.org_type;
          l_pmt_rec.default_pmt_method  := c_pmt_method;   -- <== el cambio
          l_pmt_rec.ece_tp_loc_code     := l_payee.ece_tp_location_code;
          l_pmt_rec.bank_charge_bearer  := l_payee.bank_charge_bearer;
          l_pmt_rec.bank_instr1_code    := l_payee.bank_instruction1_code;
          l_pmt_rec.bank_instr2_code    := l_payee.bank_instruction2_code;
          l_pmt_rec.bank_instr_detail   := l_payee.bank_instruction_details;
          l_pmt_rec.pay_reason_code     := l_payee.payment_reason_code;
          l_pmt_rec.pay_reason_com      := l_payee.payment_reason_comments;
          l_pmt_rec.inactive_date       := l_payee.inactive_date;
          l_pmt_rec.pay_message1        := l_payee.payment_text_message1;
          l_pmt_rec.pay_message2        := l_payee.payment_text_message2;
          l_pmt_rec.pay_message3        := l_payee.payment_text_message3;
          l_pmt_rec.delivery_channel    := l_payee.delivery_channel_code;
          l_pmt_rec.settlement_priority := l_payee.settlement_priority;
          l_pmt_rec.remit_advice_delivery_method := l_payee.remit_advice_delivery_method;
          l_pmt_rec.remit_advice_email  := l_payee.remit_advice_email;
          l_pmt_rec.remit_advice_fax    := l_payee.remit_advice_fax;

          l_pmt_tab(1)                  := l_pmt_rec;
          l_pmt_id_tab(1).ext_payee_id  := l_payee.ext_payee_id;

          iby_disbursement_setup_pub.update_external_payee(
            p_api_version          => 1.0,
            p_init_msg_list        => fnd_api.g_true,
            p_ext_payee_tab        => l_pmt_tab,
            p_ext_payee_id_tab     => l_pmt_id_tab,
            x_return_status        => l_pmt_ret,
            x_msg_count            => l_pmt_cnt,
            x_msg_data             => l_pmt_data,
            x_ext_payee_status_tab => l_pmt_status_tab);

          IF l_pmt_ret = fnd_api.g_ret_sts_success THEN
            l_pmt_ok  := 'Y';
            l_pmt_msg := 'PMT OK: ' || c_pmt_method;
            -- Solo Electronico (definido con Nora): se inactivan los demas metodos del payee (ej. Cheque)
            UPDATE iby_ext_party_pmt_mthds
               SET inactive_date = TRUNC(SYSDATE) - 1,
                   primary_flag = 'N',
                   last_update_date = SYSDATE,
                   last_updated_by = c_user_id
             WHERE ext_pmt_party_id = l_payee.ext_payee_id
               AND payment_method_code <> c_pmt_method
               AND (inactive_date IS NULL OR inactive_date > SYSDATE);
          ELSE
            l_pmt_msg := 'PMT ERROR: ' || SUBSTR(l_pmt_data,1,300);
            IF l_pmt_status_tab.COUNT > 0 THEN
              l_pmt_msg := SUBSTR(l_pmt_msg || ' / ' || l_pmt_status_tab(1).payee_update_msg, 1, 500);
            END IF;
          END IF;
        EXCEPTION
          WHEN NO_DATA_FOUND THEN
            l_pmt_msg := 'PMT ERROR: el site no tiene fila en iby_external_payees_all';
          WHEN OTHERS THEN
            l_err_msg := SQLERRM;
            l_pmt_msg := 'PMT ERROR: ' || SUBSTR(l_err_msg, 1, 450);
        END;

        UPDATE bolinf.xx_concurso_vic_sites
           SET estado = CASE WHEN l_pmt_ok <> 'Y' THEN 'OK_PMT_ERR'
                             WHEN l_uso_ok <> 'Y' THEN 'OK_USO_ERR'
                             ELSE 'OK' END,
               vendor_site_id_creado = l_vendor_site_id,
               site_primario_usado = l_site_row.vendor_site_code,
               pmt_estado = l_pmt_msg,
               mensaje = SUBSTR('Creado OK' || CASE WHEN l_es_fallback = 'Y' THEN ' (origen por fallback, ningun site con Domicilio Legal = Y -- REVISAR)' ELSE '' END
                                || CASE WHEN l_uso_ok <> 'Y' THEN ' | ' || l_uso_msg ELSE '' END, 1, 2000)
         WHERE rowid = r.r_rowid;
        DBMS_OUTPUT.PUT_LINE(r.segment1 || ': site ' || r.new_site_code || ' creado a partir de ' || l_site_row.vendor_site_code || ', vendor_site_id=' || l_vendor_site_id || ' | ' || l_pmt_msg || CASE WHEN l_uso_ok <> 'Y' THEN ' | ' || l_uso_msg ELSE '' END);
      ELSE
        UPDATE bolinf.xx_concurso_vic_sites
           SET estado = 'ERROR', mensaje = SUBSTR(l_msg_data, 1, 2000)
         WHERE rowid = r.r_rowid;
        DBMS_OUTPUT.PUT_LINE(r.segment1 || ': ERROR -> ' || l_msg_data);
      END IF;

    EXCEPTION
      WHEN e_no_vendor THEN
        UPDATE bolinf.xx_concurso_vic_sites SET estado = 'ERROR', mensaje = 'CUIT no encontrado en ap_suppliers' WHERE rowid = r.r_rowid;
        DBMS_OUTPUT.PUT_LINE(r.segment1 || ': ERROR -> CUIT no encontrado');
      WHEN e_no_site THEN
        UPDATE bolinf.xx_concurso_vic_sites SET estado = 'ERROR', mensaje = 'No se encontro site primario ni pay site en org_id 83 para este vendor' WHERE rowid = r.r_rowid;
        DBMS_OUTPUT.PUT_LINE(r.segment1 || ': ERROR -> sin site primario ni pay site');
      WHEN OTHERS THEN
        l_err_msg := SQLERRM;  -- SQLERRM no se puede usar directo dentro de una sentencia SQL
        UPDATE bolinf.xx_concurso_vic_sites SET estado = 'ERROR', mensaje = SUBSTR(l_err_msg, 1, 2000) WHERE rowid = r.r_rowid;
        DBMS_OUTPUT.PUT_LINE(r.segment1 || ': ERROR -> ' || SUBSTR(l_err_msg, 1, 200));
    END;

  END LOOP;

  -- Revisar bolinf.xx_concurso_vic_sites (columnas estado/mensaje/site_primario_usado)
  -- antes de decidir
  -- COMMIT;
  -- ROLLBACK;

EXCEPTION
  WHEN e_no_ccid THEN
    DBMS_OUTPUT.PUT_LINE('No se encontro code_combination_id para ' || c_cuenta_gl || ' -- verificar ledger_id/chart_of_accounts_id');
    RAISE;
END;
/

-- 3) Verificacion post-corrida ----------------------------------------------
SELECT segment1, new_site_code, estado, vendor_site_id_creado, site_primario_usado, pmt_estado, mensaje
  FROM bolinf.xx_concurso_vic_sites
 WHERE estado <> 'PENDIENTE' OR mensaje IS NOT NULL
 ORDER BY segment1, new_site_code;

-- Site creado vs. primario (cuenta, pay group, terminos)
SELECT s.vendor_site_id, s.vendor_site_code, s.pay_group_lookup_code, s.terms_id,
       gcc.concatenated_segments cuenta_pasivo, s.primary_pay_site_flag
  FROM ap_supplier_sites_all s, gl_code_combinations_kfv gcc, bolinf.xx_concurso_vic_sites x
 WHERE gcc.code_combination_id(+) = s.accts_pay_code_combination_id
   AND s.vendor_site_id IN (x.vendor_site_id_creado)
 ORDER BY s.vendor_site_id;

-- Domicilio: cada site de concurso debe tener su propio party_site/location (y uso Pago)
SELECT x.segment1, x.new_site_code, s.vendor_site_id, s.party_site_id, s.location_id,
       o.party_site_id party_site_origen, o.location_id location_origen, ps.party_site_name, ps.status,
       (SELECT LISTAGG(u.site_use_type, ',') WITHIN GROUP (ORDER BY u.site_use_type)
          FROM hz_party_site_uses u WHERE u.party_site_id = s.party_site_id AND u.status = 'A') usos
  FROM bolinf.xx_concurso_vic_sites x, ap_supplier_sites_all s, ap_supplier_sites_all o, hz_party_sites ps
 WHERE s.vendor_site_id = x.vendor_site_id_creado
   AND o.vendor_id(+) = s.vendor_id AND o.org_id(+) = s.org_id AND o.vendor_site_code(+) = x.site_primario_usado
   AND ps.party_site_id(+) = s.party_site_id
 ORDER BY x.segment1, x.new_site_code;

-- Metodo de pago que quedo en IBY
SELECT x.segment1, x.new_site_code, m.payment_method_code, m.primary_flag, m.inactive_date
  FROM bolinf.xx_concurso_vic_sites x, iby_external_payees_all p, iby_ext_party_pmt_mthds m
 WHERE p.supplier_site_id = x.vendor_site_id_creado
   AND m.ext_pmt_party_id = p.ext_payee_id
 ORDER BY x.segment1, x.new_site_code;


SELECT estado, COUNT(*) FROM bolinf.xx_concurso_vic_sites GROUP BY estado;

SELECT segment1, new_site_code, estado, site_primario_usado, pmt_estado, mensaje
  FROM bolinf.xx_concurso_vic_sites
 WHERE estado NOT IN ('OK','OMITIDO')
 ORDER BY estado, segment1;
 
 SELECT estado, COUNT(*) FROM bolinf.xx_concurso_vic_sites GROUP BY estado;

-- los que usaron fallback (no tenían Domicilio Legal = Y) o dieron problemas
SELECT segment1, new_site_code, estado, site_primario_usado, mensaje
  FROM bolinf.xx_concurso_vic_sites
 WHERE estado NOT IN ('OMITIDO') AND (estado <> 'OK' OR mensaje LIKE '%REVISAR%')
 ORDER BY estado, segment1;
 
 
 SELECT COUNT(*) total,
       SUM(CASE WHEN s.attribute6 = 'CONCURSO' THEN 1 ELSE 0 END)           attr6_ok,
       SUM(CASE WHEN s.global_attribute17 = 'N' THEN 1 ELSE 0 END)          domic_legal_n,
       SUM(CASE WHEN s.purchasing_site_flag = 'N' THEN 1 ELSE 0 END)        compra_n,
       SUM(CASE WHEN s.pay_group_lookup_code = 'PROV_CONCURSO' THEN 1 ELSE 0 END) paygroup_ok,
       SUM(CASE WHEN s.party_site_id IS NOT NULL THEN 1 ELSE 0 END)         con_party_site,
       SUM(CASE WHEN s.party_site_id IN (SELECT o.party_site_id FROM ap_supplier_sites_all o
                  WHERE o.vendor_id = s.vendor_id AND o.vendor_site_id <> s.vendor_site_id)
                THEN 1 ELSE 0 END)                                          party_site_compartido
  FROM bolinf.xx_concurso_vic_sites x, ap_supplier_sites_all s
 WHERE s.vendor_site_id = x.vendor_site_id_creado
   AND x.estado = 'OK' AND x.vendor_site_id_creado >= 1864828;
   
   
   SELECT vendor_site_code, attribute_category, attribute6
  FROM ap_supplier_sites_all
 WHERE vendor_site_id IN (1863825, 1863826);