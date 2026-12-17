/* =====================================================================
   SIRCIP - VICENTIN (org 83) - PASO 42: Diagnostico - en el ultimo borrador todo lo adherido
   quedo con jurisdiccion 906. Revisa lookup (TAG / fecha) y la funcion por provincia. Solo SELECT.
   Correr con F5 en TOAD.
   Salida: D:\soporte_ebs\VICENTIN\AR\SIRCIP\salidas\sircip_paso42_diag_jurisdiccion.txt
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
SPOOL D:\soporte_ebs\VICENTIN\AR\SIRCIP\salidas\sircip_paso42_diag_jurisdiccion.txt

PROMPT >>> 1. Lookup JLZZ_STATE_PROVINCE completo (codigo, idioma, meaning, description, tag, fecha)
SELECT lookup_code, language, meaning, description, tag, attribute_category, attribute2, enabled_flag,
       TO_CHAR(last_update_date, 'DD/MM/YY HH24:MI') actualizado, last_updated_by
  FROM fnd_lookup_values WHERE lookup_type = 'JLZZ_STATE_PROVINCE'
 ORDER BY LPAD(lookup_code, 12), language;

PROMPT >>> 2. Funcion jurisdiccion_provincia para cada texto de provincia de sitios org 83 (top 40)
SELECT * FROM (
SELECT hl.province, apps.xx_sircip_pkg.jurisdiccion_provincia(hl.province) jur,
       TO_CHAR(apps.xx_sircip_pkg.fecha_inicio_jur(apps.xx_sircip_pkg.jurisdiccion_provincia(hl.province)), 'DD/MM/YYYY') fecha_inicio,
       COUNT(*) sitios
  FROM hz_cust_acct_sites_all s, hz_party_sites ps, hz_locations hl
 WHERE s.org_id = 83 AND ps.party_site_id = s.party_site_id AND hl.location_id = ps.location_id
 GROUP BY hl.province ORDER BY 4 DESC) WHERE ROWNUM <= 40;

PROMPT >>> 3. Ultimo borrador: provincia del sitio vs jurisdiccion grabada en el log (solo adheridas)
SELECT hl.province, l.jurisdiccion, COUNT(*) sitios
  FROM xx_sircip_log l, hz_cust_acct_sites_all s, hz_party_sites ps, hz_locations hl
 WHERE l.request_id = (SELECT MAX(request_id) FROM xx_sircip_log WHERE proceso = 'PADRON')
   AND l.address_id = s.cust_acct_site_id AND ps.party_site_id = s.party_site_id AND hl.location_id = ps.location_id
   AND l.jurisdiccion IN ('906', '911', '916', '918', '922', '923')
 GROUP BY hl.province, l.jurisdiccion ORDER BY 3 DESC;

PROMPT ===== FIN =====
SPOOL OFF
