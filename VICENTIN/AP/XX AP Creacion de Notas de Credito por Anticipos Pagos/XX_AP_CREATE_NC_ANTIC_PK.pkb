CREATE OR REPLACE PACKAGE BODY BOLINF.xx_ap_create_nc_antic_pk AS

 -- ------------------------------------------------------
 -- Funcion trunc_bytes
 -- Trunca un string de forma segura a N bytes, sin partir
 -- caracteres multibyte (evita ORA-12899 en columnas con
 -- charset AL32UTF8 cuando hay acentos/ñ/etc)
 -- ------------------------------------------------------
FUNCTION trunc_bytes(p_str IN VARCHAR2, p_max_bytes IN NUMBER) RETURN VARCHAR2 IS
  v_result VARCHAR2(4000) := p_str;
BEGIN
  IF p_str IS NULL THEN
    RETURN NULL;
  END IF;

  WHILE LENGTHB(v_result) > p_max_bytes LOOP
    v_result := SUBSTR(v_result, 1, LENGTH(v_result) - 1);
  END LOOP;

  RETURN v_result;
END trunc_bytes;


 -- ------------------------------------------------------
 -- Proceso find_payment_method_site
 -- Obtiene el metodo de pago del site del proveedor
 -- ------------------------------------------------------
PROCEDURE find_payment_method_site(p_vendor_id IN NUMBER,
                                   p_vendor_site_id IN NUMBER,
                                   x_payment_method_code OUT VARCHAR2) IS

  v_payment_method_code   VARCHAR2(30);

BEGIN
        xx_debug_pk.debug('Busqueda de payment_method find_payment_method_site.',1);
        SELECT ieppm.payment_method_code
        INTO v_payment_method_code
        FROM ap_supplier_sites_all assa,
             ap_suppliers sup,
             iby_external_payees_all iepa,
             iby_ext_party_pmt_mthds ieppm
        WHERE sup.vendor_id = assa.vendor_id
        AND assa.pay_site_flag = 'Y'
        AND ieppm.primary_flag = 'Y'
        AND assa.vendor_site_id = iepa.supplier_site_id
        AND iepa.ext_payee_id = ieppm.ext_pmt_party_id
        AND((ieppm.inactive_date IS NULL)or (ieppm.inactive_date > sysdate))
        AND sup.vendor_id = p_vendor_id
        AND assa.vendor_site_id = p_vendor_site_id
        ;

        x_payment_method_code := v_payment_method_code;

EXCEPTION
  WHEN OTHERS THEN
    x_payment_method_code := NULL;

END find_payment_method_site;


 -- ------------------------------------------------------
 -- Proceso find_payment_method_header
 -- Obtiene el metodo de pago del header del proveedor
 -- ------------------------------------------------------
PROCEDURE find_payment_method_header(p_vendor_id IN NUMBER,
                                     x_payment_method_code OUT VARCHAR2) IS

  v_payment_method_code   VARCHAR2(30);

BEGIN
        xx_debug_pk.debug('Busqueda de payment_method find_payment_method_header.',1);
          SELECT ibeppm.payment_method_code
          INTO v_payment_method_code
          FROM ap_suppliers aps,
               iby_external_payees_all ibepa,
               iby_ext_party_pmt_mthds ibeppm
          WHERE aps.party_id=ibepa.payee_party_id
          AND   ibeppm.ext_pmt_party_id =ibepa.ext_payee_id
          AND   ibepa.supplier_site_id is NULL
          AND   ibeppm.primary_flag='Y'
          AND   aps.vendor_id = p_vendor_id
          ;

          x_payment_method_code := v_payment_method_code;

EXCEPTION
  WHEN OTHERS THEN
    x_payment_method_code := NULL;

