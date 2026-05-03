BEGIN
    dbms_session.set_nls ('NLS_TERRITORY', '"ARGENTINA"');
    dbms_session.set_nls ('NLS_LANGUAGE', '"LATIN AMERICAN SPANISH"');
    mo_global.set_policy_context ('S', 83);
    fnd_global.apps_initialize(6545,56339,7004);  -- AR   
END;



select *
from XX_AP_VENDOR_HIST_AFIP_ALL
where 1=1
and vendor_id = 283895
and attribute6 is not null
order by last_updatE_date desc


select *
from fnd_user
where user_id = 1195


XX AP Interface de Cuentas Bancarias R12

XX AP Interface de Provedores


select *
from all_source
where upper(text) like '%Actualizacion CBU segun archivo SISA%'

RG4310 - SISA

XX_AP_RG_OP_GRANOS_SISA_PK

XX_AP_CINTARETSUSTITUTIVA_PK


select *
from XX_AP_Sustitutiva_Errores
order by creation_Date desc


SELECT *--PV.Vendor_Id
--        INTO pnVendor_Id
        FROM PO_Vendors PV
       WHERE PV.Num_1099           = '2311089489'
         AND PV.Global_Attribute12 = '9'
         AND TRUNC(SYSDATE) BETWEEN NVL(PV.start_date_active ,TRUNC(SYSDATE) -1)
                                AND NVL(PV.end_date_active ,TRUNC(SYSDATE) +1);
                                
                                
XX AP: Tipo de Retencion Sustitutiva


select cuit_proveedor, count(1)
from XX_AP_SISA_OPER_GRANOS_TEMP
where org_id = 83
group by cuit_proveedor having count(1) > 1

order by creation_date desc


select *
from XX_AP_SISA_OPER_GRANOS_TEMP

select vendor_id
FROM ap_suppliers asup,
       jl_zz_ap_supp_awt_types jzasat
 WHERE jzasat.vendor_id        = asup.vendor_id
   AND jzasat.wh_subject_flag  = 'Y'
   AND jzasat.awt_type_code    = 'OP_GRANOS'
   
   
SELECT jzasac.supp_awt_code_id,
       atcd.xx_cond_op_granos,
       atc.name
  FROM jl_zz_ap_supp_awt_types jzasat,
       jl_zz_ap_sup_awt_cd jzasac,
       ap_tax_codes atc,
       ap_tax_codes_all_dfv atcd
 WHERE atc.ROWID                 = atcd.row_id
   AND jzasac.tax_id             = atc.tax_id
   AND jzasat.supp_awt_type_id   = jzasac.supp_awt_type_id
   AND jzasat.awt_type_code      IN ('RET_IVA', 'OP_GRANOS')
   AND jzasat.vendor_id          in (
   select asup.vendor_id
FROM ap_suppliers asup,
       jl_zz_ap_supp_awt_types jzasat
 WHERE jzasat.vendor_id        = asup.vendor_id
   AND jzasat.wh_subject_flag  = 'Y'
   AND jzasat.awt_type_code    = 'OP_GRANOS')
   AND atcd.xx_cond_op_granos IN ('OPINS','IVAOPINS','OPNI','IVAOPNI');

CURSOR c_inv(p_vendor_id NUMBER) IS
SELECT ai.invoice_id, ai.invoice_num
  FROM ap_invoices ai
 WHERE nvl(ai.payment_status_flag,'N') = 'N'   
 
 
 SELECT Nvl(ieba_dfv.xx_ap_datanet_cbu,'x'),
                     ieba.ROWID
--        INTO v_xx_ap_datanet_cbu,
--             v_rowid
        FROM ap_suppliers                    asu,
             iby_payee_assigned_bankacct_v   abau,
             iby_ext_bank_accounts           ieba,
             iby_ext_bank_accounts_dfv       ieba_dfv
        WHERE asu.vendor_id            = 101296
        AND   abau.party_id            = asu.party_id
        AND   abau.ext_bank_account_id = ieba.ext_bank_account_id
        AND   ieba.ROWID               = ieba_dfv.ROWID
        AND   nvl(ieba_dfv.xx_ap_datanet_op_granos,'N') = 'Y'
        AND   nvl(abau.end_date,sysdate+1)             > sysdate;
        
        


ZANOY AGRO


1. INFO DE CUALES ESTA MAL






select *--SISA.cuit_proveedor
from XX_AP_SISA_OPER_GRANOS_TEMP SISA
where org_id = 83

SELECT DISTINCT VENDOR_NAME, cuit_proveedor, ''''|| CBU_EBS, ''''||CBU_SISA, vendor_id FROM (
SELECT Nvl(ieba_dfv.xx_ap_datanet_cbu,'x') CBU_EBS, cbu_proveedor CBU_SISA, sisa.cuit_proveedor,
                     ieba.ROWID, asu.*
        FROM ap_suppliers                    asu,
             iby_payee_assigned_bankacct_v   abau,
             iby_ext_bank_accounts           ieba,
             iby_ext_bank_accounts_dfv       ieba_dfv,
             (SELECT 'Y',
             xaogt.cbu_proveedor,
             xaogt.cod_categoria,
             xaogt.estado_cuit,
             cuit_proveedor                        -- 03/12/2018
        FROM XX_AP_SISA_OPER_GRANOS_TEMP xaogt
       WHERE 1=1 --xaogt.cuit_proveedor     = asu.num_1099||asu.global_attribute12
             --AND ROWNUM<=1    --04/12/2018
             AND ORG_ID = 83
             AND xaogt.cod_categoria != 2)     SISA
        WHERE 1=1
