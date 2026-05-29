CREATE OR REPLACE PACKAGE BODY BOLINF.xx_ap_reemplazo_awt_pk AS
/*=========================================================================+
|                                                                          |
| Public Function                                                          |
|    Get_SISA                                                              |
|                                                                          |
| Description                                                              |
|                                                                          |
| Parameters                                                               |
|    p_invoice_id           IN     NUMBER    Id de la Factura              |
|    p_inv_dist_id          IN     NUMBER    ID de la distribucion de FC   |
|    p_supp_awt_code_id     IN     NUMBER    Id de AWT del Proveedor       |
|                                                                          |
+=========================================================================*/
FUNCTION Get_SISA(p_invoice_id               IN NUMBER,
                  p_inv_dist_id              IN NUMBER,
                  p_supp_awt_code_id         IN NUMBER,
				  p_awt_type_code            IN VARCHAR2) RETURN NUMBER
IS
  v_categoria          NUMBER;
  v_estado_cuit        VARCHAR2(10);
  v_cuit               VARCHAR2(20);
  v_flex_value         VARCHAR2(50);
  v_supp_awt_code_id   NUMBER;
  v_count_temp         NUMBER;
  v_vendor_id          NUMBER;
  v_amount             NUMBER;
  v_ret_iva_0          VARCHAR2(30):= 'RI 0';
  v_ret_op_granos_0    VARCHAR2(30):= 'OP GRANOS 0';
  v_org_sisa           VARCHAR2(1) := 'N';    

BEGIN

SELECT nvl(hou_dfv.xx_ap_sisa, 'N')
INTO v_org_sisa
FROM hr_all_organization_units hou
    ,hr_all_organization_units_dfv hou_dfv
WHERE hou.ROWID = hou_dfv.ROWID
AND   hou.organization_id = fnd_profile.VALUE('ORG_ID')
;
xx_debug_pk.debug('v_org_sisa = '||v_org_sisa);

IF v_org_sisa = 'Y' THEN
  xx_debug_pk.debug('SISA 1 p_invoice_id ='||p_invoice_id);
  xx_debug_pk.debug('SISA 1 p_inv_dist_id ='||p_inv_dist_id);
  xx_debug_pk.debug('SISA 1 p_supp_awt_code_id ='||p_supp_awt_code_id);
  xx_debug_pk.debug('SISA 1 p_awt_type_code ='||p_awt_type_code);

  SELECT nvl(base_amount, amount)  
  INTO v_amount 
  FROM ap_invoice_distributions 
  WHERE invoice_distribution_id = p_inv_dist_id
  ;

  xx_debug_pk.debug('SISA 1.1');

  IF v_amount < 0 THEN
    IF p_awt_type_code = 'RET_IVA' THEN
      SELECT ai.vendor_id
  	INTO v_vendor_id
      FROM ap_invoices   ai 
      WHERE invoice_id = p_invoice_id
      ;

      SELECT supp_awt_code_id
        INTO v_supp_awt_code_id
        FROM jl_zz_ap_supp_awt_types jzasat,
             jl_zz_ap_sup_awt_cd jzasac,
             ap_tax_codes atc
       WHERE jzasat.supp_awt_type_id = jzasac.supp_awt_type_id
         AND jzasac.tax_id           = atc.tax_id
         AND jzasat.awt_type_code    = p_awt_type_code
         AND jzasat.vendor_id        = v_vendor_id
         AND atc.name                = v_ret_iva_0
  	 ;

  	 RETURN v_supp_awt_code_id;

    ELSIF p_awt_type_code = 'OP_GRANOS' THEN
      SELECT ai.vendor_id
  	INTO v_vendor_id
      FROM ap_invoices   ai 
      WHERE invoice_id = p_invoice_id
      ;

      SELECT supp_awt_code_id
      INTO v_supp_awt_code_id
      FROM jl_zz_ap_supp_awt_types jzasat,
           jl_zz_ap_sup_awt_cd jzasac,
           ap_tax_codes atc
      WHERE jzasat.supp_awt_type_id = jzasac.supp_awt_type_id
       AND jzasac.tax_id           = atc.tax_id
       AND jzasat.awt_type_code    = p_awt_type_code
       AND jzasat.vendor_id        = v_vendor_id
       AND atc.name                = v_ret_op_granos_0;    

  	 RETURN v_supp_awt_code_id;

    END IF;  
  END IF;
  IF p_awt_type_code = 'RET_IVA' THEN
    SELECT ffv_dfv.categoria
          ,asu.num_1099||asu.global_attribute12
  		,ai.vendor_id
    INTO v_categoria 
          ,v_cuit  
  		,v_vendor_id
    FROM ap_invoices                 ai
        ,ap_invoices_all2_dfv            ai_dfv
        ,ap_suppliers                    asu
        ,fnd_lookup_values_vl            flv
        ,fnd_lookup_values_dfv           flv_dfv
        ,ap_tax_codes                atc
        ,ap_tax_codes_all_dfv            atc_dfv
        ,fnd_flex_values                 ffv
        ,fnd_flex_values_dfv             ffv_dfv    
    WHERE ai.rowid                = ai_dfv.row_id
    AND   asu.vendor_id           = ai.vendor_id
    AND   ai.invoice_id           = p_invoice_id
    AND   flv.rowid               = flv_dfv.row_id 
    AND   flv.lookup_type         = 'JLAR_LEGAL_TRX_CATEGORY'
    AND   flv.lookup_code         = ai_dfv.legal_transaction_category
    AND   atc.name                = flv_dfv.xx_ap_cod_ret_iva 
    AND   atc.rowid               = atc_dfv.row_id
    AND   ffv.rowid               = ffv_dfv.row_id
    AND   ffv.flex_value          = atc_dfv.xx_cond_op_granos
    ;

  ELSIF p_awt_type_code = 'OP_GRANOS' THEN
    SELECT ffv_dfv.categoria
          ,asu.num_1099||asu.global_attribute12
  		,ai.vendor_id
    INTO v_categoria 
          ,v_cuit  
  		,v_vendor_id
    FROM ap_invoices                 ai
        ,ap_invoices_all2_dfv            ai_dfv
        ,ap_suppliers                    asu
        ,fnd_lookup_values_vl            flv
        ,fnd_lookup_values_dfv           flv_dfv
        ,ap_tax_codes                atc
        ,ap_tax_codes_all_dfv            atc_dfv
        ,fnd_flex_values                 ffv
        ,fnd_flex_values_dfv             ffv_dfv    
    WHERE ai.rowid                = ai_dfv.row_id
    AND   asu.vendor_id           = ai.vendor_id
    AND   ai.invoice_id           = p_invoice_id
    AND   flv.rowid               = flv_dfv.row_id 
    AND   flv.lookup_type         = 'JLAR_LEGAL_TRX_CATEGORY'
    AND   flv.lookup_code         = ai_dfv.legal_transaction_category
    AND   atc.name                = flv_dfv.XX_AP_COD_RET_OP_GR
    AND   atc.rowid               = atc_dfv.row_id
    AND   ffv.rowid               = ffv_dfv.row_id
    AND   ffv.flex_value          = atc_dfv.xx_cond_op_granos
    ;

  ELSIF p_awt_type_code = 'RET_GCIAS' THEN
  xx_debug_pk.debug('SISA 1.1.1');
    SELECT ffv_dfv.categoria
          ,asu.num_1099||asu.global_attribute12
  		,ai.vendor_id
    INTO v_categoria 
          ,v_cuit  
  		,v_vendor_id
    FROM ap_invoices                 ai
        ,ap_invoices_all2_dfv            ai_dfv
        ,ap_suppliers                    asu
        ,fnd_lookup_values_vl            flv
        ,fnd_lookup_values_dfv           flv_dfv
        ,ap_tax_codes                atc
        ,ap_tax_codes_all_dfv            atc_dfv
        ,fnd_flex_values                 ffv
        ,fnd_flex_values_dfv             ffv_dfv    
    WHERE ai.rowid                = ai_dfv.row_id
    AND   asu.vendor_id           = ai.vendor_id
    AND   ai.invoice_id           = p_invoice_id
    AND   flv.rowid               = flv_dfv.row_id 
    AND   flv.lookup_type         = 'JLAR_LEGAL_TRX_CATEGORY'
    AND   flv.lookup_code         = ai_dfv.legal_transaction_category
    AND   atc.name                = flv_dfv.XX_AP_COD_RET_GAN
    AND   atc.rowid               = atc_dfv.row_id
    AND   ffv.rowid               = ffv_dfv.row_id
    AND   ffv.flex_value          = atc_dfv.xx_cond_op_granos
    ;
  xx_debug_pk.debug('SISA 1.1.2');  
  ELSE
    xx_debug_pk.debug('SISA 1.1.3');
    RETURN p_supp_awt_code_id;
  END IF;

  xx_debug_pk.debug('SISA 2 cuit = '||v_cuit);
    BEGIN
      SELECT DISTINCT estado_cuit
      INTO v_estado_cuit  
      FROM xx_ap_sisa_oper_granos_temp
      WHERE cuit_proveedor = v_cuit
      AND ROWNUM < 2
      ;
  xx_debug_pk.debug('SISA 3');	
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
  	  v_estado_cuit := 'I';
    END;
  xx_debug_pk.debug('SISA 4 v_estado_cuit = '||v_estado_cuit);
  xx_debug_pk.debug('SISA 4 v_categoria = '||v_categoria);
  xx_debug_pk.debug('SISA 4 p_awt_type_code = '||p_awt_type_code);
    SELECT ffv.flex_value
    INTO v_flex_value
    FROM fnd_flex_value_sets             ffvs
        ,fnd_flex_values                 ffv
        ,fnd_flex_values_dfv             ffv_dfv
    WHERE ffvs.flex_value_set_id = ffv.flex_value_set_id 
    AND ffv.rowid = ffv_dfv.row_id
    AND ffvs.flex_value_set_name = 'XX_COND_OP_GRANOS'
    AND ffv_dfv.estado_cuit = v_estado_cuit
    AND ffv_dfv.categoria   = v_categoria
    AND ffv_dfv.impuesto    = p_awt_type_code
    ;
  xx_debug_pk.debug('SISA 5 v_flex_value = '||v_flex_value);
    SELECT jzasac.supp_awt_code_id 
    INTO v_supp_awt_code_id
    FROM ap_tax_codes            atc 
        ,ap_tax_codes_all_dfv        atc_dfv
        ,jl_zz_ap_sup_awt_cd     jzasac
  	  ,jl_zz_ap_supp_awt_types jzasat ----
    WHERE   atc.tax_id                = jzasac.tax_id
    AND     atc.rowid                 = atc_dfv.row_id
    AND     atc_dfv.xx_cond_op_granos = v_flex_value
    AND jzasat.supp_awt_type_id = jzasac.supp_awt_type_id ----
    AND jzasat.vendor_id = v_vendor_id ----
    AND jzasat.awt_type_code    = p_awt_type_code ----
    ;      
  xx_debug_pk.debug('SISA 6 = '||v_supp_awt_code_id);  
  RETURN v_supp_awt_code_id;
ELSE
  xx_debug_pk.debug('La organizacion no esta habilitada para SISA'); 
  RETURN p_supp_awt_code_id;
END IF;  

EXCEPTION
  WHEN OTHERS THEN
    xx_debug_pk.debug('SISA Error inesperado - '||sqlerrm); 
    RETURN p_supp_awt_code_id;	
END Get_SISA;		 


/*=========================================================================+
|                                                                          |
| Private Function                                                         |
|    Get_tax_rate_alt                                                      |
|                                                                          |
| Description                                                              |
|                                                                          |
| Parameters                                                               |
|    p_invoice_id            IN     NUMBER    Id de Factura                |
|    p_inv_dist_id           IN     NUMBER    Id de distribucion           |
|                                                                          |
+=========================================================================*/

FUNCTION Get_tax_rate_alt (p_invoice_id          IN  NUMBER,
                           p_inv_dist_id         IN  VARCHAR2,
                           x_tax_rate            OUT NUMBER)
         RETURN VARCHAR IS
  v_tax_rate NUMBER;

BEGIN
  xx_debug_pk.debug('Get_tax_rate_alt +');
  SELECT zrb.percentage_rate
  INTO v_tax_rate
  FROM  AP_INVOICE_DISTRIBUTIONS_ALL  aid
      , AP_INVOICE_LINES_ALL           ail
      , zx_rates_b                     zrb
      , zx_first_party_orgs_moac_v     zfpomv
  WHERE   ail.invoice_id              = aid.invoice_id
  AND     ail.tax_classification_code = zrb.tax_rate_code
  AND     ail.line_number             = aid.invoice_line_number
  AND     zfpomv.party_tax_profile_id   = zrb.content_owner_id
  AND     zfpomv.party_type_code       = 'OU'
  AND     aid.invoice_distribution_id = p_inv_dist_id
  AND     aid.invoice_id = p_invoice_id
  ;

  x_tax_rate := v_tax_rate;

  xx_debug_pk.debug('Get_tax_rate_alt v_tax_rate = '||v_tax_rate);
  xx_debug_pk.debug('Get_tax_rate_alt -');

  RETURN 'FOUND';
