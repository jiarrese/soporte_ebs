/* =====================================================================
   SIRCIP - BUYANOR - PASO 10 (SOLO TEST (host ebsdbbuytest)): fecha de inicio SIRCIP por provincia
   Carga ATTRIBUTE2 (formato canonico FND) = 2026/10/01 en las jurisdicciones
   adheridas segun el padron de prueba (campo 7 = 1/2/3):
   903,904,906,907,910,911,912,913,914,915,916,917,918,920,922,923
   (CABA, Bs As, Corrientes, Entre Rios, Formosa, San Luis, Santa Fe y Tucuman quedan sin fecha).
   El segmento DFF "Fecha Inicio SIRCIP" (ATTRIBUTE2, FND_STANDARD_DATE) se define por
   pantalla; el proceso lee ATTRIBUTE2 aunque el segmento aun no exista.
   Backup: BOLINF.BKP_JLZZ_PROV_ATT2_20261022
   Rollback: UPDATE fnd_lookup_values SET attribute2 = NULL WHERE lookup_type = 'JLZZ_STATE_PROVINCE'; COMMIT;
   Salida: D:\soporte_ebs\BUYANOR\AR\SIRCIP\salidas\sircip_paso10_fecha_inicio_test.txt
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
SPOOL D:\soporte_ebs\BUYANOR\AR\SIRCIP\salidas\sircip_paso10_fecha_inicio_test.txt

PROMPT >>> 0. Instancia (debe ser host ebsdbbuytest)
SELECT applications_system_name instancia_ebs FROM fnd_product_groups;
SELECT instance_name, host_name FROM v$instance;

PROMPT >>> 1. Backup
CREATE TABLE bolinf.bkp_jlzz_prov_att2_20261022 AS
SELECT * FROM fnd_lookup_values WHERE lookup_type = 'JLZZ_STATE_PROVINCE';

PROMPT >>> 2. UPDATE ATTRIBUTE2 (solo si el host es ebsdbbuytest = TEST)
UPDATE fnd_lookup_values v
   SET v.attribute_category = NVL(v.attribute_category, 'JLZZ_STATE_PROVINCE'),
       v.attribute2 = '2026/10/01 00:00:00',
       v.last_update_date = SYSDATE, v.last_updated_by = 6545
 WHERE v.lookup_type = 'JLZZ_STATE_PROVINCE'
   AND v.tag IN ('903','904','906','907','910','911','912','913','914','915','916','917','918','920','922','923')
   AND (SELECT host_name FROM v$instance) = 'ebsdbbuytest.ebsdomain.com';
COMMIT;

PROMPT >>> 3. POST: fecha de inicio por jurisdiccion (segun el paquete)
SELECT tag jurisdiccion, MAX(meaning) provincia, MAX(attribute2) attribute2,
       apps.xx_sircip_pkg.fecha_inicio_jur(tag) fecha_inicio
  FROM fnd_lookup_values
 WHERE lookup_type = 'JLZZ_STATE_PROVINCE' AND tag LIKE '9__' AND language = 'US'
 GROUP BY tag ORDER BY tag;

PROMPT ===== FIN =====
SPOOL OFF
