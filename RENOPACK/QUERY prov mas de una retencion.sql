BEGIN
    dbms_session.set_nls ('NLS_TERRITORY', '"ARGENTINA"');
    dbms_session.set_nls ('NLS_LANGUAGE', '"LATIN AMERICAN SPANISH"');
    mo_global.set_policy_context ('S', 1839);
    fnd_global.apps_initialize(1095,56339,7004);  -- AR   
END;


select *
from hr_operating_units

-- 0. Factura, proveedor, sitio y si ya está pagada
SELECT ai.invoice_id, ai.invoice_num, ai.invoice_date, ai.payment_status_flag,
       ai.vendor_id, ai.vendor_site_id,
       asu.allow_awt_flag sup_awt, ass.allow_awt_flag site_awt
FROM ap_invoices_all ai
JOIN ap_suppliers asu ON asu.vendor_id = ai.vendor_id
JOIN ap_supplier_sites_all ass ON ass.vendor_site_id = ai.vendor_site_id
WHERE ai.invoice_id = &invoice_id;

-- 1. Aplicabilidad SUSS del proveedor (tipos y códigos)
SELECT st.awt_type_code, st.wh_subject_flag,
       sc.tax_id, tc.name tax_name, sc.primary_tax_flag,
       sc.effective_start_date, sc.effective_end_date,
       sc.exemption_percent
FROM jl_zz_ap_supp_awt_types st
JOIN jl_zz_ap_sup_awt_cd sc ON sc.supp_awt_type_id = st.supp_awt_type_id
JOIN ap_tax_codes_all tc ON tc.tax_id = sc.tax_id
WHERE st.vendor_id = (SELECT vendor_id FROM ap_invoices_all WHERE invoice_id = &invoice_id)
  AND st.awt_type_code LIKE '%SUSS%';

-- 2. Códigos de retención asignados a las distribuciones
SELECT d.invoice_distribution_id, d.distribution_line_number, d.amount,
       wh.supp_awt_code_id, tc.name
FROM ap_invoice_distributions_all d
LEFT JOIN jl_zz_ap_inv_dis_wh_all wh ON wh.invoice_distribution_id = d.invoice_distribution_id
LEFT JOIN jl_zz_ap_sup_awt_cd sc ON sc.supp_awt_code_id = wh.supp_awt_code_id
LEFT JOIN ap_tax_codes_all tc ON tc.tax_id = sc.tax_id
WHERE d.invoice_id = &invoice_id;

-- 3. Definición del tipo SUSS (mínimos y base)
SELECT * FROM jl_zz_ap_awt_types WHERE awt_type_code LIKE '%SUSS%';

-- 4. Tasa vigente del código a la fecha del pago
SELECT r.tax_name, r.tax_rate, r.start_date, r.end_date
FROM ap_awt_tax_rates_all r
WHERE r.tax_name IN (SELECT name FROM ap_tax_codes_all WHERE name LIKE '%SUSS%');


SELECT ai.vendor_id, asu.segment1, asu.vendor_name,
       asu.allow_awt_flag sup, ass.allow_awt_flag site,
       ass.last_updated_by, ass.last_update_date,
       COUNT(*) dist_awt
FROM ap_invoice_distributions_all d
JOIN ap_invoices_all ai ON ai.invoice_id = d.invoice_id
JOIN ap_suppliers asu ON asu.vendor_id = ai.vendor_id
JOIN ap_supplier_sites_all ass ON ass.vendor_site_id = ai.vendor_site_id
WHERE d.org_id = 83
  AND d.line_type_lookup_code = 'AWT'
  AND d.accounting_date >= SYSDATE - 60
GROUP BY ai.vendor_id, asu.segment1, asu.vendor_name, asu.allow_awt_flag,
         ass.allow_awt_flag, ass.last_updated_by, ass.last_update_date
FETCH FIRST 20 ROWS ONLY;


-- 1. Qué son los 3 códigos de la factura
SELECT sc.*, st.awt_type_code, st.wh_subject_flag
FROM jl_zz_ap_sup_awt_cd sc
JOIN jl_zz_ap_supp_awt_types st ON st.supp_awt_type_id = sc.supp_awt_type_id
WHERE sc.supp_awt_code_id IN (14014920, 14014921, 14015007);

-- 2. Proveedores a los que sí se les retuvo SUSS (para comparar)
SELECT r.tax_name, ai.vendor_id, asu.vendor_name, COUNT(*) n, MAX(d.accounting_date) ult
FROM ap_invoice_distributions_all d
JOIN ap_awt_tax_rates_all r ON r.tax_rate_id = d.awt_tax_rate_id
JOIN ap_invoices_all ai ON ai.invoice_id = d.invoice_id
JOIN ap_suppliers asu ON asu.vendor_id = ai.vendor_id
WHERE d.org_id = 83 AND d.line_type_lookup_code = 'AWT'
  AND UPPER(r.tax_name) LIKE '%SUSS%'