EXCEPTION
  WHEN NO_DATA_FOUND THEN
    x_tax_rate := 0;
    xx_debug_pk.debug('Get_tax_rate_alt - No se encontro v_tax_rate');
    RETURN 'NO_DATA_FOUND';
  WHEN OTHERS THEN
    xx_debug_pk.debug('Get_tax_rate_alt - error inesperado - '||SQLERRM);
    RETURN 'ERROR';

END;


/*=========================================================================+
|                                                                          |
| Private Function                                                         |
|    Get_supp_awt_code_id                                                  |
|                                                                          |
| Description                                                              |
|    Obtiene el codigo de impuesto de aplicabilidad del proveedor          |
|                                                                          |
| Parameters                                                               |
|    p_vendor_id            IN     NUMBER    Id del Proveedor              |
|    p_
|    p_supp_awt_code_id     IN     NUMBER    Id de AWT del Proveedor       |
|                                                                          |
+=========================================================================*/
FUNCTION Get_supp_awt_code_id (p_vendor_id          IN NUMBER,
                               p_awt_type_code      IN VARCHAR2,
                               p_awt_code           IN VARCHAR2,
                               p_tax_id             IN NUMBER)
         RETURN NUMBER IS
  v_supp_awt_code_id NUMBER;
  v_tax_id           NUMBER;
BEGIN
  IF (p_awt_code IS NULL AND p_tax_id IS NULL)
      OR p_awt_type_code IS NULL
  THEN
    RETURN NULL;
  END IF;

  IF p_tax_id IS NULL THEN
    SELECT tax_id
    INTO   v_tax_id
    FROM   ap_tax_codes
    WHERE  name = p_awt_code;
  ELSE
    v_tax_id := p_tax_id;
  END IF;
    --
    -- Obtengo el codigo de supp_awt_code_id nuevo
    --
  SELECT supp_awt_code_id
    INTO v_supp_awt_code_id
    FROM jl_zz_ap_supp_awt_types jzasat,
         jl_zz_ap_sup_awt_cd jzasac
   WHERE jzasat.supp_awt_type_id = jzasac.supp_awt_type_id
     AND jzasac.tax_id           = v_tax_id
     AND jzasat.awt_type_code    = p_awt_type_code
     AND jzasat.vendor_id        = p_vendor_id;

  RETURN v_supp_awt_code_id;

EXCEPTION
  WHEN NO_DATA_FOUND THEN
    xx_debug_pk.debug('No se encontro aplicabilidad del proveedor: '||
        to_char(p_vendor_id)||', '||p_awt_type_code||', Tax_id: '||to_char(v_tax_id));
    RETURN NULL;
  WHEN OTHERS THEN
    RAISE_APPLICATION_ERROR (-20000,'XX_AP_REEMPLAZO_AWT_PK.GET_SUPP_AWT_CODE_ID: '||
                                 'Error Buscando el supp_awt_code_id nuevo: '||
                                 p_awt_type_code|| '-' ||p_awt_code||' - '||p_vendor_id||' '||
                                 SQLERRM);
END;


/*=========================================================================+
|                                                                          |
| Public Function                                                          |
|    Get_AWT_IIBB_BA                                                       |
|                                                                          |
| Description                                                              |
|    Obtiene el codigo de Retencion que corresponda a IIBB Buenos Aires    |
|                                                                          |
| Parameters                                                               |
|    p_vendor_id              IN     NUMBER    Id de la Factura            |
|    p_awt_type_code          IN     VARCHAR2  Codigo de tipo de impuesto  |
|    p_invoice_distribution_id  IN NUMBER      ID distribucion de factura  |
|                                                                          |
+=========================================================================*/
FUNCTION Get_AWT_IIBB_BA(p_vendor_id     IN  NUMBER
                        ,p_awt_type_code IN  VARCHAR2
						,p_invoice_distribution_id  IN NUMBER
						,p_error_status  OUT VARCHAR2
						,p_error_msg     OUT VARCHAR2
						) RETURN NUMBER
IS
  v_supp_awt_code_id    NUMBER;
  v_cont_percep         NUMBER;

BEGIN
    xx_debug_pk.debug('IIBB 1');
    -- Percepcion
    SELECT count(1)
	INTO v_cont_percep
    FROM ap_invoice_distributions aid
    , ap_invoices  ai
    , gl_code_combinations glcc
    WHERE 1                          = 1
    AND aid.dist_code_combination_id = glcc.code_combination_id
    AND AI.INVOICE_ID = AID.INVOICE_ID
    AND aid.invoice_distribution_id = p_invoice_distribution_id
    AND (EXISTS
      (SELECT 1
      FROM fnd_flex_value_norm_hierarchy fvh
      , fnd_flex_values ffv
      , fnd_flex_values_dfv dfv
      WHERE 1                                      = 1
      AND fvh.flex_value_set_id                    =1009349 -- Valor Segmento Cuenta Vicentin
      AND ffv.flex_value_set_id                    =fvh.flex_value_set_id
      AND ffv.rowid                                = dfv.rowid
      AND fvh.parent_flex_value                    = ffv.flex_value
      AND NVL(dfv.xx_ap_rubro_percepccion_imp,'N') = 'Y'
      AND glcc.segment2 BETWEEN fvh.child_flex_value_low AND fvh.child_flex_value_high
      )
      ---- ARSA No Facturas CI Imputadas a Combinacion 26.99999999.00.00000.0000.00
    OR EXISTS
      (SELECT 1
      FROM ap_invoice_lines ail
      , ap_invoice_distributions aid2
      WHERE 1                          = 1
      AND aid.invoice_distribution_id  = aid2.invoice_distribution_id
      AND AID.INVOICE_LINE_NUMBER      = AIL.LINE_NUMBER
      AND aid.invoice_id               = ail.invoice_id
      AND aid.dist_code_combination_id = 1776589                               -- 26.99999999.00.00000.0000.00
      AND ail.tax_classification_code  = 'IVA EXENTO'
      AND aid.accounting_date          < to_date('01-MAY-2017', 'DD-MON-YYYY') -- Carga Inicial
      --AND aid.org_id                   = 1727                                  -- ARSA
      ))
    ;

	xx_debug_pk.debug('IIBB 2.1 p_awt_type_code = '||p_awt_type_code);
	xx_debug_pk.debug('IIBB 2.1 p_vendor_id = '||p_vendor_id);

	-- no es percepcion
      SELECT jzasac.supp_awt_code_id
      INTO   v_supp_awt_code_id
      FROM jl_zz_ap_supp_awt_types jzasat,
           jl_zz_ap_sup_awt_cd     jzasac,
           ap_tax_codes_all atc
      WHERE jzasat.supp_awt_type_id = jzasac.supp_awt_type_id
      AND jzasac.tax_id             = atc.tax_id
      AND jzasat.awt_type_code      = p_awt_type_code
      AND jzasac.primary_tax_flag   = 'Y'
      AND jzasat.vendor_id          = p_vendor_id
      ;

    xx_debug_pk.debug('IIBB 3');

	IF v_cont_percep > 0 THEN
	  xx_debug_pk.debug('IIBB 4');
	  -- Es percepcion. tasa cero
    BEGIN
	    SELECT jsup.supp_awt_code_id
	    INTO   v_supp_awt_code_id
      FROM ap_tax_codes aptc
          ,jl_zz_ap_sup_awt_cd jsup
          ,ap_awt_tax_rates aptr
          ,jl_zz_ap_supp_awt_types jzasat
      WHERE aptc.tax_id         = jsup.tax_id
      AND aptr.tax_name       = aptc.name
      AND aptr.tax_rate       = 0
      AND jzasat.vendor_id = p_vendor_id
      AND sysdate between nvl(aptr.start_date,sysdate) and nvl(aptr.end_date, sysdate)
      AND jzasat.supp_awt_type_id = jsup.supp_awt_type_id
      AND jzasat.awt_type_code = p_awt_type_code
      AND ROWNUM < 2
      ;
	  xx_debug_pk.debug('IIBB 5');
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
	    xx_debug_pk.debug('IIBB 6');
        xx_debug_pk.debug('No encontro tasa cero, deja el que estaba. ');
    END;
	END IF;

  p_error_status := 'S';
  p_error_msg    := NULL;
  xx_debug_pk.debug('IIBB 7');
  RETURN v_supp_awt_code_id;

EXCEPTION
  WHEN OTHERS THEN
    xx_debug_pk.debug('IIBB 8');
    p_error_status := 'E';
    p_error_msg    := 'Get_AWT_IIBB_BA: '|| 'Error Buscando retencion de IIBB Buenos Aires' || SQLERRM;
	RETURN NULL;
END Get_AWT_IIBB_BA
;


/*=========================================================================+
|                                                                          |
| Public Function                                                          |
|    Get_AWT                                                               |
|                                                                          |
| Description                                                              |
|    Obtiene el codigo de Retencion que corresponda                        |
|                                                                          |
| Parameters                                                               |
|    p_invoice_id           IN     NUMBER    Id de la Factura              |
|    p_inv_dist_id          IN     NUMBER    ID de la distribucion de FC   |
|    p_supp_awt_code_id     IN     NUMBER    Id de AWT del Proveedor       |
|    p_orig                 IN     VARCHAR                                 |
|                                                                          |
+=========================================================================*/
FUNCTION Get_AWT(p_invoice_id               IN NUMBER,
                 p_inv_dist_id              IN OUT NUMBER,
                 p_supp_awt_code_id         IN NUMBER,
				 p_orig                     IN VARCHAR)
         RETURN NUMBER IS

  v_trx_category            VARCHAR2(250);
  v_awt_type_code           VARCHAR2(30);
  v_awt_code                VARCHAR2(30);
  v_ret_sustitutiva         VARCHAR2(30);
  v_inscripto               VARCHAR2(30);
  v_ret_rsf_0               VARCHAR2(30):= 'RSF 0';
  v_ret_iva_0               VARCHAR2(30):= 'RI 0';
  v_ret_op_granos_0         VARCHAR2(30):= 'OP GRANOS 0';
  v_supp_awt_code_id        NUMBER(15);
  v_supp_awt_code_id_sust   NUMBER(15);
  v_vendor_id               NUMBER(15);
  v_tax_rate                NUMBER;
  v_nro_contrato            NUMBER;
  v_contrato_inscripto      VARCHAR2(10);
  v_prov_inscripto_1394     VARCHAR2(10);
  v_condicion_1394          VARCHAR2(30);
  v_line_type               VARCHAR2(30);
  v_calc_wh_on_tax_line     VARCHAR2(30);
  v_tax_id_sustitutiva      NUMBER;
  v_resp_tax                VARCHAR2(100);
  v_cambio_sisa             VARCHAR2(1) := 'N';   --FGM MODIFICACION SISA
  --v_tax_class_code_deb      VARCHAR2(100);
  --v_user_defined_fisc_class_deb  VARCHAR2(100);

  -- FGM -----------------------------------------------------------------------
  v_tax_classification_code VARCHAR2(100);
  v_tax_rate_temp           NUMBER;
  v_encontro                VARCHAR2(1);
  v_tag                     VARCHAR2(100);
  v_es_cta_hacienda         VARCHAR2(1);
  v_supp_awt_code_id_final  NUMBER;
  v_cont_percep             NUMBER;

  CURSOR c_tax_rate
  IS
      SELECT zl.tax_rate
            ,Upper(ail.tax_classification_code) tax_classification_code
      FROM zx_lines                  zl,
           ap_invoice_distributions  aid,
           ap_invoice_lines          ail
      WHERE zl.trx_id                    = p_invoice_id
      AND zl.trx_level_type              = 'LINE'
      AND zl.trx_line_id                 = aid.invoice_line_number--distribution_line_number
      AND aid.invoice_distribution_id    = p_inv_dist_id
      AND aid.invoice_id                 = zl.trx_id
      AND zl.cancel_flag                 = 'N'
      AND ail.invoice_id = aid.invoice_id
      AND aid.invoice_line_number = ail.line_number
  ;
  -- ---------------------------------------------------------------------------

  -- COMIENZO Modificaciones por retencion compra de ganado hacienda --------------------------------
  v_es_hacienda              VARCHAR2(1);
  v_cont_aplicabilidad       NUMBER := 0;
  v_cont_primario_aplic      NUMBER := 0;
  v_situacion                VARCHAR2(100);
  v_iva_cero_check           VARCHAR2(1) := 'N';
  v_cant_iva_cero            NUMBER := 0;
  v_tax_id_hacienda_defecto  NUMBER;
  v_supp_awt_code_id_subst   NUMBER;
  v_errbuf                   VARCHAR2(200);
  v_retcode                  NUMBER;
  v_org_id                   NUMBER;

  CURSOR c_aplicabilidad_sup (p_vendor_id   NUMBER)
  IS
  SELECT jcd.primary_tax_flag
  FROM jl_zz_ap_supp_awt_types jtype
      ,jl_zz_ap_sup_awt_cd_all jcd
      ,ap_tax_codes_all        atax
  WHERE jtype.awt_type_code LIKE '%HACIENDA%'
  AND   jcd.supp_awt_type_id = jtype.supp_awt_type_id
  AND   atax.tax_id          = jcd.tax_id
  AND   atax.enabled_flag    = 'Y'
  AND   jtype.vendor_id      = p_vendor_id  -- viene de la factura
  ;

  -- ------------------------------------------------------------------------------------------------

  -- Modificaciones Monotributo ---------------------------------------------------------------------
  v_letra_fc              VARCHAR2(150);
  v_vat_reg_status_code   VARCHAR2(150);
  -- ------------------------------------------------------------------------------------------------

