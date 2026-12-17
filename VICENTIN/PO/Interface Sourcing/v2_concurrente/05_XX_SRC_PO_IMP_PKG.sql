-- =====================================================================
-- 05_XX_SRC_PO_IMP_PKG.sql   Ejecutar como APPS en TAAA1I / PAAA1I (antes correr 02_precheck_apis.sql)
--
-- Concurrente "XX Sourced - Importar OC desde SIC"
--   1. Parseo   : XX_SRC_PO_IN (RECIBIDO) -> XX_SRC_PO_HEADERS / XX_SRC_PO_LINES (JSON_TABLE)
--   2. Validación: proveedor, sitio, condición de pago, moneda/tipo de cambio, comprador,
--                  línea de SIC (aprobada, en pool, sin OC, cantidad)
--   3. Creación : PO_HEADERS_INTERFACE / PO_LINES_INTERFACE + PO_INTERFACE_S.CREATE_DOCUMENTS
--                 (Autocreate: la OC queda vinculada a la SIC; distribución, cuenta, destino,
--                  ítem/categoría y ship-to salen de la SIC)
--   4. Aprobación (opcional, parámetro APROBAR): PO_REQAPPROVAL_INIT1.START_WF_PROCESS
--   5. Refresca estado de aprobación de las OC creadas (para CONFIRMED en Sourced)
--
-- Ejecutar el concurrente desde una responsabilidad de Compras con acceso a la OU 83.
-- Ejecutar como script (F5) en Toad.
-- Salida: D:\soporte_ebs\VICENTIN\PO\Interface Sourcing\salidas\05_XX_SRC_PO_IMP_PKG.txt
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
SPOOL "D:\soporte_ebs\VICENTIN\PO\Interface Sourcing\salidas\05_XX_SRC_PO_IMP_PKG.txt"

PROMPT >>> 0. Sinónimo de la vista de PDF (creada por el 01 / 08 en BOLINF)
CREATE OR REPLACE SYNONYM apps.xx_src_po_pdf_v FOR bolinf.xx_src_po_pdf_v;

PROMPT >>> 1. Compilación de APPS.XX_SRC_PO_IMP_PKG
CREATE OR REPLACE PACKAGE apps.xx_src_po_imp_pkg AUTHID DEFINER AS

  PROCEDURE main (errbuf               OUT VARCHAR2,
                  retcode              OUT VARCHAR2,
                  p_sourced_po_id      IN  NUMBER   DEFAULT NULL,
                  p_reprocesar_errores IN  VARCHAR2 DEFAULT 'N',
                  p_aprobar            IN  VARCHAR2 DEFAULT NULL);

  -- Pública porque se usa dentro de sentencias SQL del paquete (ISO 8601 -> DATE, en UTC)
  FUNCTION iso_date (p_val IN VARCHAR2) RETURN DATE;

END xx_src_po_imp_pkg;
/