GROUP BY r.tax_name, ai.vendor_id, asu.vendor_name
ORDER BY ult DESC
FETCH FIRST 10 ROWS ONLY;



SELECT creation_date, created_by FROM ap_invoices_all WHERE invoice_id = 4789376;


-- 1. Código R SUSS: tipo, inactivación, atributos de localización
SELECT tax_id, name, tax_type, inactive_date, awt_vendor_id, awt_vendor_site_id,
       global_attribute_category, global_attribute1, global_attribute2, global_attribute3,
       global_attribute4, global_attribute5, global_attribute6, global_attribute7
FROM ap_tax_codes_all
WHERE org_id = 83 AND name LIKE 'R SUSS%';

-- 2. Tasas vigentes
SELECT tax_name, tax_rate, start_date, end_date, rate_type
FROM ap_awt_tax_rates_all
WHERE org_id = 83 AND tax_name LIKE 'R SUSS%'
ORDER BY tax_name, start_date;

-- 3. Ubicar la tabla de aplicabilidad de la compañía
SELECT table_name FROM all_tables
WHERE table_name LIKE 'JL_ZZ_AP%AWT%' OR table_name LIKE 'JL_ZZ_AP%COMP%';


-- 1. ¿La compañía es agente de SUSS? (atención a los _BAK: alguien tocó esta tabla)
SELECT 'ACTUAL' src, c.* FROM jl_zz_ap_comp_awt_types c WHERE awt_type_code = 'RET_SUSS'
UNION ALL
SELECT 'BAK_1', b.* FROM jl_zz_ap_comp_awt_types_bak_1 b WHERE awt_type_code = 'RET_SUSS'
UNION ALL
SELECT 'BAK_2', b.* FROM jl_zz_ap_comp_awt_types_bak_2 b WHERE awt_type_code = 'RET_SUSS';

-- 2. Fila SUSS del proveedor: vigencia y exención
SELECT sc.*, st.wh_subject_flag
FROM jl_zz_ap_sup_awt_cd sc
JOIN jl_zz_ap_supp_awt_types st ON st.supp_awt_type_id = sc.supp_awt_type_id
WHERE st.vendor_id = 3433750 AND st.awt_type_code = 'RET_SUSS';


SELECT ai.legal_entity_id, xep.name le_name,
       hou.location_id ou_location, ai.org_id
FROM ap_invoices_all ai
LEFT JOIN xle_entity_profiles xep ON xep.legal_entity_id = ai.legal_entity_id
LEFT JOIN hr_all_organization_units hou ON hou.organization_id = ai.org_id
WHERE ai.invoice_id = 4789376;


SELECT ai.legal_entity_id, COUNT(*)
FROM ap_invoice_distributions_all d
JOIN ap_invoices_all ai ON ai.invoice_id = d.invoice_id
WHERE d.org_id = 83 AND d.line_type_lookup_code = 'AWT'
  AND d.awt_tax_rate_id IN (SELECT tax_rate_id FROM ap_awt_tax_rates_all WHERE tax_name = 'R SUSS')
  AND d.accounting_date >= ADD_MONTHS(SYSDATE, -3)
GROUP BY ai.legal_entity_id;


-- 1. Definición del tipo (mínimos, base, flags)
SELECT * FROM jl_zz_ap_awt_types WHERE awt_type_code = 'RET_SUSS';

-- 2. Una factura reciente que retuvo SUSS: qué códigos tienen sus distribuciones
SELECT d.invoice_id, d.invoice_distribution_id, d.amount,
       st.awt_type_code, wh.supp_awt_code_id
FROM ap_invoice_distributions_all d
JOIN jl_zz_ap_inv_dis_wh_all wh ON wh.invoice_distribution_id = d.invoice_distribution_id
JOIN jl_zz_ap_sup_awt_cd sc ON sc.supp_awt_code_id = wh.supp_awt_code_id
JOIN jl_zz_ap_supp_awt_types st ON st.supp_awt_type_id = sc.supp_awt_type_id
WHERE d.invoice_id = (SELECT MAX(d2.invoice_id)
                      FROM ap_invoice_distributions_all d2
                      WHERE d2.org_id = 83 AND d2.line_type_lookup_code = 'AWT'
                        AND d2.awt_tax_rate_id IN (SELECT tax_rate_id FROM ap_awt_tax_rates_all WHERE tax_name = 'R SUSS'));
                        
