BEGIN
    dbms_session.set_nls ('NLS_TERRITORY', '"ARGENTINA"');
    dbms_session.set_nls ('NLS_LANGUAGE', '"LATIN AMERICAN SPANISH"');
    mo_global.set_policy_context ('S', 83);
    fnd_global.apps_initialize(6545,56339,7004);  -- AR   
END;


SELECT DISTINCT NAME
FROM DBA_SOURCE
WHERE UPPER(TEXT) LIKE '%XX_AP_REEMPLAZO_AWT_PK%';


XX_AP_CTACTE_PF_PK
XX_AP_AR_RG_1361_PK
XX_AP_FACTURA_DE_CREDITO_PK
XX_AP_ARSA_FACTURAS_REP_PKG
XX_JL_AR_IIBB_CF_CONT_PK
XX_AP_AR_CUENTA_ACCIONISTA_PK
XX_AP_AR_LIBRO_IVA_DIGITAL_PK
XX_AP_PAGINT_COBOL_PK
XX_AP_CTACTE_PK

XX_AP_CTACTE_ARSA_PK
XX_ARSA_JL_AR_AP_IIBB_CF_PK
JL_INTERFACE_VAL
XX_AP_PAGINT_PK
XX_VIC_SALDO_AP_PK
XX_AP_AR_IMP_CTA_UNIF_PK
XX_PO_UVAS_PK
XX_AP_CREATE_LIQ_UVA_PK
XX_AP_IIBB_TUC_PK
XX_AP_HOLD_CONTRATO_PK
XX_AP_REINTEGRO_IVA_PK
XX_AP_GEN_TRX_PK
XX_AP_AR_RG_3685_PK
XX_AP_ARSA_DETALLE_FACT_PBI


XX_AP_REEMPLAZO_AWT_PK


-- Ver categoría de transacción y datos clave de la factura
SELECT ai.invoice_id
      ,ai.invoice_num
      ,ai_dfv.legal_transaction_category
      ,flv.lookup_code
      ,flv_dfv.xx_ap_cod_ret_iva
      ,flv_dfv.xx_ap_cod_ret_op_gr
      ,flv_dfv.xx_ap_cod_ret_gan
      ,flv_dfv.xx_ap_tipo_comp_liquidacion
FROM   ap_invoices              ai
      ,ap_invoices_all2_dfv     ai_dfv
      ,fnd_lookup_values        flv
      ,fnd_lookup_values_dfv    flv_dfv
WHERE  ai.invoice_num        = '3310-08977434'
AND    ai.rowid              = ai_dfv.row_id
AND    flv.lookup_type       = 'JLAR_LEGAL_TRX_CATEGORY'
AND    flv.lookup_code       = ai_dfv.legal_transaction_category
AND    flv.rowid             = flv_dfv.row_id
;


SELECT zl.trx_line_id
      ,zl.tax_rate
      ,ail.tax_classification_code
      ,aid.invoice_distribution_id
      ,aid.line_type_lookup_code
FROM   zx_lines                 zl
      ,ap_invoice_distributions aid
      ,ap_invoice_lines         ail
WHERE  zl.trx_id                 = 4752708
AND    zl.trx_level_type         = 'LINE'
AND    zl.trx_line_id            = aid.invoice_line_number
AND    aid.invoice_id            = zl.trx_id
AND    zl.cancel_flag            = 'N'
AND    ail.invoice_id            = aid.invoice_id
AND    aid.invoice_line_number   = ail.line_number
;

CURSOR c_tax_rate IS
    SELECT zl.tax_rate
          ,Upper(ail.tax_classification_code) tax_classification_code
    FROM zx_lines                  zl,
         ap_invoice_distributions  aid,
         ap_invoice_lines          ail
    WHERE zl.trx_id                    = p_invoice_id
    AND zl.trx_level_type              = 'LINE'
    AND zl.trx_line_id                 = aid.invoice_line_number
    AND aid.invoice_distribution_id    = p_inv_dist_id
    AND aid.invoice_id                 = zl.trx_id
    AND zl.cancel_flag                 = 'N'
    AND ail.invoice_id = aid.invoice_id
    AND aid.invoice_line_number = ail.line_number
    ORDER BY zl.tax_rate DESC  -- <-- tasa más alta primero, EXENTO (0) al final
    ;
    
    
AP_CUSTOM_INV_VALIDATION_PKG    


SELECT jlwh.attribute1
        ,ai.invoice_id
        ,aid.invoice_distribution_id
        ,jlwh.supp_awt_code_id
        ,jlwh.inv_distrib_awt_id
		,aid.distribution_line_number
  FROM ap_invoices_all                ai
      ,ap_invoice_lines_all           ail
      ,ap_invoice_distributions_all   aid
      ,jl_zz_ap_inv_dis_wh_all        jlwh
      ,zx_lines                       zl
  WHERE ai.invoice_id = ail.invoice_id
  AND   ail.invoice_id = aid.invoice_id
  AND   ail.line_number = aid.invoice_line_number
  AND   NVL(ai.payment_status_flag, 'N') <> 'Y'   --FULLY PAID
  AND   aid.invoice_id               = jlwh.invoice_id
  AND   aid.invoice_distribution_id  = jlwh.invoice_distribution_id
  and   aid.org_id                   = jlwh.org_id
  and   ail.line_type_lookup_code    <> 'TAX'
  AND zl.trx_level_type              = 'LINE'
  and zl.trx_line_id                 = aid.invoice_line_number
  and aid.invoice_id                 = zl.trx_id
  and zl.cancel_flag                 = 'N'
  AND zl.tax_rate                    = 0
  AND AI.INVOICE_ID = :P_Invoice_ID
  AND aid.line_type_lookup_code NOT IN ('NONREC_TAX', 'REC_TAX')
  ORDER BY jlwh.inv_distrib_awt_id
  
  
  SELECT  ai.vendor_id
		       ,ai.global_attribute12  letra_fc
