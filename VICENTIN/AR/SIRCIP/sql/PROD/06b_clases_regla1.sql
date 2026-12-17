/* =====================================================================
   SIRCIP - VICENTIN (org 83) - PASO 41: Regla 1 en cualquier jurisdiccion (Nora 30/11/2026).
   Clases de contribuyente de sitios de entrega activos (TODAS las provincias) cuyo CUIT esta en el
   ultimo padron SIRCIP, y si la clase tiene condicion TOPSI. Las que no la tienen quedan afuera del
   proceso (Latin Tax no percibe). Muestra el valor que tienen hoy en TOPSF / TOPCC / otras TOPxx.
   Regla: clase que hoy percibe alguna TOPxx (DEFAULT / LOCAL / CONVENIO) -> TOPSI = DEFAULT.
   Solo SELECT. Correr con F5 en TOAD.
   Salida: D:\soporte_ebs\VICENTIN\AR\SIRCIP\salidas\PROD\sircip_paso41_clases_regla1.txt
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
SPOOL D:\soporte_ebs\VICENTIN\AR\SIRCIP\salidas\PROD\sircip_paso41_clases_regla1.txt

PROMPT >>> 1. Clases de sitios con CUIT en el ultimo padron (todas las provincias)
WITH per AS (SELECT MAX(periodo) periodo FROM bolinf.xx_sircip_padron),
sitios AS (
  SELECT hcas.global_attribute8 clase,
         COUNT(DISTINCT hcas.cust_acct_site_id) sitios,
         COUNT(DISTINCT CASE WHEN p.letra <> 'A' THEN hcas.cust_acct_site_id END) sitios_con_alicuota
    FROM hz_cust_accounts_all hca, hz_parties hp, hz_cust_acct_sites_all hcas, hz_cust_site_uses_all hcsu,
         bolinf.xx_sircip_padron p, per
   WHERE hca.status = 'A' AND hp.party_id = hca.party_id
     AND hcas.cust_account_id = hca.cust_account_id AND hcas.org_id = 83 AND hcas.status = 'A'
     AND hcas.global_attribute8 IS NOT NULL
     AND hcsu.cust_acct_site_id = hcas.cust_acct_site_id AND hcsu.site_use_code = 'SHIP_TO' AND hcsu.status = 'A'
     AND p.periodo = per.periodo AND p.cuit = hp.jgzz_fiscal_code || hca.global_attribute12
   GROUP BY hcas.global_attribute8),
vals AS (
  SELECT a.tax_attr_class_code clase, c.tax_category, a.tax_attribute_value valor
    FROM jl_zz_ar_tx_att_cls_all a, jl_zz_ar_tx_categ_all c
   WHERE a.tax_attr_class_type = 'CONTRIBUTOR_CLASS' AND a.org_id = 83 AND a.enabled_flag = 'Y'
     AND c.tax_category_id = a.tax_category_id AND c.org_id = a.org_id AND c.tax_category LIKE 'TOP%')
SELECT s.clase, s.sitios, s.sitios_con_alicuota,
       NVL(MAX(DECODE(v.tax_category, 'TOPSI', v.valor)), '*** FALTA ***') topsi,
       MAX(DECODE(v.tax_category, 'TOPSF', v.valor)) topsf,
       MAX(DECODE(v.tax_category, 'TOPCC', v.valor)) topcc,
       LISTAGG(CASE WHEN v.tax_category NOT IN ('TOPCC', 'TOPSF', 'TOPSI') THEN v.tax_category || '=' || v.valor END, ', ')
         WITHIN GROUP (ORDER BY v.tax_category) otras_top
  FROM sitios s, vals v
 WHERE v.clase (+) = s.clase
 GROUP BY s.clase, s.sitios, s.sitios_con_alicuota
 ORDER BY DECODE(MAX(DECODE(v.tax_category, 'TOPSI', v.valor)), NULL, 0, 1), 3 DESC;

PROMPT ===== FIN =====
SPOOL OFF