SELECT d.invoice_id
FROM ap_invoice_distributions_all d
WHERE d.org_id = 83 AND d.line_type_lookup_code = 'AWT'
  AND d.accounting_date >= SYSDATE - 7
  AND d.awt_tax_rate_id IN (SELECT tax_rate_id FROM ap_awt_tax_rates_all
                            WHERE org_id = 83 AND tax_name = 'R SUSS')
  AND ROWNUM = 1;                        
  
  
  SELECT invoice_id, global_attribute_category,
       global_attribute1, global_attribute2, global_attribute3, global_attribute4,
       global_attribute5, global_attribute11, global_attribute12, global_attribute13,
       global_attribute14, global_attribute15, global_attribute16, global_attribute17,
       global_attribute18, global_attribute19, global_attribute20
FROM ap_invoices_all WHERE invoice_id IN (4789376, &ref);

SELECT invoice_id, line_number, ship_to_location_id, global_attribute_category,
       global_attribute1, global_attribute2, global_attribute3
FROM ap_invoice_lines_all WHERE invoice_id IN (4789376, &ref);


SELECT location_id, location_code, description, inactive_date,
       inventory_organization_id, global_attribute_category,
       global_attribute1, global_attribute2, global_attribute3, global_attribute4,
       global_attribute5, global_attribute6, global_attribute7, global_attribute8
FROM hr_locations_all
WHERE location_id IN (242, 320497, 142);


SELECT ood.organization_id, ood.organization_code, ood.organization_name,
       ood.legal_entity, xep.name le_name, ood.operating_unit
FROM org_organization_definitions ood
LEFT JOIN xle_entity_profiles xep ON xep.legal_entity_id = ood.legal_entity
WHERE ood.organization_id IN (104, 2260);


-- 1. Qué es cada atributo global del encabezado
SELECT u.application_column_name, u.end_user_column_name, u.flex_value_set_id
FROM fnd_descr_flex_column_usages u
WHERE u.descriptive_flexfield_name = 'JG_AP_INVOICES'
  AND u.descriptive_flex_context_code = 'JL.AR.APXINWKB.INVOICES'
ORDER BY u.column_seq_num;

-- 2. ¿Hay facturas recientes con ship-to Feedlot o con GA11=670 que SÍ retuvieron SUSS?
SELECT ai.global_attribute18 loc, ai.global_attribute11 ga11, COUNT(DISTINCT ai.invoice_id) n
FROM ap_invoices_all ai
JOIN ap_invoice_distributions_all d ON d.invoice_id = ai.invoice_id
WHERE ai.org_id = 83
  AND ai.creation_date >= SYSDATE - 90
  AND d.line_type_lookup_code = 'AWT'
  AND d.awt_tax_rate_id IN (SELECT tax_rate_id FROM ap_awt_tax_rates_all
                            WHERE org_id = 83 AND tax_name = 'R SUSS')
  AND (ai.global_attribute18 = '320497' OR ai.global_attribute11 = '670')
GROUP BY ai.global_attribute18, ai.global_attribute11;


SELECT ai.vendor_id, asu.vendor_name, st.awt_type_code, st.wh_subject_flag,
       sc.tax_id, sc.primary_tax_flag, sc.effective_start_date, sc.effective_end_date,
       sc.exemption_rate, sc.org_id
FROM ap_invoices_all ai
JOIN ap_suppliers asu ON asu.vendor_id = ai.vendor_id
JOIN jl_zz_ap_supp_awt_types st ON st.vendor_id = ai.vendor_id AND st.awt_type_code = 'RET_SUSS'
JOIN jl_zz_ap_sup_awt_cd sc ON sc.supp_awt_type_id = st.supp_awt_type_id
WHERE ai.invoice_id IN (
        SELECT ai2.invoice_id FROM ap_invoices_all ai2
        JOIN ap_invoice_distributions_all d ON d.invoice_id = ai2.invoice_id
        WHERE ai2.org_id = 83 AND ai2.creation_date >= SYSDATE - 30
          AND ai2.global_attribute18 = '320497' AND ai2.global_attribute11 = '670'
          AND d.line_type_lookup_code = 'AWT'
          AND d.awt_tax_rate_id IN (SELECT tax_rate_id FROM ap_awt_tax_rates_all
                                    WHERE org_id = 83 AND tax_name = 'R SUSS')
          AND ROWNUM <= 3)
UNION ALL
SELECT 3433750, 'NAVARRO', st.awt_type_code, st.wh_subject_flag,
       sc.tax_id, sc.primary_tax_flag, sc.effective_start_date, sc.effective_end_date,
       sc.exemption_rate, sc.org_id
FROM jl_zz_ap_supp_awt_types st
JOIN jl_zz_ap_sup_awt_cd sc ON sc.supp_awt_type_id = st.supp_awt_type_id
WHERE st.vendor_id = 3433750 AND st.awt_type_code = 'RET_SUSS';


SELECT * FROM jl_zz_ap_inv_dis_wh_all WHERE invoice_id = 4789376;