CREATE OR REPLACE PACKAGE BODY apps.xx_src_po_imp_pkg AS

  g_org_id        NUMBER;
  g_func_curr     VARCHAR2(15);
  g_user_id       NUMBER := fnd_global.user_id;
  g_request_id    NUMBER := fnd_global.conc_request_id;
  g_cnt_ok        NUMBER := 0;
  g_cnt_err       NUMBER := 0;

  -- -------------------------------------------------------------------
  -- Utilitarios
  -- -------------------------------------------------------------------
  PROCEDURE wlog (p_msg IN VARCHAR2) IS
  BEGIN
    IF NVL(g_request_id, -1) > 0 THEN
      fnd_file.put_line(fnd_file.log, TO_CHAR(SYSDATE, 'HH24:MI:SS') || ' ' || p_msg);
    ELSE
      DBMS_OUTPUT.put_line(p_msg);
    END IF;
  END wlog;

  PROCEDURE wout (p_msg IN VARCHAR2) IS
  BEGIN
    IF NVL(g_request_id, -1) > 0 THEN
      fnd_file.put_line(fnd_file.output, p_msg);
    ELSE
      DBMS_OUTPUT.put_line(p_msg);
    END IF;
  END wout;

  -- Lookups FND de la integración (03_lookups.sql). El valor se guarda en la columna TAG,
  -- que no es traducible: un cambio hecho desde la pantalla en cualquier idioma (US/ESA)
  -- impacta en todas las filas, y el proceso lo lee igual desde el concurrente o desde Toad.
  --   XX_SRC_PARAMETROS       : código = parámetro,          tag = valor
  --   XX_SRC_TERMINOS_PAGO    : código = payment_terms_code, tag = AP_TERMS.NAME
  --   XX_SRC_SITIOS_PROVEEDOR : código = nº proveedor EBS,   tag = VENDOR_SITE_CODE
  --   XX_SRC_COMPRADORES      : código = nº empleado,        tag = email en Sourced
  --   XX_SRC_MONEDAS          : código = moneda Sourced,     tag = moneda EBS (ARS -> PES)
  FUNCTION lkp_tag (p_type IN VARCHAR2, p_code IN VARCHAR2) RETURN VARCHAR2 IS
    l_val fnd_lookup_values.tag%TYPE;
  BEGIN
    IF p_code IS NULL THEN RETURN NULL; END IF;
    SELECT MAX(TRIM(v.tag)) INTO l_val
      FROM fnd_lookup_values v
     WHERE v.lookup_type         = p_type
       AND v.lookup_code         = p_code
       AND v.security_group_id   = 0
       AND v.view_application_id = 3
       AND v.language = (SELECT language_code FROM fnd_languages WHERE installed_flag = 'B')
       AND v.enabled_flag = 'Y'
       AND TRUNC(SYSDATE) BETWEEN NVL(v.start_date_active, TRUNC(SYSDATE))
                              AND NVL(v.end_date_active,   TRUNC(SYSDATE));
    RETURN l_val;
  END lkp_tag;

  FUNCTION lkp_code_by_tag (p_type IN VARCHAR2, p_tag IN VARCHAR2) RETURN VARCHAR2 IS
    l_val fnd_lookup_values.lookup_code%TYPE;
  BEGIN
    IF p_tag IS NULL THEN RETURN NULL; END IF;
    SELECT MAX(v.lookup_code) INTO l_val
      FROM fnd_lookup_values v
     WHERE v.lookup_type         = p_type
       AND UPPER(TRIM(v.tag))    = UPPER(TRIM(p_tag))
       AND v.security_group_id   = 0
       AND v.view_application_id = 3
       AND v.language = (SELECT language_code FROM fnd_languages WHERE installed_flag = 'B')
       AND v.enabled_flag = 'Y'
       AND TRUNC(SYSDATE) BETWEEN NVL(v.start_date_active, TRUNC(SYSDATE))
                              AND NVL(v.end_date_active,   TRUNC(SYSDATE));
    RETURN l_val;
  END lkp_code_by_tag;

  FUNCTION param (p_name IN VARCHAR2) RETURN VARCHAR2 IS
  BEGIN
    RETURN lkp_tag('XX_SRC_PARAMETROS', p_name);
  END param;

  -- Moneda de Sourced -> código de moneda en EBS (ej. ARS -> PES). Sin equivalencia: mismo código.
  FUNCTION ebs_curr (p_curr IN VARCHAR2) RETURN VARCHAR2 IS
  BEGIN
    RETURN NVL(lkp_tag('XX_SRC_MONEDAS', p_curr), p_curr);
  END ebs_curr;

  FUNCTION to_num (p_val IN VARCHAR2) RETURN NUMBER IS
  BEGIN
    IF p_val IS NULL OR NOT REGEXP_LIKE(TRIM(p_val), '^[0-9]+$') THEN
      RETURN NULL;
    END IF;
    RETURN TO_NUMBER(TRIM(p_val));
  END to_num;

  FUNCTION iso_date (p_val IN VARCHAR2) RETURN DATE IS
  BEGIN
    IF p_val IS NULL THEN RETURN NULL; END IF;
    RETURN TO_DATE(SUBSTR(p_val, 1, 19), 'YYYY-MM-DD"T"HH24:MI:SS');
  EXCEPTION WHEN OTHERS THEN RETURN NULL;
  END iso_date;

  PROCEDURE add_err (x_err IN OUT VARCHAR2, p_msg IN VARCHAR2) IS
  BEGIN
    x_err := SUBSTR(x_err || CASE WHEN x_err IS NOT NULL THEN ' | ' END || p_msg, 1, 4000);
  END add_err;

  PROCEDURE set_header_status (p_id IN NUMBER, p_status IN VARCHAR2, p_err IN VARCHAR2) IS
  BEGIN
    UPDATE xx_src_po_headers
       SET process_status   = p_status,
           error_message    = p_err,
           request_id       = g_request_id,
           last_update_date = SYSDATE
     WHERE sourced_po_id = p_id;
  END set_header_status;

  -- -------------------------------------------------------------------
  -- 1. Parseo JSON -> staging
  -- -------------------------------------------------------------------
  PROCEDURE parsear IS
    l_hdr_status  xx_src_po_headers.process_status%TYPE;
    l_errmsg      VARCHAR2(4000);
    l_awarded_str VARCHAR2(40);
    l_desde_str   VARCHAR2(30) := param('FECHA_DESDE');   -- YYYY-MM-DD; vacío = sin corte
    l_desde       DATE;
  BEGIN
    IF l_desde_str IS NOT NULL THEN
      BEGIN
        l_desde := TO_DATE(l_desde_str, 'YYYY-MM-DD');
      EXCEPTION WHEN OTHERS THEN
        wlog('FECHA_DESDE inválida (' || l_desde_str || '), formato YYYY-MM-DD. Se ignora el corte.');
        l_desde := NULL;
      END;
    END IF;

    FOR r IN (SELECT in_id, sourced_po_id
                FROM xx_src_po_in
               WHERE status = 'RECIBIDO'
               ORDER BY in_id) LOOP
      BEGIN
        SAVEPOINT sp_parse;

        BEGIN
          SELECT process_status INTO l_hdr_status
            FROM xx_src_po_headers WHERE sourced_po_id = r.sourced_po_id;
        EXCEPTION WHEN NO_DATA_FOUND THEN l_hdr_status := NULL;
        END;

        -- Corte por fecha de adjudicación (parámetro FECHA_DESDE)
        l_awarded_str := NULL;
        IF l_desde IS NOT NULL THEN
          SELECT JSON_VALUE(i.payload, '$.awarded_at') INTO l_awarded_str
            FROM xx_src_po_in i WHERE i.in_id = r.in_id;
        END IF;

        IF l_desde IS NOT NULL AND NVL(iso_date(l_awarded_str), l_desde) < l_desde THEN
          UPDATE xx_src_po_in
             SET status = 'IGNORADO', parsed_date = SYSDATE,
                 error_message = 'Adjudicada el ' || SUBSTR(l_awarded_str, 1, 10) ||
                                 ', antes de FECHA_DESDE ' || l_desde_str
           WHERE in_id = r.in_id;
        ELSIF l_hdr_status = 'CREADO' THEN
          UPDATE xx_src_po_in
             SET status = 'IGNORADO', parsed_date = SYSDATE,
                 error_message = 'OC ya creada en EBS. Cambios posteriores: gestión manual.'
           WHERE in_id = r.in_id;
        ELSE
          MERGE INTO xx_src_po_headers h
          USING (
            SELECT i.in_id, j.*,
                   -- tipo de cambio Sourced: moneda de la OC -> ARS (moneda funcional)
                   ROUND(CASE j.currency
                           WHEN 'ARS' THEN 1
                           WHEN 'USD' THEN NVL(j.rate_ars, j.usd_to_ars_alt)
                           WHEN 'EUR' THEN j.rate_ars / NULLIF(j.rate_eur, 0)
                           WHEN 'BRL' THEN j.rate_ars / NULLIF(j.rate_brl, 0)
                           WHEN 'GBP' THEN j.rate_ars / NULLIF(j.rate_gbp, 0)
                         END, 6)                                              src_rate,
                   TO_DATE(SUBSTR(j.rate_date_str, 1, 10), 'YYYY-MM-DD')      src_rate_date
              FROM xx_src_po_in i,
                   JSON_TABLE(i.payload, '$'
                     COLUMNS (
                       sourced_po_id           NUMBER         PATH '$.id',
                       code                    VARCHAR2(50)   PATH '$.code',
                       status                  VARCHAR2(20)   PATH '$.status',
                       award_type              VARCHAR2(20)   PATH '$.award_type',
                       supplier_external_id    VARCHAR2(100)  PATH '$.supplier_external_id',
                       supplier_tax_id         VARCHAR2(30)   PATH '$.supplier_tax_id',
                       supplier_name           VARCHAR2(360)  PATH '$.supplier_name',
                       total_price             NUMBER         PATH '$.total_price',
                       currency                VARCHAR2(15)   PATH '$.currency',
                       payment_terms_code      VARCHAR2(50)   PATH '$.payment_terms_code',
                       observations            VARCHAR2(4000) PATH '$.observations',
                       expected_delivery_str   VARCHAR2(40)   PATH '$.expected_delivery_date',
                       awarded_by_email        VARCHAR2(240)  PATH '$.awarded_by_email',
                       requisition_external_id VARCHAR2(100)  PATH '$.requisition_external_id',
                       -- exchange_rate_data: base USD, rates = unidades de cada moneda por 1 USD
                       rate_date_str           VARCHAR2(20)   PATH '$.exchange_rate_data.date',
                       rate_ars                NUMBER         PATH '$.exchange_rate_data.rates.ARS',
                       rate_eur                NUMBER         PATH '$.exchange_rate_data.rates.EUR',
                       rate_brl                NUMBER         PATH '$.exchange_rate_data.rates.BRL',
                       rate_gbp                NUMBER         PATH '$.exchange_rate_data.rates.GBP',
                       usd_to_ars_alt          NUMBER         PATH '$.exchange_rate_data.usdToArs',
                       updated_at_str          VARCHAR2(40)   PATH '$.updated_at'
                     )) j
             WHERE i.in_id = r.in_id
          ) s
          ON (h.sourced_po_id = s.sourced_po_id)
          WHEN MATCHED THEN UPDATE SET
               h.in_id = s.in_id, h.code = s.code, h.status = s.status, h.award_type = s.award_type,
               h.supplier_external_id = s.supplier_external_id, h.supplier_tax_id = s.supplier_tax_id,
               h.supplier_name = s.supplier_name, h.total_price = s.total_price, h.currency = s.currency,
               h.payment_terms_code = s.payment_terms_code, h.observations = s.observations,
               h.expected_delivery_date = iso_date(s.expected_delivery_str),
               h.awarded_by_email = s.awarded_by_email,
               h.requisition_external_id = s.requisition_external_id,
               h.src_rate = s.src_rate, h.src_rate_date = s.src_rate_date, h.src_updated_at = s.updated_at_str,
               h.org_id = g_org_id,
               h.vendor_id = NULL, h.vendor_site_id = NULL, h.terms_id = NULL, h.agent_id = NULL,
               h.rate_type = NULL, h.rate_date = NULL, h.rate = NULL,
               h.process_status = 'PENDIENTE', h.error_message = NULL, h.last_update_date = SYSDATE
          WHEN NOT MATCHED THEN INSERT (
               sourced_po_id, in_id, code, status, award_type, supplier_external_id, supplier_tax_id,
               supplier_name, total_price, currency, payment_terms_code, observations,
               expected_delivery_date, awarded_by_email, requisition_external_id, src_rate, src_rate_date,
               src_updated_at, org_id, process_status)
             VALUES (
               s.sourced_po_id, s.in_id, s.code, s.status, s.award_type, s.supplier_external_id, s.supplier_tax_id,
               s.supplier_name, s.total_price, s.currency, s.payment_terms_code, s.observations,
               iso_date(s.expected_delivery_str), s.awarded_by_email, s.requisition_external_id, s.src_rate, s.src_rate_date,
               s.updated_at_str, g_org_id, 'PENDIENTE');

          DELETE FROM xx_src_po_lines WHERE sourced_po_id = r.sourced_po_id;

          INSERT INTO xx_src_po_lines (
                 sourced_po_id, line_num, description, quantity, unit_price, total_price,
                 unit_of_measure, currency, expected_delivery_date, external_line_id,
                 buyer_code, buyer_code_system, process_status)
          SELECT r.sourced_po_id, j.line_num, j.description, j.quantity, j.unit_price, j.total_price,
                 j.unit_of_measure, j.currency, iso_date(j.expected_delivery_str), j.external_line_id,
                 j.buyer_code, j.buyer_code_system, 'PENDIENTE'
            FROM xx_src_po_in i,
                 JSON_TABLE(i.payload, '$.items[*]'
                   COLUMNS (
                     line_num              FOR ORDINALITY,
                     description           VARCHAR2(4000) PATH '$.description',
                     quantity              NUMBER         PATH '$.quantity',
                     unit_price            NUMBER         PATH '$.unit_price',
                     total_price           NUMBER         PATH '$.total_price',
                     unit_of_measure       VARCHAR2(25)   PATH '$.unit_of_measure',
                     currency              VARCHAR2(15)   PATH '$.currency',
                     expected_delivery_str VARCHAR2(40)   PATH '$.expected_delivery_date',
                     external_line_id      VARCHAR2(100)  PATH '$.external_line_id',
                     buyer_code            VARCHAR2(100)  PATH '$.buyer_code',
                     buyer_code_system     VARCHAR2(30)   PATH '$.buyer_code_system'
                   )) j
           WHERE i.in_id = r.in_id;

          UPDATE xx_src_po_in
             SET status = 'PARSEADO', parsed_date = SYSDATE, error_message = NULL
           WHERE in_id = r.in_id;
        END IF;

        COMMIT;
      EXCEPTION
        WHEN OTHERS THEN
          l_errmsg := SUBSTR('Parseo: ' || SQLERRM, 1, 4000);
          ROLLBACK TO sp_parse;
          UPDATE xx_src_po_in
             SET status = 'ERROR', parsed_date = SYSDATE,
                 error_message = l_errmsg
           WHERE in_id = r.in_id;
          COMMIT;
          wlog('in_id ' || r.in_id || ' ERROR ' || l_errmsg);
      END;
    END LOOP;
  END parsear;

  -- -------------------------------------------------------------------
  -- 2. Validación y resolución contra EBS
  -- -------------------------------------------------------------------
  PROCEDURE validar (p_id IN NUMBER, x_ok OUT BOOLEAN) IS
    h            xx_src_po_headers%ROWTYPE;
    l_err        VARCHAR2(4000);
    l_cuit       VARCHAR2(30);
    l_cnt        NUMBER;
    l_vendor_id  NUMBER;
    l_site_id    NUMBER;
    l_site_code  VARCHAR2(240);
    l_vendor_num VARCHAR2(30);
    l_terms_id   NUMBER;
    l_terms_name VARCHAR2(240);
    l_agent_id   NUMBER;
    l_emp_num    VARCHAR2(30);
    l_rate_type  VARCHAR2(30);
    l_rate       NUMBER;
    l_rate_date  DATE;
    l_curr       VARCHAR2(15);
    l_match      VARCHAR2(30) := NVL(param('MATCH_REQ_LINE'), 'LINE_NUM');
    l_sc_num     VARCHAR2(60);
    l_sc_line    NUMBER;
    l_tol        NUMBER       := NVL(TO_NUMBER(param('QTY_TOLERANCIA')), 0);
    l_lines      NUMBER := 0;
    l_line_err   VARCHAR2(4000);
    l_first_buyer NUMBER;

    CURSOR c_req (p_line_id NUMBER, p_req_num VARCHAR2, p_line_num NUMBER) IS
      SELECT rl.requisition_line_id, rl.requisition_header_id, rl.quantity, rl.item_id,
             rl.category_id, rl.suggested_buyer_id, rl.line_location_id,
             NVL(rl.cancel_flag, 'N')           cancel_flag,
             NVL(rl.closed_code, 'OPEN')        closed_code,
             NVL(rl.reqs_in_pool_flag, 'N')     in_pool,
             NVL(rl.modified_by_agent_flag,'N') modified_flag,
             rl.source_type_code,
             rh.segment1 req_num, rh.authorization_status, rh.org_id
        FROM po_requisition_lines_all rl, po_requisition_headers_all rh
       WHERE rh.requisition_header_id = rl.requisition_header_id
         AND (   (l_match = 'LINE_ID'  AND rl.requisition_line_id = p_line_id)
              OR (l_match = 'LINE_NUM' AND rh.segment1 = p_req_num
                                       AND rh.org_id   = g_org_id
                                       AND rl.line_num = p_line_num));
    rq       c_req%ROWTYPE;
    rq_vacio c_req%ROWTYPE;
  BEGIN
    SELECT * INTO h FROM xx_src_po_headers WHERE sourced_po_id = p_id;
    l_cuit := REGEXP_REPLACE(h.supplier_tax_id, '[^0-9]');

    -- ---------- Proveedor ----------
    IF h.supplier_external_id IS NOT NULL THEN
      BEGIN
        SELECT vendor_id INTO l_vendor_id
          FROM ap_suppliers
         WHERE segment1 = h.supplier_external_id
           AND NVL(enabled_flag, 'Y') = 'Y'
           AND NVL(end_date_active, SYSDATE + 1) > SYSDATE;
      EXCEPTION WHEN NO_DATA_FOUND THEN l_vendor_id := NULL;
      END;
    END IF;

    IF l_vendor_id IS NULL AND l_cuit IS NOT NULL THEN
      SELECT COUNT(*), MAX(vendor_id) INTO l_cnt, l_vendor_id
        FROM ap_suppliers
       WHERE (num_1099 || global_attribute12 = l_cuit OR num_1099 = l_cuit)
         AND NVL(enabled_flag, 'Y') = 'Y'
         AND NVL(end_date_active, SYSDATE + 1) > SYSDATE;
      IF l_cnt > 1 THEN
        add_err(l_err, 'CUIT ' || l_cuit || ' corresponde a ' || l_cnt || ' proveedores');
        l_vendor_id := NULL;
      END IF;
    END IF;

    IF l_vendor_id IS NULL THEN
      add_err(l_err, 'Proveedor no encontrado (ext_id=' || h.supplier_external_id || ', CUIT=' || l_cuit || ')');
    ELSE
      -- ---------- Sitio de compra ----------
      SELECT segment1 INTO l_vendor_num FROM ap_suppliers WHERE vendor_id = l_vendor_id;
      l_site_code := lkp_tag('XX_SRC_SITIOS_PROVEEDOR', l_vendor_num);
      IF l_site_code IS NOT NULL THEN
        BEGIN
          SELECT vendor_site_id INTO l_site_id
            FROM ap_supplier_sites_all
           WHERE vendor_id = l_vendor_id
             AND org_id    = g_org_id
             AND vendor_site_code = l_site_code
             AND purchasing_site_flag = 'Y'
             AND NVL(inactive_date, SYSDATE + 1) > SYSDATE;
        EXCEPTION WHEN NO_DATA_FOUND THEN
          add_err(l_err, 'Sitio ' || l_site_code || ' (lookup XX_SRC_SITIOS_PROVEEDOR) no existe/activo en la OU');
        END;
      ELSE
        SELECT COUNT(*), MAX(vendor_site_id) INTO l_cnt, l_site_id
          FROM ap_supplier_sites_all
         WHERE vendor_id = l_vendor_id
           AND org_id    = g_org_id
           AND purchasing_site_flag = 'Y'
           AND NVL(inactive_date, SYSDATE + 1) > SYSDATE;
        IF l_cnt = 0 THEN
          add_err(l_err, 'Proveedor sin sitio de compra activo en la OU ' || g_org_id);
          l_site_id := NULL;
        ELSIF l_cnt > 1 THEN
          add_err(l_err, 'Proveedor ' || l_vendor_num || ' con ' || l_cnt || ' sitios de compra: cargarlo en la lookup XX_SRC_SITIOS_PROVEEDOR');
          l_site_id := NULL;
        END IF;
      END IF;
    END IF;

    -- ---------- Condición de pago (opcional: si no viene, la toma del sitio) ----------
    IF h.payment_terms_code IS NOT NULL THEN
      l_terms_name := lkp_tag('XX_SRC_TERMINOS_PAGO', h.payment_terms_code);
      IF l_terms_name IS NULL THEN
        add_err(l_err, 'Condición de pago ' || h.payment_terms_code || ' sin equivalencia en la lookup XX_SRC_TERMINOS_PAGO');
      ELSE
      BEGIN
        SELECT term_id INTO l_terms_id
          FROM ap_terms_tl
         WHERE name = l_terms_name
           AND language = (SELECT language_code FROM fnd_languages WHERE installed_flag = 'B')
           AND NVL(enabled_flag, 'Y') = 'Y'
           AND NVL(end_date_active, SYSDATE + 1) > SYSDATE;
      EXCEPTION
        WHEN NO_DATA_FOUND THEN
          add_err(l_err, 'Condición de pago EBS "' || l_terms_name || '" (lookup XX_SRC_TERMINOS_PAGO, código ' ||
                         h.payment_terms_code || ') no existe o está inactiva');
        WHEN TOO_MANY_ROWS THEN
          add_err(l_err, 'Condición de pago ' || l_terms_name || ' ambigua');
      END;
      END IF;
    END IF;

    -- ---------- Moneda / tipo de cambio ----------
    -- La moneda funcional siempre es válida; el resto debe estar habilitada y vigente.
    -- Sourced manda ISO (ARS); en EBS el peso es PES -> lookup XX_SRC_MONEDAS.
    l_curr := ebs_curr(h.currency);
    IF l_curr = g_func_curr THEN
      l_cnt := 1;
    ELSE
      SELECT COUNT(*) INTO l_cnt
        FROM fnd_currencies
       WHERE currency_code = l_curr
         AND enabled_flag = 'Y'
         AND TRUNC(SYSDATE) BETWEEN NVL(TRUNC(start_date_active), TRUNC(SYSDATE))
                                AND NVL(TRUNC(end_date_active),   TRUNC(SYSDATE));
    END IF;
    IF h.currency IS NULL THEN
      add_err(l_err, 'OC sin moneda');
    ELSIF l_cnt = 0 THEN
      add_err(l_err, 'Moneda ' || h.currency || ' (EBS ' || l_curr || ') no habilitada o sin equivalencia en la lookup XX_SRC_MONEDAS');
    ELSIF l_curr <> g_func_curr THEN
      l_rate_type := NVL(param('RATE_TYPE'), 'Corporate');
      l_rate_date := TRUNC(SYSDATE);
      IF l_rate_type = 'User' THEN
        -- tipo de cambio guardado por Sourced al adjudicar (BNA divisa vendedor)
        l_rate      := h.src_rate;
        l_rate_date := NVL(h.src_rate_date, TRUNC(SYSDATE));
        IF l_rate IS NULL OR l_rate <= 0 THEN
          add_err(l_err, 'Sin tipo de cambio de Sourced para ' || l_curr || '/' || g_func_curr ||
                         ' (exchange_rate_data.rates)');
        END IF;
      ELSE
        SELECT COUNT(*) INTO l_cnt
          FROM gl_daily_rates
         WHERE from_currency   = l_curr
           AND to_currency     = g_func_curr
           AND conversion_type = l_rate_type
           AND conversion_date = l_rate_date;
        IF l_cnt = 0 THEN
          add_err(l_err, 'No hay cotización ' || l_curr || '/' || g_func_curr || ' tipo ' || l_rate_type ||
                         ' para ' || TO_CHAR(l_rate_date, 'DD/MM/YYYY'));
        END IF;
      END IF;
    END IF;

    -- ---------- Líneas: match con la SIC ----------
    FOR l IN (SELECT * FROM xx_src_po_lines WHERE sourced_po_id = p_id ORDER BY line_num) LOOP
      l_lines    := l_lines + 1;
      l_line_err := NULL;
      rq         := rq_vacio;

      -- LINE_NUM: hoy Oracle envía las SC a Sourced con external_line_id = '<nro SC>-L<nro línea>'
      --           (ej. 105532-L2, 107935.1-L3). Si no tiene ese formato: SC = requisition_external_id
      --           y external_line_id = número de línea.
      -- LINE_ID : external_line_id = requisition_line_id.
      IF REGEXP_LIKE(l.external_line_id, '^.+-L[0-9]+$') THEN
        l_sc_num  := REGEXP_SUBSTR(l.external_line_id, '^(.+)-L([0-9]+)$', 1, 1, NULL, 1);
        l_sc_line := TO_NUMBER(REGEXP_SUBSTR(l.external_line_id, '^(.+)-L([0-9]+)$', 1, 1, NULL, 2));
      ELSE
        l_sc_num  := h.requisition_external_id;
        l_sc_line := to_num(l.external_line_id);
      END IF;
      OPEN c_req(to_num(l.external_line_id), l_sc_num, l_sc_line);
      FETCH c_req INTO rq;
      CLOSE c_req;

      IF rq.requisition_line_id IS NULL THEN
        add_err(l_line_err, 'L' || l.line_num || ': línea de SIC no encontrada (external_line_id=' ||
                            l.external_line_id || ', SIC=' || h.requisition_external_id || ')');
      ELSE
        IF rq.org_id <> g_org_id THEN
          add_err(l_line_err, 'L' || l.line_num || ': SIC ' || rq.req_num || ' de otra OU (' || rq.org_id || ')');
        END IF;
        IF rq.authorization_status <> 'APPROVED' THEN
          add_err(l_line_err, 'L' || l.line_num || ': SIC ' || rq.req_num || ' no aprobada (' || rq.authorization_status || ')');
        END IF;
        IF rq.cancel_flag = 'Y' OR rq.closed_code IN ('FINALLY CLOSED', 'CLOSED') THEN
          add_err(l_line_err, 'L' || l.line_num || ': línea de SIC cancelada/cerrada');
        END IF;
        IF rq.line_location_id IS NOT NULL THEN
          add_err(l_line_err, 'L' || l.line_num || ': línea de SIC ya está en otra OC');
        ELSIF rq.in_pool <> 'Y' OR rq.modified_flag = 'Y' THEN
          add_err(l_line_err, 'L' || l.line_num || ': línea de SIC fuera del pool de Autocreate');
        END IF;
        IF NVL(rq.source_type_code, 'VENDOR') <> 'VENDOR' THEN
          add_err(l_line_err, 'L' || l.line_num || ': línea de SIC con origen ' || rq.source_type_code);
        END IF;
        IF ABS(NVL(l.quantity, 0) - rq.quantity) > l_tol THEN
          add_err(l_line_err, 'L' || l.line_num || ': cantidad adjudicada ' || l.quantity ||
                              ' distinta a la SIC ' || rq.quantity);
        END IF;
        IF NVL(l.unit_price, -1) < 0 THEN
          add_err(l_line_err, 'L' || l.line_num || ': sin precio unitario');
        END IF;
        -- misma línea de SIC en otra OC Sourced pendiente
        SELECT COUNT(*) INTO l_cnt
          FROM xx_src_po_lines x, xx_src_po_headers y
         WHERE x.requisition_line_id = rq.requisition_line_id
           AND x.sourced_po_id <> p_id
           AND y.sourced_po_id = x.sourced_po_id
           AND y.process_status IN ('PENDIENTE', 'CREADO');
        IF l_cnt > 0 THEN
          add_err(l_line_err, 'L' || l.line_num || ': línea de SIC usada por otra OC Sourced');
        END IF;
        IF l_first_buyer IS NULL THEN
          l_first_buyer := rq.suggested_buyer_id;
        END IF;
      END IF;

      UPDATE xx_src_po_lines
         SET requisition_header_id = rq.requisition_header_id,
             requisition_line_id   = rq.requisition_line_id,
             req_quantity          = rq.quantity,
             item_id               = rq.item_id,
             category_id           = rq.category_id,
             process_status        = CASE WHEN l_line_err IS NULL THEN 'VALIDADO' ELSE 'ERROR' END,
             error_message         = l_line_err
       WHERE sourced_po_id = p_id AND line_num = l.line_num;

      IF l_line_err IS NOT NULL THEN
        add_err(l_err, l_line_err);
      END IF;
    END LOOP;

    IF l_lines = 0 THEN
      add_err(l_err, 'OC sin líneas');
    END IF;

    -- ---------- Comprador ----------
    l_emp_num := lkp_code_by_tag('XX_SRC_COMPRADORES', h.awarded_by_email);
    BEGIN
      SELECT MAX(a.agent_id) INTO l_agent_id
        FROM per_all_people_f p, po_agents a
       WHERE a.agent_id = p.person_id
         AND TRUNC(SYSDATE) BETWEEN p.effective_start_date AND p.effective_end_date
         AND TRUNC(SYSDATE) BETWEEN NVL(a.start_date_active, TRUNC(SYSDATE))
                                AND NVL(a.end_date_active,   TRUNC(SYSDATE))
         AND (   (l_emp_num IS NOT NULL AND p.employee_number = l_emp_num)
              OR (l_emp_num IS NULL AND h.awarded_by_email IS NOT NULL
                  AND UPPER(p.email_address) = UPPER(h.awarded_by_email)));
    END;
    IF l_agent_id IS NULL AND l_first_buyer IS NOT NULL THEN
      SELECT MAX(agent_id) INTO l_agent_id FROM po_agents
       WHERE agent_id = l_first_buyer
         AND TRUNC(SYSDATE) BETWEEN NVL(start_date_active, TRUNC(SYSDATE))
                                AND NVL(end_date_active,   TRUNC(SYSDATE));
    END IF;
    IF l_agent_id IS NULL THEN
      l_agent_id := TO_NUMBER(param('DEFAULT_AGENT_ID'));
    END IF;
    IF l_agent_id IS NULL THEN
      add_err(l_err, 'Comprador no resuelto (' || h.awarded_by_email || '): cargarlo en la lookup XX_SRC_COMPRADORES o definir DEFAULT_AGENT_ID en XX_SRC_PARAMETROS');
    END IF;

    -- ---------- Resultado ----------
    UPDATE xx_src_po_headers
       SET vendor_id = l_vendor_id, vendor_site_id = l_site_id, terms_id = l_terms_id,
           agent_id = l_agent_id, rate_type = l_rate_type, rate_date = l_rate_date, rate = l_rate,
           org_id = g_org_id, last_update_date = SYSDATE
     WHERE sourced_po_id = p_id;

    IF l_err IS NULL THEN
      set_header_status(p_id, 'PENDIENTE', NULL);
      x_ok := TRUE;
    ELSE
      set_header_status(p_id, 'ERROR', l_err);
      x_ok := FALSE;
    END IF;
    COMMIT;
  END validar;

  -- -------------------------------------------------------------------
  -- 3. Creación de la OC vía Autocreate
  -- -------------------------------------------------------------------
  PROCEDURE crear_oc (p_id IN NUMBER, x_ok OUT BOOLEAN) IS
    h           xx_src_po_headers%ROWTYPE;
    l_if_hdr_id NUMBER;
    l_ret       VARCHAR2(1);
    l_msg_cnt   NUMBER;
    l_msg_data  VARCHAR2(4000);
    l_doc_id    NUMBER;
    l_doc_num   VARCHAR2(30);
    l_nlines    NUMBER;
    l_err       VARCHAR2(4000);
    l_line_num  NUMBER := 0;
    l_curr      VARCHAR2(15);
  BEGIN
    x_ok := FALSE;
    SELECT * INTO h FROM xx_src_po_headers WHERE sourced_po_id = p_id;
    l_curr := ebs_curr(h.currency);

    SELECT po_headers_interface_s.NEXTVAL INTO l_if_hdr_id FROM dual;

    INSERT INTO po_headers_interface (
           interface_header_id, batch_id, interface_source_code, action, org_id,
           document_type_code, document_subtype, agent_id, vendor_id, vendor_site_id,
           currency_code, rate_type_code, rate_date, rate, terms_id, group_code, comments,
           creation_date, created_by, last_update_date, last_updated_by)
    VALUES (
           l_if_hdr_id, l_if_hdr_id, 'PO', 'NEW', g_org_id,
           'PO', 'STANDARD', h.agent_id, h.vendor_id, h.vendor_site_id,
           l_curr, h.rate_type, h.rate_date, h.rate, h.terms_id, 'DEFAULT',
           SUBSTR('Sourced ' || h.code || ' (id ' || h.sourced_po_id || ')', 1, 240),
           SYSDATE, g_user_id, SYSDATE, g_user_id);

    FOR l IN (SELECT sl.line_num, sl.quantity, sl.unit_price, sl.expected_delivery_date,
                     rl.requisition_line_id, rl.line_type_id, rl.item_id, rl.item_revision,
                     rl.category_id, rl.item_description, rl.unit_meas_lookup_code,
                     rl.need_by_date, rl.destination_organization_id, rl.deliver_to_location_id
                FROM xx_src_po_lines sl, po_requisition_lines_all rl
               WHERE sl.sourced_po_id = p_id
                 AND rl.requisition_line_id = sl.requisition_line_id
               ORDER BY sl.line_num) LOOP
      l_line_num := l_line_num + 1;
      INSERT INTO po_lines_interface (
             interface_line_id, interface_header_id, line_num, line_type_id, item_id, item_revision,
             category_id, item_description, unit_of_measure, quantity, unit_price,
             requisition_line_id, need_by_date, ship_to_organization_id, ship_to_location_id,
             creation_date, created_by, last_update_date, last_updated_by)
      VALUES (
             po_lines_interface_s.NEXTVAL, l_if_hdr_id, l_line_num, l.line_type_id, l.item_id, l.item_revision,
             l.category_id, l.item_description, l.unit_meas_lookup_code, l.quantity, l.unit_price,
             l.requisition_line_id, NVL(l.need_by_date, l.expected_delivery_date),
             l.destination_organization_id, l.deliver_to_location_id,
             SYSDATE, g_user_id, SYSDATE, g_user_id);
    END LOOP;

    l_doc_id := NULL;
    fnd_msg_pub.initialize;
    po_interface_s.create_documents(
        p_api_version              => 1.0,
        x_return_status            => l_ret,
        x_msg_count                => l_msg_cnt,
        x_msg_data                 => l_msg_data,
        p_batch_id                 => l_if_hdr_id,
        p_req_operating_unit_id    => g_org_id,
        p_purch_operating_unit_id  => g_org_id,
        x_document_id              => l_doc_id,
        x_number_lines             => l_nlines,
        x_document_number          => l_doc_num,
        p_document_creation_method => 'AUTOCREATE');

    IF l_ret = fnd_api.g_ret_sts_success AND l_doc_id IS NOT NULL THEN
      UPDATE xx_src_po_headers
         SET process_status   = 'CREADO',
             error_message    = NULL,
             ebs_po_header_id = l_doc_id,
             ebs_segment1     = l_doc_num,
             ebs_auth_status  = (SELECT authorization_status FROM po_headers_all WHERE po_header_id = l_doc_id),
             request_id       = g_request_id,
             last_update_date = SYSDATE
       WHERE sourced_po_id = p_id;
      UPDATE xx_src_po_lines SET process_status = 'CREADO' WHERE sourced_po_id = p_id;
      COMMIT;
      x_ok := TRUE;
      wlog('OC Sourced ' || h.code || ' -> OC EBS ' || l_doc_num || ' (' || l_nlines || ' líneas)');
    ELSE
      -- Mensajes de la API
      FOR i IN 1 .. NVL(l_msg_cnt, 0) LOOP
        add_err(l_err, fnd_msg_pub.get(p_msg_index => i, p_encoded => fnd_api.g_false));
      END LOOP;
      IF l_err IS NULL THEN
        add_err(l_err, NVL(l_msg_data, 'create_documents status=' || l_ret || ' sin document_id'));
      END IF;
      -- Errores de interfaz
      FOR e IN (SELECT column_name, error_message
                  FROM po_interface_errors
                 WHERE interface_header_id = l_if_hdr_id
                   AND ROWNUM <= 20) LOOP
        add_err(l_err, e.column_name || ': ' || e.error_message);
      END LOOP;
      ROLLBACK;
      DELETE FROM po_lines_interface   WHERE interface_header_id = l_if_hdr_id;
      DELETE FROM po_headers_interface WHERE interface_header_id = l_if_hdr_id;
      set_header_status(p_id, 'ERROR', 'Autocreate: ' || l_err);
      COMMIT;
      wlog('OC Sourced ' || h.code || ' ERROR Autocreate: ' || l_err);
    END IF;

  EXCEPTION
    WHEN OTHERS THEN
      l_err := SUBSTR(SQLERRM, 1, 3900);
      ROLLBACK;
      DELETE FROM po_lines_interface   WHERE interface_header_id = l_if_hdr_id;
      DELETE FROM po_headers_interface WHERE interface_header_id = l_if_hdr_id;
      set_header_status(p_id, 'ERROR', 'Autocreate (excepción): ' || l_err);
      COMMIT;
      wlog('OC Sourced ' || p_id || ' EXCEPCION crear_oc: ' || l_err);
      x_ok := FALSE;
  END crear_oc;

  -- -------------------------------------------------------------------
  -- 4. Aprobación (opcional)
  -- -------------------------------------------------------------------
  PROCEDURE iniciar_aprobacion (p_id IN NUMBER) IS
    h          xx_src_po_headers%ROWTYPE;
    l_errmsg   VARCHAR2(4000);
    l_item_key VARCHAR2(240);
    l_seq      NUMBER;
    l_itemtype po_document_types_all_b.wf_approval_itemtype%TYPE;
    l_process  po_document_types_all_b.wf_approval_process%TYPE;
    l_path_id  po_document_types_all_b.default_approval_path_id%TYPE;
    l_paso     VARCHAR2(60);
  BEGIN
    l_paso := 'lectura XX_SRC_PO_HEADERS';
    SELECT * INTO h FROM xx_src_po_headers WHERE sourced_po_id = p_id;

    -- Workflow y jerarquía configurados para la OC estándar en la OU (Tipos de documento de Compras)
    l_paso := 'PO_DOCUMENT_TYPES_ALL_B PO/STANDARD';
    BEGIN
      SELECT wf_approval_itemtype, wf_approval_process, default_approval_path_id
        INTO l_itemtype, l_process, l_path_id
        FROM po_document_types_all_b      -- tabla base: no depende del idioma de la sesión
       WHERE document_type_code = 'PO'
         AND document_subtype   = 'STANDARD'
         AND org_id             = g_org_id;
    EXCEPTION
      WHEN NO_DATA_FOUND THEN NULL;
    END;
    l_itemtype := NVL(l_itemtype, 'POAPPRV');
    l_process  := NVL(l_process,  'POAPPRV_TOP');

    l_paso := 'PO_WF_ITEMKEY_S';
    SELECT po_wf_itemkey_s.NEXTVAL INTO l_seq FROM dual;
    l_item_key := TO_CHAR(h.ebs_po_header_id) || '-' || TO_CHAR(l_seq);

    l_paso := 'UPDATE PO_HEADERS_ALL wf_item_key';
    UPDATE po_headers_all
       SET wf_item_type = l_itemtype,
           wf_item_key  = l_item_key
     WHERE po_header_id = h.ebs_po_header_id;

    l_paso := 'START_WF_PROCESS ' || l_itemtype || '/' || l_process;
    po_reqapproval_init1.start_wf_process(
        itemtype               => l_itemtype,
        itemkey                => l_item_key,
        workflowprocess        => l_process,
        actionoriginatedfrom   => 'PO_FORM',
        documentid             => h.ebs_po_header_id,
        documentnumber         => h.ebs_segment1,
        preparerid             => h.agent_id,
        documenttypecode       => 'PO',
        documentsubtype        => 'STANDARD',
        submitteraction        => 'APPROVE',
        forwardtoid            => NULL,
        forwardfromid          => NULL,
        defaultapprovalpathid  => l_path_id,
        note                   => 'Sourced ' || h.code,
        printflag              => 'N',
        faxflag                => 'N',
        faxnumber              => NULL,
        emailflag              => 'N',
        emailaddress           => NULL,
        createsourcingrule     => 'N',
        releasegenmethod       => 'N',
        updatesourcingrule     => 'N',
        massupdatereleases     => 'N',
        retroactivepricechange => 'N',
        orgassignchange        => 'N',
        communicatepricechange => 'N',
        p_background_flag      => 'N',
        p_initiator            => NULL,
        p_xml_flag             => NULL,
        fpdsngflag             => 'N',
        p_source_type_code     => NULL);

    UPDATE xx_src_po_headers
       SET wf_item_key = l_item_key, error_message = NULL, last_update_date = SYSDATE
     WHERE sourced_po_id = p_id;
    COMMIT;
    wlog('OC EBS ' || h.ebs_segment1 || ': workflow de aprobación iniciado (' || l_item_key || ')');
  EXCEPTION
    WHEN OTHERS THEN
      l_errmsg := SUBSTR('OC creada; falló inicio de aprobación (' || l_paso || '): ' || SQLERRM ||
                         ' | ' || DBMS_UTILITY.format_error_backtrace, 1, 4000);
      ROLLBACK;
      UPDATE xx_src_po_headers
         SET error_message = l_errmsg,
             last_update_date = SYSDATE
       WHERE sourced_po_id = p_id;
      COMMIT;
      wlog('OC Sourced ' || p_id || ' ' || l_errmsg);
  END iniciar_aprobacion;

  -- -------------------------------------------------------------------
  -- 5. Refresco de estado de aprobación (alimenta CONFIRMED en la vista)
  -- -------------------------------------------------------------------
  PROCEDURE actualizar_estados IS
  BEGIN
    UPDATE xx_src_po_headers h
       SET h.ebs_auth_status = (SELECT ph.authorization_status
                                  FROM po_headers_all ph
                                 WHERE ph.po_header_id = h.ebs_po_header_id),
           h.last_update_date = SYSDATE
     WHERE h.process_status = 'CREADO'
       AND h.notif_confirmed_date IS NULL
       AND NVL(h.ebs_auth_status, '#') <> NVL((SELECT ph.authorization_status
                                                 FROM po_headers_all ph
                                                WHERE ph.po_header_id = h.ebs_po_header_id), '#');
    wlog('Estados de aprobación actualizados: ' || SQL%ROWCOUNT);
    COMMIT;
  END actualizar_estados;

  -- -------------------------------------------------------------------
  -- 6. PDF de la OC aprobada (concurrente propio XXPOCSTD "XX PO Impresion de Orden De Compra")
  --    6a. lanza XXPOCSTD para cada OC aprobada sin PDF (sin envío de mail al proveedor)
  --    6b. cuando terminó, lee el PDF de la carpeta de salidas (directorio PDF_DIR) y lo
  --        guarda en XX_SRC_PO_HEADERS.PDF_BLOB; el conector lo toma de XX_SRC_PO_PDF_V
  -- -------------------------------------------------------------------
  PROCEDURE generar_pdfs IS
    l_req  NUMBER;
    l_logo VARCHAR2(500);
    l_msg  VARCHAR2(4000);
  BEGIN
    IF NVL(param('GENERAR_PDF'), 'N') <> 'Y' THEN
      RETURN;
    END IF;

    -- Logo: parámetro PDF_LOGO o el que usó la última impresión de la OU
    l_logo := param('PDF_LOGO');
    IF l_logo IS NULL THEN
      BEGIN
        SELECT argument15 INTO l_logo
          FROM (SELECT r.argument15
                  FROM fnd_concurrent_requests r, fnd_concurrent_programs cp
                 WHERE cp.concurrent_program_id = r.concurrent_program_id
                   AND cp.application_id        = r.program_application_id
                   AND cp.concurrent_program_name = 'XXPOCSTD'
                   AND r.argument1  = TO_CHAR(g_org_id)
                   AND r.argument15 IS NOT NULL
                 ORDER BY r.request_id DESC)
         WHERE ROWNUM = 1;
      EXCEPTION
        WHEN NO_DATA_FOUND THEN l_logo := NULL;
      END;
    END IF;

    FOR r IN (SELECT sourced_po_id, ebs_segment1
                FROM xx_src_po_headers
               WHERE process_status  = 'CREADO'
                 AND ebs_auth_status = 'APPROVED'
                 AND pdf_status IS NULL
               ORDER BY sourced_po_id) LOOP
      l_req := fnd_request.submit_request(
                  application => 'XBOL',
                  program     => 'XXPOCSTD',
                  description => 'Sourced - PDF OC ' || r.ebs_segment1,
                  start_time  => NULL,
                  sub_request => FALSE,
                  argument1   => TO_CHAR(g_org_id),   -- Organización
                  argument2   => r.ebs_segment1,      -- OC desde
                  argument3   => r.ebs_segment1,      -- OC hasta
                  argument4   => NULL,                -- Fecha aprobación desde
                  argument5   => NULL,                -- Fecha aprobación hasta
                  argument6   => NULL,                -- Agente
                  argument7   => NULL,                -- Proveedor
                  argument8   => NULL,                -- Fecha creación desde
                  argument9   => NULL,                -- Fecha creación hasta
                  argument10  => NULL,                -- Tipo de orden
                  argument11  => NULL,                -- Release desde
                  argument12  => NULL,                -- Release hasta
                  argument13  => 'N',                 -- Envío de mail: NO
                  argument14  => NULL,                -- Destinatario
                  argument15  => l_logo,              -- Archivo logo
                  argument16  => CHR(0));
      IF NVL(l_req, 0) > 0 THEN
        UPDATE xx_src_po_headers
           SET pdf_request_id = l_req, pdf_status = 'PENDIENTE', pdf_error = NULL, last_update_date = SYSDATE
         WHERE sourced_po_id = r.sourced_po_id;
        wlog('OC EBS ' || r.ebs_segment1 || ': PDF solicitado (request ' || l_req || ')');
      ELSE
        l_msg := SUBSTR('No se pudo lanzar XXPOCSTD: ' || fnd_message.get, 1, 4000);
        UPDATE xx_src_po_headers
           SET pdf_status = 'ERROR', pdf_error = l_msg, last_update_date = SYSDATE
         WHERE sourced_po_id = r.sourced_po_id;
        wlog('OC EBS ' || r.ebs_segment1 || ': ' || l_msg);
      END IF;
      COMMIT;
    END LOOP;
  END generar_pdfs;

  PROCEDURE cargar_pdfs IS
    l_dir  VARCHAR2(30) := UPPER(NVL(param('PDF_DIR'), 'DIR_OUT'));
    l_file VARCHAR2(200);
    l_bf   BFILE;
    l_blob BLOB;
    l_msg  VARCHAR2(4000);
  BEGIN
    FOR r IN (SELECT h.sourced_po_id, h.ebs_segment1, h.pdf_request_id,
                     cr.status_code, cr.outfile_name, cr.outfile_node_name
                FROM xx_src_po_headers h, fnd_concurrent_requests cr
               WHERE h.pdf_status   = 'PENDIENTE'
                 AND cr.request_id  = h.pdf_request_id
                 AND cr.phase_code  = 'C'
               ORDER BY h.sourced_po_id) LOOP
      l_msg := NULL;
      IF r.status_code NOT IN ('C', 'G') OR r.outfile_name IS NULL THEN
        l_msg := 'XXPOCSTD (request ' || r.pdf_request_id || ') terminó con estado ' || r.status_code ||
                 ' sin archivo de salida';
      ELSE
        l_file := SUBSTR(r.outfile_name, INSTR(r.outfile_name, '/', -1) + 1);
        l_bf   := BFILENAME(l_dir, l_file);
        BEGIN
          IF DBMS_LOB.fileexists(l_bf) = 1 THEN
            DBMS_LOB.createtemporary(l_blob, TRUE);
            DBMS_LOB.fileopen(l_bf, DBMS_LOB.file_readonly);
            DBMS_LOB.loadfromfile(l_blob, l_bf, DBMS_LOB.getlength(l_bf));
            DBMS_LOB.fileclose(l_bf);
            UPDATE xx_src_po_headers
               SET pdf_blob = l_blob, pdf_file_name = 'OC_' || r.ebs_segment1 || '.pdf',
                   pdf_status = 'GENERADO', pdf_error = NULL, last_update_date = SYSDATE
             WHERE sourced_po_id = r.sourced_po_id;
            DBMS_LOB.freetemporary(l_blob);
            wlog('OC EBS ' || r.ebs_segment1 || ': PDF cargado (' || l_file || ')');
          ELSE
            l_msg := 'No se encuentra ' || l_file || ' en el directorio ' || l_dir ||
                     ' (salida en el nodo ' || r.outfile_node_name || ')';
          END IF;
        EXCEPTION
          WHEN OTHERS THEN
            IF DBMS_LOB.fileisopen(l_bf) = 1 THEN DBMS_LOB.fileclose(l_bf); END IF;
            l_msg := SUBSTR('Error leyendo ' || l_file || ': ' || SQLERRM, 1, 4000);
        END;
      END IF;
      IF l_msg IS NOT NULL THEN
        UPDATE xx_src_po_headers
           SET pdf_status = 'ERROR', pdf_error = l_msg, last_update_date = SYSDATE
         WHERE sourced_po_id = r.sourced_po_id;
        wlog('OC EBS ' || r.ebs_segment1 || ': ' || l_msg);
      END IF;
      COMMIT;
    END LOOP;
  END cargar_pdfs;

  -- -------------------------------------------------------------------
  -- MAIN
  -- -------------------------------------------------------------------
  PROCEDURE main (errbuf               OUT VARCHAR2,
                  retcode              OUT VARCHAR2,
                  p_sourced_po_id      IN  NUMBER   DEFAULT NULL,
                  p_reprocesar_errores IN  VARCHAR2 DEFAULT 'N',
                  p_aprobar            IN  VARCHAR2 DEFAULT NULL)
  IS
    l_aprobar VARCHAR2(1);
    l_inicio  DATE := SYSDATE;
    l_ok      BOOLEAN;
    l_errmsg  VARCHAR2(4000);
  BEGIN
    retcode      := '0';
    g_cnt_ok     := 0;
    g_cnt_err    := 0;
    g_user_id    := fnd_global.user_id;
    g_request_id := fnd_global.conc_request_id;
    g_org_id     := TO_NUMBER(NVL(param('ORG_ID'), '83'));
    l_aprobar    := UPPER(SUBSTR(NVL(p_aprobar, NVL(param('APROBAR'), 'N')), 1, 1));

    -- Contexto MOAC en modo OU única (S). No se llama a MO_GLOBAL.INIT: en Vicentin las
    -- responsabilidades usan "MO: Unidad operativa" sin "MO: Perfil de seguridad" y el INIT
    -- falla con APP-FND-02901 (probado en TAAA1I); SET_POLICY_CONTEXT('S', org) alcanza.
    mo_global.set_policy_context('S', g_org_id);

    SELECT gl.currency_code INTO g_func_curr
      FROM financials_system_params_all fsp, gl_ledgers gl
     WHERE fsp.org_id = g_org_id
       AND gl.ledger_id = fsp.set_of_books_id;

    wlog('XX Sourced - Importar OC | org_id=' || g_org_id || ' moneda funcional=' || g_func_curr ||
        ' | aprobar=' || l_aprobar || ' | po_id=' || p_sourced_po_id ||
        ' | reprocesar_errores=' || p_reprocesar_errores);

    -- Reproceso de errores
    IF NVL(p_reprocesar_errores, 'N') = 'Y' OR p_sourced_po_id IS NOT NULL THEN
      UPDATE xx_src_po_headers
         SET process_status = 'PENDIENTE', error_message = NULL, last_update_date = SYSDATE
       WHERE process_status = 'ERROR'
         AND (p_sourced_po_id IS NULL OR sourced_po_id = p_sourced_po_id);
      wlog('OC con error vueltas a PENDIENTE: ' || SQL%ROWCOUNT);
      UPDATE xx_src_po_headers
         SET pdf_status = NULL, pdf_request_id = NULL, pdf_error = NULL, last_update_date = SYSDATE
       WHERE pdf_status = 'ERROR'
         AND (p_sourced_po_id IS NULL OR sourced_po_id = p_sourced_po_id);
      wlog('PDF con error para volver a generar: ' || SQL%ROWCOUNT);
      COMMIT;
    END IF;

    -- 1. Parseo
    parsear;

    -- 2..4 Validación, creación, aprobación
    FOR r IN (SELECT sourced_po_id, code
                FROM xx_src_po_headers
               WHERE process_status = 'PENDIENTE'
                 AND (p_sourced_po_id IS NULL OR sourced_po_id = p_sourced_po_id)
               ORDER BY sourced_po_id) LOOP
      BEGIN
        validar(r.sourced_po_id, l_ok);
        IF l_ok THEN
          crear_oc(r.sourced_po_id, l_ok);
          IF l_ok AND l_aprobar = 'Y' THEN
            iniciar_aprobacion(r.sourced_po_id);
          END IF;
        END IF;
        IF l_ok THEN g_cnt_ok := g_cnt_ok + 1; ELSE g_cnt_err := g_cnt_err + 1; END IF;
      EXCEPTION
        WHEN OTHERS THEN
          l_errmsg := SUBSTR('Inesperado: ' || SQLERRM, 1, 4000);
          ROLLBACK;
          set_header_status(r.sourced_po_id, 'ERROR', l_errmsg);
          COMMIT;
          g_cnt_err := g_cnt_err + 1;
          wlog('OC Sourced ' || r.code || ' ' || l_errmsg);
      END;
    END LOOP;

    -- 4b. Reintento de aprobación: OC ya creadas que siguen Incompletas y sin workflow
    --     (por ej. falló el inicio de la aprobación o se corrigió la jerarquía del comprador)
    IF l_aprobar = 'Y' THEN
      FOR r IN (SELECT x.sourced_po_id
                  FROM xx_src_po_headers x, po_headers_all ph
                 WHERE x.process_status = 'CREADO'
                   AND x.wf_item_key IS NULL
                   AND (p_sourced_po_id IS NULL OR x.sourced_po_id = p_sourced_po_id)
                   AND ph.po_header_id = x.ebs_po_header_id
                   AND NVL(ph.authorization_status, 'INCOMPLETE') = 'INCOMPLETE'
                   AND x.last_update_date < l_inicio) LOOP   -- no reintenta las que fallaron en esta corrida
        iniciar_aprobacion(r.sourced_po_id);
      END LOOP;
    END IF;

    -- 5. Estados de aprobación
    actualizar_estados;

    -- 6. PDF de las OC aprobadas: primero carga los ya generados, después lanza los nuevos
    cargar_pdfs;
    generar_pdfs;

    -- Reporte
    wout('XX Sourced - Importar OC desde SIC     Fecha: ' || TO_CHAR(SYSDATE, 'DD/MM/YYYY HH24:MI'));
    wout('Creadas: ' || g_cnt_ok || '   Con error: ' || g_cnt_err);
    wout(RPAD('-', 130, '-'));
    wout(RPAD('Id Sourced', 12) || RPAD('Código', 18) || RPAD('Estado', 11) || RPAD('OC EBS', 12) || 'Detalle');
    wout(RPAD('-', 130, '-'));
    FOR r IN (SELECT sourced_po_id, code, process_status, ebs_segment1, error_message
                FROM xx_src_po_headers
               WHERE request_id = g_request_id OR (g_request_id <= 0 AND last_update_date > SYSDATE - 1/24)
               ORDER BY process_status, sourced_po_id) LOOP
      wout(RPAD(r.sourced_po_id, 12) || RPAD(NVL(r.code, ' '), 18) || RPAD(r.process_status, 11) ||
          RPAD(NVL(r.ebs_segment1, ' '), 12) || SUBSTR(r.error_message, 1, 3000));
    END LOOP;
    FOR r IN (SELECT in_id, sourced_po_id, error_message
                FROM xx_src_po_in
               WHERE status = 'ERROR' AND parsed_date > SYSDATE - 1/24) LOOP
      wout('JSON in_id ' || r.in_id || ' (OC ' || r.sourced_po_id || ') no parseado: ' || r.error_message);
    END LOOP;

    IF g_cnt_err > 0 THEN
      retcode := '1';
      errbuf  := g_cnt_err || ' OC con error. Ver salida.';
    END IF;

  EXCEPTION
    WHEN OTHERS THEN
      ROLLBACK;
      retcode := '2';
      errbuf  := SUBSTR(SQLERRM, 1, 240);
      wlog('ERROR general: ' || SQLERRM || ' ' || DBMS_UTILITY.format_error_backtrace);
  END main;

END xx_src_po_imp_pkg;
/


PROMPT >>> 2. Estado del paquete (PACKAGE y PACKAGE BODY en VALID)
SELECT object_name, object_type, status, last_ddl_time
  FROM dba_objects
 WHERE owner = 'APPS' AND object_name = 'XX_SRC_PO_IMP_PKG';

PROMPT >>> 3. Errores de compilación (debe volver vacío)
SELECT type, line, position, text
  FROM dba_errors
 WHERE owner = 'APPS' AND name = 'XX_SRC_PO_IMP_PKG'
 ORDER BY type, sequence;

PROMPT ===== FIN =====
SPOOL OFF