BEGIN
    IF fnd_profile.value('XX_DEBUG_ENABLED') = 'Y' THEN  
       xx_debug_pk.force_on
                  (p_output          => 'DB_TABLE'
                  ,p_level           => 1
                  ,p_directory       => NULL
                  ,p_file            => NULL
                  ,p_other_statement => NULL
                  ,p_message_length  => 4000
                  );
    ELSE
      xx_debug_pk.force_off;
    END IF;  
  xx_debug_pk.debug('Inicio Reemplazo AWT');
xx_debug_pk.debug('Inicio Reemplazo AWT');xx_debug_pk.debug('FF1');
  v_cambio_sisa := 'N';  --FGM MODIFICACION SISA
  IF p_orig = 'TRIGGER' OR p_orig = 'XXAPPARH' OR p_orig = 'NO_HACIENDA' THEN
xx_debug_pk.debug('FF2');
    --
    -- Obtengo el tipo de transaccion y el proveedor de la factura
    --
    BEGIN
      SELECT ai.global_attribute11,
             ai.vendor_id,
             nvl(aid.line_type_lookup_code,'ITEM'),
             xac.nro_contrato,
             nvl(xac.inscripto,'N')
        INTO v_trx_category,
             v_vendor_id,
             v_line_type,
             v_nro_contrato,
             v_contrato_inscripto
        FROM ap_invoices ai
           , ap_invoice_distributions aid
           , xx_ap_contratos xac
       WHERE ai.invoice_id = p_invoice_id
         AND ai.attribute11 = xac.nro_contrato(+)
         AND aid.invoice_id (+) = p_invoice_id
         AND aid.invoice_distribution_id (+)= p_inv_dist_id
           ;
    EXCEPTION
      WHEN OTHERS THEN
        RAISE_APPLICATION_ERROR (-20000,'XX_AP_REEMPLAZO_AWT_PK: '||
                                 'Error Buscando datos de la Factura: '||
                                 p_invoice_id||' '||
                                 SQLERRM);
    END;

    xx_debug_pk.debug('Trx Category: '||v_trx_category||
                      ', Contrato: '||to_char(v_nro_contrato)||
                      ', Cont. Insc: '||v_contrato_inscripto||
                      ', vendor_id: '||to_char(v_vendor_id));
xx_debug_pk.debug('FF3');    
	--
    -- Obtengo el tipo de retencion
    --
    BEGIN
      SELECT jzasat.awt_type_code
        INTO v_awt_type_code
        FROM jl_zz_ap_supp_awt_types jzasat,
             jl_zz_ap_sup_awt_cd jzasac
       WHERE jzasat.supp_awt_type_id = jzasac.supp_awt_type_id
         AND jzasac.supp_awt_code_id = p_supp_awt_code_id
         AND jzasat.vendor_id        = v_vendor_id;
    EXCEPTION
      WHEN OTHERS THEN
        RAISE_APPLICATION_ERROR (-20000,'XX_AP_REEMPLAZO_AWT_PK: '||
                                 'Error Buscando el tipo de retencion: '||
                                 p_supp_awt_code_id||' - '||
                                 v_vendor_id||' '||
                                 SQLERRM);
    END;

    xx_debug_pk.debug('Awt Type Code: '||v_awt_type_code);
xx_debug_pk.debug('FF4');
    BEGIN
      SELECT decode(v_awt_type_code,'RET_IVA',XX_AP_COD_RET_IVA,
                                    'RET_GCIAS',XX_AP_COD_RET_GAN,
                                    'RET_IB_CH',XX_AP_COD_RET_IB_CH,
                                    'RET_IB_SF',XX_AP_COD_RET_IB_SF,
                                    'RET_SUSS',XX_AP_COD_RET_SUSS,
                                    'OP_GRANOS',XX_AP_COD_RET_OP_GR,
                                    'RET_IB_FO',XX_AP_COD_RET_IB_FO,
                                    'RET_IVA_3164',XX_AP_COD_RET_IVA_3164,
                                    'RET_SUSS_1769',XX_AP_COD_RET_SUSS_1769,
                                    'RET_SUSS_2682',XX_AP_COD_RET_SUSS_2682,                     -- 08/01/2013 suss 2682
                                    'RET_IB_CF', XX_AP_COD_RET_IB_CF)
      INTO   v_awt_code
      FROM   fnd_lookup_values_vl flv,
             fnd_lookup_values_dfv flvd
      WHERE  flv.ROWID = flvd.row_id
      AND    flv.lookup_type = 'JLAR_LEGAL_TRX_CATEGORY'
      AND    flv.lookup_code = v_trx_category;

      xx_debug_pk.debug('Awt Code (Cod Oper) : '||v_awt_code);

      IF v_awt_code IS NULL THEN
        v_supp_awt_code_id := p_supp_awt_code_id;

        SELECT atc.name
        INTO   v_awt_code
        FROM   ap_tax_codes atc
             , jl_zz_ap_sup_awt_cd jzasac
        WHERE  atc.tax_id = jzasac.tax_id
        AND    jzasac.supp_awt_code_id = p_supp_awt_code_id;

      ELSE
        v_supp_awt_code_id := nvl(Get_supp_awt_code_id ( v_vendor_id
                                                   , v_awt_type_code
                                                   , v_awt_code
                                                   , NULL)
                         , p_supp_awt_code_id);
      END IF;

      xx_debug_pk.debug('v_supp_awt_code_id : '||to_char(v_supp_awt_code_id));

    -- Obtengo Sustitutiva y si aplica sobre Lineas de TAX

      SELECT atc.attribute4
           , to_number(atc.attribute1)
           , nvl(atc.global_attribute11,'N')
      INTO   v_condicion_1394
           , v_tax_id_sustitutiva
           , v_calc_wh_on_tax_line
      FROM   ap_tax_codes atc
      WHERE  atc.name = v_awt_code;
      xx_debug_pk.debug('Condicion_1394: '||v_condicion_1394);
      xx_debug_pk.debug('v_tax_id_sustitutiva : '||to_char(v_tax_id_sustitutiva));

      IF v_tax_id_sustitutiva IS NULL THEN
        v_supp_awt_code_id_sust := v_supp_awt_code_id;
		xx_debug_pk.debug('v_supp_awt_code_id_sust 1 : '||to_char(v_supp_awt_code_id_sust));
      ELSE
        v_supp_awt_code_id_sust := nvl(Get_supp_awt_code_id (v_vendor_id
                                                       , v_awt_type_code
                                                       , NULL
                                                       , v_tax_id_sustitutiva)
                                      , v_supp_awt_code_id);
        xx_debug_pk.debug('v_supp_awt_code_id_sust 2 : '||to_char(v_supp_awt_code_id_sust));
      END IF;

    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        xx_debug_pk.debug('v_supp_awt_code_id_sust : '||to_char(v_supp_awt_code_id_sust));
        xx_debug_pk.debug('No se encontraron datos para calculo de sustitutiva para el impuesto: '||v_awt_code);
        v_condicion_1394      := NULL;
        v_tax_id_sustitutiva  := NULL;
        v_calc_wh_on_tax_line := NULL;

      WHEN OTHERS THEN
        RAISE_APPLICATION_ERROR (-20000,'XX_AP_REEMPLAZO_AWT_PK: '||
                             'Error Buscando el codigo de retencion: '||
                             v_trx_category||' '||
                             SQLERRM);
    END;

xx_debug_pk.debug('FF5');
    IF v_awt_type_code IN ('RET_IVA', 'OP_GRANOS', 'RET_GCIAS') THEN
xx_debug_pk.debug('FF6');
      BEGIN

        xx_debug_pk.debug('Obtengo situacion del Proveedor');

        SELECT 'Y'
        INTO v_prov_inscripto_1394
        FROM  xx_ap_oper_granos_temp xaogt
             ,ap_suppliers  asup
        WHERE asup.vendor_id = v_vendor_id
              AND xaogt.cuit_proveedor  = asup.num_1099||asup.global_attribute12
              AND xaogt.tipo_proveedor != 'C';

        /*  Esta query se basa en la tabla HISTORICA de la afip que se actualiza en el proceso XX AP RG1394 (Operadores de Granos),
            la cambiamos por una query sobre la tabla auxiliar XX_AP_OPER_GRANOS_TEMP que es donde van los registros cargados con el loader
            del proceso Operadores de Granos
         select decode(nvl(xavha.attribute1,'N')
               ,'Cambio a Inscripto Operador Granos','Y'
               ,'Cambio a No Inscripto Operador Granos','N','N')
           into v_prov_inscripto_1394
           from xx_ap_vendor_hist_afip_all xavha
          where xavha.attribute_category = 'RG1394'
            and xavha.vendor_id = v_vendor_id
            and xavha.creation_date = (select max(creation_date)
                            from xx_ap_vendor_hist_afip xavha
                            where xavha.attribute_category = 'RG1394'
                            and xavha.vendor_id = v_vendor_id
                           )
            and rownum <= 1; */

      EXCEPTION
        WHEN NO_DATA_FOUND THEN
          v_prov_inscripto_1394 := 'N';
        WHEN OTHERS THEN
          RAISE_APPLICATION_ERROR (-20000,'XX_AP_REEMPLAZO_AWT_PK: '||
                                   'Error Buscando datos RG1394: '||
                                   p_invoice_id||' '||
                                   SQLERRM);
      END;

      xx_debug_pk.debug('Proveedor Inscripto 1394: '||v_prov_inscripto_1394);
    END IF;
xx_debug_pk.debug('FF7');
    IF v_awt_type_code = 'RET_IVA' THEN
xx_debug_pk.debug('FF8');
      --
      -- Si es Retencion de IVA y la alicuota es 0 lo reemplazo por Ret IVA 0
      --

        -- FGM COMENZO -------------------------------------------------------------------
        v_tax_rate := NULL;
        v_encontro := 'N';

        FOR r_tax_rate IN c_tax_rate
        LOOP
          v_encontro                := 'Y';
          v_tax_rate_temp           := r_tax_rate.tax_rate;
          v_tax_classification_code := r_tax_rate.tax_classification_code;

          IF InStr(Upper(v_tax_classification_code), 'EXENTO') > 0 THEN
            -- Es EXENTO
            v_tax_rate := 0;
            EXIT;
          ELSE
            -- No es EXENTO
            IF v_tax_rate_temp > v_tax_rate THEN
              -- Me quedo con la tasa mas alta
              v_tax_rate := v_tax_rate_temp;
            END IF;
          END IF;
        END LOOP;

        IF v_encontro = 'N' THEN
            v_resp_tax := Get_tax_rate_alt (p_invoice_id    => p_invoice_id,
                                            p_inv_dist_id   => p_inv_dist_id,
                                            x_tax_rate      => v_tax_rate);
            IF v_resp_tax = 'NO_DATA_FOUND' THEN
              v_tax_rate := 0;
            ELSIF v_resp_tax = 'ERROR' THEN
               RAISE_APPLICATION_ERROR (-20000,'XX_AP_REEMPLAZO_AWT_PK: '||
                                     'Error Buscando el Rate '||
                                     'para IVA de linea: '||
                                     p_inv_dist_id||' '||
                                     SQLERRM);

            END IF;
        END IF;
        -- FGM FIN -----------------------------------------------------------------------
      xx_debug_pk.debug('IVA Rate : '||v_tax_rate);
