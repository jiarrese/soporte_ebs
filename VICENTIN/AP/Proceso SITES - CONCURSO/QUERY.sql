BEGIN
    dbms_session.set_nls ('NLS_TERRITORY', '"ARGENTINA"');
    dbms_session.set_nls ('NLS_LANGUAGE', '"LATIN AMERICAN SPANISH"');
    mo_global.set_policy_context ('S', 83);
    fnd_global.apps_initialize(1095,56339,7004);  -- AR   
END;




select *
from AP_SUPPLIER_SITES_ALL
where org_id = 83
and PRIMARY_PAY_SITE_FLAG is not null


select *
from fnd_user
where user_name = 'ORACLE'

--1095

SELECT *
FROM FND_RESPONSIBILITY
WHERE RESPONSIBILITY_KEY LIKE 'XX_VIC_AP_SUPERUSER_VICENTIN'

--50264

SELECT fpov.profile_option_value
  FROM fnd_profile_option_values fpov
  JOIN fnd_profile_options fpo ON fpo.application_id = fpov.application_id AND fpo.profile_option_id = fpov.profile_option_id
 WHERE fpo.profile_option_name IN ('MO_OPERATING_UNIT','MO_SECURITY_PROFILE_ID')
--   AND fpov.level_id = 10003  -- Responsibility
   AND fpov.level_value = &&p_resp_id;
   
   
   
SELECT *
FROM bolinf.xx_concurso_vic_sites

-- valores que ya usan otros sites de Vicentin (org 83)
SELECT DISTINCT pay_group_lookup_code
  FROM ap_supplier_sites_all
 WHERE org_id = 83
   AND pay_group_lookup_code IS NOT NULL
 ORDER BY 1;

-- default del sistema, por si no hay nada raro y todos usan el mismo
SELECT vendor_pay_group_lookup_code
  FROM ap_system_parameters_all
 WHERE org_id = 83;
 
 
 UPDATE bolinf.xx_concurso_vic_sites
   SET pay_group_lookup_code = 'CH_BIENES_SERVICIOS',
       new_site_code = 'CONCURSO_TEST',  -- provisorio, hasta que te pasen el codigo definitivo
       estado = 'PENDIENTE'
 WHERE segment1 IN ('00550714770','00003891991');

COMMIT;


SELECT fr.responsibility_id, frt.responsibility_name
  FROM fnd_user_resp_groups_direct furg
  JOIN fnd_responsibility fr  ON fr.responsibility_id = furg.responsibility_id
                              AND fr.application_id    = furg.responsibility_application_id
  JOIN fnd_responsibility_tl frt ON frt.responsibility_id = fr.responsibility_id
                                 AND frt.language = USERENV('LANG')
 WHERE furg.user_id = &&p_user_id
   AND furg.end_date IS NULL
 ORDER BY frt.responsibility_name;
 
 
 SELECT fpo.profile_option_name,
       fpov.profile_option_value
  FROM fnd_profile_option_values fpov, fnd_profile_options fpo
 WHERE fpo.profile_option_name IN ('MO_OPERATING_UNIT','MO_SECURITY_PROFILE_ID')
   AND fpov.application_id = fpo.application_id
   AND fpov.profile_option_id = fpo.profile_option_id
   AND fpov.level_id = 10003          -- Responsibility
   AND fpov.level_value = &&p_resp_id_candidata;
   
   
XX_APINV_IFACE_PKG



select X.*, X.ROWID
from XX_APINV_IFACE_TBL X

XX_APINV_IFACE_PKG.XX_APINV_IFACE_IMPORT_PRC


