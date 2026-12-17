/* =====================================================================
   *** VERSION PROD (carpeta sql\PROD) - salida en salidas\PROD - archivo: 07e_fix_valores_trans.sql ***
   SIRCIP - VICENTIN (org 83) - 07e: TOPSI - la condicion TO SI TRANS STATUS quedo con los 12 valores
   de contribuyente (CONVENIO, DEFAULT, ...) en lugar de APLICABLE / APPLICABLE / NO APLICABLE / NOT APPLICABLE.
   Borra esos 12 valores (con backup) para cargar los 4 correctos por pantalla.
   Backup: BOLINF.BKP_SIRCIP_ATTVAL_PROD
   Rollback: INSERT INTO jl_zz_ar_tx_att_val_all SELECT * FROM bolinf.bkp_sircip_attval_prod; COMMIT;
   Correr con F5 en TOAD (como APPS), con la pantalla de categorias CERRADA.
   Salida: D:\soporte_ebs\VICENTIN\AR\SIRCIP\salidas\PROD\07e_fix_valores_trans.txt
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
SPOOL D:\soporte_ebs\VICENTIN\AR\SIRCIP\salidas\PROD\07e_fix_valores_trans.txt

PROMPT >>> 1. Backup de los valores mal cargados (esperado 12)
CREATE TABLE bolinf.bkp_sircip_attval_prod AS
SELECT v.* FROM jl_zz_ar_tx_att_val_all v
 WHERE v.org_id = 83
   AND v.tax_category_id = (SELECT tax_category_id FROM jl_zz_ar_tx_categ_all WHERE tax_category = 'TOPSI' AND org_id = 83)
   AND v.tax_attribute_type = 'TRANSACTION_ATTRIBUTE'
   AND v.tax_attribute_name = 'TO SI TRANS STATUS'
   AND v.tax_attribute_value NOT IN ('APLICABLE', 'APPLICABLE', 'NO APLICABLE', 'NOT APPLICABLE');
SELECT COUNT(*) filas_backup FROM bolinf.bkp_sircip_attval_prod;

PROMPT >>> 2. DELETE
DELETE FROM jl_zz_ar_tx_att_val_all v
 WHERE v.org_id = 83
   AND v.tax_category_id = (SELECT tax_category_id FROM jl_zz_ar_tx_categ_all WHERE tax_category = 'TOPSI' AND org_id = 83)
   AND v.tax_attribute_type = 'TRANSACTION_ATTRIBUTE'
   AND v.tax_attribute_name = 'TO SI TRANS STATUS'
   AND v.tax_attribute_value NOT IN ('APLICABLE', 'APPLICABLE', 'NO APLICABLE', 'NOT APPLICABLE');
COMMIT;

PROMPT >>> 3. POST: valores de TOPSI por condicion (esperado CONT 12, ORG 4, TRANS 0)
SELECT v.tax_attribute_name, COUNT(*) valores, SUM(DECODE(v.default_to_class, 'Y', 1, 0)) por_defecto
  FROM jl_zz_ar_tx_att_val_all v
 WHERE v.org_id = 83
   AND v.tax_category_id = (SELECT tax_category_id FROM jl_zz_ar_tx_categ_all WHERE tax_category = 'TOPSI' AND org_id = 83)
 GROUP BY v.tax_attribute_name ORDER BY 1;

PROMPT ===== FIN =====
SPOOL OFF
