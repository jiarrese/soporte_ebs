/* =====================================================================
   SIRCIP - VICENTIN (org 83) - PASO 42b: Diagnostico - sitios de entrega de La Pampa, Rio Negro, San Juan,
   Santiago del Estero y Tierra del Fuego que no aparecen en el log del ultimo borrador. Solo SELECT.
   Salida: D:\soporte_ebs\VICENTIN\AR\SIRCIP\salidas\sircip_paso42b_diag_sitios.txt
   ===================================================================== */
SET ECHO OFF
SET FEEDBACK OFF
SET VERIFY OFF
SET DEFINE OFF
SET TIMING OFF
SET SQLBLANKLINES ON
SET TRIMSPOOL ON
SET LINESIZE 32767
SET PAGESIZE 50000
WHENEVER SQLERROR CONTINUE
SPOOL D:\soporte_ebs\VICENTIN\AR\SIRCIP\salidas\sircip_paso42b_diag_sitios.txt

PROMPT >>> 1. Ultimas corridas del proceso (argumentos)
SELECT * FROM (
SELECT r.request_id, TO_CHAR(r.actual_start_date, 'DD/MM HH24:MI') inicio, TO_CHAR(r.actual_completion_date, 'DD/MM HH24:MI') fin,
       r.status_code, r.argument_text, SUBSTR(r.completion_text, 1, 200) resultado
  FROM fnd_concurrent_requests r, fnd_concurrent_programs p
 WHERE p.concurrent_program_name = 'XXARSIRCIPPAD'
   AND r.concurrent_program_id = p.concurrent_program_id AND r.program_application_id = p.application_id
 ORDER BY r.request_id DESC) WHERE ROWNUM <= 4;

PROMPT >>> 2. Log de la ultima corrida: request y total de filas por nivel
SELECT l.request_id, l.nivel, COUNT(*) filas, MIN(l.creation_date) desde, MAX(l.creation_date) hasta
  FROM xx_sircip_log l
 WHERE l.request_id = (SELECT MAX(request_id) FROM xx_sircip_log WHERE proceso = 'PADRON')
 GROUP BY l.request_id, l.nivel;

PROMPT >>> 3. Sitios SHIP_TO activos de esas provincias: filtros del proceso
SELECT hl.province, hcas.global_attribute8 clase,
       (SELECT COUNT(*) FROM jl_zz_ar_tx_att_cls_all a, jl_zz_ar_tx_categ_all c
         WHERE a.tax_attr_class_type = 'CONTRIBUTOR_CLASS' AND a.tax_attr_class_code = hcas.global_attribute8
           AND a.org_id = 83 AND a.enabled_flag = 'Y' AND c.tax_category_id = a.tax_category_id
           AND c.org_id = a.org_id AND c.tax_category = 'TOPSI') clase_con_topsi,
       hca.global_attribute_category ga_cta, hca.global_attribute9 origen, hca.global_attribute10 tipo_doc,
       hcas.global_attribute_category ga_site,
       COUNT(DISTINCT hcas.cust_acct_site_id) sitios,
       COUNT(DISTINCT CASE WHEN EXISTS (SELECT 1 FROM xx_sircip_log l
                                        WHERE l.request_id = (SELECT MAX(request_id) FROM xx_sircip_log WHERE proceso = 'PADRON')
                                          AND l.address_id = hcas.cust_acct_site_id)
                           THEN hcas.cust_acct_site_id END) en_log
  FROM hz_cust_accounts_all hca, hz_parties hp, hz_cust_acct_sites_all hcas, hz_cust_site_uses_all hcsu,
       hz_party_sites hps, hz_locations hl
 WHERE hca.status = 'A' AND hp.party_id = hca.party_id
   AND hcas.cust_account_id = hca.cust_account_id AND hcas.org_id = 83 AND hcas.status = 'A'
   AND hcsu.cust_acct_site_id = hcas.cust_acct_site_id AND hcsu.site_use_code = 'SHIP_TO' AND hcsu.status = 'A'
   AND hps.party_site_id = hcas.party_site_id AND hl.location_id = hps.location_id
   AND UPPER(hl.province) IN ('LA PAMPA', 'RIO NEGRO', 'SAN JUAN', 'SANTIAGO DEL ESTERO', 'TIERRA DEL FUEGO')
 GROUP BY hl.province, hcas.global_attribute8, hca.global_attribute_category, hca.global_attribute9,
          hca.global_attribute10, hcas.global_attribute_category
 ORDER BY 1, 8 DESC;

PROMPT ===== FIN =====
SPOOL OFF
