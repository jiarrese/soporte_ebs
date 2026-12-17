/* =====================================================================
   *** VERSION PROD (carpeta sql\PROD) - salida en salidas\PROD - archivo: 15_fin_topxx.sql ***
   SIRCIP - VICENTIN (org 83) - PASO 26: Fin de vigencia de las percepciones provinciales (TOPxx)
   que pasan a SIRCIP. Para cada jurisdiccion con "Fecha Inicio SIRCIP" (lookup JLZZ_STATE_PROVINCE,
   ATTRIBUTE2) pone END_DATE_ACTIVE = fecha inicio - 1 en las filas de esa categoria TOPxx de los
   grupos de impuesto (JL_ZZ_AR_TX_GROUPS_ALL). Ej.: Cordoba inicio 01/10/2026 -> TOPCO hasta 30/09/2026.
   Asi Latin Tax deja de calcular la percepcion provincial para facturas posteriores y se conserva el historico.
   Solo toca filas cuya fecha hasta actual es posterior.
   Ademas cierra las excepciones por sucursal de cliente (JL_ZZ_AR_TX_EXC_CUS_ALL) de esas categorias:
     - vigentes en la fecha hasta: END_DATE_ACTIVE = fecha hasta
     - que empiezan despues de la fecha hasta (futuras): se BORRAN (quedan en el backup)
   *** En TEST las fechas de inicio son de prueba: revisar el bloque 1 antes del UPDATE. ***
   Backup: BOLINF.BKP_SIRCIP_TOPEND_20261023
   Backup excepciones: BOLINF.BKP_SIRCIP_EXCEND_20261023
   Rollback excepciones:
     UPDATE jl_zz_ar_tx_exc_cus_all e SET end_date_active = (SELECT b.end_date_active FROM bolinf.bkp_sircip_excend_20261023 b
      WHERE b.exc_cus_id = e.exc_cus_id) WHERE e.exc_cus_id IN (SELECT exc_cus_id FROM bolinf.bkp_sircip_excend_20261023);
     INSERT INTO jl_zz_ar_tx_exc_cus_all SELECT * FROM bolinf.bkp_sircip_excend_20261023 b
      WHERE NOT EXISTS (SELECT 1 FROM jl_zz_ar_tx_exc_cus_all e WHERE e.exc_cus_id = b.exc_cus_id); COMMIT;
   Rollback grupos:
     UPDATE jl_zz_ar_tx_groups_all g SET end_date_active = (SELECT b.end_date_active FROM bolinf.bkp_sircip_topend_20261023 b
      WHERE b.tax_group_record_id = g.tax_group_record_id)
      WHERE g.tax_group_record_id IN (SELECT tax_group_record_id FROM bolinf.bkp_sircip_topend_20261023); COMMIT;
   Salida: D:\soporte_ebs\VICENTIN\AR\SIRCIP\salidas\PROD\sircip_paso26_fin_topxx.txt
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
SPOOL D:\soporte_ebs\VICENTIN\AR\SIRCIP\salidas\PROD\sircip_paso26_fin_topxx.txt

PROMPT >>> 1. Jurisdicciones con fecha de inicio SIRCIP -> categoria provincial y fecha hasta a aplicar
CREATE OR REPLACE VIEW apps.xx_sircip_fin_topxx_v AS
WITH mapa AS (
          SELECT '901' jur, 'TOPCF' categ FROM dual
UNION ALL SELECT '902', 'TOPBA' FROM dual
UNION ALL SELECT '903', 'TOPCA' FROM dual
UNION ALL SELECT '904', 'TOPCO' FROM dual
UNION ALL SELECT '905', 'TOPCR' FROM dual
UNION ALL SELECT '906', 'TOPCC' FROM dual
UNION ALL SELECT '907', 'TOPCH' FROM dual
UNION ALL SELECT '908', 'TOPER' FROM dual
UNION ALL SELECT '909', 'TOPFO' FROM dual
UNION ALL SELECT '910', 'TOPJJ' FROM dual
UNION ALL SELECT '911', 'TOPLP' FROM dual
UNION ALL SELECT '912', 'TOPLR' FROM dual
UNION ALL SELECT '913', 'TOPMN' FROM dual
UNION ALL SELECT '914', 'TOPMI' FROM dual
UNION ALL SELECT '915', 'TOPNQ' FROM dual
UNION ALL SELECT '916', 'TOPRN' FROM dual
UNION ALL SELECT '917', 'TOPSA' FROM dual
UNION ALL SELECT '918', 'TOPSJ' FROM dual
UNION ALL SELECT '919', 'TOPSL' FROM dual
UNION ALL SELECT '920', 'TOPSC' FROM dual
UNION ALL SELECT '921', 'TOPSF' FROM dual
UNION ALL SELECT '922', 'TOPSE' FROM dual
UNION ALL SELECT '923', 'TOPTF' FROM dual
UNION ALL SELECT '924', 'TOPTU' FROM dual)
SELECT m.jur, m.categ, apps.xx_sircip_pkg.fecha_inicio_jur(m.jur) fecha_inicio,
       apps.xx_sircip_pkg.fecha_inicio_jur(m.jur) - 1 fecha_hasta
  FROM mapa m
 WHERE apps.xx_sircip_pkg.fecha_inicio_jur(m.jur) IS NOT NULL;
SELECT jur, categ, fecha_inicio, fecha_hasta FROM apps.xx_sircip_fin_topxx_v ORDER BY jur;

PROMPT >>> 2. PRE: filas de grupos a modificar
SELECT gv.tax_code grupo, c.tax_category, g.tax_group_record_id, g.establishment_type, g.contributor_type,
       g.transaction_nature, g.tax_code, g.start_date_active, g.end_date_active fin_actual, f.fecha_hasta fin_nuevo
  FROM jl_zz_ar_tx_groups_all g, jl_zz_ar_tx_categ_all c, ar_vat_tax_all_b gv, apps.xx_sircip_fin_topxx_v f
 WHERE g.org_id = 83 AND c.tax_category_id = g.tax_category_id AND c.org_id = g.org_id
   AND c.tax_category = f.categ
   AND NVL(g.end_date_active, TO_DATE('31/12/4712','DD/MM/YYYY')) > f.fecha_hasta
   AND gv.vat_tax_id (+) = g.group_tax_id
 ORDER BY 2, 1;

PROMPT >>> 3. Backup
CREATE TABLE bolinf.bkp_sircip_topend_20261023 AS
SELECT g.* FROM jl_zz_ar_tx_groups_all g, jl_zz_ar_tx_categ_all c, apps.xx_sircip_fin_topxx_v f
 WHERE g.org_id = 83 AND c.tax_category_id = g.tax_category_id AND c.org_id = g.org_id
   AND c.tax_category = f.categ
   AND NVL(g.end_date_active, TO_DATE('31/12/4712','DD/MM/YYYY')) > f.fecha_hasta;
SELECT COUNT(*) filas_backup FROM bolinf.bkp_sircip_topend_20261023;

PROMPT >>> 4. UPDATE fecha hasta en grupos
UPDATE jl_zz_ar_tx_groups_all g
   SET g.end_date_active = (SELECT f.fecha_hasta FROM apps.xx_sircip_fin_topxx_v f, jl_zz_ar_tx_categ_all c
                             WHERE c.tax_category_id = g.tax_category_id AND c.org_id = g.org_id AND f.categ = c.tax_category),
       g.last_update_date = SYSDATE,
       g.last_updated_by = 6545
 WHERE g.tax_group_record_id IN (SELECT tax_group_record_id FROM bolinf.bkp_sircip_topend_20261023);
COMMIT;

PROMPT >>> 5. POST: filas de grupos de esas categorias
SELECT gv.tax_code grupo, c.tax_category, g.tax_group_record_id, g.tax_code, g.start_date_active, g.end_date_active
  FROM jl_zz_ar_tx_groups_all g, jl_zz_ar_tx_categ_all c, ar_vat_tax_all_b gv, apps.xx_sircip_fin_topxx_v f
 WHERE g.org_id = 83 AND c.tax_category_id = g.tax_category_id AND c.org_id = g.org_id
   AND c.tax_category = f.categ AND gv.vat_tax_id (+) = g.group_tax_id
 ORDER BY 2, 1;

PROMPT >>> 6. PRE: excepciones por sucursal de esas categorias vigentes despues de la fecha hasta
SELECT c.tax_category, f.fecha_hasta,
       SUM(CASE WHEN e.start_date_active <= f.fecha_hasta THEN 1 ELSE 0 END) a_cerrar,
       SUM(CASE WHEN e.start_date_active > f.fecha_hasta THEN 1 ELSE 0 END) futuras_a_borrar,
       MAX(e.end_date_active) fin_max
  FROM jl_zz_ar_tx_exc_cus_all e, jl_zz_ar_tx_categ_all c, apps.xx_sircip_fin_topxx_v f
 WHERE e.org_id = 83 AND c.tax_category_id = e.tax_category_id AND c.org_id = e.org_id
   AND c.tax_category = f.categ AND NVL(e.end_date_active, TO_DATE('31/12/4712','DD/MM/YYYY')) > f.fecha_hasta
 GROUP BY c.tax_category, f.fecha_hasta ORDER BY 1;

PROMPT >>> 7. Backup excepciones
CREATE TABLE bolinf.bkp_sircip_excend_20261023 AS
SELECT e.* FROM jl_zz_ar_tx_exc_cus_all e, jl_zz_ar_tx_categ_all c, apps.xx_sircip_fin_topxx_v f
 WHERE e.org_id = 83 AND c.tax_category_id = e.tax_category_id AND c.org_id = e.org_id
   AND c.tax_category = f.categ AND NVL(e.end_date_active, TO_DATE('31/12/4712','DD/MM/YYYY')) > f.fecha_hasta;
SELECT COUNT(*) filas_backup FROM bolinf.bkp_sircip_excend_20261023;

PROMPT >>> 8. UPDATE fecha hasta en excepciones vigentes
UPDATE jl_zz_ar_tx_exc_cus_all e
   SET e.end_date_active = (SELECT f.fecha_hasta FROM apps.xx_sircip_fin_topxx_v f, jl_zz_ar_tx_categ_all c
                             WHERE c.tax_category_id = e.tax_category_id AND c.org_id = e.org_id AND f.categ = c.tax_category),
       e.last_update_date = SYSDATE,
       e.last_updated_by = 6545
 WHERE e.exc_cus_id IN (SELECT b.exc_cus_id FROM bolinf.bkp_sircip_excend_20261023 b, jl_zz_ar_tx_categ_all c, apps.xx_sircip_fin_topxx_v f
                         WHERE c.tax_category_id = b.tax_category_id AND c.org_id = b.org_id AND f.categ = c.tax_category
                           AND b.start_date_active <= f.fecha_hasta);

PROMPT >>> 9. DELETE excepciones futuras (empiezan despues de la fecha hasta)
DELETE FROM jl_zz_ar_tx_exc_cus_all e
 WHERE e.exc_cus_id IN (SELECT b.exc_cus_id FROM bolinf.bkp_sircip_excend_20261023 b, jl_zz_ar_tx_categ_all c, apps.xx_sircip_fin_topxx_v f
                         WHERE c.tax_category_id = b.tax_category_id AND c.org_id = b.org_id AND f.categ = c.tax_category
                           AND b.start_date_active > f.fecha_hasta);
COMMIT;

PROMPT >>> 10. POST: excepciones de esas categorias vigentes despues de la fecha hasta (esperado 0 filas)
SELECT c.tax_category, COUNT(*) excepciones
  FROM jl_zz_ar_tx_exc_cus_all e, jl_zz_ar_tx_categ_all c, apps.xx_sircip_fin_topxx_v f
 WHERE e.org_id = 83 AND c.tax_category_id = e.tax_category_id AND c.org_id = e.org_id
   AND c.tax_category = f.categ AND NVL(e.end_date_active, TO_DATE('31/12/4712','DD/MM/YYYY')) > f.fecha_hasta
 GROUP BY c.tax_category ORDER BY 1;

DROP VIEW apps.xx_sircip_fin_topxx_v;

PROMPT ===== FIN =====
SPOOL OFF