--        INTO l_vendor_id
--		    ,l_letra_fc
		FROM ap_invoices_all  ai
		WHERE invoice_id = :P_Invoice_ID
		
		
XX_AP_REEMPLAZO_AWT_PK		

SELECT asup.num_1099||asup.global_attribute12
--        INTO v_prov_inscripto_1394
        FROM  xx_ap_oper_granos_temp xaogt
             ,ap_suppliers  asup
        WHERE asup.vendor_id = :v_vendor_id
              AND xaogt.cuit_proveedor  = asup.num_1099||asup.global_attribute12
              AND xaogt.tipo_proveedor != 'C';
              
select *
from xx_debug_messages
where creation_Date like sysdate
order by debug_sequence asc


SELECT *
FROM xx_ap_sisa_oper_granos_temp
WHERE cuit_proveedor = '30576144160'
      
      
      
      
      
      
      
      
SELECT ai_dfv.legal_transaction_category, atc.*, ffv_dfv.categoria
          ,asu.num_1099||asu.global_attribute12
  		,ai.vendor_id
--    INTO v_categoria 
--          ,v_cuit  
--  		,v_vendor_id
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
    AND   ai.invoice_id           = :p_invoice_id
    AND   flv.rowid               = flv_dfv.row_id 
    AND   flv.lookup_type         = 'JLAR_LEGAL_TRX_CATEGORY'
    AND   flv.lookup_code         = ai_dfv.legal_transaction_category
    AND   atc.name                = flv_dfv.XX_AP_COD_RET_OP_GR
    AND   atc.rowid               = atc_dfv.row_id
    AND   ffv.rowid               = ffv_dfv.row_id
    AND   ffv.flex_value          = atc_dfv.xx_cond_op_granos      
    
    
SELECT *
      --,tipo_prove edor
FROM   xx_ap_sisa_oper_granos_temp


WHERE  cuit_proveedor = '30708589175'
;    


SELECT ffv.*
--        ffv.flex_value
--      ,ffv_dfv.estado_cuit
--      ,ffv_dfv.categoria
--      ,ffv_dfv.impuesto
FROM   fnd_flex_values     ffv
      ,fnd_flex_values_dfv ffv_dfv
WHERE  ffv.rowid       = ffv_dfv.row_id
AND    ffv_dfv.impuesto IN ('RET_IVA','OP_GRANOS','RET_GCIAS')
ORDER BY ffv_dfv.impuesto, ffv_dfv.estado_cuit, ffv_dfv.categoria
;


SELECT atc.name
      ,atc_dfv.xx_cond_op_granos
FROM   ap_tax_codes         atc
      ,ap_tax_codes_all_dfv atc_dfv
WHERE  atc.rowid   = atc_dfv.row_id
AND    atc.name   IN ('RI SISA O1','RI SISA O3','OP SISA O1','OP SISA O3','RG SISA CG1','RG SISA CG3')
ORDER BY atc.name
;


UPDATE xx_ap_sisa_oper_granos_temp
SET    estado_cuit = '1'
WHERE  cuit_proveedor = '30708589175'
AND    org_id = 83
;
-- COMMIT;


select *
from xx_ap_sisa_oper_granos_temp
WHERE  cuit_proveedor = '30576144160'
AND    org_id = 83


SELECT ffv.flex_value, ffv_dfv.impuesto
--    INTO v_flex_value
    FROM fnd_flex_value_sets             ffvs
        ,fnd_flex_values                 ffv
        ,fnd_flex_values_dfv             ffv_dfv
    WHERE ffvs.flex_value_set_id = ffv.flex_value_set_id 
    AND ffv.rowid = ffv_dfv.row_id
    AND ffvs.flex_value_set_name = 'XX_COND_OP_GRANOS'
    AND ffv_dfv.estado_cuit = '0'
    AND ffv_dfv.categoria   = '2'
--    AND ffv_dfv.impuesto    = :p_awt_type_code
    

SELECT ffv.*
--    INTO v_flex_value
    FROM fnd_flex_value_sets             ffvs
        ,fnd_flex_values                 ffv
        ,fnd_flex_values_dfv             ffv_dfv
    WHERE ffvs.flex_value_set_id = ffv.flex_value_set_id 
    AND ffv.rowid = ffv_dfv.row_id
    AND ffvs.flex_value_set_name = 'XX_COND_OP_GRANOS'
    AND ffv_dfv.estado_cuit = '1'--v_estado_cuit
--    AND ffv_dfv.categoria   = v_categoria
--    AND ffv_dfv.impuesto    = p_awt_type_code


select *
from fnd_flex_value_sets
where flex_value_set_id = 1009711



select *
from po_vendors
where vendor_name = 'GUARDATTI TORTI S.A.'