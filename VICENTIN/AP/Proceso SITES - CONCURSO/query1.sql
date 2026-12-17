BEGIN
    dbms_session.set_nls ('NLS_TERRITORY', '"ARGENTINA"');
    dbms_session.set_nls ('NLS_LANGUAGE', '"LATIN AMERICAN SPANISH"');
    mo_global.set_policy_context ('S', 83);
    fnd_global.apps_initialize(1095,56339,7004);  -- AR   
END;


SELECT lookup_type, lookup_code, meaning, enabled_flag, start_date_active, end_date_active
  FROM fnd_lookup_values
 WHERE lookup_type = 'PAY GROUP' AND language = USERENV('LANG')
 ORDER BY lookup_code;
 
 
 SELECT vendor_site_id, vendor_site_code, pay_site_flag, primary_pay_site_flag, inactive_date
  FROM ap_supplier_sites_all
 WHERE vendor_id = (SELECT vendor_id FROM ap_suppliers WHERE segment1 = '20128712543')
   AND org_id = 83;
   
   
   SELECT vendor_site_id, vendor_site_code, terms_id, invoice_currency_code, payment_currency_code,
       address_line1, city, state, zip, accts_pay_code_combination_id, pay_group_lookup_code,
       hold_all_payments_flag, creation_date
  FROM ap_supplier_sites_all
 WHERE vendor_site_id IN (1823254, 1819942);
 
 
 SELECT s.vendor_site_id, s.vendor_site_code, s.org_id, s.pay_site_flag, s.inactive_date,
       s.party_site_id, s.location_id, ps.status, ps.party_site_name
  FROM ap_supplier_sites_all s, hz_party_sites ps
 WHERE ps.party_site_id(+) = s.party_site_id
   AND s.vendor_site_id IN (1863824, 1819942, 1823254);
   
   
   SELECT line, text FROM all_source
 WHERE owner='APPS' AND name='AP_VENDOR_PUB_PKG' AND type='PACKAGE'
   AND UPPER(text) LIKE '%LOCATION_ID%' OR (owner='APPS' AND name='AP_VENDOR_PUB_PKG' AND type='PACKAGE' AND UPPER(text) LIKE '%PARTY_SITE_ID%')
 ORDER BY line;
 
 SELECT COUNT(*) sin_primario
  FROM (SELECT DISTINCT segment1 FROM bolinf.xx_concurso_vic_sites) x
 WHERE NOT EXISTS (
   SELECT 1 FROM ap_suppliers v, ap_supplier_sites_all s
    WHERE v.segment1 = x.segment1
      AND s.vendor_id = v.vendor_id
      AND s.org_id = 83
      AND s.primary_pay_site_flag = 'Y');
      