SELECT sequence_name FROM all_sequences
WHERE sequence_name LIKE 'JL_ZZ_AP_INV_DIS_WH%';


-- 1. Facturas impagas recientes con código SUSS en alguna distribución
SELECT ai.invoice_id, ai.invoice_num, ai.vendor_id, ai.creation_date,
       COUNT(*) dist_con_suss
FROM ap_invoices_all ai
JOIN jl_zz_ap_inv_dis_wh_all wh ON wh.invoice_id = ai.invoice_id
JOIN jl_zz_ap_sup_awt_cd sc ON sc.supp_awt_code_id = wh.supp_awt_code_id
JOIN jl_zz_ap_supp_awt_types st ON st.supp_awt_type_id = sc.supp_awt_type_id
WHERE ai.org_id = 83
  AND ai.payment_status_flag = 'N'
  AND ai.creation_date >= SYSDATE - 30
  AND st.awt_type_code = 'RET_SUSS'
GROUP BY ai.invoice_id, ai.invoice_num, ai.vendor_id, ai.creation_date
FETCH FIRST 20 ROWS ONLY;

-- 2. Facturas que SÍ retuvieron SUSS: ¿tenían el código en la distribución?
SELECT ai.invoice_id, ai.invoice_num,
       CASE WHEN EXISTS (SELECT 1
                         FROM jl_zz_ap_inv_dis_wh_all wh
                         JOIN jl_zz_ap_sup_awt_cd sc ON sc.supp_awt_code_id = wh.supp_awt_code_id
                         JOIN jl_zz_ap_supp_awt_types st ON st.supp_awt_type_id = sc.supp_awt_type_id
                         WHERE wh.invoice_id = ai.invoice_id AND st.awt_type_code = 'RET_SUSS')
            THEN 'SI' ELSE 'NO' END suss_en_dist
FROM ap_invoices_all ai
WHERE ai.org_id = 83
  AND ai.creation_date >= SYSDATE - 30
  AND EXISTS (SELECT 1 FROM ap_invoice_distributions_all d
              WHERE d.invoice_id = ai.invoice_id
                AND d.line_type_lookup_code = 'AWT'
                AND d.awt_tax_rate_id IN (SELECT tax_rate_id FROM ap_awt_tax_rates_all
                                          WHERE org_id = 83 AND tax_name = 'R SUSS'))
  AND ROWNUM <= 20;
  
  
  SELECT 'SUP' nivel, vendor_id, NULL vendor_site_id, vendor_type_lookup_code, organization_type_lookup_code,
       global_attribute_category gac, global_attribute1 g1, global_attribute2 g2, global_attribute3 g3,
       global_attribute4 g4, global_attribute5 g5, global_attribute8 g8, global_attribute9 g9,
       global_attribute10 g10, global_attribute11 g11, global_attribute12 g12, global_attribute15 g15
FROM ap_suppliers
WHERE vendor_id IN (3433750, 3427427, 85074)
UNION ALL
SELECT 'SITE', vendor_id, vendor_site_id, NULL, NULL,
       global_attribute_category, global_attribute1, global_attribute2, global_attribute3,
       global_attribute4, global_attribute5, global_attribute8, global_attribute9,
       global_attribute10, global_attribute11, global_attribute12, global_attribute15
FROM ap_supplier_sites_all
WHERE vendor_id IN (3433750, 3427427, 85074) AND org_id = 83
ORDER BY 2, 1;



-- 1. Código custom/triggers que escriben en la tabla de retenciones por distribución
SELECT owner, name, type, MIN(line) linea
FROM all_source
WHERE UPPER(text) LIKE '%JL_ZZ_AP_INV_DIS_WH%'
  AND (name LIKE 'XX%' OR owner IN ('BOLINF'))
GROUP BY owner, name, type;

SELECT owner, trigger_name, table_name, status
FROM all_triggers
WHERE table_name IN ('AP_INVOICE_DISTRIBUTIONS_ALL','AP_INVOICE_LINES_ALL','AP_INVOICES_ALL','JL_ZZ_AP_INV_DIS_WH_ALL')
  AND (trigger_name LIKE 'XX%' OR owner = 'BOLINF');

-- 2. Fila completa de RET_SUSS: NAVARRO contra HACIENDAS
SELECT st.vendor_id, st.*, sc.*
FROM jl_zz_ap_supp_awt_types st
JOIN jl_zz_ap_sup_awt_cd sc ON sc.supp_awt_type_id = st.supp_awt_type_id
WHERE st.vendor_id IN (3433750, 3427427) AND st.awt_type_code = 'RET_SUSS';

SELECT line, text FROM all_source
WHERE owner = 'BOLINF' AND name = 'XX_AP_INV_DIS_WH_BI_TRG'
ORDER BY line;


