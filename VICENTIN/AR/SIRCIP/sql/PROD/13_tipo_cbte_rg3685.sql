/* =====================================================================
   *** VERSION PROD (carpeta sql\PROD) - salida en salidas\PROD - archivo: 13_tipo_cbte_rg3685.sql ***
   SIRCIP - VICENTIN - PASO 18: Carga del tipo de comprobante SIRCIP (DDJJ campo 8)
   en el DFF del value set XX_AP_TIPO_DOC_VENTAS_RG3685 (ATTRIBUTE1, contexto = nombre del value set).
   Requiere el contexto XX_AP_TIPO_DOC_VENTAS_RG3685 definido (paso 17 = OK).
   Solo carga los codigos seguros; 034, 038, 060, 081, 083, 110, 115, 332 quedan vacios (definir con Nora).
   Backup: BOLINF.BKP_SIRCIP_RG3685_20261022
   Rollback:
     UPDATE fnd_flex_values v SET (value_category, attribute1) =
       (SELECT b.value_category, b.attribute1 FROM bolinf.bkp_sircip_rg3685_20261022 b WHERE b.flex_value_id = v.flex_value_id)
      WHERE v.flex_value_id IN (SELECT flex_value_id FROM bolinf.bkp_sircip_rg3685_20261022); COMMIT;
   Salida: D:\soporte_ebs\VICENTIN\AR\SIRCIP\salidas\PROD\sircip_paso18_tipo_cbte_rg3685.txt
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
SPOOL D:\soporte_ebs\VICENTIN\AR\SIRCIP\salidas\PROD\sircip_paso18_tipo_cbte_rg3685.txt

PROMPT >>> 0. Contexto definido en el DFF (esperado 1 fila)
SELECT descriptive_flex_context_code, enabled_flag FROM fnd_descr_flex_contexts
 WHERE descriptive_flexfield_name = 'FND_FLEX_VALUES' AND descriptive_flex_context_code = 'XX_AP_TIPO_DOC_VENTAS_RG3685';

PROMPT >>> 1. Backup
CREATE TABLE bolinf.bkp_sircip_rg3685_20261022 AS
SELECT fv.* FROM fnd_flex_values fv, fnd_flex_value_sets fvs
 WHERE fvs.flex_value_set_name = 'XX_AP_TIPO_DOC_VENTAS_RG3685' AND fv.flex_value_set_id = fvs.flex_value_set_id;
SELECT COUNT(*) filas_backup FROM bolinf.bkp_sircip_rg3685_20261022;

PROMPT >>> 2. UPDATE tipo SIRCIP por codigo AFIP
UPDATE fnd_flex_values fv
   SET fv.value_category = 'XX_AP_TIPO_DOC_VENTAS_RG3685',
       fv.attribute1 = CASE
                         WHEN fv.flex_value IN ('001', '006', '201', '206', '211') THEN '1'
                         WHEN fv.flex_value IN ('002', '202', '207', '212')        THEN '2'
                         WHEN fv.flex_value IN ('003', '203', '208', '213')        THEN '102'
                         WHEN fv.flex_value = '004'                                THEN '3'
                         WHEN fv.flex_value = '005'                                THEN '4'
                         WHEN fv.flex_value = '019'                                THEN '5'
                         WHEN fv.flex_value = '020'                                THEN '6'
                         WHEN fv.flex_value = '021'                                THEN '106'
                         WHEN fv.flex_value IN ('033', '063', '186', '331')        THEN '7'
                       END,
       fv.last_update_date = SYSDATE,
       fv.last_updated_by = 6545
 WHERE fv.flex_value_set_id = (SELECT flex_value_set_id FROM fnd_flex_value_sets
                                WHERE flex_value_set_name = 'XX_AP_TIPO_DOC_VENTAS_RG3685')
   AND fv.flex_value IN ('001','006','201','206','211','002','202','207','212','003','203','208','213',
                         '004','005','019','020','021','033','063','186','331');
COMMIT;

PROMPT >>> 3. POST: mapeo completo (vacios = a definir con Nora)
SELECT fv.flex_value codigo_afip, fvt.description, fv.value_category contexto, fv.attribute1 tipo_sircip
  FROM fnd_flex_value_sets fvs, fnd_flex_values fv, fnd_flex_values_tl fvt
 WHERE fvs.flex_value_set_name = 'XX_AP_TIPO_DOC_VENTAS_RG3685'
   AND fv.flex_value_set_id = fvs.flex_value_set_id
   AND fvt.flex_value_id = fv.flex_value_id AND fvt.language = 'ESA'
 ORDER BY fv.flex_value;

PROMPT >>> 4. Prueba funcion del paquete (esperado FA=1 NDA=2 NCA=102 FB=1 FE=5 NCE=106)
SELECT apps.xx_sircip_pkg.tipo_cbte('INV','A') fa, apps.xx_sircip_pkg.tipo_cbte('DM','A') nda,
       apps.xx_sircip_pkg.tipo_cbte('CM','A') nca, apps.xx_sircip_pkg.tipo_cbte('INV','B') fb,
       apps.xx_sircip_pkg.tipo_cbte('INV','E') fe, apps.xx_sircip_pkg.tipo_cbte('CM','E') nce
  FROM dual;

PROMPT ===== FIN =====
SPOOL OFF
