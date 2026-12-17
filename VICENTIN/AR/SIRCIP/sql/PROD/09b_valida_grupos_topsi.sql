/* SIRCIP - VICENTIN (org 83) - PASO 24: Filas TOPSF / TOPSI en JL_ZZ_AR_TX_GROUPS_ALL (todas las columnas). Solo SELECT.
   Salida: D:\soporte_ebs\VICENTIN\AR\SIRCIP\salidas\PROD\sircip_paso24_grupos_topsi.txt */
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
SPOOL D:\soporte_ebs\VICENTIN\AR\SIRCIP\salidas\PROD\sircip_paso24_grupos_topsi.txt

PROMPT >>> 1. Columnas de la tabla
SELECT column_id, column_name, data_type FROM dba_tab_columns
 WHERE owner = 'JL' AND table_name = 'JL_ZZ_AR_TX_GROUPS_ALL' ORDER BY column_id;

PROMPT >>> 2. Filas TOPSF y TOPSI por grupo (todas las columnas)
SELECT gv.tax_code grupo, c.tax_category, g.*
  FROM jl_zz_ar_tx_groups_all g, jl_zz_ar_tx_categ_all c, ar_vat_tax_all_b gv
 WHERE g.org_id = 83 AND c.tax_category_id = g.tax_category_id AND c.org_id = g.org_id
   AND c.tax_category IN ('TOPSF', 'TOPSI')
   AND gv.vat_tax_id (+) = g.group_tax_id
 ORDER BY 1, 2;

PROMPT ===== FIN =====
SPOOL OFF
