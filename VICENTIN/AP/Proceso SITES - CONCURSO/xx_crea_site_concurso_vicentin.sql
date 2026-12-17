/*==============================================================================
  Script: xx_crea_site_concurso_vicentin.sql
  Objetivo: Para cada CUIT del listado, ubicar el site PRIMARIO del proveedor
            en Vicentin (org_id 83), copiar sus atributos a un site nuevo,
            pisando la cuenta contable (liability) por
            01.30101014.00.00000.0000.00, y dejando vendor_site_code /
            pay_group_lookup_code a completar cuando los pasen.

  IMPORTANTE:
  - Validar primero en TAAA1I antes de PAAA1I.
  - Backupear ap_supplier_sites_all para los vendor_id afectados antes de
    correr (bolinf.bkp_ap_supplier_sites_all_YYYYMMDD).
  - Este script solo crea el site nuevo. NO reasigna facturas/pagos ya
    existentes -- eso se resuelve aparte si hace falta.
  - Resolucion del site primario: primary_pay_site_flag = 'Y' en org_id 83.
    Si un vendor no tiene ninguno marcado como primario, hace fallback a
    pay_site_flag = 'Y' tomando el de menor vendor_site_id (el mas viejo) y
    lo deja marcado en el mensaje para que se revise a mano.
  - Copia un subconjunto de atributos estandar (direccion, moneda, terminos,
    flags de pago, FOB/flete, holds). Si falta copiar algo puntual (ej.
    retenciones/percepciones AR, datos bancarios via IBY), se agrega
    siguiendo el mismo patron -- esos ultimos, en particular, NO se
    resuelven con esta API y son un paso aparte.
==============================================================================*/
/*
-- 1) Tabla staging con los proveedores a procesar --------------------------
CREATE TABLE bolinf.xx_concurso_vic_sites (
  segment1               VARCHAR2(30)  NOT NULL,  -- CUIT (ap_suppliers.segment1)
  vendor_name             VARCHAR2(240),           -- solo referencia
  new_site_code           VARCHAR2(15),            -- completar cuando lo pasen
  pay_group_lookup_code   VARCHAR2(25),            -- completar cuando lo pasen
  site_primario_usado     VARCHAR2(15),            -- lo completa el proceso, para trazabilidad
  estado                  VARCHAR2(10)  DEFAULT 'PENDIENTE',
  vendor_site_id_creado   NUMBER,
  mensaje                 VARCHAR2(2000)
);

INSERT INTO bolinf.xx_concurso_vic_sites (segment1, vendor_name, new_site_code, pay_group_lookup_code)
VALUES ('00550714770', 'NITRON GROUP CORPORATION', NULL, NULL);

INSERT INTO bolinf.xx_concurso_vic_sites (segment1, vendor_name, new_site_code, pay_group_lookup_code)
VALUES ('00003891991', 'NARDELLI ESTELA V.DE', NULL, NULL);

COMMIT;
*/
-- 2) Bloque principal --------------------------------------------------------
SET SERVEROUTPUT ON SIZE UNLIMITED;

DECLARE

  c_org_id       CONSTANT NUMBER := 83;      -- Vicentin
  c_user_id      CONSTANT NUMBER := &p_user_id;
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

  e_no_vendor          EXCEPTION;
  e_no_site            EXCEPTION;
  e_no_ccid            EXCEPTION;

  -- Cursor: site primario del proveedor en Vicentin (org_id 83)
  CURSOR c_site_primario(p_vendor_id NUMBER) IS
    SELECT *
      FROM ap_supplier_sites_all
     WHERE vendor_id = p_vendor_id
       AND org_id    = c_org_id
       AND primary_pay_site_flag = 'Y';

  -- Fallback si no hay ninguno marcado como primario: el pay site mas viejo
  CURSOR c_site_fallback(p_vendor_id NUMBER) IS
    SELECT *
      FROM ap_supplier_sites_all
     WHERE vendor_id = p_vendor_id
       AND org_id    = c_org_id
       AND pay_site_flag = 'Y'
     ORDER BY vendor_site_id ASC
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

      -- Terminos / moneda / metodo de pago (copiado)
      l_vendor_site_rec.terms_id                  := l_site_row.terms_id;
      -- payment_method_lookup_code: no existe como campo en r_vendor_site_rec_type
      -- en esta instancia -- el metodo de pago se resuelve por default del sistema
      -- (AP System Parameters) o se actualiza aparte despues de crear el site
      -- (ver UPDATE de ejemplo al final del script).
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
      l_vendor_site_rec.purchasing_site_flag := l_site_row.purchasing_site_flag;
      l_vendor_site_rec.pay_site_flag        := 'Y';
      l_vendor_site_rec.rfq_only_site_flag   := l_site_row.rfq_only_site_flag;

      -- Holds (copiado tal cual esta en el site primario)
      l_vendor_site_rec.hold_all_payments_flag       := l_site_row.hold_all_payments_flag;
      l_vendor_site_rec.hold_unmatched_invoices_flag := l_site_row.hold_unmatched_invoices_flag;
      l_vendor_site_rec.hold_future_payments_flag    := l_site_row.hold_future_payments_flag;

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
        UPDATE bolinf.xx_concurso_vic_sites
           SET estado = 'OK',
               vendor_site_id_creado = l_vendor_site_id,
               site_primario_usado = l_site_row.vendor_site_code,
               mensaje = 'Creado OK' || CASE WHEN l_es_fallback = 'Y' THEN ' (site primario por fallback, no estaba flageado -- REVISAR)' ELSE '' END
         WHERE rowid = r.r_rowid;
        DBMS_OUTPUT.PUT_LINE(r.segment1 || ': site ' || r.new_site_code || ' creado OK a partir de ' || l_site_row.vendor_site_code || ', vendor_site_id=' || l_vendor_site_id);
      ELSE
        UPDATE bolinf.xx_concurso_vic_sites
           SET estado = 'ERROR', mensaje = SUBSTR(l_msg_data, 1, 2000)
         WHERE rowid = r.r_rowid;
        DBMS_OUTPUT.PUT_LINE(r.segment1 || ': ERROR -> ' || l_msg_data);
      END IF;

    EXCEPTION
      WHEN e_no_vendor THEN
        UPDATE bolinf.xx_concurso_vic_sites SET estado = 'ERROR', mensaje = 'CUIT no encontrado en ap_suppliers' WHERE rowid = r.r_rowid;
      WHEN e_no_site THEN
        UPDATE bolinf.xx_concurso_vic_sites SET estado = 'ERROR', mensaje = 'No se encontro site primario ni pay site en org_id 83 para este vendor' WHERE rowid = r.r_rowid;
      WHEN OTHERS THEN
        l_err_msg := SQLERRM;  -- SQLERRM no se puede usar directo dentro de una sentencia SQL
        UPDATE bolinf.xx_concurso_vic_sites SET estado = 'ERROR', mensaje = SUBSTR(l_err_msg, 1, 2000) WHERE rowid = r.r_rowid;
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
-- SELECT * FROM bolinf.xx_concurso_vic_sites ORDER BY segment1;
