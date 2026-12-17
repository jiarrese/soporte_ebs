/* =====================================================================
   *** VERSION PROD (carpeta sql\PROD) - salida en salidas\PROD - archivo: 08_valida_codigos.sql ***
   SIRCIP - Vicentin (org 83) - PASO 6c: Validacion de los 50 codigos SIRCIP
   (AR_VAT_TAX_ALL_B + E-Business Tax + cuenta 30303026). Solo SELECT.
   Correr con F5 en TOAD.
   Salida: D:\soporte_ebs\VICENTIN\AR\SIRCIP\salidas\PROD\sircip_paso6c_valida_codigos.txt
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
SPOOL D:\soporte_ebs\VICENTIN\AR\SIRCIP\salidas\PROD\sircip_paso6c_valida_codigos.txt

PROMPT >>> 1. Esperados vs existentes en AR_VAT_TAX_ALL_B (solo problemas - esperado 0 filas)
WITH esp AS (
  SELECT 'SIRCIP ' || TO_CHAR(porcentaje, 'FM990.00') tax_code, porcentaje tasa FROM bolinf.xx_sircip_alicuotas WHERE fecha_hasta IS NULL
  UNION SELECT 'SIRCIP ST ' || TO_CHAR(porcentaje + 1, 'FM990.00'), porcentaje + 1 FROM bolinf.xx_sircip_alicuotas WHERE fecha_hasta IS NULL
  UNION SELECT 'SIRCIP NI 2.00', 2 FROM dual
  UNION SELECT 'SIRCIP NA 0.00', 0 FROM dual),
cat AS (SELECT tax_category_id FROM jl_zz_ar_tx_categ_all WHERE org_id = 83 AND tax_category = 'TOPSI'),
v AS (SELECT * FROM ar_vat_tax_all_b WHERE org_id = 83 AND tax_code LIKE 'SIRCIP%')
SELECT NVL(e.tax_code, v.tax_code) tax_code, e.tasa tasa_esperada, v.tax_rate, v.global_attribute1 categ,
       (SELECT tax_category_id FROM cat) categ_topsi, v.enabled_flag, v.validate_flag, v.start_date, v.end_date,
       CASE WHEN v.vat_tax_id IS NULL THEN 'FALTA'
            WHEN e.tax_code IS NULL THEN 'SOBRA / NOMBRE MAL'
            WHEN v.tax_rate <> e.tasa THEN 'TASA MAL'
            WHEN NVL(v.global_attribute1, 'x') <> (SELECT TO_CHAR(tax_category_id) FROM cat) THEN 'CATEGORIA MAL'
            WHEN NVL(v.enabled_flag, 'N') <> 'Y' THEN 'DESHABILITADO'
            WHEN NVL(v.end_date, SYSDATE + 1) < SYSDATE THEN 'VENCIDO'
            WHEN v.start_date > TO_DATE('01/11/2026', 'DD/MM/YYYY') THEN 'INICIO POSTERIOR A 01/11/2026'
       END problema
  FROM esp e FULL OUTER JOIN v ON v.tax_code = e.tax_code
 WHERE v.vat_tax_id IS NULL OR e.tax_code IS NULL OR v.tax_rate <> e.tasa
    OR NVL(v.global_attribute1, 'x') <> (SELECT TO_CHAR(tax_category_id) FROM cat)
    OR NVL(v.enabled_flag, 'N') <> 'Y' OR NVL(v.end_date, SYSDATE + 1) < SYSDATE
    OR v.start_date > TO_DATE('01/11/2026', 'DD/MM/YYYY')
 ORDER BY 1;

PROMPT >>> 2. Cantidad de codigos SIRCIP (esperado 50)
SELECT COUNT(*) codigos FROM ar_vat_tax_all_b WHERE org_id = 83 AND tax_code LIKE 'SIRCIP%';

PROMPT >>> 3. Atributos distintos a IIBB SF 2.50 (referencia). Esperado: solo difieren codigo/tasa/categoria/cuenta
SELECT 'IIBB SF 2.50' ref, tax_type, global_attribute_category, global_attribute2, global_attribute3, global_attribute4,
       global_attribute5, global_attribute6, global_attribute7, validate_flag, tax_class, displayed_flag,
       amount_includes_tax_flag, amount_includes_tax_override, taxable_basis, tax_calculation_plsql_block,
       COUNT(*) codigos
  FROM ar_vat_tax_all_b WHERE org_id = 83 AND tax_code = 'IIBB SF 2.50'
 GROUP BY tax_type, global_attribute_category, global_attribute2, global_attribute3, global_attribute4,
       global_attribute5, global_attribute6, global_attribute7, validate_flag, tax_class, displayed_flag,
       amount_includes_tax_flag, amount_includes_tax_override, taxable_basis, tax_calculation_plsql_block
UNION ALL
SELECT 'SIRCIP', tax_type, global_attribute_category, global_attribute2, global_attribute3, global_attribute4,
       global_attribute5, global_attribute6, global_attribute7, validate_flag, tax_class, displayed_flag,
       amount_includes_tax_flag, amount_includes_tax_override, taxable_basis, tax_calculation_plsql_block,
       COUNT(*)
  FROM ar_vat_tax_all_b WHERE org_id = 83 AND tax_code LIKE 'SIRCIP%'
 GROUP BY tax_type, global_attribute_category, global_attribute2, global_attribute3, global_attribute4,
       global_attribute5, global_attribute6, global_attribute7, validate_flag, tax_class, displayed_flag,
       amount_includes_tax_flag, amount_includes_tax_override, taxable_basis, tax_calculation_plsql_block;

PROMPT >>> 4. Cuenta en AR_VAT_TAX_ALL_B (esperado 01.30303026.00.00000.0000.00 en los 50)
SELECT gcc.concatenated_segments cuenta, COUNT(*) codigos
  FROM ar_vat_tax_all_b v, gl_code_combinations_kfv gcc
 WHERE v.org_id = 83 AND v.tax_code LIKE 'SIRCIP%'
   AND gcc.code_combination_id (+) = v.tax_account_id
 GROUP BY gcc.concatenated_segments;

PROMPT >>> 5. E-Business Tax: impuesto y tasas (regimen / impuesto / cantidad / vigencia)
SELECT r.tax_regime_code, r.tax, r.tax_status_code, COUNT(*) tasas, MIN(r.effective_from) desde,
       MAX(NVL(r.effective_to, TO_DATE('31/12/4712','DD/MM/YYYY'))) hasta, MIN(r.active_flag) activo_min
  FROM zx_rates_b r
 WHERE r.tax_rate_code LIKE 'SIRCIP%' OR r.tax_rate_code IN ('IIBB SF 2.50')
 GROUP BY r.tax_regime_code, r.tax, r.tax_status_code
 ORDER BY 2;

PROMPT >>> 6. E-Business Tax: cuenta por tasa SIRCIP y org (esperado org 83 -> 01.30303026...)
SELECT za.internal_organization_id org, g.concatenated_segments cuenta, COUNT(*) tasas
  FROM zx_rates_b r, zx_accounts za, gl_code_combinations_kfv g
 WHERE r.tax_rate_code LIKE 'SIRCIP%'
   AND za.tax_account_entity_code (+) = 'RATES'
   AND za.tax_account_entity_id (+) = r.tax_rate_id
   AND g.code_combination_id (+) = za.tax_account_ccid
 GROUP BY za.internal_organization_id, g.concatenated_segments
 ORDER BY 1;

PROMPT >>> 7. Listado completo SIRCIP
SELECT v.vat_tax_id, v.tax_code, v.tax_rate, v.global_attribute1 categ, v.enabled_flag, v.start_date,
       v.end_date, gcc.concatenated_segments cuenta
  FROM ar_vat_tax_all_b v, gl_code_combinations_kfv gcc
 WHERE v.org_id = 83 AND v.tax_code LIKE 'SIRCIP%'
   AND gcc.code_combination_id (+) = v.tax_account_id
 ORDER BY DECODE(SUBSTR(v.tax_code, 8, 2), 'ST', 2, 'NI', 3, 'NA', 4, 1), v.tax_rate;

PROMPT ===== FIN =====
SPOOL OFF