-- 1. ¿El trigger dejó algún error en las filas de la factura?
SELECT invoice_distribution_id, supp_awt_code_id, attribute1, attribute10
FROM jl_zz_ap_inv_dis_wh_all
WHERE invoice_id = 4789376;

-- 2. Dónde menciona SUSS / hacienda el paquete de reemplazo
SELECT line, text FROM all_source
WHERE owner = 'BOLINF' AND name = 'XX_AP_REEMPLAZO_AWT_PK' AND type = 'PACKAGE BODY'
  AND (UPPER(text) LIKE '%SUSS%' OR UPPER(text) LIKE '%HACIENDA%'
       OR UPPER(text) LIKE '%FUNCTION GET_AWT%' OR UPPER(text) LIKE '%RETURN%')
ORDER BY line;


-- 1. ¿Índice único sobre la tabla?
SELECT i.index_name, i.uniqueness, c.column_name, c.column_position
FROM all_indexes i
JOIN all_ind_columns c ON c.index_owner = i.owner AND c.index_name = i.index_name
WHERE i.table_name = 'JL_ZZ_AP_INV_DIS_WH_ALL'
ORDER BY i.index_name, c.column_position;

-- 2. El bloque del mapeo y el tramo final de get_awt
SELECT line, text FROM all_source
WHERE owner = 'BOLINF' AND name = 'XX_AP_REEMPLAZO_AWT_PK' AND type = 'PACKAGE BODY'
  AND (line BETWEEN 600 AND 760 OR line BETWEEN 1685 AND 1866)
ORDER BY line;


-- 1. Qué tipos tiene configurados la compañía por location
SELECT location_id, awt_type_code, wh_agent_flag, legal_entity_id
FROM jl_zz_ap_comp_awt_types
WHERE location_id IN (320497, 242, 142)
ORDER BY location_id, awt_type_code;

-- 2. Origen de las facturas Feedlot que sí retuvieron SUSS
SELECT ai.source, ai.created_by, COUNT(DISTINCT ai.invoice_id) n
FROM ap_invoices_all ai
JOIN ap_invoice_distributions_all d ON d.invoice_id = ai.invoice_id
WHERE ai.org_id = 83
  AND ai.creation_date >= SYSDATE - 90
  AND ai.global_attribute18 = '320497'
  AND d.line_type_lookup_code = 'AWT'
  AND d.awt_tax_rate_id IN (SELECT tax_rate_id FROM ap_awt_tax_rates_all
                            WHERE org_id = 83 AND tax_name = 'R SUSS')
GROUP BY ai.source, ai.created_by;


SELECT p.profile_option_name, t.user_profile_option_name
FROM fnd_profile_options p
JOIN fnd_profile_options_tl t ON t.profile_option_name = p.profile_option_name
WHERE t.language = 'ESA'
  AND p.profile_option_name IN ('XX_DEBUG_ENABLED',
                                'AFLOG_ENABLED',
                                'AFLOG_MODULE',
                                'AFLOG_LEVEL');

/*
AFLOG_ENABLED	FND: Registro de Depuración Activado
AFLOG_LEVEL	FND: Nivel Registro Depuración
AFLOG_MODULE	FND: Depurar Módulo Conexión
XX_DEBUG_ENABLED	XX: Debug Habilitado


*/



select *
from fnd_log_messages
where user_id = 1095
and timestamp like sysdate


SELECT *
FROM xx_debug_messages
WHERE created_by = 1095
and creation_date like sysdate
order by debug_sequence asc

  AND timestamp >= SYSDATE - 1/24
  
ORDER BY log_sequence;


SELECT line, text FROM all_source
WHERE name = 'XX_DEBUG_PK' AND type = 'PACKAGE BODY'
  AND UPPER(text) LIKE '%INSERT INTO%';
  
  
  SELECT wh.invoice_id, wh.invoice_distribution_id, st.awt_type_code,
       wh.created_by, TO_CHAR(wh.creation_date,'DD/MM HH24:MI:SS') creada
FROM jl_zz_ap_inv_dis_wh_all wh
JOIN jl_zz_ap_sup_awt_cd sc ON sc.supp_awt_code_id = wh.supp_awt_code_id
JOIN jl_zz_ap_supp_awt_types st ON st.supp_awt_type_id = sc.supp_awt_type_id
WHERE wh.invoice_id IN (SELECT ai.invoice_id FROM ap_invoices_all ai
                        WHERE ai.org_id = 83 AND ai.created_by = 1650
                          AND ai.global_attribute18 = '320497'
                          AND ai.creation_date >= SYSDATE - 30)
  AND EXISTS (SELECT 1 FROM jl_zz_ap_inv_dis_wh_all w2
              JOIN jl_zz_ap_sup_awt_cd s2 ON s2.supp_awt_code_id = w2.supp_awt_code_id
              JOIN jl_zz_ap_supp_awt_types t2 ON t2.supp_awt_type_id = s2.supp_awt_type_id
              WHERE w2.invoice_distribution_id = wh.invoice_distribution_id
                AND t2.awt_type_code = 'RET_SUSS')