--        AND   asu.vendor_id            = r_prov.vendor_id
        AND   abau.party_id            = asu.party_id
        AND   abau.ext_bank_account_id = ieba.ext_bank_account_id
        AND   ieba.ROWID               = ieba_dfv.ROWID
        AND   nvl(ieba_dfv.xx_ap_datanet_op_granos,'N') = 'Y'
        AND   nvl(abau.end_date,sysdate+1)             > sysdate
        AND   SISA.cuit_proveedor     = asu.num_1099||asu.global_attribute12
        AND   abau.org_id = 83
) WHERE CBU_EBS != CBU_SISA
ORDER BY 1



XX_AP_RG_OP_GRANOS_SISA_PK


SELECT distinct Nvl(ieba_dfv.xx_ap_datanet_cbu,'x'),
                     ieba.ROWID, asu.*
--        INTO v_xx_ap_datanet_cbu,
--             v_rowid
        FROM ap_suppliers                    asu,
             iby_payee_assigned_bankacct_v   abau,
             iby_ext_bank_accounts           ieba,
             iby_ext_bank_accounts_dfv       ieba_dfv
        WHERE asu.vendor_id            = 101296
        AND   abau.party_id            = asu.party_id
        AND   abau.ext_bank_account_id = ieba.ext_bank_account_id
        AND   ieba.ROWID               = ieba_dfv.ROWID
        AND   nvl(ieba_dfv.xx_ap_datanet_op_granos,'N') = 'Y'
        AND   org_id = 83
        AND   nvl(abau.end_date,sysdate+1)             > sysdate;
        
select *
from ap_supplier_sites
where party_site_id in (
2620460,
2620463
)        

69042
69280


select *
from iby_payee_assigned_bankacct_v
where party_id  =2581439
and org_id = 83


select *
from iby_ext_bank_accounts


/* Formatted on 14/4/2026 17:41:03 (QP5 v5.318) */
  SELECT *
    FROM (SELECT req.account_request_id,
                 req.mapping_id,
                 req.temp_ext_bank_acct_id,
                 req.ext_bank_account_id,
                 req.last_updated_by,
                 req.last_update_date,
                 temp.status,
                 temp.bank_name,
                 temp.bank_number,
                 temp.branch_name,
                 temp.branch_number,
                 temp.country_code,
                 temp.bank_account_name,
                 IBY_EXT_BANKACCT_PUB.Mask_Bank_Number (temp.bank_account_num)
                     AS bank_account_number,
                 temp.iban,
                 temp.check_digits,
                 fl.meaning
                     AS display_status,
                 fc.name
                     AS currency_name,
                 fvl.territory_short_name
                     AS country_name,
                 temp.creation_date
            FROM POS_ACNT_GEN_REQ       req,
                 IBY_TEMP_EXT_BANK_ACCTS temp,
                 POS_SUPPLIER_MAPPINGS  pmap,
                 fnd_lookups            fl,
                 fnd_currencies_vl      fc,
                 fnd_territories_vl     fvl
           WHERE     req.mapping_id = pmap.mapping_id
                 AND pmap.party_id = :1
                 AND temp.status IN ('CORRECTED',
                                     'NEW',
                                     'IN_VERIFICATION',
                                     'VERIFICATION_FAILED',
                                     'CHANGE_PENDING')
                 AND fl.lookup_type = 'POS_SUP_BANK_ACNT_REQ_STATUS'
                 AND fl.lookup_code = temp.status
                 AND req.temp_ext_bank_acct_id = temp.temp_ext_bank_acct_id
                 AND fc.currency_code(+) = temp.currency_code
                 AND temp.country_code = fvl.territory_code) QRSLT
ORDER BY CREATION_DATE ASC


SELECT 
    aps.vendor_name,
    apss.vendor_site_code,
    ieba.bank_account_name,
    ieba.bank_account_num,
    ieb.bank_name,
    iebb.bank_branch_name,
    ieba.currency_code,
    ieba.iban
FROM 
    ap.ap_suppliers aps,
    ap.ap_supplier_sites_all apss,
    apps.iby_ext_bank_accounts ieba,
    apps.iby_account_owners iao,
    apps.iby_ext_banks_v ieb,
    apps.iby_ext_bank_branches_v iebb,
    apps.iby_external_payees_all iepa,
    apps.iby_pmt_instr_uses_all ipiua
WHERE 
    aps.vendor_id = apss.vendor_id
    AND aps.party_id = iao.account_owner_party_id
    AND iao.ext_bank_account_id = ieba.ext_bank_account_id
    AND ieb.bank_party_id = iebb.bank_party_id
    AND ieba.branch_id = iebb.branch_party_id
    AND apss.vendor_site_id = iepa.supplier_site_id(+)
    AND iepa.ext_payee_id = ipiua.ext_pmt_party_id(+)
    AND ipiua.instrument_id(+) = ieba.ext_bank_account_id
    AND apss.org_id = 83
    AND aps.vendor_id  =101296