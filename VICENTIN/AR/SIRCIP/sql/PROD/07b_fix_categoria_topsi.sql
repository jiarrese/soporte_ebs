/* =====================================================================
   *** VERSION PROD (carpeta sql\PROD) - salida en salidas\PROD - archivo: 07b_fix_categoria_topsi.sql ***
   SIRCIP - Vicentin (org 83) - PASO 6b: Corrige categoria TOPSI
   - THRESHOLD_CHECK_GRP_BY: TO SF TRANS STATUS -> TO SI TRANS STATUS
   - TAX_AUTHORITY_CODE: igual a TOPSF
   Alternativa por pantalla: Categoria de Impuesto Latino, TOPSI.
   Backup: BOLINF.BKP_JL_TX_CATEG_TOPSI_20261021
   Correr con F5 en TOAD.
   Salida: D:\soporte_ebs\VICENTIN\AR\SIRCIP\salidas\PROD\sircip_paso6b_fix_categoria_topsi.txt
   Rollback:
     UPDATE jl_zz_ar_tx_categ_all c SET (threshold_check_grp_by, tax_authority_code) =
       (SELECT b.threshold_check_grp_by, b.tax_authority_code FROM bolinf.bkp_jl_tx_categ_topsi_20261021 b
         WHERE b.tax_category_id = c.tax_category_id)
      WHERE org_id = 83 AND tax_category = 'TOPSI'; COMMIT;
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
SPOOL D:\soporte_ebs\VICENTIN\AR\SIRCIP\salidas\PROD\sircip_paso6b_fix_categoria_topsi.txt

PROMPT >>> 1. Backup
CREATE TABLE bolinf.bkp_jl_tx_categ_topsi_20261021 AS
SELECT * FROM jl_zz_ar_tx_categ_all WHERE org_id = 83 AND tax_category = 'TOPSI';
SELECT COUNT(*) filas_backup FROM bolinf.bkp_jl_tx_categ_topsi_20261021;

PROMPT >>> 2. PRE
SELECT tax_category, threshold_check_grp_by, tax_authority_code
  FROM jl_zz_ar_tx_categ_all WHERE org_id = 83 AND tax_category IN ('TOPSF', 'TOPSI') ORDER BY 1;

PROMPT >>> 3. UPDATE
UPDATE jl_zz_ar_tx_categ_all c
   SET c.threshold_check_grp_by = 'TO SI TRANS STATUS',
       c.tax_authority_code     = (SELECT f.tax_authority_code FROM jl_zz_ar_tx_categ_all f
                                    WHERE f.org_id = 83 AND f.tax_category = 'TOPSF'),
       c.last_update_date       = SYSDATE,
       c.last_updated_by        = 6545
 WHERE c.org_id = 83
   AND c.tax_category = 'TOPSI';

PROMPT >>> 4. POST (esperado TOPSI: TO SI TRANS STATUS y misma autoridad que TOPSF)
SELECT tax_category, threshold_check_grp_by, tax_authority_code
  FROM jl_zz_ar_tx_categ_all WHERE org_id = 83 AND tax_category IN ('TOPSF', 'TOPSI') ORDER BY 1;

COMMIT;

PROMPT ===== FIN =====
SPOOL OFF