END find_payment_method_header;


 -- ------------------------------------------------------
 -- Proceso Principal
 -- Obtiene la informacion necesaria para la creacion
 -- de las Notas de Credito para Anticipos
 -- ------------------------------------------------------
  PROCEDURE principal(errbuf            OUT VARCHAR2,
                      retcode           OUT VARCHAR2) IS

  v_int_invoice_id        NUMBER;
  v_invoice_id            NUMBER;
  v_org_id                NUMBER;
  v_group_id              NUMBER:=TO_NUMBER(TO_CHAR(SYSDATE,'hh24miss'));
  v_holds                 NUMBER;
  v_invoices_fetches      NUMBER;
  v_invoices_created      NUMBER;
  v_total_invoice_amount  NUMBER;
  v_check_id              NUMBER;
  v_po_number             NUMBER;
  v_max_invoice           NUMBER;
  v_aux                   NUMBER;
  v_print_batch           VARCHAR2(100);
  v_checkrun_name         VARCHAR2(100);
  v_approval_status       VARCHAR2(30);
  v_batch_error_flag      VARCHAR2(100);
  v_invoice_num           VARCHAR2(30);
  v_trx_type              VARCHAR2(30);
  v_letra_trx             VARCHAR2(30);
  v_dgi_code              VARCHAR2(30);
  v_exchange_rate_type    VARCHAR2(30);
  v_exchange_rate         NUMBER;
  v_exchange_rate_date    DATE;
  v_errmsg                VARCHAR2(2000);
  v_funds_return_code     VARCHAR2(10);
  v_empresa               VARCHAR2(200);
  v_payment_method_code   VARCHAR2(30);
  v_cont_line             NUMBER;
  v_original_invoice_amount  NUMBER;
  v_check_date            DATE;
  v_fecha_inicio_periodo  DATE;                  -- 28/05/2019
  v_description           VARCHAR2(240);         -- 16/09/2026 descripcion truncada de forma segura por bytes
  v_line_desc             VARCHAR2(240);         -- 16/09/2026 descripcion de linea truncada de forma segura por bytes

  --
  -- Cursor para obtener los Anticipos pagos y
  -- sin Nota de Credito generada
  --
  CURSOR c_antic IS
  SELECT ai.*,
         aid.xx_ap_interes
    FROM ap_invoices  ai,
         ap_invoices_all_dfv aid
   WHERE ai.ROWID = aid.row_id
     AND ai.invoice_type_lookup_code     = 'STANDARD'
     --AND ai.global_attribute11           IN ('040', '04033', '04032', '04034')-- = fnd_profile.value('XX_AP_TRX_ANTIC')
	 AND (ai.global_attribute11 = '040'
	      OR ai.global_attribute11 IN (SELECT flv_dfv.xx_tipo_operacion
                                       FROM fnd_lookup_values_vl          flv
                                           ,fnd_lookup_values_dfv         flv_dfv
                                       WHERE flv.lookup_type = 'XX_PO_PROPIEDADES_TIPO_UVA'
                                       AND   flv.ROWID       = flv_dfv.row_id
		                              )
	     )
     AND nvl(ai.payment_status_flag,'N') = 'Y'
     AND aid.xx_ap_nc_generated          IS NULL;

  --
  -- Cursor para obtener las lineas de
  -- los Anticipos
  --
  CURSOR c_lines(p_invoice_id NUMBER) IS
  SELECT ail.*
    FROM ap_invoice_lines  ail
   WHERE ail.invoice_id             = p_invoice_id
     --AND ail.line_type_lookup_code != 'AWT';
     AND ail.line_type_lookup_code = 'ITEM'
     AND Nvl(ail.discarded_flag, 'N') = 'N';

     -- Cursor para obtener las Distribuciones del anticipo
  CURSOR c_dist(p_invoice_id NUMBER,
                p_invoice_line_num NUMBER,
                p_line_type_lookup_code  VARCHAR2 )IS
  SELECT aid.dist_code_combination_id,
         aid.amount
    FROM ap_invoice_distributions_all aid
   WHERE aid.invoice_id               = p_invoice_id
     AND aid.invoice_line_number      = p_invoice_line_num
     --AND aid.line_type_lookup_code    = p_line_type_lookup_code
     ;


  BEGIN
    xx_debug_pk.force_on(p_output          => 'CONC_LOG'
                        ,p_level           => 1
                        ,p_directory       => NULL
                        ,p_file            => NULL
                        ,p_other_statement => NULL
                        ,p_message_length  => 4000);
    xx_debug_pk.debug('PROCESO PRINCIPAL + ',1);
    /*
    SELECT    substr(hr.global_attribute8,1,80)
    INTO      v_empresa
    FROM      hr_locations_all hr
    WHERE     hr.location_id =  xx_util_pk.get_location_id;
    */
    xx_debug_pk.debug(v_empresa,1);


    --
    -- Recorro el cursor de Anticipos pagos y sin Nota de Credito
    --
    FOR r_antic IN c_antic LOOP

      xx_debug_pk.debug('------------------------------------------------------------------------------------------------------------------------------------------------------------------------',1);
      xx_debug_pk.debug('INICIO RECORRIDA CURSOR R_ANTIC PARA EL ANTICIPO: '||R_ANTIC.INVOICE_NUM,1);

    --
    -- Inicializo Variables
    --
    --v_trx_type          := fnd_profile.value('XX_AP_ANTIC_TRX_TYPE');
    /*
    IF r_antic.global_attribute11 = '040' THEN
      v_trx_type := fnd_profile.value('XX_AP_ANTIC_TRX_TYPE');
	  v_original_invoice_amount := NVL(r_antic.original_invoice_amount, 0);
    ELSIF r_antic.global_attribute11 = '04033' THEN
      v_trx_type := 'NC_UVA_CYA';
	  v_original_invoice_amount := NVL(r_antic.original_invoice_amount, 0) * -1;
    ELSIF r_antic.global_attribute11 = '04032' THEN
      v_trx_type := 'NC_UVA_ANT';
	  v_original_invoice_amount := NVL(r_antic.original_invoice_amount, 0) * -1;
	ELSIF r_antic.global_attribute11 = '04034' THEN
      v_trx_type := 'NC_UVA_CCG';
	  v_original_invoice_amount := NVL(r_antic.original_invoice_amount, 0) * -1;
    END IF;
    */

    IF r_antic.global_attribute11 = '040' THEN
      v_trx_type := fnd_profile.value('XX_AP_ANTIC_TRX_TYPE');
	  v_original_invoice_amount := NVL(r_antic.original_invoice_amount, 0);
	ELSE
      SELECT flv_dfv.xx_nc_ant
	  INTO v_trx_type
      FROM fnd_lookup_values_vl          flv
          ,fnd_lookup_values_dfv         flv_dfv
      WHERE flv.lookup_type = 'XX_PO_PROPIEDADES_TIPO_UVA'
      AND   flv.ROWID       = flv_dfv.row_id
      AND   flv_dfv.xx_tipo_operacion = r_antic.global_attribute11
      ;

	  v_original_invoice_amount := NVL(r_antic.original_invoice_amount, 0);
	END IF;

    IF v_trx_type IS NULL THEN
      v_errmsg:= 'Asignar un valor a la Opcion de Perfil '||
                 'XX AP: Tipo de Transaccion Notas de Credito por Anticipos.';
      xx_debug_pk.debug(v_errmsg,1);
      xx_msg_pk.error(v_errmsg);
      retcode := 1;
      RETURN;
    ELSE
      xx_debug_pk.debug('v_trx_type: '||v_trx_type,1);
    END IF;

    v_letra_trx         := fnd_profile.value('XX_AP_ANTIC_LETRA_TRX');

    IF v_letra_trx IS NULL THEN
      v_errmsg:='Asignar un valor a la Opcion de Perfil '||
                'XX AP: Letra de Transaccion  Notas de Credito por Anticipos.';
      xx_debug_pk.debug(v_errmsg,1);
      xx_msg_pk.error(v_errmsg);
      retcode := 1;
      RETURN;
    ELSE
      xx_debug_pk.debug('v_letra_trx: '||v_letra_trx,1);
    END IF;

    --
    -- Obtengo DGI Code por Tipo de Trx y Letra
    --
    xx_debug_pk.debug('Obtengo dgi_code para trx_category: '||v_trx_type||
                      ' y trx_letter: '||v_letra_trx,1);
    BEGIN
      SELECT dgi_code
        INTO v_dgi_code
        FROM jl_ar_ap_trx_dgi_codes
       WHERE trx_category = v_trx_type
         AND trx_letter   = v_letra_trx;
    EXCEPTION
      WHEN OTHERS THEN
        v_errmsg:='Error al Obtener el Codigo de DGI. Tipo Trx: '||v_trx_type||', Letra: '||v_letra_trx||'. Error: ' || SQLERRM;
        xx_debug_pk.debug(v_errmsg,1);
        xx_msg_pk.error(v_errmsg);
        retcode := 1;
        RETURN;
    END;
    xx_debug_pk.debug('v_dgi_code: '||v_dgi_code,1);

    v_org_id := mo_global.get_current_org_id; --fnd_profile.value('ORG_ID');

    xx_debug_pk.debug('v_ORG_ID: '||v_org_id);


      v_cont_line := 0;

      v_invoice_id     := NULL;
      v_int_invoice_id := NULL;
      v_po_number      := NULL;
      v_check_id       := NULL;
      v_checkrun_name  := NULL;
      v_max_invoice    := NULL;
      v_aux            := NULL;
      v_invoice_num    := NULL;

      --
      -- Obtengo el invoice_id y el nro de factura
      --
      BEGIN
        SELECT ap_invoices_interface_s.NEXTVAL
          INTO v_int_invoice_id
          FROM dual;
      EXCEPTION
        WHEN OTHERS THEN
          v_errmsg := 'Error al obtener el int_invoice_id: '||SQLERRM;
          xx_debug_pk.debug(v_errmsg,1);
          xx_msg_pk.error(v_errmsg);
          retcode := 1;
          RETURN;
      END;
      xx_debug_pk.debug('v_int_invoice_id: '||v_int_invoice_id,1);

      --
      -- Obtengo el Check_id y el nro de Orden de Pago
      --
      BEGIN
        SELECT ac.doc_sequence_value,
               ac.check_id,
               ac.checkrun_name,
               ac.exchange_rate,
               ac.exchange_date,
               ac.exchange_rate_type,
               ac.check_date
          INTO v_po_number,
               v_check_id,
               v_checkrun_name,
               v_exchange_rate,
               v_exchange_rate_date,
               v_exchange_rate_type,
               v_check_date
          FROM ap_invoice_payments aip,
               ap_checks ac
         WHERE aip.check_id   = ac.check_id
           AND aip.invoice_id = r_antic.invoice_id
           AND ac.status_lookup_code  != 'VOIDED'
           AND ROWNUM < 2;               --Levanto el primer pago en el caso que tenga pagos parciales
      EXCEPTION
        WHEN OTHERS THEN
          v_errmsg := 'Error al obtener el Numero de OP: '||SQLERRM;
          xx_debug_pk.debug(v_errmsg,1);
          xx_msg_pk.error(v_errmsg);
          retcode := 1;
          RETURN;
      END;
      xx_debug_pk.debug('v_po_number: '||v_po_number,1);
      xx_debug_pk.debug('v_check_id: '||v_check_id,1);
      xx_debug_pk.debug('v_checkrun_name: '||v_checkrun_name,1);
      xx_debug_pk.debug('v_exchange_rate: '||v_exchange_rate,1);
      xx_debug_pk.debug('v_exchange_rate_date: '||v_exchange_rate_date,1);
      xx_debug_pk.debug('v_exchange_rate_type: '||v_exchange_rate_type,1);
      xx_debug_pk.debug('v_check_date: '||v_check_date,1);

      -- 28/05/2019 INICIO: verificar si v_check_date est?n un per?o de AR abierto
      BEGIN
        SELECT  ps.start_date
        INTO    v_fecha_inicio_periodo
        FROM    gl_period_statuses ps,
                GL_SETS_OF_BOOKS sob,
                FND_APPLICATION_VL fnd,
                HR_OPERATING_UNITS un
        WHERE   1=1
                AND sob.SET_OF_BOOKS_ID       = ps.SET_OF_BOOKS_ID
                AND fnd.application_id        = ps.application_id
                AND ps.adjustment_period_flag = 'N'
                AND un.SET_OF_BOOKS_ID = SOB.set_of_books_id
                AND ps.closing_status= 'O'                                      -- PERIODO ABIERTO
                AND fnd.product_code='AP'                                       -- MODULO AR (es para generar nc por anticipo)
                AND un.organization_id=fnd_profile.value('ORG_ID')
                AND Trunc(v_check_date) BETWEEN ps.start_date AND ps.end_date;         -- que la fecha a utilizar se encuentre en un perido: ABIERTO y del modulo de AR
      EXCEPTION
        WHEN OTHERS THEN
          v_fecha_inicio_periodo:=NULL;
      END;

      IF v_fecha_inicio_periodo IS NULL THEN
        BEGIN
          SELECT  Min(ps.start_date)
          INTO    v_fecha_inicio_periodo
          FROM    gl_period_statuses ps,
                  GL_SETS_OF_BOOKS sob,
                  FND_APPLICATION_VL fnd,
                  HR_OPERATING_UNITS un
          WHERE   1=1
                  AND sob.SET_OF_BOOKS_ID       = ps.SET_OF_BOOKS_ID
                  AND fnd.application_id        = ps.application_id
                  AND ps.adjustment_period_flag = 'N'
                  AND un.SET_OF_BOOKS_ID = SOB.set_of_books_id
                  AND ps.closing_status= 'O'                                    -- PERIODO ABIERTO
                  AND fnd.product_code='AP'                                     -- MODULO AR (es para generar nc por anticipo)
                  AND un.organization_id=fnd_profile.value('ORG_ID');
        EXCEPTION
          WHEN OTHERS THEN
            v_fecha_inicio_periodo:=v_check_date;
        END;
        v_check_date:=v_fecha_inicio_periodo;
      END IF;
      xx_debug_pk.debug('Fecha verificada en periodo de AR abierto: v_check_date: '||v_check_date,1);
      -- 28/05/2019 FIN: verificar si v_check_date est?n un per?o de AR abierto



      /* REEMPLAZO ESTE BLOQUE POR EL USO DE LA SECUENCIA   XX_AP_NC_ANTICIPO_S
      BEGIN
        SELECT max(substr(ai.invoice_num,1,4))
          INTO v_max_invoice
          FROM ap_invoices ai
         WHERE ai.global_attribute11 = v_trx_type
           AND ai.invoice_num        like '%'||to_char(v_po_number)||'NC'
           AND ai.vendor_id          = r_antic.vendor_id;
      EXCEPTION
        WHEN NO_DATA_FOUND THEN
          null;
        WHEN OTHERS THEN
          v_errmsg := 'Error al obtener el Maximo numero de factura para la OP: '||SQLERRM;
          xx_debug_pk.debug(v_errmsg,1);
          xx_msg_pk.error(v_errmsg);
          retcode := 1;
          RETURN;
      END;
      */
      v_max_invoice := xx_ap_nc_anticipo_s.NEXTVAL;
      xx_debug_pk.debug('v_max_invoice: '||v_max_invoice,1);
      SELECT To_Number(SubStr(To_Char(v_max_invoice,'0000000000'),8,4)) INTO v_aux FROM dual;
      --v_invoice_num := lpad(nvl(v_max_invoice,0) + 1,4,0)||'-'||lpad(v_po_number,8,0)||'NC';
      v_invoice_num := lpad(nvl(v_aux,0) + 1,4,0)||'-'||lpad(v_po_number,8,0)||'NC';
      xx_debug_pk.debug('Int. Invoice Id:'||v_int_invoice_id,1);
      xx_debug_pk.debug('Numero ND:'||v_invoice_num,1);


      --Busco el payment method configurado en el prooveedor primero a nivel site
      --y luego a nivel cabecera, si estuviera vacio
      --lo carga del perfil XX_PAYMENT_METHOD_INT_NC_ANT

        find_payment_method_site(p_vendor_id           => r_antic.vendor_id,
                                 p_vendor_site_id      => r_antic.vendor_site_id,
                                 x_payment_method_code => v_payment_method_code
                                );
        xx_debug_pk.debug('Site v_payment_method_code= '||v_payment_method_code,1);

        IF v_payment_method_code IS NULL THEN
          find_payment_method_header(p_vendor_id      => r_antic.vendor_id,
                                     x_payment_method_code => v_payment_method_code
                                    );
          xx_debug_pk.debug('Header v_payment_method_code= '||v_payment_method_code,1);

          IF v_payment_method_code IS NULL THEN
            v_payment_method_code := fnd_profile.Value('XX_AP_PAYMENT_METHOD_INT_NC_ANTIC');
            xx_debug_pk.debug('Desde perfil v_payment_method_code= '||v_payment_method_code,1);
          END IF;
        END IF;

      -- 16/09/2026 INICIO: truncado seguro por BYTES (no por caracteres) para evitar ORA-12899
      -- con acentos/ñ en charset AL32UTF8, donde substr(x,0,240) por caracteres puede dar 241 bytes
      v_description := trunc_bytes(v_checkrun_name||' - '||r_antic.description, 240);
      -- 16/09/2026 FIN

      --
      -- Inserto la cabecera de la Nota de Credito
      --
      xx_debug_pk.debug('INICIO Inserto Cabecera de Nota de Credito',1);
      INSERT INTO ap_invoices_interface
            (invoice_id,
             invoice_num,
             invoice_type_lookup_code,
             invoice_date,
             vendor_id,
             vendor_site_id,
             invoice_amount,
             invoice_currency_code,
             terms_id,
             accts_pay_code_combination_id,
             description,
             source,
             last_update_date,
             last_updated_by,
             last_update_login,
             creation_date,
             created_by,
             group_id,
             payment_currency_code,
             payment_method_lookup_code,
             pay_group_lookup_code,
             invoice_received_date,
             gl_date,
             org_id,
             terms_date,
             attribute_category,
             attribute2,
             attribute11,   --contrato
             attribute13,   --planta
             attribute14,
             -- 21/10/2020 INICIO: agregar m?info del comprobante original a la nc que se genera
             attribute7,    -- 21/10/2020 CONTRATO EXPORTACION
             attribute8,    -- 21/10/2020 PORCENTAJE A LIBERAR POR ANTICIPOS
             attribute1,    -- 21/10/2020 MARCA CODIGO DE BARRAS
             -- 21/10/2020 FIN: agregar m?info del comprobante original a la nc que se genera
             global_attribute_category,
             global_attribute1,
             global_attribute11,
             global_attribute12,
             global_attribute13,
             global_attribute17,
             global_attribute18,
             exchange_rate,
             exchange_date,
             exchange_rate_type,
             payment_method_code,
			 original_invoice_amount
          )
      VALUES
            (v_int_invoice_id,
             v_invoice_num,
             'CREDIT',
             Nvl(v_check_date,trunc(SYSDATE)),   --trunc(SYSDATE), 08/11/2018   cambio para generar el anticipo con la fecha del comprobante a pagar
             r_antic.vendor_id,
             r_antic.vendor_site_id,
             r_antic.invoice_amount * (-1),
             r_antic.invoice_currency_code,
             NULL,
             r_antic.accts_pay_code_combination_id,
             -- 21/10/2020 INICIO: agregar m?info del comprobante original a la nc que se genera
             --'NC Generada Automaticamente : '||v_checkrun_name,
             v_description,   -- 16/09/2026 truncado seguro por bytes (antes: substr(v_checkrun_name||' - '||r_antic.description, 0, 240))
             -- 21/10/2020 FIN: agregar m?info del comprobante original a la nc que se genera
             'XX_ANTICIPO',
             SYSDATE,
             fnd_global.user_id,
             fnd_global.login_id,
             SYSDATE,
             fnd_global.user_id,
             v_group_id,
             r_antic.payment_currency_code,
             NULL, --v_pymt_method,
             NULL, --v_pay_group,
             Nvl(v_check_date,trunc(SYSDATE)), -- trunc(SYSDATE),  08/11/2018   --invoice_received_date,
             Nvl(v_check_date,trunc(SYSDATE)), -- trunc(SYSDATE),  08/11/2018   --gl_date
             v_org_id,
             Nvl(v_check_date,trunc(SYSDATE)), -- trunc(SYSDATE),  08/11/2018   --terms_date
             NULL,
             NULL,
             r_antic.attribute11,                                        --NULL,                              contrato
             Nvl(r_antic.attribute13,fnd_profile.value('XX_AP_PLANTA')), --fnd_profile.value('XX_AP_PLANTA'), planta
             r_antic.xx_ap_interes,
             -- 21/10/2020 INICIO: agregar m?info del comprobante original a la nc que se genera
             r_antic.attribute7,    -- 21/10/2020 CONTRATO EXPORTACION
             r_antic.attribute8,    -- 21/10/2020 PORCENTAJE A LIBERAR POR ANTICIPOS
             r_antic.attribute1,    -- 21/10/2020 MARCA CODIGO DE BARRAS
             -- 21/10/2020 FIN: agregar m?info del comprobante original a la nc que se genera
             'JL.AR.APXIISIM.INVOICES_FOLDER',
             r_antic.invoice_id,
             v_trx_type,
             v_letra_trx,
             v_dgi_code,
             'N',
             r_antic.global_attribute18,
             decode(v_exchange_rate_type,'User',v_exchange_rate,''),
             decode(v_exchange_rate_type,'User','',v_exchange_rate_date),
             v_exchange_rate_type,
             v_payment_method_code,
			 v_original_invoice_amount
           );
           xx_debug_pk.debug('FIN Inserto Cabecera de Nota de Credito',1);

      --
      -- Recorro el cursor de las Distribuciones
      --
      FOR r_lines IN c_lines(r_antic.invoice_id) LOOP

          xx_debug_pk.debug('INICIO RECORRIDA CURSOR R_DISTR PARA EL '||
                            'r_antic.invoice_id: '||R_ANTIC.INVOICE_ID,1);
          FOR r_distr IN c_dist(r_antic.invoice_id,
                                 r_lines.line_number,
                                 r_lines.line_type_lookup_code ) LOOP
              --
              -- Inserto lineas de Distribucion
              --
              xx_debug_pk.debug('INICIO Inserto linea de la factura nro:'||
                                 r_lines.line_number,1);

              v_cont_line := v_cont_line + 1;

              xx_debug_pk.debug('Inserta dist_code_combination_id = '||
                                 r_distr.dist_code_combination_id);

              -- 16/09/2026: precalculo fuera del SQL porque las funciones propias
              -- no se pueden invocar directamente dentro de un INSERT (PLS-00231)
              v_line_desc := trunc_bytes('Correspondiente al Comprobante: ' || r_antic.invoice_num, 240);

            INSERT INTO ap_invoice_lines_interface
                  (   invoice_id,
                      invoice_line_id,
                      line_number,
                      line_type_lookup_code,
                      amount,
                      dist_code_combination_id,
                      accounting_date,
                      description,
                      last_updated_by,
                      last_update_date,
                      last_update_login,
                      created_by,
                      creation_date,
                      org_id,
                      tax_code_id,
                      --- tax_recoverable_flag,
                      tax_code_override_flag,
                      ---tax_recovery_override_flag,
                      global_attribute_category,
                      global_attribute3,
                      tax_regime_code,
                      tax,
                      tax_status_code,
                      tax_rate_code,
                      tax_classification_code
                   )
                   VALUES
                    (v_int_invoice_id,
                     ap_invoice_lines_interface_s.NEXTVAL,
                     v_cont_line, --r_lines.line_number,
                     r_lines.line_type_lookup_code,
                     r_distr.amount * (-1),
                     r_distr.dist_code_combination_id,
                     Nvl(v_check_date,trunc(SYSDATE)), -- trunc(SYSDATE),  08/11/2018   --accounting_date,
                     v_line_desc, -- 16/09/2026 truncado seguro por bytes
                     fnd_global.user_id,
                     SYSDATE,
                     fnd_global.login_id,
                     fnd_global.user_id,
                     SYSDATE,
                     v_org_id,
                     r_lines.tax_code_id,
                     --r_distr.tax_recoverable_flag,
                     'Y',
                     --r_distr.tax_recovery_override_flag,
                     'JL.AR.APXIISIM.LINES_FOLDER',
                     nvl(r_lines.global_attribute3,r_antic.global_attribute18),
                     r_lines.tax_regime_code ,
                     r_lines.tax              ,
                     r_lines.tax_status_code  ,
                     r_lines.tax_rate_code    ,
                     r_lines.tax_classification_code
                     );
         END LOOP;

         xx_debug_pk.debug('FIN Inserto linea de Distribucion nro:'||r_lines.line_number,1);

                 xx_debug_pk.debug('FIN RECORRIDA CURSOR R_DUSTR PARA EL r_antic.invoice_id: '||R_ANTIC.INVOICE_ID,1);
      END LOOP; --r_lines

      --
      -- Corro la importacion de la Nota de Credito
      --
      xx_debug_pk.debug('INICIO Corro la importacion de la NC',1);

      IF Ap_Import_Invoices_Pkg.import_invoices(
           p_batch_name           => 'NC Generada '||TO_CHAR(SYSDATE,'dd/mm/yyyy'),
           p_gl_date              => SYSDATE,
           p_hold_code            => '',
           p_hold_reason          => '',
           p_commit_cycles        => NULL,
           p_source               => 'XX_ANTICIPO',
           p_group_id             => v_group_id,
           p_conc_request_id      => NULL,
           p_debug_switch         => 'Y',
           p_org_id               => v_org_id,
           p_batch_error_flag     => v_batch_error_flag,
           p_invoices_fetched     => v_invoices_fetches,
           p_invoices_created     => v_invoices_created,
           p_total_invoice_amount => v_total_invoice_amount,
           p_print_batch          => v_print_batch,
           p_calling_sequence     => 'NC. Generada automaticamente') THEN
           --p_invoice_interface_id    => v_int_invoice_id) THEN

        xx_debug_pk.debug('Error flag:'||v_batch_error_flag,1);
        xx_debug_pk.debug('NC recuperadas:'||v_invoices_fetches,1);
        xx_debug_pk.debug('NC creadas:'||v_invoices_created,1);
        xx_debug_pk.debug('Se genero la Nota de Credito Numero: '||v_invoice_num,1);
      END IF;
      xx_debug_pk.debug('FIN Corro la importacion de la NC',1);

      --
      -- Obtengo el invoice_id a partir del Numero de Factura y Proveedor
      --

      BEGIN
        SELECT invoice_id
          INTO v_invoice_id
          FROM ap_invoices
         WHERE invoice_num = v_invoice_num
           AND vendor_id   = r_antic.vendor_id;
      EXCEPTION
        WHEN OTHERS THEN
          v_errmsg := 'Error al obtener el invoice_id generado: '||SQLERRM;
          xx_debug_pk.debug(v_errmsg,1);
          xx_msg_pk.error(v_errmsg);
          v_invoice_id := NULL;
          retcode := 1;
      END;
      xx_debug_pk.debug('Invoice_id nuevo de Nota de Credito Creada: '||v_invoice_id,1);

      --
      -- Corro la aprobacion de la NC generada
      --
      xx_debug_pk.debug('INICIO Corro la aprobacion de la NC generada',1);
      Ap_Approval_Pkg.Approve( p_run_option          => ''
                              ,p_invoice_batch_id    => ''
                              ,p_begin_invoice_date  => ''
                              ,p_end_invoice_date    => ''
                              ,p_vendor_id           => ''
                              ,p_pay_group           => ''
                              ,p_invoice_id          => v_invoice_id
                              ,p_entered_by          => ''
                              ,p_set_of_books_id     => ''
                              ,p_trace_option        => ''
                              ,p_conc_flag           => 'N'
                              ,p_holds_count         => v_holds
                              ,p_approval_status     => v_approval_status
                              ,p_funds_return_code   => v_funds_return_code
                              ,p_calling_sequence    => 'VALIDATE_AND_APPROVE');

      xx_debug_pk.debug('FIN Corro la aprobacion de la NC generada',1);
      xx_debug_pk.debug('Approve Status: '||v_approval_status,1);

      IF v_approval_status IN ('APPROVED') THEN
        xx_debug_pk.debug( 'La Nota de Credito invoice_num: '||v_invoice_num||
                           ' quedo con estado ' || v_approval_status,1);
      ELSE
        xx_debug_pk.debug('WARNING La Nota de Credito invoice_num '||
                          v_invoice_num|| ' No pudo ser Aprobada',1);
        retcode:= 1;
      END IF;

      --
      -- Actualizo al Anticipo con la marca que se genero la Nota de Credito
      --
      BEGIN
        UPDATE ap_invoices_all
           SET attribute9 = v_invoice_id
         WHERE invoice_id = r_antic.invoice_id
               AND invoice_amount = r_antic.invoice_amount;
      EXCEPTION
        WHEN OTHERS THEN
          xx_debug_pk.debug('Error al actualizar el Anticipo'||r_antic.invoice_num || SQLERRM,1);
          retcode:= 1;
      END;

      COMMIT;

      xx_debug_pk.debug( 'ATTRIBUTE9 del anticipo '||r_antic.invoice_num||' fue actualizado con el id '||v_invoice_id||' correspondiente a la nota de credito por aticipo '||v_invoice_num,1);
      xx_debug_pk.debug('FIN RECORRIDA CURSOR R_ANTIC PARA EL ANTICIPO: '||R_ANTIC.INVOICE_NUM,1);

