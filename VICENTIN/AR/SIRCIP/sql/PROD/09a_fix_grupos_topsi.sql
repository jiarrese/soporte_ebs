/* =====================================================================
   *** VERSION PROD (carpeta sql\PROD) - salida en salidas\PROD - archivo: 09a_fix_grupos_topsi.sql ***
   SIRCIP - VICENTIN (org 83) - PASO 25: Fix fila TOPSI en grupos de impuesto (JL_ZZ_AR_TX_GROUPS_ALL)
   La pantalla de grupos deja por defecto TAX_INCLUSIVE=N, TRIBUTARY_SUBSTITUTION=Y, USED_TO_REDUCE=N y
   TAX_CATEGORY_TO_REDUCE_ID = la misma categoria -> "Error inesperado" al calcular impuestos.
   Se dejan en NULL como en TOPSF (verificado en Buyanor: con este fix calcula SIRCIP 1.40).
   Backup: BOLINF.BKP_SIRCIP_GRP_20261023
   Rollback:
     UPDATE jl_zz_ar_tx_groups_all g SET (tax_inclusive, tributary_substitution, used_to_reduce, tax_category_to_reduce_id) =
       (SELECT b.tax_inclusive, b.tributary_substitution, b.used_to_reduce, b.tax_category_to_reduce_id
          FROM bolinf.bkp_sircip_grp_20261023 b WHERE b.tax_group_record_id = g.tax_group_record_id)
      WHERE g.tax_group_record_id IN (SELECT tax_group_record_id FROM bolinf.bkp_sircip_grp_20261023); COMMIT;
   Salida: D:\soporte_ebs\VICENTIN\AR\SIRCIP\salidas\PROD\sircip_paso25_fix_grupos_topsi.txt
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
SPOOL D:\soporte_ebs\VICENTIN\AR\SIRCIP\salidas\PROD\sircip_paso25_fix_grupos_topsi.txt

PROMPT >>> 1. Backup filas TOPSI de los grupos
CREATE TABLE bolinf.bkp_sircip_grp_20261023 AS
SELECT g.* FROM jl_zz_ar_tx_groups_all g, jl_zz_ar_tx_categ_all c
 WHERE g.org_id = 83 AND c.tax_category_id = g.tax_category_id AND c.org_id = g.org_id AND c.tax_category = 'TOPSI';
SELECT COUNT(*) filas_backup FROM bolinf.bkp_sircip_grp_20261023;

PROMPT >>> 2. PRE
SELECT gv.tax_code grupo, c.tax_category, g.tax_group_record_id, g.tax_inclusive, g.tributary_substitution,
       g.used_to_reduce, g.tax_category_to_reduce_id, g.tax_code, g.min_taxable_basis
  FROM jl_zz_ar_tx_groups_all g, jl_zz_ar_tx_categ_all c, ar_vat_tax_all_b gv
 WHERE g.org_id = 83 AND c.tax_category_id = g.tax_category_id AND c.org_id = g.org_id
   AND c.tax_category IN ('TOPSF', 'TOPSI') AND gv.vat_tax_id (+) = g.group_tax_id
 ORDER BY 1, 2;

PROMPT >>> 3. UPDATE
UPDATE jl_zz_ar_tx_groups_all g
   SET g.tax_inclusive = NULL,
       g.tributary_substitution = NULL,
       g.used_to_reduce = NULL,
       g.tax_category_to_reduce_id = NULL,
       g.last_update_date = SYSDATE,
       g.last_updated_by = 6545
 WHERE g.org_id = 83
   AND g.tax_category_id = (SELECT tax_category_id FROM jl_zz_ar_tx_categ_all WHERE org_id = 83 AND tax_category = 'TOPSI')
   AND (g.tax_inclusive IS NOT NULL OR g.tributary_substitution IS NOT NULL
        OR g.used_to_reduce IS NOT NULL OR g.tax_category_to_reduce_id IS NOT NULL);
COMMIT;

PROMPT >>> 4. POST (TOPSI igual a TOPSF en esas 4 columnas = vacias)
SELECT gv.tax_code grupo, c.tax_category, g.tax_group_record_id, g.tax_inclusive, g.tributary_substitution,
       g.used_to_reduce, g.tax_category_to_reduce_id, g.tax_code, g.min_taxable_basis
  FROM jl_zz_ar_tx_groups_all g, jl_zz_ar_tx_categ_all c, ar_vat_tax_all_b gv
 WHERE g.org_id = 83 AND c.tax_category_id = g.tax_category_id AND c.org_id = g.org_id
   AND c.tax_category IN ('TOPSF', 'TOPSI') AND gv.vat_tax_id (+) = g.group_tax_id
 ORDER BY 1, 2;

PROMPT ===== FIN =====
SPOOL OFF
