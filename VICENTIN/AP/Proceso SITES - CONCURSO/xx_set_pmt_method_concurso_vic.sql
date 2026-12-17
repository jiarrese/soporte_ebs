/*==============================================================================
  Script: xx_set_pmt_method_concurso_vic.sql
  Objetivo: Dejar el metodo de pago 'Electronico' como default en los sites de
            concurso ya creados (staging estado = 'OK'), usando
            IBY_DISBURSEMENT_SETUP_PUB.UPDATE_EXTERNAL_PAYEE.
  Correr DESPUES de xx_crea_site_concurso_vicentin.sql (mismo usuario/sesion de
  prueba). Sin COMMIT: revisar resultado y confirmar a mano.
  Para no pisar otros datos del payee, se lee la fila actual de
  iby_external_payees_all y solo se cambia Default_Pmt_method.
==============================================================================*/

SET SERVEROUTPUT ON SIZE UNLIMITED;

DECLARE
  c_org_id       CONSTANT NUMBER := 83;
  c_user_id      CONSTANT NUMBER := &&p_user_id;
  c_resp_id      CONSTANT NUMBER := 50264;
  c_resp_appl_id CONSTANT NUMBER := 7004;
  c_pmt_method   CONSTANT VARCHAR2(30) := 'Electronico';

  l_payee        iby_external_payees_all%ROWTYPE;
  l_rec          iby_disbursement_setup_pub.external_payee_rec_type;
  l_tab          iby_disbursement_setup_pub.external_payee_tab_type;
  l_id_tab       iby_disbursement_setup_pub.ext_payee_id_tab_type;
  l_status_tab   iby_disbursement_setup_pub.ext_payee_update_tab_type;
  l_ret          VARCHAR2(10);
  l_cnt          NUMBER;
  l_data         VARCHAR2(4000);
  l_msg          VARCHAR2(2000);
  l_err          VARCHAR2(2000);
BEGIN
  dbms_session.set_nls ('NLS_TERRITORY', '"ARGENTINA"');
  dbms_session.set_nls ('NLS_LANGUAGE', '"LATIN AMERICAN SPANISH"');
  mo_global.init('SQLAP');
  mo_global.set_policy_context('S', c_org_id);
  fnd_global.apps_initialize(user_id => c_user_id, resp_id => c_resp_id, resp_appl_id => c_resp_appl_id);

  FOR r IN (SELECT rowid r_rowid, segment1, new_site_code, vendor_site_id_creado
              FROM bolinf.xx_concurso_vic_sites
             WHERE estado = 'OK' AND vendor_site_id_creado IS NOT NULL
               AND pmt_estado IS NULL) LOOP
    BEGIN
      l_tab.DELETE; l_id_tab.DELETE; l_status_tab.DELETE;

      SELECT * INTO l_payee
        FROM iby_external_payees_all
       WHERE supplier_site_id = r.vendor_site_id_creado
         AND payment_function = 'PAYABLES_DISB';

      l_rec.payee_party_id      := l_payee.payee_party_id;
      l_rec.payment_function    := l_payee.payment_function;
      l_rec.exclusive_pay_flag  := l_payee.exclusive_payment_flag;
      l_rec.payee_party_site_id := l_payee.party_site_id;
      l_rec.supplier_site_id    := l_payee.supplier_site_id;
      l_rec.payer_org_id        := l_payee.org_id;
      l_rec.payer_org_type      := l_payee.org_type;
      l_rec.default_pmt_method  := c_pmt_method;            -- <== el cambio
      l_rec.ece_tp_loc_code     := l_payee.ece_tp_location_code;
      l_rec.bank_charge_bearer  := l_payee.bank_charge_bearer;
      l_rec.bank_instr1_code    := l_payee.bank_instruction1_code;
      l_rec.bank_instr2_code    := l_payee.bank_instruction2_code;
      l_rec.bank_instr_detail   := l_payee.bank_instruction_details;
      l_rec.pay_reason_code     := l_payee.payment_reason_code;
      l_rec.pay_reason_com      := l_payee.payment_reason_comments;
      l_rec.inactive_date       := l_payee.inactive_date;
      l_rec.pay_message1        := l_payee.payment_text_message1;
      l_rec.pay_message2        := l_payee.payment_text_message2;
      l_rec.pay_message3        := l_payee.payment_text_message3;
      l_rec.delivery_channel    := l_payee.delivery_channel_code;
      l_rec.settlement_priority := l_payee.settlement_priority;
      l_rec.remit_advice_delivery_method := l_payee.remit_advice_delivery_method;
      l_rec.remit_advice_email  := l_payee.remit_advice_email;
      l_rec.remit_advice_fax    := l_payee.remit_advice_fax;

      l_tab(1)                  := l_rec;
      l_id_tab(1).ext_payee_id  := l_payee.ext_payee_id;

      iby_disbursement_setup_pub.update_external_payee(
        p_api_version          => 1.0,
        p_init_msg_list        => fnd_api.g_true,
        p_ext_payee_tab        => l_tab,
        p_ext_payee_id_tab     => l_id_tab,
        x_return_status        => l_ret,
        x_msg_count            => l_cnt,
        x_msg_data             => l_data,
        x_ext_payee_status_tab => l_status_tab);

      IF l_ret = fnd_api.g_ret_sts_success THEN
        l_msg := 'PMT OK: ' || c_pmt_method;
      ELSE
        l_msg := 'PMT ERROR: ' || SUBSTR(l_data,1,400);
        IF l_status_tab.COUNT > 0 THEN
          l_msg := l_msg || ' / ' || SUBSTR(l_status_tab(1).payee_update_msg,1,300);
        END IF;
      END IF;
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        l_msg := 'PMT ERROR: el site no tiene fila en iby_external_payees_all';
      WHEN OTHERS THEN
        l_err := SUBSTR(SQLERRM,1,400);
        l_msg := 'PMT ERROR: ' || l_err;
    END;
    UPDATE bolinf.xx_concurso_vic_sites SET pmt_estado = l_msg WHERE rowid = r.r_rowid;
    DBMS_OUTPUT.PUT_LINE(r.segment1 || ' / ' || r.new_site_code || ': ' || l_msg);
  END LOOP;
  -- COMMIT;   -- revisar la verificacion de abajo antes de confirmar
END;
/

-- Verificacion: el metodo default de cada site de concurso
SELECT s.segment1, s.new_site_code, s.vendor_site_id_creado, s.pmt_estado,
       m.payment_method_code, m.primary_flag, m.inactive_date
  FROM bolinf.xx_concurso_vic_sites s,
       iby_external_payees_all p,
       iby_ext_party_pmt_mthds m
 WHERE p.supplier_site_id = s.vendor_site_id_creado
   AND m.ext_pmt_party_id = p.ext_payee_id
 ORDER BY s.segment1, s.new_site_code;
