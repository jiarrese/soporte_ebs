/* =====================================================================
   SIRCIP - VICENTIN - PASO 45: Pedido de CAE - Codigo Jurisdiccion IIBB para SIRCIP
   El registro PLANEXWARE-070 manda en COLUMN8 el AR_VAT_TAX.GLOBAL_ATTRIBUTE5
   (segmento TURNOVER_JURISDICTION_CODE del GDF). Los codigos SIRCIP lo tienen NULL.
   Se carga (org 83, categoria TOPSI):
       SIRCIP ST n.nn          -> 27 (sobretasa)
       SIRCIP NI n.nn          -> 28 (no inscripto)
       resto SIRCIP (n.nn, NA) -> 26 (general)
   Backup: BKP_SIRCIP_VATTAX_GA5
   Rollback:
     UPDATE ar_vat_tax_all_b t
        SET global_attribute5 = (SELECT b.global_attribute5 FROM bkp_sircip_vattax_ga5 b WHERE b.vat_tax_id = t.vat_tax_id)
      WHERE t.vat_tax_id IN (SELECT vat_tax_id FROM bkp_sircip_vattax_ga5);
     COMMIT;
   Correr con F5 en TOAD (en TEST).
   Salida: D:\soporte_ebs\VICENTIN\AR\SIRCIP\salidas\sircip_paso45_cae_jurisdiccion_sircip.txt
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
SPOOL D:\soporte_ebs\VICENTIN\AR\SIRCIP\salidas\sircip_paso45_cae_jurisdiccion_sircip.txt

PROMPT >>> 1. Value set JLZZ_AR_TURNOVER_JURISDICTION_CODE (tabla que valida el segmento)
SELECT s.flex_value_set_name, t.application_table_name, t.value_column_name, t.id_column_name,
       t.meaning_column_name, REPLACE(REPLACE(t.additional_where_clause, CHR(10), ' '), CHR(13), ' ') where_clause
  FROM fnd_flex_value_sets s, fnd_flex_validation_tables t
 WHERE s.flex_value_set_name = 'JLZZ_AR_TURNOVER_JURISDICTION_CODE'
   AND t.flex_value_set_id = s.flex_value_set_id;

PROMPT >>> 2. Valores validos del value set (buscar si existen 26 / 27 / 28)
DECLARE
  v_tab  VARCHAR2(240);
  v_val  VARCHAR2(240);
  v_mean VARCHAR2(240);
  v_whr  VARCHAR2(4000);
  v_sql  VARCHAR2(8000);
  TYPE t_cur IS REF CURSOR;
  c      t_cur;
  v1     VARCHAR2(240);
  v2     VARCHAR2(4000);
BEGIN
  SELECT t.application_table_name, t.value_column_name, NVL(t.meaning_column_name, 'NULL'),
         TO_CHAR(t.additional_where_clause)
    INTO v_tab, v_val, v_mean, v_whr
    FROM fnd_flex_value_sets s, fnd_flex_validation_tables t
   WHERE s.flex_value_set_name = 'JLZZ_AR_TURNOVER_JURISDICTION_CODE'
     AND t.flex_value_set_id = s.flex_value_set_id;
  v_whr := TRIM(v_whr);
  IF v_whr IS NOT NULL AND UPPER(SUBSTR(v_whr, 1, 5)) <> 'WHERE' AND UPPER(SUBSTR(v_whr, 1, 8)) <> 'ORDER BY' THEN
    v_whr := 'WHERE ' || v_whr;
  END IF;
  v_sql := 'SELECT TO_CHAR(' || v_val || '), TO_CHAR(' || v_mean || ') FROM ' || v_tab || ' ' || v_whr;
  DBMS_OUTPUT.PUT_LINE('SQL: ' || v_sql);
  OPEN c FOR v_sql;
  LOOP
    FETCH c INTO v1, v2;
    EXIT WHEN c%NOTFOUND;
    DBMS_OUTPUT.PUT_LINE(RPAD(v1, 6) || ' ' || v2);
  END LOOP;
  CLOSE c;
EXCEPTION WHEN OTHERS THEN
  DBMS_OUTPUT.PUT_LINE('No se pudo listar el value set: ' || SQLERRM);
END;
/

PROMPT >>> 3. Codigos SIRCIP ANTES (org 83)
SELECT b.vat_tax_id, b.tax_code, b.tax_rate, b.global_attribute_category, b.global_attribute1,
       b.global_attribute5 ga5_actual,
       CASE WHEN UPPER(b.tax_code) LIKE 'SIRCIP ST%' THEN '27'
            WHEN UPPER(b.tax_code) LIKE 'SIRCIP NI%' THEN '28'
            ELSE '26' END ga5_nuevo,
       b.start_date, b.end_date, b.enabled_flag
  FROM ar_vat_tax_all_b b, jl_zz_ar_tx_categ_all c
 WHERE b.org_id = 83
   AND b.tax_code LIKE 'SIRCIP%'
   AND c.tax_category_id = TO_NUMBER(b.global_attribute1)
   AND c.org_id = b.org_id
   AND c.tax_category = 'TOPSI'
 ORDER BY b.tax_code;

PROMPT >>> 4. Backup BKP_SIRCIP_VATTAX_GA5
CREATE TABLE bkp_sircip_vattax_ga5 AS
SELECT b.*
  FROM ar_vat_tax_all_b b, jl_zz_ar_tx_categ_all c
 WHERE b.org_id = 83
   AND b.tax_code LIKE 'SIRCIP%'
   AND c.tax_category_id = TO_NUMBER(b.global_attribute1)
   AND c.org_id = b.org_id
   AND c.tax_category = 'TOPSI';
SELECT COUNT(*) filas_backup FROM bkp_sircip_vattax_ga5;

PROMPT >>> 5. Update GLOBAL_ATTRIBUTE5
UPDATE ar_vat_tax_all_b b
   SET b.global_attribute5 = CASE WHEN UPPER(b.tax_code) LIKE 'SIRCIP ST%' THEN '27'
                                  WHEN UPPER(b.tax_code) LIKE 'SIRCIP NI%' THEN '28'
                                  ELSE '26' END,
       b.last_update_date  = SYSDATE
 WHERE b.vat_tax_id IN (SELECT vat_tax_id FROM bkp_sircip_vattax_ga5);
SELECT COUNT(*) filas_actualizadas FROM ar_vat_tax_all_b
 WHERE vat_tax_id IN (SELECT vat_tax_id FROM bkp_sircip_vattax_ga5) AND global_attribute5 IN ('26', '27', '28');
COMMIT;

PROMPT >>> 6. Validacion - resumen por codigo de jurisdiccion
SELECT b.global_attribute5 ga5, COUNT(*) cant, MIN(b.tax_code) ejemplo_min, MAX(b.tax_code) ejemplo_max
  FROM ar_vat_tax_all_b b
 WHERE b.vat_tax_id IN (SELECT vat_tax_id FROM bkp_sircip_vattax_ga5)
 GROUP BY b.global_attribute5
 ORDER BY 1;

PROMPT >>> 7. Validacion - codigos SIRCIP que siguen sin GA5 (debe dar 0 filas)
SELECT b.vat_tax_id, b.tax_code
  FROM ar_vat_tax_all_b b
 WHERE b.org_id = 83 AND b.tax_code LIKE 'SIRCIP%' AND b.global_attribute5 IS NULL;

PROMPT >>> 8. Factura de prueba A-0058-00035241 - percepciones y COLUMN8 que mandaria el 070
SELECT rct.customer_trx_id, rct.trx_number, avt.tax_code, c.tax_category, c.tax_regime,
       avt.global_attribute5 column8, rctlt.tax_rate, rctlt.extended_amount
  FROM ra_customer_trx_all rct, ra_customer_trx_lines_all rctlt, ar_vat_tax_all_b avt, jl_zz_ar_tx_categ_all c
 WHERE rct.trx_number = 'A-0058-00035241'
   AND rct.org_id = 83
   AND rctlt.customer_trx_id = rct.customer_trx_id
   AND rctlt.line_type = 'TAX'
   AND avt.vat_tax_id = rctlt.vat_tax_id
   AND c.tax_category_id = TO_NUMBER(avt.global_attribute1)
   AND c.org_id = avt.org_id
   AND c.tax_regime IN ('PROVINCIAL', 'MUNICIPAL')
 ORDER BY c.tax_category, avt.tax_code;

PROMPT ===== FIN =====
SPOOL OFF