SELECT n_sites_pago, COUNT(*) proveedores
  FROM (SELECT x.segment1,
               (SELECT COUNT(*) FROM ap_suppliers v, ap_supplier_sites_all s
                 WHERE v.segment1 = x.segment1 AND s.vendor_id = v.vendor_id
                   AND s.org_id = 83 AND s.pay_site_flag = 'Y'
                   AND (s.inactive_date IS NULL OR s.inactive_date > SYSDATE)) n_sites_pago
          FROM (SELECT DISTINCT segment1 FROM bolinf.xx_concurso_vic_sites) x
         WHERE NOT EXISTS (SELECT 1 FROM ap_suppliers v, ap_supplier_sites_all s
                            WHERE v.segment1 = x.segment1 AND s.vendor_id = v.vendor_id
                              AND s.org_id = 83 AND s.primary_pay_site_flag = 'Y'))
 GROUP BY n_sites_pago ORDER BY 1;      
 
 
 SELECT v.segment1, v.vendor_name, s.vendor_site_code, s.pay_site_flag, s.inactive_date
  FROM ap_suppliers v, ap_supplier_sites_all s
 WHERE s.vendor_id(+) = v.vendor_id AND s.org_id(+) = 83
   AND v.segment1 IN (SELECT segment1 FROM bolinf.xx_concurso_vic_sites)
   AND NOT EXISTS (SELECT 1 FROM ap_supplier_sites_all p WHERE p.vendor_id = v.vendor_id
                    AND p.org_id = 83 AND p.pay_site_flag = 'Y'
                    AND (p.inactive_date IS NULL OR p.inactive_date > SYSDATE))
   AND NOT EXISTS (SELECT 1 FROM ap_supplier_sites_all p WHERE p.vendor_id = v.vendor_id
                    AND p.org_id = 83 AND p.primary_pay_site_flag = 'Y')
 ORDER BY v.segment1;
 
 
 /* PROVEEDORES SIN SITE PRIMARIO */
 
 SELECT v.segment1 cuit,
       v.vendor_name,
       (SELECT COUNT(*) FROM ap_supplier_sites_all s
         WHERE s.vendor_id = v.vendor_id AND s.org_id = 83
           AND s.pay_site_flag = 'Y'
           AND (s.inactive_date IS NULL OR s.inactive_date > SYSDATE)) sites_pago_activos,
       (SELECT MIN(s.vendor_site_code) KEEP (DENSE_RANK FIRST ORDER BY s.vendor_site_id)
          FROM ap_supplier_sites_all s
         WHERE s.vendor_id = v.vendor_id AND s.org_id = 83
           AND s.pay_site_flag = 'Y'
           AND (s.inactive_date IS NULL OR s.inactive_date > SYSDATE)) site_fallback_hoy,
       (SELECT COUNT(*) FROM bolinf.xx_concurso_vic_sites x
         WHERE x.segment1 = v.segment1) legajos
  FROM ap_suppliers v
 WHERE v.segment1 IN (SELECT segment1 FROM bolinf.xx_concurso_vic_sites)
   AND NOT EXISTS (SELECT 1 FROM ap_supplier_sites_all p
                    WHERE p.vendor_id = v.vendor_id AND p.org_id = 83
                      AND p.primary_pay_site_flag = 'Y')
 ORDER BY sites_pago_activos, v.segment1; 
 
 
 SELECT s.vendor_site_id, s.vendor_site_code, s.org_id, s.pay_site_flag,
       s.primary_pay_site_flag, s.purchasing_site_flag, s.inactive_date,
       s.party_site_id, s.pay_group_lookup_code
  FROM ap_suppliers v, ap_supplier_sites_all s
 WHERE v.segment1 = '20163287022'
   AND s.vendor_id = v.vendor_id
-- ORDER BY s.org_id, s.vendor_site_id;

SELECT descriptive_flexfield_name, descriptive_flex_context_code,
       application_column_name, form_left_prompt
  FROM fnd_descr_flex_col_usage_vl
 WHERE application_id = 200
   AND UPPER(descriptive_flexfield_name) LIKE '%SITE%'
   AND UPPER(form_left_prompt) LIKE 'DOMICILIO LEGAL%';
   
   
   SELECT global_attribute17 valor, COUNT(*)
  FROM ap_supplier_sites_all
 WHERE org_id = 83
 GROUP BY global_attribute17;
 
 
 SELECT COUNT(*) sin_domicilio_legal
  FROM (SELECT DISTINCT segment1 FROM bolinf.xx_concurso_vic_sites) x
 WHERE NOT EXISTS (
   SELECT 1 FROM ap_suppliers v, ap_supplier_sites_all s
    WHERE v.segment1 = x.segment1 AND s.vendor_id = v.vendor_id
      AND s.org_id = 83 AND s.global_attribute17 = 'Y');
      
      
SELECT v.segment1 cuit, v.vendor_name,
       (SELECT COUNT(*) FROM ap_supplier_sites_all s
         WHERE s.vendor_id = v.vendor_id AND s.org_id = 83
           AND s.pay_site_flag = 'Y'
           AND (s.inactive_date IS NULL OR s.inactive_date > SYSDATE)) sites_pago_activos,
       (SELECT MIN(s.vendor_site_code) KEEP (DENSE_RANK FIRST
                ORDER BY CASE WHEN s.primary_pay_site_flag = 'Y' THEN 0 ELSE 1 END, s.vendor_site_id)
          FROM ap_supplier_sites_all s
         WHERE s.vendor_id = v.vendor_id AND s.org_id = 83
           AND s.pay_site_flag = 'Y'
           AND (s.inactive_date IS NULL OR s.inactive_date > SYSDATE)) site_fallback
  FROM ap_suppliers v
 WHERE v.segment1 IN (SELECT segment1 FROM bolinf.xx_concurso_vic_sites)
   AND NOT EXISTS (SELECT 1 FROM ap_supplier_sites_all s
                    WHERE s.vendor_id = v.vendor_id AND s.org_id = 83
                      AND s.global_attribute17 = 'Y')
 ORDER BY sites_pago_activos, v.segment1;      
 
 

--XX_AP_CTACTE_PK.Grabar_Tabla_Temp


SELECT * 
FROM bolinf.xx_concurso_vic_sites
where estado != 'OMITIDO'
