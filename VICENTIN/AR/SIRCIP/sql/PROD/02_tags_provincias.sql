/* =====================================================================
   *** VERSION PROD (carpeta sql\PROD) - salida en salidas\PROD - archivo: 02_tags_provincias.sql ***
   SIRCIP - Vicentin - PASO 2: Completar codigo de jurisdiccion CM (TAG)
   en lookup JLZZ_STATE_PROVINCE (solo donde TAG esta vacio, todos los idiomas)
   Backup: BOLINF.BKP_JLZZ_STATE_PROV_20261021
   Correr con F5 en TOAD. Salida:
   D:\soporte_ebs\VICENTIN\AR\SIRCIP\salidas\PROD\sircip_paso2_tags_provincias.txt
   Rollback (si hiciera falta):
     UPDATE fnd_lookup_values v SET tag = (SELECT b.tag FROM bolinf.bkp_jlzz_state_prov_20261021 b
      WHERE b.lookup_type = v.lookup_type AND b.lookup_code = v.lookup_code AND b.language = v.language
        AND b.security_group_id = v.security_group_id AND b.view_application_id = v.view_application_id)
      WHERE v.lookup_type = 'JLZZ_STATE_PROVINCE'; COMMIT;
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
SPOOL D:\soporte_ebs\VICENTIN\AR\SIRCIP\salidas\PROD\sircip_paso2_tags_provincias.txt

PROMPT >>> 1. Backup
CREATE TABLE bolinf.bkp_jlzz_state_prov_20261021 AS
SELECT * FROM fnd_lookup_values WHERE lookup_type = 'JLZZ_STATE_PROVINCE';
SELECT COUNT(*) filas_backup FROM bolinf.bkp_jlzz_state_prov_20261021;

PROMPT >>> 2. PRE: codigos sin TAG
SELECT language, lookup_code, meaning, tag FROM fnd_lookup_values
 WHERE lookup_type = 'JLZZ_STATE_PROVINCE' AND tag IS NULL
   AND lookup_code NOT IN ('EX','EXPORTACION')
 ORDER BY lookup_code, language;

PROMPT >>> 3. UPDATE: TAG = codigo de jurisdiccion Convenio Multilateral
UPDATE fnd_lookup_values v
   SET v.tag = DECODE(v.lookup_code,
                      '05','907',  '10','910',  '11','911',  '12','912',
                      '15','915',  '19','919',  '20','920',  '23','923',
                      '110','910', '121','921'),
       v.last_update_date = SYSDATE,
       v.last_updated_by  = 6545
 WHERE v.lookup_type = 'JLZZ_STATE_PROVINCE'
   AND v.tag IS NULL
   AND v.lookup_code IN ('05','10','11','12','15','19','20','23','110','121');

PROMPT >>> 4. POST: lookup completo (cada codigo debe tener el mismo TAG en ESA y US)
SELECT lookup_code, MAX(meaning) provincia,
       MAX(DECODE(language,'ESA',tag)) tag_esa, MAX(DECODE(language,'US',tag)) tag_us,
       COUNT(DISTINCT NVL(tag,'-')) distintos
  FROM fnd_lookup_values
 WHERE lookup_type = 'JLZZ_STATE_PROVINCE'
 GROUP BY lookup_code
 ORDER BY LPAD(lookup_code, 12);

COMMIT;

PROMPT ===== FIN =====
SPOOL OFF
