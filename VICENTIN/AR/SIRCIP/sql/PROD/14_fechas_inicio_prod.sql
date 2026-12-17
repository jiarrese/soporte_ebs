/* =====================================================================
   *** VERSION PROD (carpeta sql\PROD) - salida en salidas\PROD - archivo: 14_fechas_inicio_prod.sql ***
   SIRCIP - VICENTIN - 14: Fecha Inicio SIRCIP (lookup JLZZ_STATE_PROVINCE, ATTRIBUTE2) para PROD.
   Adheridas (Nora 25/11/2026): 906 Chaco, 911 La Pampa, 916 Rio Negro, 918 San Juan,
              922 Santiago del Estero, 923 Tierra del Fuego. Mendoza (913) NO.
   Fecha: 2026/12/01. El resto de las provincias queda en NULL.
   Requiere: 02 (TAG 90x) y el DFF del lookup (ATTRIBUTE2) definido.
   Despues: 15_fin_topxx.sql (cierra TOPxx de esas provincias al 30/11/2026).
   Backup: BOLINF.BKP_SIRCIP_PROV_PROD
   Rollback:
     UPDATE fnd_lookup_values v SET (attribute_category, attribute2) = (SELECT b.attribute_category, b.attribute2
       FROM bolinf.bkp_sircip_prov_prod b WHERE b.lookup_type = v.lookup_type AND b.lookup_code = v.lookup_code
        AND b.language = v.language AND b.view_application_id = v.view_application_id AND b.security_group_id = v.security_group_id)
      WHERE v.lookup_type = 'JLZZ_STATE_PROVINCE'; COMMIT;
   Correr con F5 en TOAD (como APPS).
   Salida: D:\soporte_ebs\VICENTIN\AR\SIRCIP\salidas\PROD\14_fechas_inicio_prod.txt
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
SPOOL D:\soporte_ebs\VICENTIN\AR\SIRCIP\salidas\PROD\14_fechas_inicio_prod.txt

PROMPT >>> 1. Backup lookup
CREATE TABLE bolinf.bkp_sircip_prov_prod AS
SELECT * FROM fnd_lookup_values WHERE lookup_type = 'JLZZ_STATE_PROVINCE';
SELECT COUNT(*) filas_backup FROM bolinf.bkp_sircip_prov_prod;

PROMPT >>> 2. PRE: provincias con TAG y fecha actual
SELECT tag jurisdiccion, MAX(meaning) provincia, MAX(attribute2) fecha_actual
  FROM fnd_lookup_values WHERE lookup_type = 'JLZZ_STATE_PROVINCE' AND tag LIKE '9__'
 GROUP BY tag ORDER BY tag;

PROMPT >>> 3. UPDATE fecha inicio 2026/12/01 en las 6 adheridas (resto NULL)
UPDATE fnd_lookup_values v
   SET v.attribute_category = 'JLZZ_STATE_PROVINCE',
       v.attribute2 = CASE WHEN v.tag IN ('906','911','916','918','922','923') THEN '2026/12/01 00:00:00' END,
       v.last_update_date = SYSDATE, v.last_updated_by = 6545
 WHERE v.lookup_type = 'JLZZ_STATE_PROVINCE'
   AND (v.tag IN ('906','911','916','918','922','923') OR v.attribute2 IS NOT NULL);
COMMIT;

PROMPT >>> 4. POST (esperado 906 911 916 918 922 923 con 2026/12/01, el resto vacio)
SELECT tag jurisdiccion, MAX(meaning) provincia, MAX(attribute2) fecha_inicio,
       TO_CHAR(apps.xx_sircip_pkg.fecha_inicio_jur(tag), 'DD/MM/YYYY') fecha_leida_por_proceso
  FROM fnd_lookup_values WHERE lookup_type = 'JLZZ_STATE_PROVINCE' AND tag LIKE '9__'
 GROUP BY tag ORDER BY tag;

PROMPT ===== FIN =====
SPOOL OFF
