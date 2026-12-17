/* =====================================================================
   SIRCIP - BUYANOR (org 824) - PASO 15: DFF de la excepcion de cliente
   ATTRIBUTE3 = jurisdiccion sede, ATTRIBUTE4 = CRC (cargados por el proceso de padron).
   1) Uso actual de ATTRIBUTE1..5 por categoria (que no los use otro proceso)
   2) Segmentos DFF definidos para la tabla JL_ZZ_AR_TX_EXC_CUS_ALL
   3) Control post-proceso: excepciones TOPSI con / sin sede y CRC
   Solo SELECT. Salida: D:\soporte_ebs\BUYANOR\AR\SIRCIP\salidas\sircip_paso15_dff_excepcion.txt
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
SPOOL D:\soporte_ebs\BUYANOR\AR\SIRCIP\salidas\sircip_paso15_dff_excepcion.txt

PROMPT >>> 1. Uso de ATTRIBUTE_CATEGORY / ATTRIBUTE1..5 en excepciones por categoria
SELECT c.tax_category, COUNT(*) filas, COUNT(e.attribute_category) att_cat, COUNT(e.attribute1) att1,
       COUNT(e.attribute2) att2, COUNT(e.attribute3) att3, COUNT(e.attribute4) att4, COUNT(e.attribute5) att5
  FROM jl_zz_ar_tx_exc_cus_all e, jl_zz_ar_tx_categ_all c
 WHERE e.org_id = 824 AND c.tax_category_id = e.tax_category_id AND c.org_id = e.org_id
 GROUP BY c.tax_category ORDER BY 1;

PROMPT >>> 2. DFF definido sobre JL_ZZ_AR_TX_EXC_CUS_ALL (contextos y segmentos)
SELECT f.descriptive_flexfield_name dff, u.descriptive_flex_context_code contexto, u.application_column_name columna,
       u.end_user_column_name segmento, u.enabled_flag, s.flex_value_set_name value_set
  FROM fnd_descriptive_flexs f, fnd_descr_flex_column_usages u, fnd_flex_value_sets s
 WHERE f.application_table_name = 'JL_ZZ_AR_TX_EXC_CUS_ALL'
   AND u.application_id (+) = f.application_id
   AND u.descriptive_flexfield_name (+) = f.descriptive_flexfield_name
   AND s.flex_value_set_id (+) = u.flex_value_set_id
 ORDER BY 1, 2, 3;

PROMPT >>> 3. Excepciones TOPSI: codigo / con sede y CRC (padron) o sin (No Inscripto)
SELECT e.tax_code, TO_CHAR(e.start_date_active, 'YYYYMM') periodo, COUNT(*) filas,
       COUNT(e.attribute3) con_sede, COUNT(e.attribute4) con_crc
  FROM jl_zz_ar_tx_exc_cus_all e, jl_zz_ar_tx_categ_all c
 WHERE e.org_id = 824 AND c.tax_category_id = e.tax_category_id AND c.org_id = e.org_id AND c.tax_category = 'TOPSI'
 GROUP BY e.tax_code, TO_CHAR(e.start_date_active, 'YYYYMM') ORDER BY 2, 1;

PROMPT >>> 4. Control CRC de la excepcion = CRC del padron del periodo (esperado 0 filas)
SELECT e.address_id, e.tax_code, e.attribute3, e.attribute4, p.jurisdiccion_sede, p.crc
  FROM jl_zz_ar_tx_exc_cus_all e, jl_zz_ar_tx_categ_all c, hz_cust_acct_sites_all s, hz_cust_accounts_all hca,
       hz_parties hp, bolinf.xx_sircip_padron p
 WHERE e.org_id = 824 AND c.tax_category_id = e.tax_category_id AND c.org_id = e.org_id AND c.tax_category = 'TOPSI'
   AND e.tax_code NOT LIKE 'SIRCIP NI%'
   AND s.cust_acct_site_id = e.address_id AND hca.cust_account_id = s.cust_account_id AND hp.party_id = hca.party_id
   AND p.periodo = TO_CHAR(e.start_date_active, 'YYYYMM') AND p.cuit = hp.jgzz_fiscal_code || hca.global_attribute12
   AND (NVL(e.attribute3, '#') <> NVL(p.jurisdiccion_sede, '#') OR NVL(e.attribute4, '#') <> TO_CHAR(p.crc));

PROMPT ===== FIN =====
SPOOL OFF
