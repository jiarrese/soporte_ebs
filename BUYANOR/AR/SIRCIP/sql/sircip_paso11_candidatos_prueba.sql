/* =====================================================================
   SIRCIP - BUYANOR (org 824) - PASO 11: Candidatos para factura de prueba
   (excepciones TOPSI creadas por el proceso 202610). Solo SELECT.
   Salida: D:\soporte_ebs\BUYANOR\AR\SIRCIP\salidas\sircip_paso11_candidatos_prueba.txt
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
SPOOL D:\soporte_ebs\BUYANOR\AR\SIRCIP\salidas\sircip_paso11_candidatos_prueba.txt

PROMPT >>> 1. Excepciones TOPSI por codigo
SELECT e.tax_code, COUNT(*) sitios, MIN(e.start_date_active) desde, MAX(e.end_date_active) hasta
  FROM jl_zz_ar_tx_exc_cus_all e, jl_zz_ar_tx_categ_all c
 WHERE e.org_id = 824 AND c.tax_category_id = e.tax_category_id AND c.org_id = e.org_id AND c.tax_category = 'TOPSI'
 GROUP BY e.tax_code ORDER BY 1;

PROMPT >>> 2. Clientes en padron (general / informativo) con su sitio de entrega - candidatos prueba
SELECT l.cuit, hp.party_name cliente, hca.account_number cuenta, hps.party_site_number sitio, hl.province,
       l.jurisdiccion, l.tax_code, p.letra, p.porcentaje, p.crc,
       (SELECT MAX(su.location) FROM hz_cust_site_uses_all su
         WHERE su.cust_acct_site_id = l.address_id AND su.site_use_code = 'SHIP_TO' AND su.status = 'A') ship_to,
       (SELECT COUNT(*) FROM ra_customer_trx_all t
         WHERE t.org_id = 824 AND t.bill_to_customer_id = hca.cust_account_id AND t.trx_date >= ADD_MONTHS(SYSDATE, -6)) facturas_6m
  FROM bolinf.xx_sircip_log l, hz_cust_accounts_all hca, hz_parties hp, hz_cust_acct_sites_all s,
       hz_party_sites hps, hz_locations hl, bolinf.xx_sircip_padron_v p
 WHERE l.request_id = (SELECT MAX(r.request_id) FROM fnd_concurrent_requests r, fnd_concurrent_programs p WHERE p.concurrent_program_id = r.concurrent_program_id AND p.application_id = r.program_application_id AND p.concurrent_program_name = 'XXARSIRCIPPAD' AND r.argument_text NOT LIKE '%, Y') AND l.nivel = 'INFO' AND l.accion = 'INSERTA'
   AND l.tax_code NOT LIKE 'SIRCIP NI%'
   AND hca.cust_account_id = l.cust_account_id AND hp.party_id = hca.party_id
   AND s.cust_acct_site_id = l.address_id AND hps.party_site_id = s.party_site_id AND hl.location_id = hps.location_id
   AND p.periodo = '202610' AND p.cuit = l.cuit
 ORDER BY facturas_6m DESC, l.cuit;

PROMPT >>> 3. No inscriptos con mas facturacion en 6 meses (top 20) - candidatos prueba NI
SELECT * FROM (
SELECT l.cuit, hp.party_name cliente, hca.account_number cuenta, hl.province, l.jurisdiccion, l.tax_code,
       (SELECT COUNT(*) FROM ra_customer_trx_all t
         WHERE t.org_id = 824 AND t.bill_to_customer_id = hca.cust_account_id AND t.trx_date >= ADD_MONTHS(SYSDATE, -6)) facturas_6m
  FROM bolinf.xx_sircip_log l, hz_cust_accounts_all hca, hz_parties hp, hz_cust_acct_sites_all s,
       hz_party_sites hps, hz_locations hl
 WHERE l.request_id = (SELECT MAX(r.request_id) FROM fnd_concurrent_requests r, fnd_concurrent_programs p WHERE p.concurrent_program_id = r.concurrent_program_id AND p.application_id = r.program_application_id AND p.concurrent_program_name = 'XXARSIRCIPPAD' AND r.argument_text NOT LIKE '%, Y') AND l.nivel = 'INFO' AND l.accion = 'INSERTA'
   AND l.tax_code LIKE 'SIRCIP NI%'
   AND hca.cust_account_id = l.cust_account_id AND hp.party_id = hca.party_id
   AND s.cust_acct_site_id = l.address_id AND hps.party_site_id = s.party_site_id AND hl.location_id = hps.location_id
 ORDER BY facturas_6m DESC)
 WHERE ROWNUM <= 20;

PROMPT >>> 4. Perfil creado vs perfil Santa Fe de un mismo sitio (atributo y valor)
SELECT * FROM (
SELECT c.tax_category, cc.address_id, cc.tax_attr_class_code, cc.tax_attribute_name, cc.tax_attribute_value, cc.enabled_flag
  FROM jl_zz_ar_tx_cus_cls_all cc, jl_zz_ar_tx_categ_all c
 WHERE cc.org_id = 824 AND c.tax_category_id = cc.tax_category_id AND c.org_id = cc.org_id
   AND c.tax_category IN ('TOPSF', 'TOPSI')
   AND cc.address_id IN (SELECT cc2.address_id FROM jl_zz_ar_tx_cus_cls_all cc2, jl_zz_ar_tx_categ_all c2
                          WHERE cc2.org_id = 824 AND c2.tax_category_id = cc2.tax_category_id AND c2.org_id = cc2.org_id
                            AND c2.tax_category = 'TOPSF')
 ORDER BY cc.address_id, c.tax_category)
 WHERE ROWNUM <= 10;

PROMPT ===== FIN =====
SPOOL OFF
