/* *** YA EJECUTADO EN PROD EL 02/12/2026 (como sircip_paso45). NO VOLVER A CORRER. ***
   =====================================================================
   SIRCIP - VICENTIN - PROD 24: Pedido de CAE - Codigo Jurisdiccion IIBB para SIRCIP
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
   Correr con F5 en TOAD (en PROD).
   Salida: D:\soporte_ebs\VICENTIN\AR\SIRCIP\salidas\PROD\24_cae_jurisdiccion_sircip.txt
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
SPOOL D:\soporte_ebs\VICENTIN\AR\SIRCIP\salidas\PROD\24_cae_jurisdiccion_sircip.txt

PROMPT >>> 1. Codigos SIRCIP ANTES (org 83)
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

PROMPT >>> 2. Backup BKP_SIRCIP_VATTAX_GA5
CREATE TABLE bkp_sircip_vattax_ga5 AS
SELECT b.*
  FROM ar_vat_tax_all_b b, jl_zz_ar_tx_categ_all c
 WHERE b.org_id = 83
   AND b.tax_code LIKE 'SIRCIP%'
   AND c.tax_category_id = TO_NUMBER(b.global_attribute1)
   AND c.org_id = b.org_id
   AND c.tax_category = 'TOPSI';
SELECT COUNT(*) filas_backup FROM bkp_sircip_vattax_ga5;

PROMPT >>> 3. Update GLOBAL_ATTRIBUTE5
UPDATE ar_vat_tax_all_b b
   SET b.global_attribute5 = CASE WHEN UPPER(b.tax_code) LIKE 'SIRCIP ST%' THEN '27'
                                  WHEN UPPER(b.tax_code) LIKE 'SIRCIP NI%' THEN '28'
                                  ELSE '26' END,
       b.last_update_date  = SYSDATE
 WHERE b.vat_tax_id IN (SELECT vat_tax_id FROM bkp_sircip_vattax_ga5);
SELECT COUNT(*) filas_actualizadas FROM ar_vat_tax_all_b
 WHERE vat_tax_id IN (SELECT vat_tax_id FROM bkp_sircip_vattax_ga5) AND global_attribute5 IN ('26', '27', '28');
COMMIT;

PROMPT >>> 4. Validacion - resumen por codigo de jurisdiccion
SELECT b.global_attribute5 ga5, COUNT(*) cant, MIN(b.tax_code) ejemplo_min, MAX(b.tax_code) ejemplo_max
  FROM ar_vat_tax_all_b b
 WHERE b.vat_tax_id IN (SELECT vat_tax_id FROM bkp_sircip_vattax_ga5)
 GROUP BY b.global_attribute5
 ORDER BY 1;

PROMPT >>> 5. Validacion - codigos SIRCIP que siguen sin GA5 (debe dar 0 filas)
SELECT b.vat_tax_id, b.tax_code
  FROM ar_vat_tax_all_b b
 WHERE b.org_id = 83 AND b.tax_code LIKE 'SIRCIP%' AND b.global_attribute5 IS NULL;

PROMPT >>> 6. Factura de prueba A-0058-00035241 - percepciones y COLUMN8 que mandaria el 070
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