xx_debug_pk.debug('FF9');
      IF v_tax_rate = 0 THEN
      --
      -- Obtengo el codigo de supp_awt_code_id de Ret IVA 0
      --
        BEGIN
          xx_debug_pk.debug('Encontro impuesto cero');
          SELECT supp_awt_code_id
            INTO v_supp_awt_code_id
            FROM jl_zz_ap_supp_awt_types jzasat,
                 jl_zz_ap_sup_awt_cd jzasac,
                 ap_tax_codes atc
           WHERE jzasat.supp_awt_type_id = jzasac.supp_awt_type_id
             AND jzasac.tax_id           = atc.tax_id
             AND jzasat.awt_type_code    = v_awt_type_code
             AND jzasat.vendor_id        = v_vendor_id
             AND atc.name                = v_ret_iva_0;

             xx_debug_pk.debug('Encontro impuesto cero v_supp_awt_code_id = '||v_supp_awt_code_id);
        EXCEPTION
          WHEN NO_DATA_FOUND THEN
            xx_debug_pk.debug('Encontro impuesto cero NULL');
            NULL;
          WHEN OTHERS THEN
            xx_debug_pk.debug('Encontro impuesto cero ERROR');
            RAISE_APPLICATION_ERROR (-20000,'XX_AP_REEMPLAZO_AWT_PK: '||
                                   'Error Buscando el supp_awt_code_id para : '||
                                   v_ret_iva_0||' - '||v_vendor_id||' '||
                                   SQLERRM);
        END;

        xx_debug_pk.debug('Supp_awt_code_id de RI 0 : '||v_supp_awt_code_id);
        --fgm RETURN v_supp_awt_code_id;
        v_supp_awt_code_id_final := v_supp_awt_code_id;
      END IF;
xx_debug_pk.debug('FF10');	  
      --
      -- Si es retencion de IVA tengo que ver si el Proveedor tiene la sustitutiva
      --
      IF v_condicion_1394 IS NULL THEN
        BEGIN
          SELECT pvd.xx_ap_estado_iva100
            INTO v_ret_sustitutiva
            FROM ap_suppliers  asup,
                 po_vendors_dfv pvd
           WHERE asup.ROWID      = pvd.row_id
             AND asup.vendor_id  = v_vendor_id;
        EXCEPTION
          WHEN OTHERS THEN
            RAISE_APPLICATION_ERROR (-20000,'XX_AP_REEMPLAZO_AWT_PK: '||
                                     'Error Buscando estado IVA100: '||
                                     v_vendor_id||' '||
                                     SQLERRM);
        END;

        xx_debug_pk.debug('Ret Sustitutiva: '||v_ret_sustitutiva);
        IF nvl(v_ret_sustitutiva,'No') = 'Cambio a estado sustitutiva' THEN
          --fgm RETURN v_supp_awt_code_id_sust;
		  v_supp_awt_code_id_final := v_supp_awt_code_id_sust;
        ELSE
          --fgm RETURN v_supp_awt_code_id;
		  v_supp_awt_code_id_final := v_supp_awt_code_id;
        END IF;

      ELSIF v_condicion_1394 = 'IVAOPNI' THEN
        IF v_contrato_inscripto ='Y' AND v_prov_inscripto_1394 = 'Y' THEN
          --fgm RETURN v_supp_awt_code_id_sust;
		  v_supp_awt_code_id_final := v_supp_awt_code_id_sust;
        ELSE
          --fgm RETURN v_supp_awt_code_id;
		  v_supp_awt_code_id_final := v_supp_awt_code_id;
        END IF;

      ELSIF v_condicion_1394 = 'IVAOPINS' THEN
        IF v_contrato_inscripto ='N' OR v_prov_inscripto_1394 = 'N' THEN
          --fgm RETURN v_supp_awt_code_id_sust;
		  v_supp_awt_code_id_final := v_supp_awt_code_id_sust;
        ELSE
          --fgm RETURN v_supp_awt_code_id;
		  v_supp_awt_code_id_final := v_supp_awt_code_id;
        END IF;

      ELSE
        --fgm RETURN v_supp_awt_code_id;
		    v_supp_awt_code_id_final := v_supp_awt_code_id;
      END IF;
xx_debug_pk.debug('FF11');	  
      -- -------------------------------------------------------------------------------------------------------
	  -- FGM COMIENZO MODIFICACION SISA
	  -- -------------------------------------------------------------------------------------------------------
xx_debug_pk.debug('v_tax_classification_code 1 SISA = '||v_tax_classification_code);
	    IF InStr(Upper(v_tax_classification_code), 'EXENTO') = 0 THEN
	       v_supp_awt_code_id_final := Get_SISA(p_invoice_id       => p_invoice_id,
                                                p_inv_dist_id      => p_inv_dist_id,
                                                p_supp_awt_code_id => v_supp_awt_code_id_final,
		  		   	 					      p_awt_type_code    => v_awt_type_code);
           v_cambio_sisa := 'Y'; 											  
        END IF;

	  -- -------------------------------------------------------------------------------------------------------
      -- FGM FIN MODIFICACION SISA
      -- -------------------------------------------------------------------------------------------------------

    ELSIF v_awt_type_code = 'OP_GRANOS' THEN
xx_debug_pk.debug('FF12');
	  --
      -- Si es Retencion de OP GRANOS y la alicuota es 0 lo reemplazo por 'OP GRANOS 0'
      --

        -- FGM COMENZO -------------------------------------------------------------------
        v_tax_rate := NULL;
        v_encontro := 'N';

        FOR r_tax_rate IN c_tax_rate
        LOOP
          v_encontro                := 'Y';
          v_tax_rate_temp           := r_tax_rate.tax_rate;
          v_tax_classification_code := r_tax_rate.tax_classification_code;

          IF InStr(Upper(v_tax_classification_code), 'EXENTO') > 0 THEN
            -- Es EXENTO
            v_tax_rate := 0;
            EXIT;
          ELSE
            -- No es EXENTO
            IF v_tax_rate_temp > v_tax_rate THEN
              -- Me quedo con la tasa mas alta
              v_tax_rate := v_tax_rate_temp;
            END IF;
          END IF;
        END LOOP;

        IF v_encontro = 'N' THEN
            v_resp_tax := Get_tax_rate_alt (p_invoice_id    => p_invoice_id,
                                            p_inv_dist_id   => p_inv_dist_id,
                                            x_tax_rate      => v_tax_rate);
            IF v_resp_tax = 'NO_DATA_FOUND' THEN
              v_tax_rate := 0;
            ELSIF v_resp_tax = 'ERROR' THEN
               RAISE_APPLICATION_ERROR (-20000,'XX_AP_REEMPLAZO_AWT_PK: '||
                                     'Error Buscando el Rate '||
                                     'para IVA de linea: '||
                                     p_inv_dist_id||' '||
                                     SQLERRM);

            END IF;
        END IF;
        -- FGM FIN -----------------------------------------------------------------------
xx_debug_pk.debug('FF12');
      xx_debug_pk.debug('IVA Rate : '||v_tax_rate);
      IF v_tax_rate = 0 THEN
        --
        -- Obtengo el codigo de supp_awt_code_id de 'OP GRANOS 0'
        --
        BEGIN
          xx_debug_pk.debug('Encontro impuesto cero');
          SELECT supp_awt_code_id
            INTO v_supp_awt_code_id
            FROM jl_zz_ap_supp_awt_types jzasat,
                 jl_zz_ap_sup_awt_cd jzasac,
                 ap_tax_codes atc
           WHERE jzasat.supp_awt_type_id = jzasac.supp_awt_type_id
             AND jzasac.tax_id           = atc.tax_id
             AND jzasat.awt_type_code    = v_awt_type_code
             AND jzasat.vendor_id        = v_vendor_id
             AND atc.name                = v_ret_op_granos_0;

             xx_debug_pk.debug('Encontro impuesto cero v_supp_awt_code_id = '||v_supp_awt_code_id);
        EXCEPTION
          WHEN NO_DATA_FOUND THEN
            xx_debug_pk.debug('Encontro impuesto cero NULL');
            NULL;
          WHEN OTHERS THEN
            xx_debug_pk.debug('Encontro impuesto cero ERROR');
            RAISE_APPLICATION_ERROR (-20000,'XX_AP_REEMPLAZO_AWT_PK: '||
                                     'Error Buscando el supp_awt_code_id para : '||
                                     v_ret_op_granos_0||' - '||v_vendor_id||' '||
                                     SQLERRM);
        END;

        xx_debug_pk.debug('Supp_awt_code_id de OP GRANOS 0: '||v_supp_awt_code_id);
        --fgm RETURN v_supp_awt_code_id;
		v_supp_awt_code_id_final := v_supp_awt_code_id;

      END IF;
xx_debug_pk.debug('FF14');
      IF v_condicion_1394 = 'OPNI' THEN
        IF v_contrato_inscripto ='Y' AND v_prov_inscripto_1394 = 'Y' THEN
          --fgm RETURN v_supp_awt_code_id_sust;
		  v_supp_awt_code_id_final := v_supp_awt_code_id_sust;
        ELSE
          --fgm RETURN v_supp_awt_code_id;
		  v_supp_awt_code_id_final := v_supp_awt_code_id;
        END IF;

      ELSIF v_condicion_1394 = 'OPINS' THEN
        IF v_contrato_inscripto ='N' OR v_prov_inscripto_1394 = 'N' THEN
          --fgm RETURN v_supp_awt_code_id_sust;
		  v_supp_awt_code_id_final := v_supp_awt_code_id_sust;
		  xx_debug_pk.debug('v_supp_awt_code_id_final 1 : '||to_char(v_supp_awt_code_id_final));
        ELSE
          --fgm RETURN v_supp_awt_code_id;
		  v_supp_awt_code_id_final := v_supp_awt_code_id;
        END IF;

      ELSE
        --fgm RETURN v_supp_awt_code_id;
		v_supp_awt_code_id_final := v_supp_awt_code_id;
      END IF;
xx_debug_pk.debug('FF15');
      -- -------------------------------------------------------------------------------------------------------
	  -- FGM COMIENZO MODIFICACION SISA
	  -- -------------------------------------------------------------------------------------------------------
xx_debug_pk.debug('v_tax_classification_code 2 SISA = '||v_tax_classification_code);
	  IF InStr(Upper(v_tax_classification_code), 'EXENTO') = 0 THEN
	     v_supp_awt_code_id_final := Get_SISA(p_invoice_id       => p_invoice_id,
                                              p_inv_dist_id      => p_inv_dist_id,
                                              p_supp_awt_code_id => v_supp_awt_code_id_final,
			   			  				      p_awt_type_code    => v_awt_type_code);
         v_cambio_sisa := 'Y';											  
	  END IF;

      -- -------------------------------------------------------------------------------------------------------
      -- FGM FIN MODIFICACION SISA
      -- -------------------------------------------------------------------------------------------------------
xx_debug_pk.debug('FF16');	  
    END IF;
xx_debug_pk.debug('FF17');
    --
    -- Si es retencion de Ganancias tengo que ver si es inscripto
    --
    IF v_awt_type_code = 'RET_GCIAS' THEN
xx_debug_pk.debug('FF18');	
      BEGIN
	    xx_debug_pk.debug('Paso 1');
        SELECT atc.global_attribute20
          INTO v_inscripto
          FROM jl_zz_ap_sup_awt_cd jzasac,
               ap_tax_codes atc
         WHERE atc.tax_id              = jzasac.tax_id
           AND jzasac.supp_awt_code_id = p_supp_awt_code_id;

		xx_debug_pk.debug('Paso 2 v_inscripto = '||v_inscripto);
      EXCEPTION
        WHEN OTHERS THEN
		  xx_debug_pk.debug('Paso 3');
          RAISE_APPLICATION_ERROR (-20000,'XX_AP_REEMPLAZO_AWT_PK: '||
                                   'Error Buscando Condicion de inscripto '||
                                   'para Retencion de Ganancias: '||
                                   p_supp_awt_code_id||' '||
                                   SQLERRM);
      END;

      --
      -- Si es No Inscripto dejo el que esta, no lo reemplazo
      --
      IF v_inscripto = '02' THEN
	    xx_debug_pk.debug('Paso 4');
        --fgm RETURN p_supp_awt_code_id;
		v_supp_awt_code_id_final := p_supp_awt_code_id;
      END IF;

	  xx_debug_pk.debug('Paso 5');

/*   Inicio Agregado por resolucion vigente al 1-Ago-2006 */
      IF v_condicion_1394 = 'IVAOPNI' THEN
        IF v_contrato_inscripto ='Y' AND v_prov_inscripto_1394 = 'Y' THEN
          --fgm RETURN v_supp_awt_code_id_sust;
		  v_supp_awt_code_id_final := v_supp_awt_code_id_sust;
        ELSE
          --fgm RETURN v_supp_awt_code_id;
		  v_supp_awt_code_id_final := v_supp_awt_code_id;
        END IF;

      ELSIF v_condicion_1394 = 'IVAOPINS' THEN
        IF v_contrato_inscripto ='N' OR v_prov_inscripto_1394 = 'N' THEN
          --fgm RETURN v_supp_awt_code_id_sust;
		      v_supp_awt_code_id_final := v_supp_awt_code_id_sust;
        ELSE
          --fgm RETURN v_supp_awt_code_id;
		      v_supp_awt_code_id_final := v_supp_awt_code_id;
        END IF;

      -- Comentado porque se maneja en hacienda parcial
	  -- ----------------------------------------------------------------------------
	  --ELSE
        --RETURN v_supp_awt_code_id;
      -- ----------------------------------------------------------------------------
      END IF;