ORDER BY wh.invoice_distribution_id, wh.creation_date
FETCH FIRST 30 ROWS ONLY;


-- Quién es 1579
SELECT user_id, user_name, description FROM fnd_user WHERE user_id = 1579;

-- Qué concurrente corrió a esa hora
SELECT r.request_id, p.user_concurrent_program_name, r.actual_start_date,
       r.actual_completion_date, r.argument_text
FROM fnd_concurrent_requests r
JOIN fnd_concurrent_programs_vl p ON p.concurrent_program_id = r.concurrent_program_id
                                 AND p.application_id = r.program_application_id
WHERE r.requested_by = 1579
  AND r.actual_start_date BETWEEN TO_DATE('22/09/2026 03:30','DD/MM/YYYY HH24:MI')
                              AND TO_DATE('22/09/2026 04:00','DD/MM/YYYY HH24:MI');
                              
                              
                              SELECT r.request_id, r.requested_by, p.user_concurrent_program_name,
       r.actual_start_date, r.actual_completion_date, r.argument_text
FROM fnd_concurrent_requests r
JOIN fnd_concurrent_programs_vl p ON p.concurrent_program_id = r.concurrent_program_id
                                 AND p.application_id = r.program_application_id
WHERE r.actual_start_date <= TO_DATE('22/09/2026 03:46:51','DD/MM/YYYY HH24:MI:SS')
  AND NVL(r.actual_completion_date, SYSDATE) >= TO_DATE('22/09/2026 03:46:51','DD/MM/YYYY HH24:MI:SS')
ORDER BY r.actual_start_date;


SELECT invoice_id, created_by, creation_date, last_updated_by, last_update_date, source
FROM ap_invoices_all WHERE invoice_id IN (4783752, 4783755);


SELECT line, text FROM all_source
WHERE owner = 'BOLINF' AND name = 'XX_AP_RG_OP_GRANOS_SISA_PK' AND type = 'PACKAGE BODY'
  AND (UPPER(text) LIKE '%JL_ZZ_AP_INV_DIS_WH%'
       OR UPPER(text) LIKE '%DELETE%'
       OR UPPER(text) LIKE '%CURSOR%'
       OR UPPER(text) LIKE '%OP_GRANOS%'
       OR UPPER(text) LIKE '%SUSS%')
ORDER BY line;


SELECT ai.invoice_id, ai.vendor_id, asu.vendor_name,
       TO_CHAR(ai.creation_date,'DD/MM HH24:MI:SS') fc_creada,
       TO_CHAR(wh.creation_date,'DD/MM HH24:MI:SS') suss_creada
FROM ap_invoices_all ai
JOIN ap_suppliers asu ON asu.vendor_id = ai.vendor_id
JOIN jl_zz_ap_inv_dis_wh_all wh ON wh.invoice_id = ai.invoice_id
JOIN jl_zz_ap_sup_awt_cd sc ON sc.supp_awt_code_id = wh.supp_awt_code_id
JOIN jl_zz_ap_supp_awt_types st ON st.supp_awt_type_id = sc.supp_awt_type_id
WHERE ai.org_id = 83
  AND ai.source = 'Manual Invoice Entry'
  AND ai.creation_date >= SYSDATE - 30
  AND st.awt_type_code = 'RET_SUSS'
  AND NOT EXISTS (SELECT 1 FROM jl_zz_ap_supp_awt_types g
                  WHERE g.vendor_id = ai.vendor_id AND g.awt_type_code = 'OP_GRANOS')
  AND ROWNUM <= 20;
  
  
  
  -- 1. Proveedor
SELECT vendor_id, segment1, vendor_name, vendor_type_lookup_code, organization_type_lookup_code,
       enabled_flag, start_date_active, end_date_active, party_id, num_1099, vat_registration_num,
       allow_awt_flag, awt_group_id, tax_reporting_name, type_1099, federal_reportable_flag,
       global_attribute_category, global_attribute1, global_attribute8, global_attribute9,
       global_attribute10, global_attribute12, global_attribute15, global_attribute16,
       global_attribute17, global_attribute18, creation_date
FROM ap_suppliers
WHERE vendor_id IN (3433750, 1770028, 3475104);

-- 2. Sitio usado en las facturas
SELECT s.vendor_id, s.vendor_site_id, s.vendor_site_code, s.org_id, s.creation_date, s.inactive_date,
       s.pay_site_flag, s.purchasing_site_flag, s.primary_pay_site_flag, s.tax_reporting_site_flag,
       s.allow_awt_flag, s.awt_group_id, s.vat_code, s.vat_registration_num, s.country,
       s.province, s.state, s.city, s.location_id, s.party_site_id,
       s.global_attribute_category, s.global_attribute1, s.global_attribute2, s.global_attribute3,
       s.global_attribute17, s.global_attribute18, s.global_attribute19, s.global_attribute20