v_invoice_id:=-1;


    END LOOP; --r_antic
    xx_debug_pk.debug('PROCESO PRINCIPAL - ',1);
  EXCEPTION
    WHEN OTHERS THEN
      xx_debug_pk.debug('Error generico: '||SQLERRM,1);
      retcode := 1;
  END principal;







/*=========================================================================*
|                                                                          |
| Public procedure                                                         |
|    princial sin fecha sysdate para la generacion del comprobante         |
|                                                                          |
| Description                                                              |
|    Proceso de generacion de Notas de Debito por Diferencia de Cambio     |
|                                                                          |
| Parameters                                                               |
|    errbuf          OUT     varchar2  mandatorio para ejecutarse como     |
|                                      package concurrente                 |
|    retcode         OUT     varchar2  mandatorio para ejecutarse como     |
|                                      package concurrente                 |
|                                                                          |
+=========================================================================*/
--princial sin fecha sysdate para la generacion del comprobante
PROCEDURE principal_no_usar(errbuf           OUT VARCHAR2,
                      retcode           OUT VARCHAR2) IS

  v_int_invoice_id        NUMBER;
  v_invoice_id            NUMBER;
  v_org_id                NUMBER;
  v_group_id              NUMBER:=TO_NUMBER(TO_CHAR(SYSDATE,'hh24miss'));
  v_holds                 NUMBER;
  v_invoices_fetches      NUMBER;
  v_invoices_created      NUMBER;
  v_total_invoice_amount  NUMBER;
  v_check_id              NUMBER;
  v_po_number             NUMBER;
  v_max_invoice           NUMBER;
  v_aux                   NUMBER;
  v_print_batch           VARCHAR2(100);
  v_checkrun_name         VARCHAR2(100);
  v_approval_status       VARCHAR2(30);
  v_batch_error_flag      VARCHAR2(100);
  v_invoice_num           VARCHAR2(30);
  v_trx_type              VARCHAR2(30);
  v_letra_trx             VARCHAR2(30);
  v_dgi_code              VARCHAR2(30);
  v_exchange_rate_type    VARCHAR2(30);
  v_exchange_rate         NUMBER;
  v_exchange_rate_date    DATE;
  v_errmsg                VARCHAR2(2000);
  v_funds_return_code     VARCHAR2(10);
  v_empresa               VARCHAR2(200);
  v_payment_method_code   VARCHAR2(30);
  v_cont_line             NUMBER;
  v_description            VARCHAR2(240);        -- 16/09/2026 descripcion truncada de forma segura por bytes
  v_line_desc              VARCHAR2(240);        -- 16/09/2026 descripcion de linea truncada de forma segura por bytes
  --
  -- Cursor para obtener los Anticipos pagos y
  -- sin Nota de Credito generada
  --
  CURSOR c_antic IS
  SELECT ai.*,
         aid.xx_ap_interes
    FROM ap_invoices  ai,
         ap_invoices_all_dfv aid
   WHERE ai.ROWID = aid.row_id
     AND ai.invoice_type_lookup_code     = 'STANDARD'
     AND ai.global_attribute11           = fnd_profile.value('XX_AP_TRX_ANTIC')
     AND nvl(ai.payment_status_flag,'N') = 'Y'
     AND aid.xx_ap_nc_generated          IS NULL;

  --
  -- Cursor para obtener las lineas de
  -- los Anticipos
  --
  CURSOR c_lines(p_invoice_id NUMBER) IS
  SELECT ail.*
    FROM ap_invoice_lines  ail
   WHERE ail.invoice_id             = p_invoice_id
     --AND ail.line_type_lookup_code != 'AWT';
     AND ail.line_type_lookup_code = 'ITEM'
     AND Nvl(ail.discarded_flag, 'N') = 'N';

     -- Cursor para obtener las Distribuciones del anticipo
  CURSOR c_dist(p_invoice_id NUMBER,
                p_invoice_line_num NUMBER,
                p_line_type_lookup_code  VARCHAR2 )IS
  SELECT aid.dist_code_combination_id,
         aid.amount
    FROM ap_invoice_distributions_all aid
   WHERE aid.invoice_id               = p_invoice_id
     AND aid.invoice_line_number      = p_invoice_line_num
     --AND aid.line_type_lookup_code    = p_line_type_lookup_code
     ;


  BEGIN
    xx_debug_pk.force_on(p_output          => 'CONC_LOG'
                        ,p_level           => 1
                        ,p_directory       => NULL
                        ,p_file            => NULL
                        ,p_other_statement => NULL
                        ,p_message_length  => 4000);
    xx_debug_pk.debug('PROCESO PRINCIPAL + ',1);
    /*
    SELECT    substr(hr.global_attribute8,1,80)
    INTO      v_empresa
    FROM      hr_locations_all hr
    WHERE     hr.location_id =  xx_util_pk.get_location_id;
    */
    xx_debug_pk.debug(v_empresa,1);

    --
    -- Inicializo Variables
    --
    v_trx_type          := fnd_profile.value('XX_AP_ANTIC_TRX_TYPE');

    IF v_trx_type IS NULL THEN
      v_errmsg:= 'Asignar un valor a la Opcion de Perfil '||
                 'XX AP: Tipo de Transaccion Notas de Credito por Anticipos.';
      xx_debug_pk.debug(v_errmsg,1);
      xx_msg_pk.error(v_errmsg);
      retcode := 1;
      RETURN;
    ELSE
      xx_debug_pk.debug('v_trx_type: '||v_trx_type,1);
    END IF;

    v_letra_trx         := fnd_profile.value('XX_AP_ANTIC_LETRA_TRX');

    IF v_letra_trx IS NULL THEN
      v_errmsg:='Asignar un valor a la Opcion de Perfil '||
                'XX AP: Letra de Transaccion  Notas de Credito por Anticipos.';
      xx_debug_pk.debug(v_errmsg,1);
      xx_msg_pk.error(v_errmsg);
      retcode := 1;
      RETURN;
    ELSE
      xx_debug_pk.debug('v_letra_trx: '||v_letra_trx,1);
    END IF;

    --
    -- Obtengo DGI Code por Tipo de Trx y Letra
    --
    xx_debug_pk.debug('Obtengo dgi_code para trx_category: '||v_trx_type||
                      ' y trx_letter: '||v_letra_trx,1);
    BEGIN
      SELECT dgi_code
        INTO v_dgi_code
        FROM jl_ar_ap_trx_dgi_codes
       WHERE trx_category = v_trx_type
         AND trx_letter   = v_letra_trx;
    EXCEPTION
      WHEN OTHERS THEN
        v_errmsg:='Error al Obtener el Codigo de DGI. Tipo Trx: '||v_trx_type||', Letra: '||v_letra_trx||'. Error: ' || SQLERRM;
        xx_debug_pk.debug(v_errmsg,1);
        xx_msg_pk.error(v_errmsg);
        retcode := 1;
        RETURN;
    END;
    xx_debug_pk.debug('v_dgi_code: '||v_dgi_code,1);

    v_org_id := mo_global.get_current_org_id; --fnd_profile.value('ORG_ID');

    xx_debug_pk.debug('v_ORG_ID: '||v_org_id);

    --
    -- Recorro el cursor de Anticipos pagos y sin Nota de Credito
    --
    FOR r_antic IN c_antic LOOP

      xx_debug_pk.debug('------------------------------------------------------------------------------------------------------------------------------------------------------------------------',1);
      xx_debug_pk.debug('INICIO RECORRIDA CURSOR R_ANTIC PARA EL ANTICIPO: '||R_ANTIC.INVOICE_NUM,1);

      v_cont_line := 0;

      v_invoice_id     := NULL;
      v_int_invoice_id := NULL;
      v_po_number      := NULL;
      v_check_id       := NULL;
      v_checkrun_name  := NULL;
      v_max_invoice    := NULL;
      v_aux            := NULL;
      v_invoice_num    := NULL;

      --
      -- Obtengo el invoice_id y el nro de factura
      --
      BEGIN
        SELECT ap_invoices_interface_s.NEXTVAL
          INTO v_int_invoice_id
          FROM dual;
      EXCEPTION
        WHEN OTHERS THEN
          v_errmsg := 'Error al obtener el int_invoice_id: '||SQLERRM;
          xx_debug_pk.debug(v_errmsg,1);
          xx_msg_pk.error(v_errmsg);
          retcode := 1;
          RETURN;
      END;
      xx_debug_pk.debug('v_int_invoice_id: '||v_int_invoice_id,1);

      --
      -- Obtengo el Check_id y el nro de Orden de Pago
      --
      BEGIN
        SELECT ac.doc_sequence_value,
               ac.check_id,
               ac.checkrun_name,
               ac.exchange_rate,
               ac.exchange_date,
               ac.exchange_rate_type
          INTO v_po_number,
               v_check_id,
               v_checkrun_name,
               v_exchange_rate,
               v_exchange_rate_date,
               v_exchange_rate_type
          FROM ap_invoice_payments aip,
               ap_checks ac
         WHERE aip.check_id   = ac.check_id
           AND aip.invoice_id = r_antic.invoice_id
           AND ac.status_lookup_code  != 'VOIDED'
           AND ROWNUM < 2;               --Levanto el primer pago en el caso que tenga pagos parciales
      EXCEPTION
        WHEN OTHERS THEN
          v_errmsg := 'Error al obtener el Numero de OP: '||SQLERRM;
          xx_debug_pk.debug(v_errmsg,1);
          xx_msg_pk.error(v_errmsg);
          retcode := 1;
          RETURN;
      END;
      xx_debug_pk.debug('v_po_number: '||v_po_number,1);
      xx_debug_pk.debug('v_check_id: '||v_check_id,1);
      xx_debug_pk.debug('v_checkrun_name: '||v_checkrun_name,1);
      xx_debug_pk.debug('v_exchange_rate: '||v_exchange_rate,1);
      xx_debug_pk.debug('v_exchange_rate_date: '||v_exchange_rate_date,1);
      xx_debug_pk.debug('v_exchange_rate_type: '||v_exchange_rate_type,1);

      /* REEMPLAZO ESTE BLOQUE POR EL USO DE LA SECUENCIA   XX_AP_NC_ANTICIPO_S
      BEGIN
        SELECT max(substr(ai.invoice_num,1,4))
          INTO v_max_invoice
          FROM ap_invoices ai
         WHERE ai.global_attribute11 = v_trx_type
           AND ai.invoice_num        like '%'||to_char(v_po_number)||'NC'
           AND ai.vendor_id          = r_antic.vendor_id;
      EXCEPTION
        WHEN NO_DATA_FOUND THEN
          null;
        WHEN OTHERS THEN
          v_errmsg := 'Error al obtener el Maximo numero de factura para la OP: '||SQLERRM;
          xx_debug_pk.debug(v_errmsg,1);
          xx_msg_pk.error(v_errmsg);
          retcode := 1;
          RETURN;
      END;
      */
      v_max_invoice := xx_ap_nc_anticipo_s.NEXTVAL;
      xx_debug_pk.debug('v_max_invoice: '||v_max_invoice,1);
      SELECT To_Number(SubStr(To_Char(v_max_invoice,'0000000000'),8,4)) INTO v_aux FROM dual;
      --v_invoice_num := lpad(nvl(v_max_invoice,0) + 1,4,0)||'-'||lpad(v_po_number,8,0)||'NC';
      v_invoice_num := lpad(nvl(v_aux,0) + 1,4,0)||'-'||lpad(v_po_number,8,0)||'NC';
      xx_debug_pk.debug('Int. Invoice Id:'||v_int_invoice_id,1);
      xx_debug_pk.debug('Numero ND:'||v_invoice_num,1);


      --Busco el payment method configurado en el prooveedor primero a nivel site
      --y luego a nivel cabecera, si estuviera vacio
      --lo carga del perfil XX_PAYMENT_METHOD_INT_NC_ANT

        find_payment_method_site(p_vendor_id           => r_antic.vendor_id,
                                 p_vendor_site_id      => r_antic.vendor_site_id,
                                 x_payment_method_code => v_payment_method_code
                                );
        xx_debug_pk.debug('Site v_payment_method_code= '||v_payment_method_code,1);

        IF v_payment_method_code IS NULL THEN
          find_payment_method_header(p_vendor_id      => r_antic.vendor_id,
                                     x_payment_method_code => v_payment_method_code
                                    );
          xx_debug_pk.debug('Header v_payment_method_code= '||v_payment_method_code,1);

          IF v_payment_method_code IS NULL THEN
            v_payment_method_code := fnd_profile.Value('XX_AP_PAYMENT_METHOD_INT_NC_ANTIC');
            xx_debug_pk.debug('Desde perfil v_payment_method_code= '||v_payment_method_code,1);
          END IF;
        END IF;

      -- 16/09/2026 INICIO: truncado seguro por BYTES para evitar ORA-12899
      v_description := trunc_bytes('NC Generada Automaticamente : '||v_checkrun_name, 240);
      -- 16/09/2026 FIN

      --
      -- Inserto la cabecera de la Nota de Credito
      --
      xx_debug_pk.debug('INICIO Inserto Cabecera de Nota de Credito',1);
      INSERT INTO ap_invoices_interface
            (invoice_id,
             invoice_num,
             invoice_type_lookup_code,
             invoice_date,
             vendor_id,
             vendor_site_id,
             invoice_amount,
             invoice_currency_code,
             terms_id,
             accts_pay_code_combination_id,
             description,
             source,
             last_update_date,
             last_updated_by,
             last_update_login,
             creation_date,
             created_by,
             group_id,
             payment_currency_code,
             payment_method_lookup_code,
             pay_group_lookup_code,
             invoice_received_date,
             gl_date,
             org_id,
             terms_date,
             attribute_category,
             attribute2,
             attribute11,   --contrato
             attribute13,   --planta
             attribute14,
             global_attribute_category,
             global_attribute11,
             global_attribute12,
             global_attribute13,
             global_attribute17,
             global_attribute18,
             exchange_rate,
             exchange_date,
             exchange_rate_type,
             payment_method_code
          )
      VALUES
            (v_int_invoice_id,
             v_invoice_num,
             'CREDIT',
             To_Date('30/10/2015','dd/mm/yyyy'),      --trunc(SYSDATE),     fecha factura manual
             r_antic.vendor_id,
             r_antic.vendor_site_id,
             r_antic.invoice_amount * (-1),
             r_antic.invoice_currency_code,
             NULL,
             r_antic.accts_pay_code_combination_id,
             v_description,   -- 16/09/2026 truncado seguro por bytes (antes: substr('NC Generada Automaticamente : '||v_checkrun_name, 0, 240))
             'XX_ANTICIPO',
             SYSDATE,
             fnd_global.user_id,
             fnd_global.login_id,
             SYSDATE,
             fnd_global.user_id,
             v_group_id,
             r_antic.payment_currency_code,
             NULL, --v_pymt_method,
             NULL, --v_pay_group,
             To_Date('30/10/2015','dd/mm/yyyy'),      --trunc(SYSDATE),     fecha factura manualtrunc(SYSDATE),
             To_Date('30/10/2015','dd/mm/yyyy'),      --trunc(SYSDATE),     fecha factura manualtrunc(SYSDATE),trunc(SYSDATE),
             v_org_id,
             To_Date('30/10/2015','dd/mm/yyyy'),      --trunc(SYSDATE),     fecha factura manualtrunc(SYSDATE),trunc(SYSDATE),
             NULL,
             NULL,
             r_antic.attribute11,                                        --NULL,                              contrato
             Nvl(r_antic.attribute13,fnd_profile.value('XX_AP_PLANTA')), --fnd_profile.value('XX_AP_PLANTA'), planta
             r_antic.xx_ap_interes,
             'JL.AR.APXIISIM.INVOICES_FOLDER',
             v_trx_type,
             v_letra_trx,
             v_dgi_code,
             'N',
             r_antic.global_attribute18,
             decode(v_exchange_rate_type,'User',v_exchange_rate,''),
             decode(v_exchange_rate_type,'User','',v_exchange_rate_date),
             v_exchange_rate_type,
             v_payment_method_code
           );
           xx_debug_pk.debug('FIN Inserto Cabecera de Nota de Credito',1);

      --
      -- Recorro el cursor de las Distribuciones
      --
      FOR r_lines IN c_lines(r_antic.invoice_id) LOOP

          xx_debug_pk.debug('INICIO RECORRIDA CURSOR R_DISTR PARA EL '||
                            'r_antic.invoice_id: '||R_ANTIC.INVOICE_ID,1);
          FOR r_distr IN c_dist(r_antic.invoice_id,
                                 r_lines.line_number,
                                 r_lines.line_type_lookup_code ) LOOP
              --
              -- Inserto lineas de Distribucion
              --
              xx_debug_pk.debug('INICIO Inserto linea de la factura nro:'||
                                 r_lines.line_number,1);

              v_cont_line := v_cont_line + 1;

              xx_debug_pk.debug('Inserta dist_code_combination_id = '||
                                 r_distr.dist_code_combination_id);

              -- 16/09/2026: precalculo fuera del SQL porque las funciones propias
              -- no se pueden invocar directamente dentro de un INSERT (PLS-00231)
              v_line_desc := trunc_bytes('Correspondiente al Comprobante: ' || r_antic.invoice_num, 240);

            INSERT INTO ap_invoice_lines_interface
                  (   invoice_id,
                      invoice_line_id,
                      line_number,
                      line_type_lookup_code,
                      amount,
                      dist_code_combination_id,
                      accounting_date,
                      description,
                      last_updated_by,
                      last_update_date,
                      last_update_login,
                      created_by,
                      creation_date,
                      org_id,
                      tax_code_id,
                      --- tax_recoverable_flag,
                      tax_code_override_flag,
                      ---tax_recovery_override_flag,
                      global_attribute_category,
                      global_attribute3,
                      tax_regime_code,
                      tax,
                      tax_status_code,
                      tax_rate_code,
                      tax_classification_code
                   )
                   VALUES
                    (v_int_invoice_id,
                     ap_invoice_lines_interface_s.NEXTVAL,
                     v_cont_line, --r_lines.line_number,
                     r_lines.line_type_lookup_code,
                     r_distr.amount * (-1),
                     r_distr.dist_code_combination_id,
                     To_Date('30/10/2015','dd/mm/yyyy'),      --trunc(SYSDATE),     fecha factura manualtrunc(SYSDATE), trunc(SYSDATE),
                     v_line_desc, -- 16/09/2026 truncado seguro por bytes
                     fnd_global.user_id,
                     SYSDATE,
                     fnd_global.login_id,
                     fnd_global.user_id,
                     SYSDATE,
                     v_org_id,
                     r_lines.tax_code_id,
                     --r_distr.tax_recoverable_flag,
                     'Y',
                     --r_distr.tax_recovery_override_flag,
                     'JL.AR.APXIISIM.LINES_FOLDER',
                     nvl(r_lines.global_attribute3,r_antic.global_attribute18),
                     r_lines.tax_regime_code ,
                     r_lines.tax              ,
                     r_lines.tax_status_code  ,
                     r_lines.tax_rate_code    ,
                     r_lines.tax_classification_code
                     );
         END LOOP;

         xx_debug_pk.debug('FIN Inserto linea de Distribucion nro:'||r_lines.line_number,1);

                 xx_debug_pk.debug('FIN RECORRIDA CURSOR R_DUSTR PARA EL r_antic.invoice_id: '||R_ANTIC.INVOICE_ID,1);
      END LOOP; --r_lines

      --
      -- Corro la importacion de la Nota de Credito
      --
      xx_debug_pk.debug('INICIO Corro la importacion de la NC',1);

      IF Ap_Import_Invoices_Pkg.import_invoices(
           p_batch_name           => 'NC Generada '||TO_CHAR(SYSDATE,'dd/mm/yyyy'),
           p_gl_date              => To_Date('30/10/2015','dd/mm/yyyy'),      --trunc(SYSDATE),     fecha factura manualtrunc(SYSDATE), SYSDATE,
           p_hold_code            => '',
           p_hold_reason          => '',
           p_commit_cycles        => NULL,
           p_source               => 'XX_ANTICIPO',
           p_group_id             => v_group_id,
           p_conc_request_id      => NULL,
           p_debug_switch         => 'Y',
           p_org_id               => v_org_id,
           p_batch_error_flag     => v_batch_error_flag,
           p_invoices_fetched     => v_invoices_fetches,
           p_invoices_created     => v_invoices_created,
           p_total_invoice_amount => v_total_invoice_amount,
           p_print_batch          => v_print_batch,
           p_calling_sequence     => 'NC. Generada automaticamente') THEN
           --p_invoice_interface_id    => v_int_invoice_id) THEN

        xx_debug_pk.debug('Error flag:'||v_batch_error_flag,1);
        xx_debug_pk.debug('NC recuperadas:'||v_invoices_fetches,1);
        xx_debug_pk.debug('NC creadas:'||v_invoices_created,1);
        xx_debug_pk.debug('Se genero la Nota de Credito Numero: '||v_invoice_num,1);
      END IF;
      xx_debug_pk.debug('FIN Corro la importacion de la NC',1);

      --
      -- Obtengo el invoice_id a partir del Numero de Factura y Proveedor
      --

      BEGIN
        SELECT invoice_id
          INTO v_invoice_id
          FROM ap_invoices
         WHERE invoice_num = v_invoice_num
           AND vendor_id   = r_antic.vendor_id;
      EXCEPTION
        WHEN OTHERS THEN
          v_errmsg := 'Error al obtener el invoice_id generado: '||SQLERRM;
          xx_debug_pk.debug(v_errmsg,1);
          xx_msg_pk.error(v_errmsg);
          v_invoice_id := NULL;
          retcode := 1;
      END;
      xx_debug_pk.debug('Invoice_id nuevo de Nota de Credito Creada: '||v_invoice_id,1);

      --
      -- Corro la aprobacion de la NC generada
      --
      xx_debug_pk.debug('INICIO Corro la aprobacion de la NC generada',1);
      Ap_Approval_Pkg.Approve( p_run_option          => ''
                              ,p_invoice_batch_id    => ''
                              ,p_begin_invoice_date  => ''
                              ,p_end_invoice_date    => ''
                              ,p_vendor_id           => ''
                              ,p_pay_group           => ''
                              ,p_invoice_id          => v_invoice_id
                              ,p_entered_by          => ''
                              ,p_set_of_books_id     => ''
                              ,p_trace_option        => ''
                              ,p_conc_flag           => 'N'
                              ,p_holds_count         => v_holds
                              ,p_approval_status     => v_approval_status
                              ,p_funds_return_code   => v_funds_return_code
                              ,p_calling_sequence    => 'VALIDATE_AND_APPROVE');

      xx_debug_pk.debug('FIN Corro la aprobacion de la NC generada',1);
      xx_debug_pk.debug('Approve Status: '||v_approval_status,1);

      IF v_approval_status IN ('APPROVED') THEN
        xx_debug_pk.debug( 'La Nota de Credito invoice_num: '||v_invoice_num||
                           ' quedo con estado ' || v_approval_status,1);
      ELSE
        xx_debug_pk.debug('WARNING La Nota de Credito invoice_num '||
                          v_invoice_num|| ' No pudo ser Aprobada',1);
        retcode:= 1;
      END IF;

      --
      -- Actualizo al Anticipo con la marca que se genero la Nota de Credito
      --
      BEGIN
        UPDATE ap_invoices_all
           SET attribute9 = v_invoice_id
         WHERE invoice_id = r_antic.invoice_id
               AND invoice_amount = r_antic.invoice_amount;
      EXCEPTION
        WHEN OTHERS THEN
          xx_debug_pk.debug('Error al actualizar el Anticipo'||r_antic.invoice_num || SQLERRM,1);
          retcode:= 1;
      END;

      COMMIT;

      xx_debug_pk.debug( 'ATTRIBUTE9 del anticipo '||r_antic.invoice_num||' fue actualizado con el id '||v_invoice_id||' correspondiente a la nota de credito por aticipo '||v_invoice_num,1);
      xx_debug_pk.debug('FIN RECORRIDA CURSOR R_ANTIC PARA EL ANTICIPO: '||R_ANTIC.INVOICE_NUM,1);

v_invoice_id:=-1;


    END LOOP; --r_antic
    xx_debug_pk.debug('PROCESO PRINCIPAL - ',1);
  EXCEPTION
    WHEN OTHERS THEN
      xx_debug_pk.debug('Error generico: '||SQLERRM,1);
      retcode := 1;
  END principal_no_usar;






-----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
FUNCTION calcular_imp_nc_dif_cbio (p_invoice_id IN NUMBER, p_amount IN NUMBER) RETURN NUMBER
-----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------
IS
l_importe NUMBER;
BEGIN
    l_importe:=0;
    BEGIN
      SELECT invoice_amount
      INTO   l_importe
      FROM   ap_invoices_all
      WHERE  invoice_id=p_invoice_id;
    EXCEPTION
      WHEN OTHERS THEN
        l_importe:=0;
    END;
    RETURN(l_importe+p_amount);
END calcular_imp_nc_dif_cbio;


END Xx_ap_Create_NC_Antic_PK;
/