/*   fin Agregado por resolucion vigente al 1-Ago-2006 */


      -- -------------------------------------------------------------------------------------------------------
	  -- FGM COMIENZO MODIFICACION SISA
	  -- -------------------------------------------------------------------------------------------------------
xx_debug_pk.debug('v_tax_classification_code 3 SISA = '||v_tax_classification_code);
xx_debug_pk.debug('v_supp_awt_code_id 3 SISA = '||v_supp_awt_code_id);
xx_debug_pk.debug('v_supp_awt_code_id_final 3 SISA = '||v_supp_awt_code_id_final);
	     v_supp_awt_code_id_final := Get_SISA(p_invoice_id       => p_invoice_id,
                                              p_inv_dist_id      => p_inv_dist_id,
                                              p_supp_awt_code_id => v_supp_awt_code_id_final,
			   			  				      p_awt_type_code    => v_awt_type_code);
         v_cambio_sisa := 'Y';	  
      -- -------------------------------------------------------------------------------------------------------
      -- FGM FIN MODIFICACION SISA
      -- -------------------------------------------------------------------------------------------------------

    END IF;
xx_debug_pk.debug('FF19 v_supp_awt_code_id_final = '||v_supp_awt_code_id_final);
    --
    -- Si es retencion de RET_IB_SF tengo que ver si la linea es TAX,
    --
    IF v_awt_type_code = 'RET_IB_SF' THEN
      IF v_line_type = 'TAX' AND v_calc_wh_on_tax_line = 'N' THEN
      --
      -- Obtengo el codigo de supp_awt_code_id de RSF 0
      --
        BEGIN
          SELECT supp_awt_code_id
            INTO v_supp_awt_code_id
            FROM jl_zz_ap_supp_awt_types jzasat,
                 jl_zz_ap_sup_awt_cd jzasac,
                 ap_tax_codes atc
           WHERE jzasat.supp_awt_type_id = jzasac.supp_awt_type_id
             AND jzasac.tax_id           = atc.tax_id
             AND jzasat.awt_type_code    = v_awt_type_code
             AND jzasat.vendor_id        = v_vendor_id
             AND atc.name                = v_ret_rsf_0;
        EXCEPTION
          WHEN NO_DATA_FOUND THEN
            NULL;
          WHEN OTHERS THEN
            RAISE_APPLICATION_ERROR (-20000,'XX_AP_REEMPLAZO_AWT_PK: '||
                                   'Error Buscando el supp_awt_code_id para : '||
                                   v_ret_iva_0||' - '||v_vendor_id||' '||
                                   SQLERRM);
        END;
      END IF;

    END IF;
  END IF; -- p_orig = 'TRIGGER'
xx_debug_pk.debug('FF20');
  -- ------------------------------------------------------------------------------------------------
  -- COMIENZO Modificaciones por retencion compra de ganado hacienda
  -- ------------------------------------------------------------------------------------------------

  -- Solo usa un manejo de hacienda temporal
  -- Cuando se active hacienda completo quitar lo que sigue
  -- COMIENZO MANEJO HACIENDA PARCIAL

    BEGIN
      xx_debug_pk.debug('Manejo hacienda parcial.');

        SELECT 'Y'
	          ,ai.vendor_id
	  		,ai.org_id
			,flv.tag
        INTO v_es_hacienda
	        ,v_vendor_id
	  	  ,v_org_id
		  ,v_tag
        FROM AP_INVOICES_ALL          AI
            ,AP_INVOICES_ALL2_DFV     AI_DFV
            ,FND_LOOKUP_VALUES        FLV
            ,FND_LOOKUP_VALUES_DFV    FLV_DFV
        WHERE 1=1
        AND AI.INVOICE_ID                       = p_invoice_id
        AND   AI.rowid                          = AI_DFV.ROW_ID
        AND   FLV.LOOKUP_TYPE                   = 'JLAR_LEGAL_TRX_CATEGORY'
        AND FLV.LANGUAGE                        = fnd_global.current_language
        AND FLV.rowid                           = FLV_DFV.ROW_ID
        AND FLV.LOOKUP_CODE                     = AI_DFV.LEGAL_TRANSACTION_CATEGORY
        AND FLV_DFV.XX_AP_TIPO_COMP_LIQUIDACION = 'HACIENDA'
        ;

      IF v_es_hacienda = 'Y' THEN
	    IF NVL(v_tag, 'XX') = 'CBU_HAC' THEN
		  xx_debug_pk.debug('Es v_tag = CBU_HAC');
		  IF v_awt_type_code = 'OP_HACIENDA' THEN
		    BEGIN
              SELECT NVL(ffdfv.xx_ap_ret_hacienda, 'N')    -- cuenta de hacienda
			  INTO v_es_cta_hacienda
              FROM ap_invoice_distributions_all   aid
                  ,gl_code_combinations           gcc
                  ,fnd_flex_values_vl ffv
                  ,fnd_flex_values_dfv ffdfv
              WHERE aid.invoice_distribution_id = p_inv_dist_id
              AND   aid.dist_code_combination_id = code_combination_id
              AND ffv.FLEX_VALUE       = gcc.segment2
              AND ffv.FLEX_VALUE_SET_ID = 1009349 -- segmento cuenta
              AND ffv.row_id = ffdfv.row_id
			  ;

			  xx_debug_pk.debug('v_es_cta_hacienda = '||v_es_cta_hacienda);
            EXCEPTION
            WHEN OTHERS THEN
			  v_es_cta_hacienda := NULL;
              xx_debug_pk.debug('ERROR al buscar segment2 de cta. ble. de distribucion - '||sqlerrm);
              RAISE_APPLICATION_ERROR (-20000,'XX_AP_REEMPLAZO_AWT_PK: '||
                                   'ERROR al buscar segment2 de cta. ble. de distribucion -'||SQLERRM);

			END;

			IF v_es_cta_hacienda = 'Y' THEN
              BEGIN
              xx_debug_pk.debug('Busca codigo CBU_HAC OP_HACIENDA v_es_cta_hacienda = Y');
              SELECT supp_awt_code_id
              INTO v_supp_awt_code_id
              FROM jl_zz_ap_supp_awt_types jzasat,
                   jl_zz_ap_sup_awt_cd jzasac,
                   ap_tax_codes atc
             WHERE jzasat.supp_awt_type_id = jzasac.supp_awt_type_id
               AND jzasac.tax_id           = atc.tax_id
               AND jzasat.awt_type_code    = v_awt_type_code
               AND jzasat.vendor_id        = v_vendor_id
               AND atc.name                = 'OP HACIENDA 0';

               xx_debug_pk.debug('Encontro codigo CBU_HAC OP_HACIENDA 0 asignado al proveedor');

  			 --fgm RETURN v_supp_awt_code_id;
			 v_supp_awt_code_id_final := v_supp_awt_code_id;
              EXCEPTION
              WHEN NO_DATA_FOUND THEN
                xx_debug_pk.debug('No encontro codigo CBU_HAC OP_HACIENDA asignado al proveedor');
                NULL;
              WHEN OTHERS THEN
                xx_debug_pk.debug('ERROR al buscar codigo CBU_HAC OP_HACIENDA  asignado al proveedor - '||sqlerrm);
                RAISE_APPLICATION_ERROR (-20000,'XX_AP_REEMPLAZO_AWT_PK: '||
                                     'ERROR al buscar codigo CBU_HAC OP_HACIENDA  asignado al proveedor - '||SQLERRM);
              END;
			ELSE
              BEGIN
              xx_debug_pk.debug('Busca codigo CBU_HAC OP_HACIENDA');
              SELECT supp_awt_code_id
              INTO v_supp_awt_code_id
              FROM jl_zz_ap_supp_awt_types jzasat,
                   jl_zz_ap_sup_awt_cd jzasac,
                   ap_tax_codes atc
             WHERE jzasat.supp_awt_type_id = jzasac.supp_awt_type_id
               AND jzasac.tax_id           = atc.tax_id
               AND jzasat.awt_type_code    = v_awt_type_code
               AND jzasat.vendor_id        = v_vendor_id
               AND atc.name                = 'OP HACIENDA';

               xx_debug_pk.debug('Encontro codigo CBU_HAC OP_HACIENDA asignado al proveedor');

  			 --fgm RETURN v_supp_awt_code_id;
			 v_supp_awt_code_id_final := v_supp_awt_code_id;
              EXCEPTION
              WHEN NO_DATA_FOUND THEN
                xx_debug_pk.debug('No encontro codigo CBU_HAC OP_HACIENDA asignado al proveedor');
                NULL;
              WHEN OTHERS THEN
                xx_debug_pk.debug('ERROR al buscar codigo CBU_HAC OP_HACIENDA  asignado al proveedor - '||sqlerrm);
                RAISE_APPLICATION_ERROR (-20000,'XX_AP_REEMPLAZO_AWT_PK: '||
                                     'ERROR al buscar codigo CBU_HAC OP_HACIENDA  asignado al proveedor - '||SQLERRM);
              END;
			END IF;

/*
          ELSIF v_awt_type_code = 'RET_IVA_HACIENDA_3873' THEN
            BEGIN
            xx_debug_pk.debug('Busca codigo CBU_HAC RET_IVA_HACIENDA_3873');
            SELECT supp_awt_code_id
            INTO v_supp_awt_code_id
            FROM jl_zz_ap_supp_awt_types jzasat,
                 jl_zz_ap_sup_awt_cd jzasac,
                 ap_tax_codes atc
           WHERE jzasat.supp_awt_type_id = jzasac.supp_awt_type_id
             AND jzasac.tax_id           = atc.tax_id
             AND jzasat.awt_type_code    = v_awt_type_code
             AND jzasat.vendor_id        = v_vendor_id
             AND atc.name                = 'RI BOV 0';

             xx_debug_pk.debug('Encontro codigo CBU_HAC RET_IVA_HACIENDA_3873 asignado al proveedor');

			 RETURN v_supp_awt_code_id;
            EXCEPTION
            WHEN NO_DATA_FOUND THEN
              xx_debug_pk.debug('No encontro codigo CBU_HAC RET_IVA_HACIENDA_3873 asignado al proveedor');
              NULL;
            WHEN OTHERS THEN
              xx_debug_pk.debug('ERROR al buscar codigo CBU_HAC RET_IVA_HACIENDA_3873  asignado al proveedor - '||sqlerrm);
              RAISE_APPLICATION_ERROR (-20000,'XX_AP_REEMPLAZO_AWT_PK: '||
                                   'ERROR al buscar codigo CBU_HAC RET_IVA_HACIENDA_3873  asignado al proveedor - '||SQLERRM);
            END;
*/

		  ELSIF v_awt_type_code = 'RET_GCIAS' THEN
		    xx_debug_pk.debug('Paso 6');
		    --fgm RETURN v_supp_awt_code_id;
			v_supp_awt_code_id_final := v_supp_awt_code_id;
		  END IF;
        ELSE  -- no es CBU_HAC
          xx_debug_pk.debug('No es CBU_HAC v_awt_type_code = '||v_awt_type_code);
		  IF v_awt_type_code = 'OP_HACIENDA' THEN
            xx_debug_pk.debug('v_awt_type_code = '||v_awt_type_code);

  		    BEGIN
            xx_debug_pk.debug('Busca codigo NO CBU_HAC OP_HACIENDA 0');
            SELECT supp_awt_code_id
            INTO v_supp_awt_code_id
            FROM jl_zz_ap_supp_awt_types jzasat,
                 jl_zz_ap_sup_awt_cd jzasac,
                 ap_tax_codes atc
           WHERE jzasat.supp_awt_type_id = jzasac.supp_awt_type_id
             AND jzasac.tax_id           = atc.tax_id
             AND jzasat.awt_type_code    = v_awt_type_code
             AND jzasat.vendor_id        = v_vendor_id
             AND atc.name                = 'OP HACIENDA 0';

             xx_debug_pk.debug('Encontro codigo No CBU_HAC OP_HACIENDA 0 asignado al proveedor');

			 --fgm RETURN v_supp_awt_code_id;
			 v_supp_awt_code_id_final := v_supp_awt_code_id;
            EXCEPTION
            WHEN NO_DATA_FOUND THEN
              xx_debug_pk.debug('No encontro codigo No CBU_HAC OP_HACIENDA asignado al proveedor');
              NULL;
            WHEN OTHERS THEN
              xx_debug_pk.debug('ERROR al buscar codigo No CBU_HAC OP_HACIENDA  asignado al proveedor - '||sqlerrm);
              RAISE_APPLICATION_ERROR (-20000,'XX_AP_REEMPLAZO_AWT_PK: '||
                                   'ERROR al buscar codigo No CBU_HAC OP_HACIENDA  asignado al proveedor - '||SQLERRM);
            END;

          ELSIF v_awt_type_code = 'RET_GCIAS' THEN
		    BEGIN
              SELECT NVL(ffdfv.xx_ap_ret_hacienda, 'N')    -- cuenta de hacienda
			  INTO v_es_cta_hacienda
              FROM ap_invoice_distributions_all   aid
                  ,gl_code_combinations           gcc
                  ,fnd_flex_values_vl ffv
                  ,fnd_flex_values_dfv ffdfv
              WHERE aid.invoice_distribution_id = p_inv_dist_id
              AND   aid.dist_code_combination_id = code_combination_id
              AND ffv.FLEX_VALUE       = gcc.segment2
              AND ffv.FLEX_VALUE_SET_ID = 1009349 -- segmento cuenta
              AND ffv.row_id = ffdfv.row_id
			  ;

			  xx_debug_pk.debug('v_es_cta_hacienda = '||v_es_cta_hacienda);
            EXCEPTION
            WHEN OTHERS THEN
			  v_es_cta_hacienda := NULL;
              xx_debug_pk.debug('ERROR al buscar segment2 de cta. ble. de distribucion - '||sqlerrm);
              RAISE_APPLICATION_ERROR (-20000,'XX_AP_REEMPLAZO_AWT_PK: '||
                                   'ERROR al buscar segment2 de cta. ble. de distribucion -'||SQLERRM);

			END;

			IF v_es_cta_hacienda = 'Y' THEN
              BEGIN
              xx_debug_pk.debug('Busca codigo No CBU_HAC RET_GCIAS');
              SELECT supp_awt_code_id
              INTO v_supp_awt_code_id
              FROM jl_zz_ap_supp_awt_types jzasat,
                   jl_zz_ap_sup_awt_cd jzasac,
                   ap_tax_codes atc
             WHERE jzasat.supp_awt_type_id = jzasac.supp_awt_type_id
               AND jzasac.tax_id           = atc.tax_id
               AND jzasat.awt_type_code    = v_awt_type_code
               AND jzasat.vendor_id        = v_vendor_id
               AND atc.name                = 'RG 0';

               xx_debug_pk.debug('Encontro codigo No CBU_HAC RET_GCIAS asignado al proveedor');

  			 --fgm RETURN v_supp_awt_code_id;
			 v_supp_awt_code_id_final := v_supp_awt_code_id;
              EXCEPTION
              WHEN NO_DATA_FOUND THEN
                xx_debug_pk.debug('No encontro codigo No CBU_HAC RET_GCIAS asignado al proveedor');
                NULL;
              WHEN OTHERS THEN
                xx_debug_pk.debug('ERROR al buscar codigo No CBU_HAC RET_GCIAS  asignado al proveedor - '||sqlerrm);
                RAISE_APPLICATION_ERROR (-20000,'XX_AP_REEMPLAZO_AWT_PK: '||
                                     'ERROR al buscar codigo No CBU_HAC RET_GCIAS  asignado al proveedor - '||SQLERRM);
              END;
            ELSE  --v_es_cta_hacienda = 'Y' es falso
		      xx_debug_pk.debug('Paso 7');
		      --fgm RETURN v_supp_awt_code_id;
			  v_supp_awt_code_id_final := v_supp_awt_code_id;
			END IF;
          END IF;

		END IF; --v_tag = 'CBU_HAC'
      END IF; --v_es_hacienda = 'Y'