FROM ap_supplier_sites_all s
WHERE s.vendor_site_id IN (1863339,
        (SELECT vendor_site_id FROM ap_invoices_all WHERE invoice_id = 4783100),
        (SELECT vendor_site_id FROM ap_invoices_all WHERE invoice_id = 4783083));

-- 3. Perfil fiscal eBTax (proveedor y sitio)
SELECT p.party_type_code, p.party_id, p.rep_registration_number, p.process_for_applicability_flag,
       p.allow_awt_flag, p.allow_offset_tax_flag, p.registration_type_code, p.creation_date
FROM zx_party_tax_profile p
WHERE (p.party_type_code = 'THIRD_PARTY'
       AND p.party_id IN (SELECT party_id FROM ap_suppliers WHERE vendor_id IN (3433750, 1770028, 3475104)))
   OR (p.party_type_code = 'THIRD_PARTY_SITE'
       AND p.party_id IN (SELECT party_site_id FROM ap_supplier_sites_all
                          WHERE vendor_site_id IN (1863339,
                                (SELECT vendor_site_id FROM ap_invoices_all WHERE invoice_id = 4783100),
                                (SELECT vendor_site_id FROM ap_invoices_all WHERE invoice_id = 4783083))));

-- 4. Tipos de retención cargados en cada proveedor
SELECT st.vendor_id, st.awt_type_code, st.wh_subject_flag, COUNT(sc.supp_awt_code_id) codigos,
       MAX(sc.primary_tax_flag) hay_primario
FROM jl_zz_ap_supp_awt_types st
LEFT JOIN jl_zz_ap_sup_awt_cd sc ON sc.supp_awt_type_id = st.supp_awt_type_id
WHERE st.vendor_id IN (3433750, 1770028, 3475104)
GROUP BY st.vendor_id, st.awt_type_code, st.wh_subject_flag
ORDER BY st.awt_type_code, st.vendor_id;


SELECT supp_awt_type_id, awt_type_code, wh_subject_flag, last_updated_by, last_update_date
FROM jl_zz_ap_supp_awt_types
WHERE vendor_id = 3433750 AND awt_type_code LIKE 'RET_SUSS%';


-- 1. Qué paquete estándar inserta los códigos en las distribuciones
SELECT DISTINCT owner, name, type
FROM all_source
WHERE name LIKE 'JL%'
  AND UPPER(text) LIKE '%INSERT INTO JL_ZZ_AP_INV_DIS_WH%';
  
  
  -- 2. El SELECT que arma la lista de tipos/códigos a defaultear
SELECT line, text FROM all_source
WHERE name = '&paquete' AND type = 'PACKAGE BODY'
  AND (UPPER(text) LIKE '%CURSOR%' OR UPPER(text) LIKE '%JL_ZZ_AP_SUPP_AWT_TYPES%'
       OR UPPER(text) LIKE '%JL_ZZ_AP_COMP_AWT_TYPES%' OR UPPER(text) LIKE '%PRIMARY_TAX_FLAG%'
       OR UPPER(text) LIKE '%WH_SUBJECT_FLAG%' OR UPPER(text) LIKE '%PROCEDURE%')
ORDER BY line;


-- 1. La lógica exacta del filtro de tipo de línea y el loop principal
SELECT line, text FROM all_source
WHERE name = 'JL_ZZ_AP_AWT_DEFAULT_PKG' AND type = 'PACKAGE BODY'
  AND (line BETWEEN 380 AND 450 OR line BETWEEN 550 AND 830)
ORDER BY line;

-- 2. Qué código SUSS es primario en cada proveedor
SELECT st.vendor_id, sc.tax_id, tc.name, sc.primary_tax_flag
FROM jl_zz_ap_supp_awt_types st
JOIN jl_zz_ap_sup_awt_cd sc ON sc.supp_awt_type_id = st.supp_awt_type_id
JOIN ap_tax_codes_all tc ON tc.tax_id = sc.tax_id
WHERE st.vendor_id IN (3433750, 1770028, 3475104) AND st.awt_type_code = 'RET_SUSS';

-- 3. Todos los atributos globales de los dos códigos SUSS
SELECT tax_id, name, global_attribute8, global_attribute9, global_attribute10,
       global_attribute11, global_attribute12, global_attribute13, global_attribute14,
       global_attribute15, global_attribute16, global_attribute17
FROM ap_tax_codes_all WHERE tax_id IN (10086, 10321);