SELECT API.ORG_ID,
                     API.INVOICE_TYPE,
                     API.VENDOR_ID,
                     API.VENDOR_SITE_ID,
                     API.INVOICE_DATE,
                     API.INVOICE_NUMBER,
                     API.INVOICE_AMOUNT,
                     API.TERM_ID,
                     API.TERMS_DATE,
                     API.GL_DATE,
                     API.INVOICE_CURRENCY,
                     API.PAYMENT_METHOD,
                     API.GLOBAL_ATTRIBUTE11,
                     API.GLOBAL_ATTRIBUTE19,
                     API.GLOBAL_ATTRIBUTE20,
                     API.GLOBAL_ATTRIBUTE13,
                     API.GLOBAL_ATTRIBUTE12,
                     API.DESCRIPTION,
                     API.EXCHANGE_RATE,
                     API.EXCHANGE_RATE_TYPE,
                     API.EXCHANGE_DATE,
                     API.TAX_INVOICE_RECORDING_DATE,
                     API.GLOBAL_ATTRIBUTE2, -- NRO INTERNO
                     API.SEGMENT1 AS PAY_GROUP_LOOKUP_CODE -- GRUPO DE PAGO
                FROM XX_APINV_IFACE_TBL API
               WHERE API.STATUS = 'NEW' AND API.CREATED_BY = FND_GLOBAL.USER_ID
            GROUP BY API.ORG_ID,
                     API.INVOICE_TYPE,
                     API.VENDOR_ID,
                     API.VENDOR_SITE_ID,
                     API.INVOICE_DATE,
                     API.INVOICE_NUMBER,
                     API.INVOICE_AMOUNT,
                     API.TERM_ID,
                     API.TERMS_DATE,
                     API.GL_DATE,
                     API.INVOICE_CURRENCY,
                     API.PAYMENT_METHOD,
                     API.GLOBAL_ATTRIBUTE11,
                     API.GLOBAL_ATTRIBUTE19,
                     API.GLOBAL_ATTRIBUTE20,
                     API.GLOBAL_ATTRIBUTE13,
                     API.GLOBAL_ATTRIBUTE12,
                     API.DESCRIPTION,
                     API.EXCHANGE_RATE,
                     API.EXCHANGE_RATE_TYPE,
                     API.EXCHANGE_DATE,
                     API.TAX_INVOICE_RECORDING_DATE,
                     API.GLOBAL_ATTRIBUTE2,
                     API.SEGMENT1;
                     
SELECT SHIP_TO_LOCATION_ID                --GLOBAL_ATTRIBUTE18
--                  INTO L_SHIP_TO_LOCATION_ID
                  FROM AP_SUPPLIER_SITES_ALL
                 WHERE VENDOR_SITE_ID = :VENDOR_SITE_ID;                     
                 
select x.*, x.rowid
from AP_INVOICES_INTERFACE x
order by creation_date desc                 

AP_IMPORT_INVOICES_PKG.IMPORT_INVOICES

select x.*, x.rowid
from AP_INVOICE_LINES_INTERFACE x
order by creation_date desc                 



select X.*, X.ROWID
from XX_APINV_IFACE_TBL X

SELECT invoice_id, group_id, status, invoice_num, vendor_id, vendor_site_id,
       org_id, invoice_type_lookup_code, pay_group_lookup_code
  FROM ap_invoices_interface_all
 WHERE creation_date > SYSDATE - 1/24  -- última hora
 ORDER BY creation_date DESC;

SELECT invoice_id, line_number, amount, line_type_lookup_code, dist_code_concatenated
  FROM ap_invoice_lines_interface
 WHERE creation_date > SYSDATE - 1/24
 ORDER BY invoice_id, line_number;
 
 SELECT fcr.request_id,
       fcr.responsibility_id,
       fcr.responsibility_application_id,
       frt.responsibility_name,
       fu.user_name
  FROM fnd_concurrent_requests fcr
  JOIN fnd_responsibility_tl frt ON frt.responsibility_id = fcr.responsibility_id
                                  AND frt.language = USERENV('LANG')
  JOIN fnd_user fu ON fu.user_id = fcr.requestor_id
 WHERE fcr.request_id = 132558655;
 
 SELECT request_id, argument_text, description
  FROM fnd_concurrent_requests
 WHERE request_id = 132558655;
 
 SELECT *--lookup_code, meaning, enabled_flag
  FROM ap_lookup_codes
 WHERE lookup_type = 'SOURCE'
   AND lookup_code = 'MANUAL INVOICE ENTRY';
   
   SELECT request_id, phase_code, status_code, actual_start_date, actual_completion_date
  FROM fnd_concurrent_requests
 WHERE concurrent_program_id = (
         SELECT concurrent_program_id
           FROM fnd_concurrent_programs
          WHERE concurrent_program_name = 'APXIIMPT'
       )
 ORDER BY request_id DESC
 FETCH FIRST 20 ROWS ONLY;
 
