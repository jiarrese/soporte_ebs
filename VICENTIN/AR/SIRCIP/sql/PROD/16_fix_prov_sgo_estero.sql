/* =====================================================================
   *** VERSION PROD (carpeta sql\PROD) - salida en salidas\PROD - archivo: 16_fix_prov_sgo_estero.sql ***
   SIRCIP - VICENTIN (org 83) - PASO 38: Correccion de la provincia "S.DEL ESTERO" / "SANTIANGO DEL ESTERO"
   en HZ_LOCATIONS de las direcciones usadas por sitios de clientes de Vicentin (org 83).
   Se reemplaza por el texto de provincia mas usado hoy en Santiago del Estero (el que el lookup
   JLZZ_STATE_PROVINCE reconoce como jurisdiccion 922), asi el Proceso de Padron SIRCIP las toma.
   Nota: una location puede estar compartida con sitios de otras OU; la correccion aplica a la direccion.
   Backup: BOLINF.BKP_SIRCIP_LOC_SDE_20261125
   Rollback:
     UPDATE hz_locations l SET (province, last_update_date, last_updated_by) = (SELECT b.province, b.last_update_date, b.last_updated_by
      FROM bolinf.bkp_sircip_loc_sde_20261125 b WHERE b.location_id = l.location_id)
      WHERE l.location_id IN (SELECT location_id FROM bolinf.bkp_sircip_loc_sde_20261125); COMMIT;
   Despues: correr de nuevo el Proceso de Padron 202612 en borrador y el paso 37.
   Correr con F5 en TOAD (como APPS).
   Salida: D:\soporte_ebs\VICENTIN\AR\SIRCIP\salidas\PROD\sircip_paso38_fix_prov_sgo_estero.txt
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
SET SERVEROUTPUT ON SIZE UNLIMITED
WHENEVER SQLERROR CONTINUE
SPOOL D:\soporte_ebs\VICENTIN\AR\SIRCIP\salidas\PROD\sircip_paso38_fix_prov_sgo_estero.txt

PROMPT >>> 1. PRE: textos de provincia que hoy dan jurisdiccion 922 (sitios org 83) - el mas usado es el valor correcto
SELECT hl.province, COUNT(DISTINCT s.cust_acct_site_id) sitios
  FROM hz_cust_acct_sites_all s, hz_party_sites ps, hz_locations hl
 WHERE s.org_id = 83 AND ps.party_site_id = s.party_site_id AND hl.location_id = ps.location_id
   AND apps.xx_sircip_pkg.jurisdiccion_provincia(hl.province) = '922'
 GROUP BY hl.province ORDER BY 2 DESC;

PROMPT >>> 2. PRE: direcciones a corregir (usadas por sitios de org 83)
SELECT hl.province, COUNT(DISTINCT hl.location_id) locations,
       COUNT(DISTINCT s.cust_acct_site_id) sitios_org83
  FROM hz_cust_acct_sites_all s, hz_party_sites ps, hz_locations hl
 WHERE s.org_id = 83 AND ps.party_site_id = s.party_site_id AND hl.location_id = ps.location_id
   AND UPPER(TRIM(hl.province)) IN ('S.DEL ESTERO', 'SANTIANGO DEL ESTERO')
 GROUP BY hl.province;

PROMPT >>> 3. Backup
CREATE TABLE bolinf.bkp_sircip_loc_sde_20261125 AS
SELECT hl.location_id, hl.province, hl.state, hl.city, hl.address1, hl.last_update_date, hl.last_updated_by
  FROM hz_locations hl
 WHERE hl.location_id IN (SELECT ps.location_id
                            FROM hz_cust_acct_sites_all s, hz_party_sites ps
                           WHERE s.org_id = 83 AND ps.party_site_id = s.party_site_id)
   AND UPPER(TRIM(hl.province)) IN ('S.DEL ESTERO', 'SANTIANGO DEL ESTERO');
SELECT COUNT(*) locations_backup FROM bolinf.bkp_sircip_loc_sde_20261125;

PROMPT >>> 4. UPDATE province al texto correcto de Santiago del Estero
DECLARE
  v_val  hz_locations.province%TYPE;
  v_n    NUMBER;
BEGIN
  SELECT province INTO v_val FROM (
    SELECT hl.province, COUNT(*) n
      FROM hz_cust_acct_sites_all s, hz_party_sites ps, hz_locations hl
     WHERE s.org_id = 83 AND ps.party_site_id = s.party_site_id AND hl.location_id = ps.location_id
       AND apps.xx_sircip_pkg.jurisdiccion_provincia(hl.province) = '922'
     GROUP BY hl.province ORDER BY 2 DESC) WHERE ROWNUM = 1;
  UPDATE hz_locations l
     SET l.province = v_val, l.last_update_date = SYSDATE, l.last_updated_by = 6545
   WHERE l.location_id IN (SELECT location_id FROM bolinf.bkp_sircip_loc_sde_20261125);
  v_n := SQL%ROWCOUNT;
  COMMIT;
  dbms_output.put_line('Valor usado: [' || v_val || '] - locations actualizadas: ' || v_n);
EXCEPTION
  WHEN OTHERS THEN
    ROLLBACK;
    dbms_output.put_line('ERROR: ' || SQLERRM);
END;
/

PROMPT >>> 5. POST: textos que dan 922 (los corregidos deben sumarse al valor correcto)
SELECT hl.province, COUNT(DISTINCT s.cust_acct_site_id) sitios
  FROM hz_cust_acct_sites_all s, hz_party_sites ps, hz_locations hl
 WHERE s.org_id = 83 AND ps.party_site_id = s.party_site_id AND hl.location_id = ps.location_id
   AND apps.xx_sircip_pkg.jurisdiccion_provincia(hl.province) = '922'
 GROUP BY hl.province ORDER BY 2 DESC;

PROMPT >>> 6. POST: quedan direcciones con el texto viejo (esperado 0)
SELECT COUNT(*) quedan
  FROM hz_cust_acct_sites_all s, hz_party_sites ps, hz_locations hl
 WHERE s.org_id = 83 AND ps.party_site_id = s.party_site_id AND hl.location_id = ps.location_id
   AND UPPER(TRIM(hl.province)) IN ('S.DEL ESTERO', 'SANTIANGO DEL ESTERO');

PROMPT ===== FIN =====
SPOOL OFF