SELECT log_sequence, module, message_text
FROM fnd_log_messages
WHERE module LIKE 'JL.plsql.JL_ZZ_AP_AWT_DEFAULT_PKG%'
  AND timestamp >= SYSDATE - 1/24
ORDER BY log_sequence;



SELECT *
FROM xx_debug_messages
WHERE created_by = 1095
and creation_date like sysdate
order by debug_sequence asc


SELECT log_sequence, TO_CHAR(timestamp,'HH24:MI:SS') hora, module, message_text
FROM fnd_log_messages
WHERE 1=1--module LIKE 'JL.plsql.JL_ZZ_AP_AWT_DEFAULT_PKG%'
  AND timestamp >= TO_DATE('14/10/2026 08:00','DD/MM/YYYY HH24:MI')
ORDER BY log_sequence;


-- 1. Cursor Supp_Wh_Types del estándar, copiado literal
SELECT swt.vendor_id, swt.awt_type_code, swc.supp_awt_code_id, tca.name,
       awt.jurisdiction_type, tca.global_attribute8 item_flag
FROM jl_zz_ap_supp_awt_types swt,
     jl_zz_ap_sup_awt_cd     swc,
     ap_tax_codes_all        tca,
     jl_zz_ap_awt_types      awt
WHERE swt.vendor_id IN (3433750, 1770028)
  AND swt.wh_subject_flag  = 'Y'
  AND swc.supp_awt_type_id = swt.supp_awt_type_id
  AND swc.tax_id           = tca.tax_id
  AND (TRUNC(tca.inactive_date) > TRUNC(SYSDATE) OR tca.inactive_date IS NULL)
  AND swc.primary_tax_flag = 'Y'
  AND awt.awt_type_code    = swt.awt_type_code
  AND TRUNC(SYSDATE) BETWEEN TRUNC(NVL(swc.effective_start_date, SYSDATE))
                         AND TRUNC(NVL(swc.effective_end_date, SYSDATE))
ORDER BY swt.awt_type_code, swt.vendor_id;

-- 2. Código de Company_Agent, el otro filtro que puede descartar SUSS
SELECT line, text FROM all_source
WHERE name = 'JL_ZZ_AP_AWT_DEFAULT_PKG' AND type = 'PACKAGE BODY'
  AND line BETWEEN 280 AND 375
ORDER BY line;


SELECT sc.supp_awt_code_id, tc.name, sc.primary_tax_flag,
       sc.effective_start_date, sc.effective_end_date,
       sc.created_by, sc.creation_date, sc.last_updated_by, sc.last_update_date
FROM jl_zz_ap_sup_awt_cd sc
JOIN ap_tax_codes_all tc ON tc.tax_id = sc.tax_id
WHERE sc.supp_awt_code_id IN (58193692, 58198548);


SELECT sc.supp_awt_code_id, tc.name, sc.primary_tax_flag,
       sc.effective_start_date, sc.effective_end_date,
       sc.created_by, sc.creation_date, sc.last_updated_by, sc.last_update_date
FROM jl_zz_ap_sup_awt_cd sc
JOIN ap_tax_codes_all tc ON tc.tax_id = sc.tax_id
WHERE sc.supp_awt_code_id IN (58193692, 58198548);


SELECT st.vendor_id, st.awt_type_code, COUNT(*) primarios
FROM jl_zz_ap_supp_awt_types st
JOIN jl_zz_ap_sup_awt_cd sc ON sc.supp_awt_type_id = st.supp_awt_type_id
WHERE sc.primary_tax_flag = 'Y'
  AND st.wh_subject_flag = 'Y'
  AND TRUNC(SYSDATE) BETWEEN TRUNC(NVL(sc.effective_start_date, SYSDATE))
                         AND TRUNC(NVL(sc.effective_end_date, SYSDATE))
GROUP BY st.vendor_id, st.awt_type_code
HAVING COUNT(*) > 1;


SELECT st.vendor_id, asu.segment1, asu.vendor_name, st.awt_type_code, COUNT(*) primarios
FROM jl_zz_ap_supp_awt_types st
JOIN jl_zz_ap_sup_awt_cd sc ON sc.supp_awt_type_id = st.supp_awt_type_id
JOIN ap_suppliers asu ON asu.vendor_id = st.vendor_id
WHERE sc.primary_tax_flag = 'Y'
  AND st.wh_subject_flag = 'Y'
  AND TRUNC(SYSDATE) BETWEEN TRUNC(NVL(sc.effective_start_date, SYSDATE))
                         AND TRUNC(NVL(sc.effective_end_date, SYSDATE))
  AND NVL(asu.enabled_flag, 'Y') = 'Y'
GROUP BY st.vendor_id, asu.segment1, asu.vendor_name, st.awt_type_code
HAVING COUNT(*) > 1
ORDER BY asu.vendor_name, st.awt_type_code;