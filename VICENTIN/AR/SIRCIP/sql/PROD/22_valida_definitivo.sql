/* =====================================================================
   *** VERSION PROD (carpeta sql\PROD) - salida en salidas\PROD - archivo: 22_valida_definitivo.sql ***
   SIRCIP - VICENTIN (org 83) - PASO 39: Validacion del Proceso de Padron definitivo (borrador = N).
   Cruza el log de la ultima corrida con las excepciones TOPSI grabadas. Solo SELECT.
   Correr con F5 en TOAD.
   Salida: D:\soporte_ebs\VICENTIN\AR\SIRCIP\salidas\PROD\sircip_paso39_valida_definitivo.txt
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
SPOOL D:\soporte_ebs\VICENTIN\AR\SIRCIP\salidas\PROD\sircip_paso39_valida_definitivo.txt

PROMPT >>> 1. Ultima corrida del concurrente (esperado: periodo 202612, borrador N, completado)
SELECT * FROM (
SELECT r.request_id, TO_CHAR(r.actual_start_date, 'DD/MM HH24:MI') inicio, TO_CHAR(r.actual_completion_date, 'DD/MM HH24:MI') fin,
       r.phase_code, r.status_code, r.argument_text, SUBSTR(r.completion_text, 1, 200) resultado
  FROM fnd_concurrent_requests r, fnd_concurrent_programs p
 WHERE p.concurrent_program_name = 'XXARSIRCIPPAD'
   AND r.concurrent_program_id = p.concurrent_program_id AND r.program_application_id = p.application_id
 ORDER BY r.request_id DESC) WHERE ROWNUM <= 3;

PROMPT >>> 2. Log de la ultima corrida por accion (esperado: INSERTA / EXTIENDE / ACTUALIZA, sin BORRADOR_ ni ERROR)
SELECT l.nivel, l.accion, COUNT(*) cantidad
  FROM xx_sircip_log l
 WHERE l.request_id = (SELECT MAX(request_id) FROM xx_sircip_log WHERE proceso = 'PADRON')
 GROUP BY l.nivel, l.accion ORDER BY 1, 2;

PROMPT >>> 3. Excepciones TOPSI vigentes en diciembre por jurisdiccion del sitio (esperado 6 jurisdicciones, sin 913)
SELECT apps.xx_sircip_pkg.jurisdiccion_provincia(hl.province) jurisdiccion,
       COUNT(*) excepciones, MIN(e.start_date_active) desde, MAX(e.end_date_active) hasta,
       SUM(CASE WHEN e.attribute3 IS NULL AND e.tax_code NOT LIKE 'SIRCIP NI%' THEN 1 ELSE 0 END) sin_sede,
       SUM(CASE WHEN e.attribute4 IS NULL AND e.tax_code NOT LIKE 'SIRCIP NI%' THEN 1 ELSE 0 END) sin_crc
  FROM jl_zz_ar_tx_exc_cus_all e, jl_zz_ar_tx_categ_all c, hz_cust_acct_sites_all s, hz_party_sites ps, hz_locations hl
 WHERE e.org_id = 83 AND c.tax_category_id = e.tax_category_id AND c.org_id = e.org_id AND c.tax_category = 'TOPSI'
   AND TO_DATE('15/12/2026','DD/MM/YYYY') BETWEEN e.start_date_active AND NVL(e.end_date_active, TO_DATE('31/12/4712','DD/MM/YYYY'))
   AND s.cust_acct_site_id = e.address_id AND ps.party_site_id = s.party_site_id AND hl.location_id = ps.location_id
 GROUP BY apps.xx_sircip_pkg.jurisdiccion_provincia(hl.province)
 ORDER BY 1;

PROMPT >>> 4. Cruce log vs tabla: sitios del log sin excepcion vigente en diciembre (esperado 0 filas)
SELECT l.address_id, l.cuit, l.jurisdiccion, l.tax_code, l.accion
  FROM xx_sircip_log l
 WHERE l.request_id = (SELECT MAX(request_id) FROM xx_sircip_log WHERE proceso = 'PADRON')
   AND l.tax_code IS NOT NULL
   AND NOT EXISTS (SELECT 1 FROM jl_zz_ar_tx_exc_cus_all e, jl_zz_ar_tx_categ_all c
                    WHERE e.org_id = 83 AND e.address_id = l.address_id
                      AND c.tax_category_id = e.tax_category_id AND c.org_id = e.org_id AND c.tax_category = 'TOPSI'
                      AND e.tax_code = l.tax_code
                      AND TO_DATE('15/12/2026','DD/MM/YYYY') BETWEEN e.start_date_active AND NVL(e.end_date_active, TO_DATE('31/12/4712','DD/MM/YYYY')))
   AND ROWNUM <= 50;

PROMPT >>> 5. Sitios con mas de una excepcion TOPSI vigente en diciembre (esperado 0 filas)
SELECT e.address_id, COUNT(*) excepciones
  FROM jl_zz_ar_tx_exc_cus_all e, jl_zz_ar_tx_categ_all c
 WHERE e.org_id = 83 AND c.tax_category_id = e.tax_category_id AND c.org_id = e.org_id AND c.tax_category = 'TOPSI'
   AND TO_DATE('15/12/2026','DD/MM/YYYY') BETWEEN e.start_date_active AND NVL(e.end_date_active, TO_DATE('31/12/4712','DD/MM/YYYY'))
 GROUP BY e.address_id HAVING COUNT(*) > 1;

PROMPT >>> 6. Muestra: 10 excepciones de Santiago del Estero con el padron (letra, sede, CRC, estado 922)
WITH ex AS (
  SELECT e.address_id, e.tax_code, e.attribute3 sede, e.attribute4 crc, s.cust_account_id
    FROM jl_zz_ar_tx_exc_cus_all e, jl_zz_ar_tx_categ_all c, hz_cust_acct_sites_all s, hz_party_sites ps, hz_locations hl
   WHERE e.org_id = 83 AND c.tax_category_id = e.tax_category_id AND c.org_id = e.org_id AND c.tax_category = 'TOPSI'
     AND e.start_date_active = TO_DATE('01/12/2026','DD/MM/YYYY')
     AND s.cust_acct_site_id = e.address_id AND ps.party_site_id = s.party_site_id AND hl.location_id = ps.location_id
     AND UPPER(hl.province) = 'SANTIAGO DEL ESTERO'
     AND ROWNUM <= 10)
SELECT hp.party_name, hp.jgzz_fiscal_code || hca.global_attribute12 cuit, ex.address_id, ex.tax_code,
       p.letra, SUBSTR(p.campo7, 3, 1) estado_922, ex.sede, ex.crc, p.jurisdiccion_sede padron_sede, p.crc padron_crc
  FROM ex, hz_cust_accounts_all hca, hz_parties hp, bolinf.xx_sircip_padron p
 WHERE hca.cust_account_id = ex.cust_account_id AND hp.party_id = hca.party_id
   AND p.periodo (+) = '202612' AND p.cuit (+) = hp.jgzz_fiscal_code || hca.global_attribute12;

PROMPT ===== FIN =====
SPOOL OFF