xx_debug_pk.debug('FF21');
    EXCEPTION
	WHEN NO_DATA_FOUND THEN
	  xx_debug_pk.debug('La factura no es de hacienda.');
	  xx_debug_pk.debug('v_supp_awt_code_id_final 3 = '||to_char(v_supp_awt_code_id_final));
    WHEN OTHERS THEN
      RAISE_APPLICATION_ERROR (-20000,'XX_AP_REEMPLAZO_AWT_PK: '||
                               'Error Buscando retencion de hacienda parcial para '||v_vendor_id||' '||
                               SQLERRM);

    END;


  -- FIN COMIENZO MANEJO HACIENDA PARCIAL
  xx_debug_pk.debug('gawt 1.');


  -- Por aca actualmente no ingresa porque esta temporalmente desactivado.
  IF p_orig = 'TRIGGER' OR p_orig = 'XXAPPARH' THEN
xx_debug_pk.debug('FF22');  
    -- 1. Determino si la factura es de hacienda
    BEGIN
      xx_debug_pk.debug('Manejo hacienda.');
      BEGIN
        SELECT 'Y'
	          ,ai.vendor_id
	  		,ai.org_id
        INTO v_es_hacienda
	        ,v_vendor_id
	  	  ,v_org_id
        FROM AP_INVOICES_ALL          AI
            ,AP_INVOICES_ALL2_DFV     AI_DFV
            ,FND_LOOKUP_VALUES        FLV
            ,FND_LOOKUP_VALUES_DFV    FLV_DFV
        WHERE 1=1
        AND AI.INVOICE_ID                       = p_invoice_id
        AND   AI.rowid                          = AI_DFV.ROW_ID
        AND   FLV.LOOKUP_TYPE                   = 'JLAR_LEGAL_TRX_CATEGORY'
        AND FLV.LANGUAGE                        = fnd_global.current_language
        AND FLV.rowid                           = FLV_DFV.ROW_ID
        AND FLV.LOOKUP_CODE                     = AI_DFV.LEGAL_TRANSACTION_CATEGORY
        AND FLV_DFV.XX_AP_TIPO_COMP_LIQUIDACION = 'HACIENDA'
        ;

      IF v_es_hacienda = 'Y' THEN
        --Es hacienda
	    xx_debug_pk.debug('Es hacienda.');
	    -- 2. Chequeo aplicabilidad del proveedor
	    v_cont_aplicabilidad  := 0;
	    v_cont_primario_aplic := 0;
	    xx_debug_pk.debug('Chequeo aplicabilidad del proveedor.');
	    FOR r_aplicabilidad_sup IN c_aplicabilidad_sup(v_vendor_id)
	    LOOP
          v_cont_aplicabilidad := v_cont_aplicabilidad + 1;
          IF r_aplicabilidad_sup.primary_tax_flag = 'Y' THEN
	        v_cont_primario_aplic := v_cont_primario_aplic + 1;
	      END IF;
	    END LOOP;

	    IF v_cont_aplicabilidad < 2 OR v_cont_primario_aplic = 0 THEN
          -- No tiene aplicabilidad de proveedor, debo ejecutar el proceso
          -- antes de continuar
	  	xx_debug_pk.debug('No existe aplicabilidad del proveedor. Ejecuto proceso.');
          xx_arap_cust_supp_cpy_pk.process_prov_copia_awt(errbuf                 => v_errbuf
                                                         ,retcode                => v_retcode
 								                         ,p_nuevos_proveedores   => 'N'
								                         ,p_cant_dias_previos    => 0
 	   				                                     ,p_vendor_id            => v_vendor_id
	  					                                 ,p_org_id               => v_org_id
	  							                         ,p_procesa_ret_hacienda => 'Y'
	  							                         ,p_cod_awt              => 'RET_IVA_HACIENDA_3873'
                                                         ,p_delete_processed     => 'N'
                                                         ,p_debug_flag           => 'N'
														 ,p_llamado_desde        => 'VALIDACION_FC'
                                                         );
	  	xx_debug_pk.debug('Fin proceso aplicabilidad del proveedor.');
        END IF;


        -- 3. Verifico que el proveedor este en la lista de AFIP de hacienda
        BEGIN
	      xx_debug_pk.debug('Verifico que el proveedor este en lista AFIP.');
	      SELECT XARH.situacion
          INTO v_situacion
          FROM XX_AP_REG_HACIENDA_TEMP     XARH
              ,ap_suppliers                aps
          WHERE XARH.CUIT         = APS.SEGMENT1
          AND   APS.VENDOR_ID     = v_vendor_id
          ;

	  	IF v_situacion = 'ACTIVO' THEN
	  	  --Continua con la configuracion impositiva por defecto.
	  	  xx_debug_pk.debug('Situacion ACTIVO.');

		  -- Busca la retencion por defecto de Hacienda (BOV 0)
          SELECT jcd.SUPP_AWT_CODE_ID
	  	  INTO v_supp_awt_code_id
          FROM JL_ZZ_AP_SUPP_AWT_TYPES JTYPE
              ,JL_ZZ_AP_SUP_AWT_CD_ALL JCD
              ,AP_TAX_CODES_ALL        atax
          WHERE JTYPE.AWT_TYPE_CODE LIKE '%HACIENDA%'
          AND   JCD.SUPP_AWT_TYPE_ID = JTYPE.SUPP_AWT_TYPE_ID
          AND   ATAX.TAX_ID          = JCD.TAX_ID
          AND   ATAX.ENABLED_FLAG    = 'Y'
          AND   JCD.PRIMARY_TAX_FLAG = 'Y'
          AND JTYPE.VENDOR_ID        = V_VENDOR_ID  -- viene de la factura
          --and jcd.SUPP_AWT_CODE_ID   = p_supp_awt_code_id
          ;

		  --fgm RETURN v_supp_awt_code_id;
		  v_supp_awt_code_id_final := v_supp_awt_code_id;
	  	ELSE
	  	  -- La situacion del proveedor es INACTIVO, chequeo si tiene IVA 0.
	  	  xx_debug_pk.debug('situacion INACTIVO.');
	  	  v_iva_cero_check := 'Y';
	  	END IF;
	    EXCEPTION
	      WHEN NO_DATA_FOUND THEN
	        -- No esta en lista, chequeo si tiene IVA 0.
	  	  xx_debug_pk.debug('Proveedor no existe en lista AFIP.');
	    	  v_iva_cero_check := 'Y';
	    END;

	    IF v_iva_cero_check = 'Y' THEN
	      -- 4. Chequeo si tiene IVA cero.
	  	  /*
		  xx_debug_pk.debug('Chequeo IVA 0.');
	      SELECT count(1)
	  	  INTO v_cant_iva_cero
          FROM AP_INVOICES_ALL AIA
          WHERE NVL(cancelled_date,SYSDATE) <= SYSDATE
          AND aia.invoice_id = p_invoice_id
          AND EXISTS (SELECT 1
                      FROM ap_invoice_lines_all  ail
                      WHERE AIL.TAX_RATE != 0
                      AND NVL(AIL.BASE_AMOUNT,AIL.AMOUNT) != 0
                      AND AIL.LINE_TYPE_LOOKUP_CODE = 'TAX'
                      AND NVL(AIL.DISCARDED_FLAG,'N') = 'N'
                      AND ail.invoice_id = aia.invoice_id
                     )
          ;
	  	  */

		  SELECT count(1)
		  INTO v_cant_iva_cero
          FROM ap_invoices_all aia
          , ap_invoice_lines_all ail
          , ap_invoice_distributions_all aid
          , zx_lines zl
          , zx_taxes_b zt
          , ZX_RATES_B ZR
          , apps.ZX_RATES_B_dfv zr_dfv
          WHERE aia.invoice_id            = ail.invoice_id
          AND ail.invoice_id              = aid.invoice_id
          AND ail.LINE_NUMBER             = aid.INVOICE_LINE_NUMBER
          AND zl.TRX_LINE_ID              = ail.LINE_NUMBER
          AND zl.trx_id                   = aia.invoice_id
          AND zl.INTERNAL_ORGANIZATION_ID = aia.org_id
          AND zl.tax_id                      = zt.tax_id
          AND zt.tax                      = zr.TAX
          AND ZR.TAX_RATE_ID              = ZL.TAX_RATE_ID
          AND ZR.ROWID = ZR_DFV.ROW_ID
          AND nvl(zr_dfv.xx_ap_hacienda,'N') = 'Y'
          AND ZL.APPLICATION_ID = 200
          AND NVL(AIL.DISCARDED_FLAG,'N') = 'N'
		  and nvl(zl.cancel_flag,'N') != 'Y'
          AND AIA.INVOICE_ID    = p_invoice_id
          AND aid.invoice_distribution_id = p_inv_dist_id
		  ;

	  	IF v_cant_iva_cero > 0 THEN
	  	  -- Tiene retenciones con IVA distinto de cero, Busco y aplico la nueva retencion de hacienda.
            -- 5. Busca retencion por defecto de hacienda.
	  	  xx_debug_pk.debug('IVA distinto a 0. Busco retencion por defecto hacienda.');
            SELECT JCD.TAX_ID
	  	  INTO v_tax_id_hacienda_defecto
            FROM JL_ZZ_AP_SUPP_AWT_TYPES JTYPE
                ,JL_ZZ_AP_SUP_AWT_CD_ALL JCD
                ,AP_TAX_CODES_ALL        atax
            WHERE JTYPE.AWT_TYPE_CODE LIKE '%HACIENDA%'
            AND   JCD.SUPP_AWT_TYPE_ID = JTYPE.SUPP_AWT_TYPE_ID
            AND   ATAX.TAX_ID          = JCD.TAX_ID
            AND   ATAX.ENABLED_FLAG    = 'Y'
            AND   JCD.PRIMARY_TAX_FLAG = 'Y'
            AND JTYPE.VENDOR_ID        = v_vendor_id  -- viene de la factura
            and jcd.SUPP_AWT_CODE_ID   = p_supp_awt_code_id
            ;

	  	  -- 6. Busco retencion de hacienda substituta.
	  	  xx_debug_pk.debug('Busco retencion de hacienda substituta.');
            SELECT jcd.SUPP_AWT_CODE_ID
	  	  INTO v_supp_awt_code_id_subst
            FROM JL_ZZ_AP_SUPP_AWT_TYPES JTYPE
                ,JL_ZZ_AP_SUP_AWT_CD_ALL JCD
                ,AP_TAX_CODES_ALL        atax
            WHERE JTYPE.AWT_TYPE_CODE LIKE '%HACIENDA%'
            AND   JCD.SUPP_AWT_TYPE_ID = JTYPE.SUPP_AWT_TYPE_ID
            AND   ATAX.TAX_ID          = JCD.TAX_ID
            AND   ATAX.ENABLED_FLAG    = 'Y'
            AND   EXISTS (SELECT APTC_DFV.XX_AP_CODIGO_SUSTITUTIVO
                          FROM  AP_TAX_CODES_ALL       APTC
                               ,AP_TAX_CODES_ALL_DFV   APTC_DFV
                          WHERE APTC.ROWID = APTC_DFV.ROW_ID
                          AND APTC.TAX_ID = v_tax_id_hacienda_defecto  -- viene de query 5
                          AND APTC_DFV.XX_AP_CODIGO_SUSTITUTIVO = ATAX.TAX_ID
                          )
            AND   JTYPE.VENDOR_ID = v_vendor_id  -- viene de la factura
            ;

	  	  xx_debug_pk.debug('Nueva retencion de hacienda a grabar: '||v_supp_awt_code_id);
	  	  v_supp_awt_code_id := v_supp_awt_code_id_subst;  -- Asigna la nueva retencion de hacienda a grabar.

	  	ELSE
	  	  -- No tiene retenciones con IVA distinto de cero, Continua con la configuracion impositiva por defecto.
	  	  xx_debug_pk.debug('No posee retenciones IVA distintas a 0.');
		  -- Busca la retencion por defecto de Hacienda (BOV 0)
          SELECT jcd.SUPP_AWT_CODE_ID
	  	  INTO v_supp_awt_code_id
          FROM JL_ZZ_AP_SUPP_AWT_TYPES JTYPE
              ,JL_ZZ_AP_SUP_AWT_CD_ALL JCD
              ,AP_TAX_CODES_ALL        atax
          WHERE JTYPE.AWT_TYPE_CODE LIKE '%HACIENDA%'
          AND   JCD.SUPP_AWT_TYPE_ID = JTYPE.SUPP_AWT_TYPE_ID
          AND   ATAX.TAX_ID          = JCD.TAX_ID
          AND   ATAX.ENABLED_FLAG    = 'Y'
          AND   JCD.PRIMARY_TAX_FLAG = 'Y'
          AND JTYPE.VENDOR_ID        = V_VENDOR_ID  -- viene de la factura
          --and jcd.SUPP_AWT_CODE_ID   = p_supp_awt_code_id
          ;

		  --fgm RETURN v_supp_awt_code_id;
		  v_supp_awt_code_id_final := v_supp_awt_code_id;
	  	END IF;  --v_cant_iva_cero > 0
	    END IF;  --v_iva_cero_check = 'Y'

      END IF;  --v_es_hacienda = 'Y'

      EXCEPTION
        WHEN NO_DATA_FOUND THEN
	      -- No es de hacienda, Continua con la configuracion impositiva por defecto.
	  	  xx_debug_pk.debug('No es de hacienda.');
	  	  --fgm RETURN v_supp_awt_code_id;
		  v_supp_awt_code_id_final := v_supp_awt_code_id;
      END;

    EXCEPTION
    WHEN OTHERS THEN
      RAISE_APPLICATION_ERROR (-20000,'XX_AP_REEMPLAZO_AWT_PK: '||
                               'Error Buscando retencion de hacienda para '||v_vendor_id||' '||
                               SQLERRM);

    END;
  END IF;  -- p_orig = 'TRIGGER' OR p_orig = 'XXAPPARH'
  -- ------------------------------------------------------------------------------------------------
  -- FIN Modificaciones por retencion compra de ganado hacienda
  -- ------------------------------------------------------------------------------------------------