-- update (
 select x.*, x.rowid
 from bolinf.xx_concurso_vic_sites x
 where segment1 = '30648289908'
-- )  set estado = 'PENDIENTE', SITE_PRIMARIO_USADO = NULL, VENDOR_SITE_ID_CREADO = NULL, MENSAJE = NULL, PMT_ESTADO = NULL;


XX_APINV_IFACE_PKG


SELECT lookup_code, meaning, enabled_flag, end_date_active
  FROM fnd_lookup_values
 WHERE lookup_type = 'HZ_CREATED_BY_MODULES' AND language = USERENV('LANG')
   AND enabled_flag = 'Y'
   AND (lookup_code LIKE '%AP%' OR lookup_code LIKE '%POS%' OR lookup_code LIKE '%TCA%' OR lookup_code LIKE '%SUPPL%')
 ORDER BY lookup_code;
 
 
 -- 1) ¿Qué site llevó la factura a la interfaz de Oracle?
SELECT i.invoice_id, i.vendor_id, i.vendor_site_id, i.vendor_site_code, i.org_id, i.status, i.source
  FROM ap_invoices_interface i
 WHERE i.invoice_num = '9998-70005627';

-- 2) ¿Qué site cargó el paquete en la tabla XX?
SELECT invoice_number, supplier_site, vendor_site_id, status, error_message, creation_date
  FROM xx_apinv_iface_tbl
 WHERE invoice_number = '9998-70005627' ORDER BY creation_date DESC;

-- 3) Motivo exacto del rechazo
SELECT r.reject_lookup_code, r.parent_table, r.parent_id, r.creation_date
  FROM ap_interface_rejections r
 WHERE r.parent_id IN (SELECT invoice_id FROM ap_invoices_interface WHERE invoice_num = '9998-70005627');
 
 
 SELECT vendor_site_id, vendor_site_code, ship_to_location_id, bill_to_location_id
  FROM ap_supplier_sites_all
 WHERE vendor_site_id IN (1819942, 1863825, 1863826);

SELECT l.invoice_id, l.line_number, l.ship_to_location_code
  FROM ap_invoice_lines_interface l WHERE l.invoice_id = 3459375;
  
  
-- 1) ¿Existe 'VIC.ADM.' y qué location_id tiene?
SELECT location_id, location_code, inactive_date, ship_to_site_flag, bill_to_site_flag
  FROM hr_locations_all
 WHERE UPPER(location_code) LIKE 'VIC.ADM%'
    OR location_id IN (166,142);

-- 2) ¿Qué rechazos tiene la línea? (la tabla padre dice si es cabecera o línea)
SELECT r.parent_table, r.parent_id, r.reject_lookup_code, r.last_update_date
  FROM ap_interface_rejections r
 WHERE (r.parent_table = 'AP_INVOICES_INTERFACE' AND r.parent_id = 3459375)
    OR (r.parent_table = 'AP_INVOICE_LINES_INTERFACE'
        AND r.parent_id IN (SELECT invoice_line_id FROM ap_invoice_lines_interface WHERE invoice_id = 3459375));

-- 3) ¿Qué ship_to usan las facturas ya importadas del site origen?
SELECT DISTINCT l.ship_to_location_id, h.location_code
  FROM ap_invoices_all i
  JOIN ap_invoice_lines_all l ON l.invoice_id = i.invoice_id
  LEFT JOIN hr_locations_all h ON h.location_id = l.ship_to_location_id
 WHERE i.vendor_site_id = 1819942 AND ROWNUM <= 20;  