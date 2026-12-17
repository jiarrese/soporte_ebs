/* =====================================================================
   SIRCIP - BUYANOR (org 824) - PASO 6: Validacion del setup (solo SELECT)
   Correr despues del setup funcional (categoria TOPSI, codigos, DFF,
   grupos de impuesto) y antes de correr el concurrente de padron.
   Salida: D:\soporte_ebs\BUYANOR\AR\SIRCIP\salidas\sircip_paso6_validacion_setup.txt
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
SPOOL D:\soporte_ebs\BUYANOR\AR\SIRCIP\salidas\sircip_paso6_validacion_setup.txt

PROMPT >>> 1. Categoria TOPSI vs TOPSF (deben coincidir salvo nombres de atributos)
SELECT tax_category_id, tax_category, description, threshold_check_level, threshold_check_grp_by,
       min_amount, min_taxable_basis, org_tax_attribute, cus_tax_attribute, txn_tax_attribute,
       mandatory_in_class, tax_rule_set, tax_authority_code, tax_code, print_flag, end_date_active
  FROM jl_zz_ar_tx_categ_all
 WHERE org_id = 824 AND tax_category IN ('TOPSF', 'TOPSI')
 ORDER BY tax_category;

PROMPT >>> 2. Codigos de impuesto esperados vs existentes (FALTA / TASA_MAL = corregir)
WITH cat AS (SELECT tax_category_id FROM jl_zz_ar_tx_categ_all WHERE org_id = 824 AND tax_category = 'TOPSI'),
esp AS (
  SELECT 'SIRCIP ' || TO_CHAR(porcentaje, 'FM990.00') tax_code, porcentaje tasa, DECODE(porcentaje, 0, 2, 1) tipo_reg
    FROM bolinf.xx_sircip_alicuotas WHERE fecha_hasta IS NULL
  UNION
  SELECT 'SIRCIP ST ' || TO_CHAR(porcentaje + 1, 'FM990.00'), porcentaje + 1, 5
    FROM bolinf.xx_sircip_alicuotas WHERE fecha_hasta IS NULL
  UNION
  SELECT 'SIRCIP NI 2.00', 2, 4 FROM dual
  UNION
  SELECT 'SIRCIP NA 0.00', 0, 0 FROM dual)
SELECT e.tax_code, e.tasa, e.tipo_reg, v.vat_tax_id, v.tax_rate, v.enabled_flag, v.start_date, v.end_date,
       CASE WHEN v.vat_tax_id IS NULL THEN 'FALTA'
            WHEN v.tax_rate <> e.tasa THEN 'TASA_MAL'
            WHEN NVL(v.enabled_flag, 'N') <> 'Y' THEN 'DESHABILITADO'
            ELSE 'OK' END estado
  FROM esp e,
       (SELECT v.* FROM ar_vat_tax_all_b v, cat
         WHERE v.org_id = 824 AND v.global_attribute1 = TO_CHAR(cat.tax_category_id)) v
 WHERE v.tax_code (+) = e.tax_code
 ORDER BY e.tipo_reg, e.tasa;

PROMPT >>> 3. Codigos TOPSF de referencia (para copiar atributos)
SELECT vat_tax_id, tax_code, tax_rate, tax_type, global_attribute_category, global_attribute1,
       global_attribute2, global_attribute3, global_attribute4, global_attribute5, global_attribute6,
       validate_flag, enabled_flag
  FROM ar_vat_tax_all_b
 WHERE org_id = 824 AND tax_code IN ('IIBB SF 2.50', 'IIBB SF 0')
   AND NVL(end_date, SYSDATE) >= SYSDATE;

PROMPT >>> 4. Grupos de impuesto: los que tienen TOPSF deben tener TOPSI
SELECT g.group_tax_id, gv.tax_code grupo,
       SUM(DECODE(c.tax_category, 'TOPSF', 1, 0)) con_topsf,
       SUM(DECODE(c.tax_category, 'TOPSI', 1, 0)) con_topsi
  FROM jl_zz_ar_tx_groups_all g, jl_zz_ar_tx_categ_all c, ar_vat_tax_all_b gv
 WHERE g.org_id = 824
   AND c.tax_category_id = g.tax_category_id AND c.org_id = g.org_id
   AND gv.vat_tax_id (+) = g.group_tax_id
 GROUP BY g.group_tax_id, gv.tax_code
HAVING SUM(DECODE(c.tax_category, 'TOPSF', 1, 0)) > 0 OR SUM(DECODE(c.tax_category, 'TOPSI', 1, 0)) > 0
 ORDER BY 2;

PROMPT >>> 5. Perfil de cliente: atributo usado por el padron SF (referencia para TOPSI)
SELECT c.tax_category, cc.tax_attribute_name, cc.tax_attribute_value, COUNT(*) sitios
  FROM jl_zz_ar_tx_cus_cls_all cc, jl_zz_ar_tx_categ_all c
 WHERE cc.org_id = 824 AND c.tax_category_id = cc.tax_category_id AND c.org_id = cc.org_id
   AND c.tax_category IN ('TOPSF', 'TOPSI')
 GROUP BY c.tax_category, cc.tax_attribute_name, cc.tax_attribute_value
 ORDER BY 1, 4 DESC;

PROMPT >>> 6. DFF definidos: fecha inicio SIRCIP (lookup) y tipo cbte SIRCIP (value set)
SELECT u.descriptive_flexfield_name dff, u.descriptive_flex_context_code contexto,
       u.application_column_name columna, u.end_user_column_name segmento, u.enabled_flag,
       s.flex_value_set_name value_set
  FROM fnd_descr_flex_column_usages u, fnd_flex_value_sets s
 WHERE ((u.descriptive_flexfield_name = 'FND_COMMON_LOOKUPS' AND u.descriptive_flex_context_code = 'JLZZ_STATE_PROVINCE')
     OR (u.descriptive_flexfield_name = 'FND_FLEX_VALUES' AND u.descriptive_flex_context_code = 'XX_AP_TIPO_DOC_VENTAS_RG3685'))
   AND s.flex_value_set_id (+) = u.flex_value_set_id
 ORDER BY 1, 3;

PROMPT >>> 7. Jurisdicciones: TAG y fecha de inicio SIRCIP (ATTRIBUTE2)
SELECT tag jurisdiccion, MAX(meaning) provincia, MAX(attribute2) fecha_inicio_canonica,
       apps.xx_sircip_pkg.fecha_inicio_jur(tag) fecha_inicio
  FROM fnd_lookup_values
 WHERE lookup_type = 'JLZZ_STATE_PROVINCE' AND tag LIKE '9__' AND language = 'US'
 GROUP BY tag
 ORDER BY tag;

PROMPT >>> 8. Mapeo tipo de comprobante (value set RG3685 -> ATTRIBUTE1 = tipo SIRCIP)
SELECT fv.flex_value codigo_afip, fv.value_category, fv.attribute1 tipo_sircip
  FROM fnd_flex_value_sets fvs, fnd_flex_values fv
 WHERE fvs.flex_value_set_name = 'XX_AP_TIPO_DOC_VENTAS_RG3685'
   AND fv.flex_value_set_id = fvs.flex_value_set_id
 ORDER BY fv.flex_value;

PROMPT >>> 9. Provincias de sitios de entrega sin jurisdiccion (esperado 0 filas)
SELECT hl.province, COUNT(*) sitios
  FROM hz_cust_acct_sites_all s, hz_cust_site_uses_all su, hz_party_sites ps, hz_locations hl
 WHERE s.org_id = 824 AND s.status = 'A'
   AND su.cust_acct_site_id = s.cust_acct_site_id AND su.site_use_code = 'SHIP_TO' AND su.status = 'A'
   AND ps.party_site_id = s.party_site_id AND hl.location_id = ps.location_id
   AND apps.xx_sircip_pkg.jurisdiccion_provincia(hl.province) IS NULL
 GROUP BY hl.province
 ORDER BY 2 DESC;

PROMPT >>> 10. Lectura del directorio XX_SIRCIP_IN (archivo de prueba SIRCIP_202610.txt)
DECLARE
  v_existe BOOLEAN; v_largo NUMBER; v_bloque NUMBER;
  v_f utl_file.file_type; v_linea VARCHAR2(32767);
BEGIN
  utl_file.fgetattr('XX_SIRCIP_IN', 'SIRCIP_202610.txt', v_existe, v_largo, v_bloque);
  IF v_existe THEN
    dbms_output.put_line('Archivo visible desde la base. Bytes: ' || v_largo);
    v_f := utl_file.fopen('XX_SIRCIP_IN', 'SIRCIP_202610.txt', 'r', 32767);
    utl_file.get_line(v_f, v_linea);
    dbms_output.put_line('Linea 1: ' || SUBSTR(v_linea, 1, 200));
    utl_file.get_line(v_f, v_linea);
    dbms_output.put_line('Linea 2: ' || SUBSTR(v_linea, 1, 200));
    utl_file.fclose(v_f);
  ELSE
    dbms_output.put_line('NO se ve el archivo desde la base (subirlo a la ruta del directorio o revisar el mount)');
  END IF;
EXCEPTION
  WHEN OTHERS THEN
    dbms_output.put_line('Error: ' || SQLERRM);
END;
/
SELECT directory_name, directory_path FROM dba_directories WHERE directory_name = 'XX_SIRCIP_IN';

PROMPT ===== FIN =====
SPOOL OFF