xx_debug_pk.debug('gawt 2.');
  -- ------------------------------------------------------------------------------------------------
  -- COMIENZO Modificaciones por Monotributo
  -- ------------------------------------------------------------------------------------------------
  IF p_orig = 'NO_HACIENDA' THEN
    xx_debug_pk.debug('gawt 3.');
    -- Determino la letra y proveedor de la factura
	SELECT ai.global_attribute12
          ,ai.vendor_id
		  ,aps_dfv.vat_reg_status_code
    INTO v_letra_fc
        ,v_vendor_id
		,v_vat_reg_status_code 
    FROM ap_invoices      ai 
	    ,ap_suppliers     aps
        ,po_vendors1_dfv  aps_dfv
    WHERE aps.rowid     = aps_dfv.row_id
    AND   aps.vendor_id = ai.vendor_id
	AND   ai.invoice_id = p_invoice_id
    ;

    xx_debug_pk.debug('gawt 4.');
	-- Determino el tipo de retencion para saber si es de monotributo
	SELECT jzasat.awt_type_code
    INTO v_awt_type_code
    FROM jl_zz_ap_supp_awt_types jzasat,
         jl_zz_ap_sup_awt_cd jzasac
    WHERE jzasat.supp_awt_type_id = jzasac.supp_awt_type_id
    AND jzasac.supp_awt_code_id = p_supp_awt_code_id
    AND jzasat.vendor_id        = v_vendor_id
    ;
    xx_debug_pk.debug('gawt 5.');
	IF v_awt_type_code = 'RET_IVA_MONOT' OR v_awt_type_code = 'RET_GCIAS_MONOT' THEN
	  IF v_letra_fc = 'C' OR v_letra_fc = 'M' THEN
	    -- Letra de factura de monotributista, deja la retencion de monotributo
		xx_debug_pk.debug('gawt 6.');
        NULL;
	  ELSE
	    -- Letra de factura de no monotributista, no debe grabar la retencion de monotributo
		xx_debug_pk.debug('gawt 7.');
		p_inv_dist_id := p_inv_dist_id * -1;
	  END IF;
    ELSE
	  IF v_vat_reg_status_code = '06' THEN
	    xx_debug_pk.debug('monot 1.');
	    IF v_awt_type_code = 'RET_GCIAS' THEN 
		  xx_debug_pk.debug('monot 2.');
          SELECT supp_awt_code_id
          INTO v_supp_awt_code_id
          FROM jl_zz_ap_supp_awt_types jzasat,
               jl_zz_ap_sup_awt_cd jzasac,
               ap_tax_codes atc
          WHERE jzasat.supp_awt_type_id = jzasac.supp_awt_type_id
           AND jzasac.tax_id           = atc.tax_id
           AND jzasat.awt_type_code    = v_awt_type_code
           AND jzasat.vendor_id        = v_vendor_id
           AND atc.name                = 'RG 0'
		   ;
		   xx_debug_pk.debug('monot 3.');
		   v_supp_awt_code_id_final := v_supp_awt_code_id;
           xx_debug_pk.debug('monot 4 v_supp_awt_code_id_final = '||v_supp_awt_code_id_final);
		ELSIF v_awt_type_code = 'RET_IVA' THEN 
          SELECT supp_awt_code_id
          INTO v_supp_awt_code_id
          FROM jl_zz_ap_supp_awt_types jzasat,
               jl_zz_ap_sup_awt_cd jzasac,
               ap_tax_codes atc
          WHERE jzasat.supp_awt_type_id = jzasac.supp_awt_type_id
           AND jzasac.tax_id           = atc.tax_id
           AND jzasat.awt_type_code    = v_awt_type_code
           AND jzasat.vendor_id        = v_vendor_id
           AND atc.name                = v_ret_iva_0
		   ;
		   v_supp_awt_code_id_final := v_supp_awt_code_id;

		END IF;
	  END IF;
	END IF;
  END IF;
  -- ------------------------------------------------------------------------------------------------
  -- FIN Modificaciones por Monotributo
  -- ------------------------------------------------------------------------------------------------
  xx_debug_pk.debug('gawt 8.');
  --fgm RETURN v_supp_awt_code_id;
    xx_debug_pk.debug('v_supp_awt_code_id_final 4 = '||to_char(v_supp_awt_code_id_final));
    xx_debug_pk.debug('v_supp_awt_code_id 4 = '||to_char(v_supp_awt_code_id));
    xx_debug_pk.debug('Final 1.0 v_tax_rate = '||to_char(v_tax_rate));
    xx_debug_pk.debug('Final 1.0 v_awt_type_code = '||v_awt_type_code);
  IF v_tax_rate = 0 AND (v_awt_type_code = 'OP_GRANOS' OR v_awt_type_code = 'RET_IVA') THEN
    xx_debug_pk.debug('Final 1.1= '||to_char(v_supp_awt_code_id));
    v_supp_awt_code_id_final := v_supp_awt_code_id;
  ELSE
    xx_debug_pk.debug('Final 1.2');
    IF v_awt_type_code <> 'OP_GRANOS' AND v_awt_type_code <> 'RET_IVA' THEN
      xx_debug_pk.debug('Final 1.3= '||to_char(v_supp_awt_code_id));
      -- -------------------------------------------------------------------------------------------------------
	  -- FGM COMIENZO MODIFICACION SISA
	  -- -------------------------------------------------------------------------------------------------------
	  IF v_cambio_sisa = 'N' THEN
	    xx_debug_pk.debug('Final 1.3.1= '||to_char(v_supp_awt_code_id));
	    v_supp_awt_code_id_final := v_supp_awt_code_id;
      ELSIF v_cambio_sisa = 'Y' AND v_supp_awt_code_id_final IS NULL THEN
	    xx_debug_pk.debug('Final 1.3.1.1= '||to_char(v_supp_awt_code_id));
	    v_supp_awt_code_id_final := v_supp_awt_code_id;
	  END IF;		
	  --v_supp_awt_code_id_final := v_supp_awt_code_id;
	  xx_debug_pk.debug('Final 1.3.2= '||to_char(v_supp_awt_code_id));
      -- -------------------------------------------------------------------------------------------------------
	  -- FGM FIN MODIFICACION SISA
	  -- -------------------------------------------------------------------------------------------------------	  
    END IF;
	END IF;

  --Manejo percepciones
    SELECT count(1)
	INTO v_cont_percep
    FROM ap_invoice_distributions aid
    , ap_invoices  ai
    , gl_code_combinations glcc
    WHERE 1                          = 1
    AND aid.dist_code_combination_id = glcc.code_combination_id
    AND AI.INVOICE_ID = AID.INVOICE_ID
    AND aid.invoice_distribution_id = p_inv_dist_id
    AND (EXISTS
      (SELECT 1
      FROM fnd_flex_value_norm_hierarchy fvh
      , fnd_flex_values ffv
      , fnd_flex_values_dfv dfv
      WHERE 1                                      = 1
      AND fvh.flex_value_set_id                    =1009349 -- Valor Segmento Cuenta Vicentin
      AND ffv.flex_value_set_id                    =fvh.flex_value_set_id
      AND ffv.rowid                                = dfv.rowid
      AND fvh.parent_flex_value                    = ffv.flex_value
      AND NVL(dfv.xx_ap_rubro_percepccion_imp,'N') = 'Y'
      AND glcc.segment2 BETWEEN fvh.child_flex_value_low AND fvh.child_flex_value_high
      )
      ---- ARSA No Facturas CI Imputadas a Combinacion 26.99999999.00.00000.0000.00
    OR EXISTS
      (SELECT 1
      FROM ap_invoice_lines ail
      , ap_invoice_distributions aid2
      WHERE 1                          = 1
      AND aid.invoice_distribution_id  = aid2.invoice_distribution_id
      AND AID.INVOICE_LINE_NUMBER      = AIL.LINE_NUMBER
      AND aid.invoice_id               = ail.invoice_id
      AND aid.dist_code_combination_id = 1776589                               -- 26.99999999.00.00000.0000.00
      AND ail.tax_classification_code  = 'IVA EXENTO'
      AND aid.accounting_date          < to_date('01-MAY-2017', 'DD-MON-YYYY') -- Carga Inicial
      --AND aid.org_id                   = 1727                                  -- ARSA
      ))
    ;

	xx_debug_pk.debug('gawt 9.');

	IF v_cont_percep > 0 THEN
	  -- Es percepcion. tasa cero
	  xx_debug_pk.debug('gawt 10.');
    BEGIN
	    SELECT jsup.supp_awt_code_id
	    INTO   v_supp_awt_code_id_final
        FROM ap_tax_codes aptc
            ,jl_zz_ap_sup_awt_cd jsup
            ,ap_awt_tax_rates aptr
            ,jl_zz_ap_supp_awt_types jzasat
        WHERE aptc.tax_id         = jsup.tax_id
        AND aptr.tax_name       = aptc.name
        AND aptr.tax_rate       = 0
        AND jzasat.vendor_id = v_vendor_id
        AND sysdate between nvl(aptr.start_date,sysdate) and nvl(aptr.end_date, sysdate)
        AND jzasat.supp_awt_type_id = jsup.supp_awt_type_id
        AND jzasat.awt_type_code = v_awt_type_code
        AND ROWNUM < 2
        ;

		xx_debug_pk.debug('v_supp_awt_code_id_final 5 = '||to_char(v_supp_awt_code_id_final));
    EXCEPTION
      WHEN No_Data_Found THEN
        xx_debug_pk.debug('No encontro tasa cero, deja el que estaba. ');
    END;
	END IF;
  xx_debug_pk.debug('Fin Reemplazo Awt v_supp_awt_code_id_final= '||v_supp_awt_code_id_final);
  RETURN v_supp_awt_code_id_final;
