/* =====================================================================
   *** VERSION PROD (carpeta sql\PROD) - salida en salidas\PROD - archivo: 11_clases_sin_topsi.sql ***
   SIRCIP - VICENTIN (org 83) - PASO 30: Clases de contribuyente usadas en sitios de entrega activos
   de provincias adheridas que NO tienen condicion TOPSI (el proceso del padron las saltea). Solo SELECT.
   Correr con F5 en TOAD.
   Salida: D:\soporte_ebs\VICENTIN\AR\SIRCIP\salidas\PROD\sircip_paso30_clases_sin_topsi.txt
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
SPOOL D:\soporte_ebs\VICENTIN\AR\SIRCIP\salidas\PROD\sircip_paso30_clases_sin_topsi.txt

PROMPT >>> 1. Clases sin TOPSI en sitios SHIP_TO activos de jurisdicciones adheridas (por clase y jurisdiccion)
SELECT hcas.global_attribute8 clase, apps.xx_sircip_pkg.jurisdiccion_provincia(hl.province) jur,
       COUNT(DISTINCT hcas.cust_acct_site_id) sitios,
       (SELECT LISTAGG(c.tax_category || '=' || a.tax_attribute_value, ', ') WITHIN GROUP (ORDER BY c.tax_category)
          FROM jl_zz_ar_tx_att_cls_all a, jl_zz_ar_tx_categ_all c
         WHERE a.tax_attr_class_type = 'CONTRIBUTOR_CLASS' AND a.tax_attr_class_code = hcas.global_attribute8
           AND a.org_id = 83 AND a.enabled_flag = 'Y'
           AND c.tax_category_id = a.tax_category_id AND c.org_id = a.org_id
           AND c.tax_category LIKE 'TOP%') categorias_top_de_la_clase
  FROM hz_cust_acct_sites_all hcas, hz_cust_site_uses_all hcsu, hz_party_sites hps, hz_locations hl
 WHERE hcas.org_id = 83
   AND hcas.status = 'A'
   AND hcas.global_attribute8 IS NOT NULL
   AND hcsu.cust_acct_site_id = hcas.cust_acct_site_id
   AND hcsu.site_use_code = 'SHIP_TO'
   AND hcsu.status = 'A'
   AND hps.party_site_id = hcas.party_site_id
   AND hl.location_id = hps.location_id
   AND apps.xx_sircip_pkg.fecha_inicio_jur(apps.xx_sircip_pkg.jurisdiccion_provincia(hl.province)) IS NOT NULL
   AND NOT EXISTS (SELECT 1 FROM jl_zz_ar_tx_att_cls_all a, jl_zz_ar_tx_categ_all c
                    WHERE a.tax_attr_class_type = 'CONTRIBUTOR_CLASS' AND a.tax_attr_class_code = hcas.global_attribute8
                      AND a.org_id = 83 AND a.enabled_flag = 'Y'
                      AND c.tax_category_id = a.tax_category_id AND c.org_id = a.org_id AND c.tax_category = 'TOPSI')
 GROUP BY hcas.global_attribute8, apps.xx_sircip_pkg.jurisdiccion_provincia(hl.province)
 ORDER BY 1, 2;

PROMPT ===== FIN =====
SPOOL OFF
