/* =====================================================================
   SIRCIP - VICENTIN (org 83) - PASO 28: Sitios SIN_JURISDICCION de la ultima corrida del padron,
   agrupados por texto de provincia (para mapear o corregir con Nora). Solo SELECT.
   Correr con F5 en TOAD.
   Salida: D:\soporte_ebs\VICENTIN\AR\SIRCIP\salidas\sircip_paso28_sin_jurisdiccion.txt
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
SPOOL D:\soporte_ebs\VICENTIN\AR\SIRCIP\salidas\sircip_paso28_sin_jurisdiccion.txt

PROMPT >>> 1. SIN_JURISDICCION por texto de provincia (ultima corrida del proceso de padron)
SELECT TRIM(SUBSTR(l.mensaje, INSTR(l.mensaje, 'lookup:') + 8)) provincia_texto,
       COUNT(*) sitios, COUNT(DISTINCT l.cuit) cuits
  FROM xx_sircip_log l
 WHERE l.accion = 'SIN_JURISDICCION'
   AND l.request_id = (SELECT MAX(request_id) FROM xx_sircip_log WHERE proceso = 'PADRON')
 GROUP BY TRIM(SUBSTR(l.mensaje, INSTR(l.mensaje, 'lookup:') + 8))
 ORDER BY 2 DESC;

PROMPT >>> 2. Textos de provincia en HZ_LOCATIONS de sitios activos de org 83 que no matchean el lookup
SELECT lo.province provincia_texto, COUNT(DISTINCT cas.cust_acct_site_id) sitios
  FROM hz_cust_acct_sites_all cas, hz_party_sites ps, hz_locations lo
 WHERE cas.org_id = 83
   AND cas.status = 'A'
   AND ps.party_site_id = cas.party_site_id
   AND lo.location_id = ps.location_id
   AND apps.xx_sircip_pkg.jurisdiccion_provincia(lo.province) IS NULL
 GROUP BY lo.province
 ORDER BY 2 DESC;

PROMPT ===== FIN =====
SPOOL OFF
