/* =====================================================================
   SIRCIP - VICENTIN (org 83) - PASO 29: Diagnostico de la ultima corrida del padron
   y de un cliente puntual (SAN JUSTO LOGISTICA S.A.). Solo SELECT.
   Correr con F5 en TOAD.
   Salida: D:\soporte_ebs\VICENTIN\AR\SIRCIP\salidas\sircip_paso29_diag_cliente.txt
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
SPOOL D:\soporte_ebs\VICENTIN\AR\SIRCIP\salidas\sircip_paso29_diag_cliente.txt

PROMPT >>> 1. Ultimas 5 corridas del Proceso de Padron (argumentos y resultado)
SELECT * FROM (
SELECT r.request_id, TO_CHAR(r.actual_start_date, 'DD/MM/YY HH24:MI') inicio, r.phase_code, r.status_code,
       r.argument_text, SUBSTR(r.completion_text, 1, 200) resultado
  FROM fnd_concurrent_requests r, fnd_concurrent_programs p
 WHERE p.concurrent_program_name = 'XXARSIRCIPPAD'
   AND r.concurrent_program_id = p.concurrent_program_id
   AND r.program_application_id = p.application_id
 ORDER BY r.request_id DESC) WHERE ROWNUM <= 5;

PROMPT >>> 2. Log de la ultima corrida: resumen por nivel / accion
SELECT l.request_id, l.nivel, l.accion, COUNT(*) cantidad
  FROM xx_sircip_log l
 WHERE l.request_id = (SELECT MAX(request_id) FROM xx_sircip_log WHERE proceso = 'PADRON')
 GROUP BY l.request_id, l.nivel, l.accion
 ORDER BY 2, 3;

PROMPT >>> 3. Log de la ultima corrida: mensajes ERROR (primeros 50)
SELECT * FROM (
SELECT l.accion, l.cuit, l.address_id, l.jurisdiccion, l.tax_code, SUBSTR(l.mensaje, 1, 400) mensaje
  FROM xx_sircip_log l
 WHERE l.request_id = (SELECT MAX(request_id) FROM xx_sircip_log WHERE proceso = 'PADRON')
   AND l.nivel = 'ERROR'
 ORDER BY l.log_id) WHERE ROWNUM <= 50;

PROMPT >>> 4. Excepciones TOPSI existentes (org 83)
SELECT COUNT(*) excepciones_topsi, MIN(e.start_date_active) desde, MAX(e.end_date_active) hasta
  FROM jl_zz_ar_tx_exc_cus_all e, jl_zz_ar_tx_categ_all c
 WHERE e.org_id = 83 AND c.tax_category_id = e.tax_category_id AND c.org_id = e.org_id
   AND c.tax_category = 'TOPSI';

PROMPT >>> 5. Cliente SAN JUSTO LOGISTICA: sitios y datos que usa el proceso (filtros del cursor)
SELECT hca.account_number, hp.party_name, hp.jgzz_fiscal_code || hca.global_attribute12 cuit,
       hca.status cta_status, hca.global_attribute_category ga_cat_cta, hca.global_attribute9 origen,
       hca.global_attribute10 tipo_doc, hcas.cust_acct_site_id address_id, hcas.status site_status,
       hcas.global_attribute_category ga_cat_site, hcas.global_attribute8 clase_contrib,
       hcsu.site_use_code, hcsu.status uso_status, hl.province, hl.city,
       apps.xx_sircip_pkg.jurisdiccion_provincia(hl.province) jur,
       (SELECT COUNT(*) FROM jl_zz_ar_tx_att_cls_all a, jl_zz_ar_tx_categ_all c
         WHERE a.tax_attr_class_type = 'CONTRIBUTOR_CLASS' AND a.tax_attr_class_code = hcas.global_attribute8
           AND a.tax_category_id = c.tax_category_id AND a.org_id = 83 AND a.enabled_flag = 'Y'
           AND c.tax_category = 'TOPSI' AND c.org_id = 83) clase_con_topsi
  FROM hz_cust_accounts_all hca, hz_parties hp, hz_cust_acct_sites_all hcas, hz_cust_site_uses_all hcsu,
       hz_party_sites hps, hz_locations hl
 WHERE hca.party_id IN (SELECT party_id FROM hz_parties WHERE party_name LIKE 'SAN JUSTO LOGISTICA%')
   AND hp.party_id = hca.party_id
   AND hcas.cust_account_id = hca.cust_account_id AND hcas.org_id = 83
   AND hcsu.cust_acct_site_id = hcas.cust_acct_site_id
   AND hps.party_site_id = hcas.party_site_id
   AND hl.location_id = hps.location_id
 ORDER BY hcas.cust_acct_site_id, hcsu.site_use_code;

PROMPT >>> 6. Cliente SAN JUSTO LOGISTICA: log de todas las corridas
SELECT l.request_id, l.nivel, l.accion, l.address_id, l.jurisdiccion, l.tax_code, SUBSTR(l.mensaje, 1, 300) mensaje
  FROM xx_sircip_log l
 WHERE l.cuit IN (SELECT hp.jgzz_fiscal_code || hca.global_attribute12 FROM hz_cust_accounts_all hca, hz_parties hp
                   WHERE hca.party_id IN (SELECT party_id FROM hz_parties WHERE party_name LIKE 'SAN JUSTO LOGISTICA%') AND hp.party_id = hca.party_id)
 ORDER BY l.log_id;

PROMPT >>> 7. Cliente SAN JUSTO LOGISTICA: excepciones vigentes
SELECT e.address_id, c.tax_category, e.start_date_active, e.end_date_active, e.tax_code, e.attribute3, e.attribute4
  FROM jl_zz_ar_tx_exc_cus_all e, jl_zz_ar_tx_categ_all c, hz_cust_acct_sites_all hcas, hz_cust_accounts_all hca
 WHERE hca.party_id IN (SELECT party_id FROM hz_parties WHERE party_name LIKE 'SAN JUSTO LOGISTICA%') AND hcas.cust_account_id = hca.cust_account_id AND hcas.org_id = 83
   AND e.address_id = hcas.cust_acct_site_id AND e.org_id = 83
   AND c.tax_category_id = e.tax_category_id AND c.org_id = e.org_id
 ORDER BY e.address_id, c.tax_category, e.start_date_active;

PROMPT ===== FIN =====
SPOOL OFF