END Get_AWT;


/*=========================================================================+
|                                                                          |
| Public Function                                                          |
|    process_aplic_awt_hacienda                                            |
|                                                                          |
| Description                                                              |
|    Cambia retencion a facturas de hacienda impagas                       |
|                                                                          |
| Parameters                                                               |
|    p_debug_flag           IN     VARCHAR2  Flag de debug                 |
|                                                                          |
+=========================================================================*/
PROCEDURE process_aplic_awt_hacienda(errbuf                  OUT     VARCHAR2
                                    ,retcode                 OUT     NUMBER
                                    ,p_debug_flag            IN      VARCHAR2
                                     )
IS
    v_new_supp_awt_code_id       NUMBER;
	v_cont_wh_new                NUMBER;
    l_error_status               VARCHAR2(1);
    l_error_msg                  VARCHAR2(1000);

    -- Selecciono las facturas impagas de hacienda para la unidad oparativa desde donde ejecuto el concurrente
	CURSOR c_invoices
	IS
    SELECT ai.invoice_id
          ,aid.invoice_line_number
          ,aid.invoice_distribution_id
          ,aid.distribution_line_number
          ,jzaidw.supp_awt_code_id
		  ,jzaidw.inv_distrib_awt_id
          ,jtype.awt_type_code
          ,aps.vendor_name
		  ,ai.global_attribute12  letra_fc
		  ,ai.vendor_id
    FROM ap_invoices              ai
        ,ap_invoice_distributions aid
        ,ap_invoice_lines         ail
        ,ap_invoices_all2_dfv     ai_dfv
        ,fnd_lookup_values        flv
        ,fnd_lookup_values_dfv    flv_dfv
        ,jl_zz_ap_inv_dis_wh      jzaidw
        ,jl_zz_ap_sup_awt_cd      jcd
        ,jl_zz_ap_supp_awt_types  jtype
        ,ap_suppliers             aps
    WHERE ai.payment_status_flag            = 'N' -- No pagada
    AND   ai.invoice_id                     = ail.invoice_id
    AND   ail.invoice_id                    = aid.invoice_id
    AND   ail.line_number                   = aid.invoice_line_number
    AND   ai.rowid                          = ai_dfv.row_id
    AND   flv.lookup_type                   = 'JLAR_LEGAL_TRX_CATEGORY'
    AND   flv.language                      = fnd_global.current_language
    AND flv.rowid                           = flv_dfv.row_id
    AND flv.lookup_code                     = ai_dfv.legal_transaction_category
	--AND flv_dfv.xx_ap_tipo_comp_liquidacion = 'HACIENDA'
    AND jzaidw.invoice_distribution_id      = aid.invoice_distribution_id
    AND jcd.supp_awt_code_id = jzaidw.supp_awt_code_id
    AND jcd.supp_awt_type_id = jtype.supp_awt_type_id
    AND aps.vendor_id        = jtype.vendor_id
	--AND jtype.awt_type_code = 'RET_IVA_HACIENDA_3873'
	AND ((jtype.awt_type_code = 'RET_IVA_HACIENDA_3873' AND flv_dfv.xx_ap_tipo_comp_liquidacion = 'HACIENDA')
	    OR (EXISTS (SELECT 1
	                FROM ap_suppliers aps2
					     ,jl_zz_ap_supp_awt_types  jtype2
				    WHERE aps2.vendor_id = aps.vendor_id
					AND   aps2.vendor_id = jtype2.vendor_id
					AND   jtype2.awt_type_code = 'RET_IB_BA'
					)
		   )
		)
    ORDER BY ai.invoice_id
            ,aid.invoice_line_number
            ,aid.distribution_line_number
            ,jzaidw.supp_awt_code_id
    ;

BEGIN

  IF p_debug_flag = 'Y' THEN
    xx_debug_pk.force_on
                    (p_output          => 'CONC_LOG'
                    ,p_level           => 1
                    ,p_directory       => NULL
                    ,p_file            => NULL
                    ,p_other_statement => NULL
                    ,p_message_length  => 4000
                    );
  END IF;
  xx_debug_pk.debug('Inicio Reemplazo AWT 1');

  FND_FILE.Put_Line( FND_FILE.OUTPUT, 'FACTURAS CON ERROR EN ACTUALIZACION DE DISTRIBUCION:');
  FND_FILE.Put_Line( FND_FILE.OUTPUT, '');
  FND_FILE.Put_Line( FND_FILE.OUTPUT, 'Nro. Factura:       Proveedor:                    Linea Distribucion     Tipo Retencion      ');
  FND_FILE.Put_Line( FND_FILE.OUTPUT, '---------------------------------------------------------------------------------------------');

  FOR r_invoices IN c_invoices
  LOOP
    BEGIN
	  savepoint s_trx;
	  xx_debug_pk.debug('r_invoices.invoice_id = '||r_invoices.invoice_id);
	  xx_debug_pk.debug('r_invoices.invoice_distribution_id = '||r_invoices.invoice_distribution_id);
	  xx_debug_pk.debug('r_invoices.supp_awt_code_id = '||r_invoices.supp_awt_code_id);

	  IF r_invoices.letra_fc = 'X' THEN
	    --Hacienda
        v_new_supp_awt_code_id := Get_AWT(p_invoice_id               => r_invoices.invoice_id
                                         ,p_inv_dist_id              => r_invoices.invoice_distribution_id
                                         ,p_supp_awt_code_id         => r_invoices.supp_awt_code_id
		                                 ,p_orig                     => 'XXAPPARH'
                                         );
        xx_debug_pk.debug('Despues funcion Get_AWT v_new_supp_awt_code_id = '||v_new_supp_awt_code_id);
	  ELSE
        --IIBB Buenos Aires, Jujuy, Entre Rios
		v_new_supp_awt_code_id := Get_AWT_IIBB_BA(p_vendor_id     => r_invoices.vendor_id
		                                         ,p_awt_type_code => r_invoices.awt_type_code
												 ,p_invoice_distribution_id => r_invoices.invoice_distribution_id
											     ,p_error_status  => l_error_status
												 ,p_error_msg     => l_error_msg
												 );
		xx_debug_pk.debug('Despues funcion Get_AWT_IIBB_BA v_new_supp_awt_code_id = '||v_new_supp_awt_code_id);
      END IF;

	  IF l_error_status = 'S' THEN
	    IF v_new_supp_awt_code_id IS NOT NULL THEN
	      IF r_invoices.letra_fc = 'X' THEN
	  	    xx_debug_pk.debug('Antes Update en jl_zz_ap_inv_dis_wh_all.');
	          UPDATE jl_zz_ap_inv_dis_wh_all
	          SET supp_awt_code_id = v_new_supp_awt_code_id
	          WHERE inv_distrib_awt_id = r_invoices.inv_distrib_awt_id
	          ;
	  	    COMMIT;
	  	    xx_debug_pk.debug('Despues Update en jl_zz_ap_inv_dis_wh_all.');
	  	ELSE
	  	  SELECT COUNT(1)
	  	  INTO v_cont_wh_new
	  	  FROM jl_zz_ap_inv_dis_wh_all
	  	  WHERE supp_awt_code_id   = v_new_supp_awt_code_id
	        AND   inv_distrib_awt_id = r_invoices.inv_distrib_awt_id
	        ;

            IF v_cont_wh_new > 0 THEN
	  	    xx_debug_pk.debug('Antes Update en jl_zz_ap_inv_dis_wh_all.');
	          UPDATE jl_zz_ap_inv_dis_wh_all
	          SET supp_awt_code_id = v_new_supp_awt_code_id
	          WHERE inv_distrib_awt_id = r_invoices.inv_distrib_awt_id
	          ;
	  	    COMMIT;
	  	    xx_debug_pk.debug('Despues Update en jl_zz_ap_inv_dis_wh_all.');
	  	  ELSE
              xx_debug_pk.debug('Antes Insert en jl_zz_ap_inv_dis_wh_all.');
	  	    INSERT INTO jl_zz_ap_inv_dis_wh_all
	  	    (inv_distrib_awt_id
	  	    ,invoice_id
	  	    ,distribution_line_number
	  	    ,supp_awt_code_id
	  	    ,created_by
	  	    ,creation_date
	  	    ,last_updated_by
	  	    ,last_update_date
	  	    ,last_update_login
	  	    ,org_id
	  	    ,attribute_category
	  	    ,attribute1
	  	    ,attribute2
	  	    ,attribute3
	  	    ,attribute4
	  	    ,attribute5
	  	    ,attribute6
	  	    ,attribute7
	  	    ,attribute8
	  	    ,attribute9
	  	    ,attribute10
	  	    ,attribute11
	  	    ,attribute12
	  	    ,attribute13
	  	    ,attribute14
	  	    ,attribute15
	  	    ,invoice_distribution_id
	  	    )
	  	    VALUES
	  	    (JL_ZZ_AP_INV_DIS_WH_S.nextval           --inv_distrib_awt_id
	  	    ,r_invoices.invoice_id                   --invoice_id
	  	    ,r_invoices.distribution_line_number     --distribution_line_number
	  	    ,v_new_supp_awt_code_id                  --supp_awt_code_id
	  	    ,fnd_global.user_id                      --created_by
	  	    ,sysdate                                 --creation_date
	  	    ,fnd_global.user_id                      --last_updated_by
	  	    ,sysdate                                 --last_update_date
	  	    ,fnd_global.user_id                      --last_update_login
	  	    ,FND_GLOBAL.ORG_ID                       --org_id
	  	    ,NULL                                    --attribute_category
	  	    ,'RET_IB_BA'                             --attribute1
	  	    ,NULL                                    --attribute2
	  	    ,NULL                                    --attribute3
	  	    ,NULL                                    --attribute4
	  	    ,NULL                                    --attribute5
	  	    ,NULL                                    --attribute6
	  	    ,NULL                                    --attribute7
	  	    ,NULL                                    --attribute8
	  	    ,NULL                                    --attribute9
	  	    ,NULL                                    --attribute10
	  	    ,NULL                                    --attribute11
	  	    ,NULL                                    --attribute12
	  	    ,NULL                                    --attribute13
	  	    ,NULL                                    --attribute14
	  	    ,NULL                                    --attribute15
	  	    ,r_invoices.invoice_distribution_id      --invoice_distribution_id
	  	    );
	  	    xx_debug_pk.debug('Despues Insert en jl_zz_ap_inv_dis_wh_all.');
            END IF;
          END IF;
	    END IF;  -- v_new_supp_awt_code_id IS NOT NULL
	  END IF;
	EXCEPTION
	  WHEN OTHERS THEN
        ROLLBACK TO s_trx;
  	    xx_debug_pk.debug('Error inesperado - '||sqlerrm);
		FND_FILE.Put_Line( FND_FILE.OUTPUT, RPAD(r_invoices.invoice_line_number, 20) || RPAD(r_invoices.vendor_name, 30) || RPAD(r_invoices.distribution_line_number, 23) || RPAD(r_invoices.awt_type_code, 20));
	END;
  END LOOP;
  retcode := 0;  -- Termina OK
EXCEPTION
  WHEN OTHERS THEN
    retcode := 2; -- Termina con error (rojo)

END process_aplic_awt_hacienda;

END XX_AP_REEMPLAZO_AWT_PK;
/