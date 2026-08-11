BEGIN
    dbms_session.set_nls ('NLS_TERRITORY', '"ARGENTINA"');
    dbms_session.set_nls ('NLS_LANGUAGE', '"LATIN AMERICAN SPANISH"');
    mo_global.set_policy_context ('S', 83);
--    fnd_global.apps_initialize(6545,56339,7004);  -- AR   
END;


bolinf.xx_ap_rg_op_granos_sisa_pk.Principal


SELECT abau.*--distinct Nvl(ieba_dfv.xx_ap_datanet_cbu,'x'), ieba.ROWID
--        INTO v_xx_ap_datanet_cbu,
--             v_rowid
        FROM ap_suppliers                    asu,
             iby_payee_assigned_bankacct_v   abau,
             iby_ext_bank_accounts           ieba,
             iby_ext_bank_accounts_dfv       ieba_dfv
        WHERE asu.vendor_id            = :vendor_id
        AND   abau.party_id            = asu.party_id
        AND   abau.ext_bank_account_id = ieba.ext_bank_account_id
        AND   ieba.ROWID               = ieba_dfv.ROWID        
        AND   nvl(ieba_dfv.xx_ap_datanet_op_granos,'N') = 'Y'
        AND   abau.bank_name = 'TRANSFERENCIA CBU'
        AND   nvl(abau.end_date,sysdate+1)             > sysdate
--        AND   abau.org_id is null
        /* SE AGREGA ORG_ID */
        --AND   abau.org_id = fnd_global.org_id;
        
        
select *
from ap_supplier_sites
where vendor_site_id = 35049        



select *
from iby_payee_assigned_bankacct_v
where party_id = 2609354

where org_id = 83


select *
from ap_suppliers
where vendor_id = 99927


select *
from iby_payee_assigned_bankacct_v

SELECT asu.vendor_id,
       asu.vendor_name,
       asu.segment1                    cuit,
       COUNT(*)                        cant_cuentas
  FROM ap_suppliers                    asu,
       iby_payee_assigned_bankacct_v   abau,
       iby_ext_bank_accounts           ieba,
       iby_ext_bank_accounts_dfv       ieba_dfv
 WHERE abau.party_id            = asu.party_id
   AND abau.ext_bank_account_id = ieba.ext_bank_account_id
   AND ieba.ROWID               = ieba_dfv.ROWID
   AND nvl(ieba_dfv.xx_ap_datanet_op_granos,'N') = 'Y'
   AND   abau.bank_name = 'TRANSFERENCIA CBU'
   AND nvl(abau.end_date,sysdate+1)             > sysdate
   /* con abau.org_id is null es a nivel cabecera */
   --AND abau.org_id is null
 GROUP BY asu.vendor_id,
          asu.vendor_name,
          asu.segment1
HAVING COUNT(*) > 1
 ORDER BY asu.vendor_name;
 
 xx_ap_rg_op_granos_sisa_pk