/* =====================================================================
   *** VERSION PROD (carpeta sql\PROD) - salida en salidas\PROD - archivo: 06_clases_diagnostico.sql ***
   SIRCIP - VICENTIN (org 83) - 06: Clases de contribuyente usadas en sitios de entrega activos de las
   6 provincias adheridas: que valor tienen hoy en TOPCC / TOPSF / otras TOPxx y en TOPSI.
   Sirve para decidir a que clases se les carga TOPSI (y con que valor) en la pantalla de clases.
   Regla: si la clase percibe hoy (DEFAULT / valor que calcula) -> TOPSI = DEFAULT;
          si es exenta / no alcanzada (EXCLUDED, EXEMPT, END CONSUMER...) -> no cargar TOPSI.
   Solo SELECT. Correr con F5 en TOAD.
   Salida: D:\soporte_ebs\VICENTIN\AR\SIRCIP\salidas\PROD\06_clases_diagnostico.txt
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
SPOOL D:\soporte_ebs\VICENTIN\AR\SIRCIP\salidas\PROD\06_clases_diagnostico.txt

PROMPT >>> 1. Clases usadas en sitios SHIP_TO activos de provincias adheridas y su valor por categoria TOP
WITH sitios AS (
  SELECT hcas.global_attribute8 clase, COUNT(DISTINCT hcas.cust_acct_site_id) sitios
    FROM hz_cust_acct_sites_all hcas, hz_cust_site_uses_all hcsu, hz_party_sites hps, hz_locations hl
   WHERE hcas.org_id = 83 AND hcas.status = 'A' AND hcas.global_attribute8 IS NOT NULL
     AND hcsu.cust_acct_site_id = hcas.cust_acct_site_id AND hcsu.site_use_code = 'SHIP_TO' AND hcsu.status = 'A'
     AND hps.party_site_id = hcas.party_site_id AND hl.location_id = hps.location_id
     AND UPPER(CONVERT(hl.province, 'US7ASCII')) IN ('CHACO', 'LA PAMPA', 'RIO NEGRO', 'SAN JUAN',
                                                     'SANTIAGO DEL ESTERO', 'S.DEL ESTERO', 'TIERRA DEL FUEGO')
   GROUP BY hcas.global_attribute8),
vals AS (
  SELECT a.tax_attr_class_code clase, c.tax_category, a.tax_attribute_value valor
    FROM jl_zz_ar_tx_att_cls_all a, jl_zz_ar_tx_categ_all c
   WHERE a.tax_attr_class_type = 'CONTRIBUTOR_CLASS' AND a.org_id = 83 AND a.enabled_flag = 'Y'
     AND c.tax_category_id = a.tax_category_id AND c.org_id = a.org_id AND c.tax_category LIKE 'TOP%')
SELECT s.clase, s.sitios,
       MAX(DECODE(v.tax_category, 'TOPCC', v.valor)) topcc,
       MAX(DECODE(v.tax_category, 'TOPSF', v.valor)) topsf,
       MAX(DECODE(v.tax_category, 'TOPSI', v.valor)) topsi,
       LISTAGG(CASE WHEN v.tax_category NOT IN ('TOPCC', 'TOPSF', 'TOPSI') THEN v.tax_category || '=' || v.valor END, ', ')
         WITHIN GROUP (ORDER BY v.tax_category) otras_top
  FROM sitios s, vals v
 WHERE v.clase (+) = s.clase
 GROUP BY s.clase, s.sitios
 ORDER BY 2 DESC;

PROMPT >>> 2. Valores posibles de TOPCC (para interpretar la columna TOPCC)
SELECT a.tax_attribute_name, a.tax_attribute_value, a.default_to_class
  FROM jl_zz_ar_tx_att_val_all a, jl_zz_ar_tx_categ_all c
 WHERE c.tax_category = 'TOPCC' AND c.org_id = 83 AND a.tax_category_id = c.tax_category_id AND a.org_id = c.org_id
 ORDER BY 1, 2;

PROMPT ===== FIN =====
SPOOL OFF
