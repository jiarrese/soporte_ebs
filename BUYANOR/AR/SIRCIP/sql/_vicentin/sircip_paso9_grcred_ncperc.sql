/* =====================================================================
   SIRCIP - BUYANOR (org 824) - PASO 9: Grupo GRCRED y NC por devolucion con percepciones
   Solo SELECT. Correr con F5 en TOAD.
   Salidas: D:\soporte_ebs\BUYANOR\AR\SIRCIP\salidas\sircip_paso9_grcred_ncperc.txt
            D:\soporte_ebs\BUYANOR\AR\SIRCIP\salidas\sircip_paso9_fuente_ncperc.txt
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
SPOOL D:\soporte_ebs\BUYANOR\AR\SIRCIP\salidas\sircip_paso9_grcred_ncperc.txt

PROMPT >>> 1. Categorias por grupo de impuesto (todos los grupos de la org 824)
SELECT gv.tax_code grupo, c.tax_category, g.*
  FROM jl_zz_ar_tx_groups_all g, jl_zz_ar_tx_categ_all c, ar_vat_tax_all_b gv
 WHERE g.org_id = 824
   AND c.tax_category_id = g.tax_category_id AND c.org_id = g.org_id
   AND gv.vat_tax_id (+) = g.group_tax_id
 ORDER BY 1, 2;

PROMPT >>> 2. Resumen: grupos con/sin TOPSF y TOPSI
SELECT gv.tax_code grupo, COUNT(*) categorias,
       SUM(DECODE(c.tax_category, 'TOPSF', 1, 0)) topsf, SUM(DECODE(c.tax_category, 'TOPSI', 1, 0)) topsi,
       SUM(DECODE(c.tax_category, 'VATPERC', 1, 0)) vatperc
  FROM jl_zz_ar_tx_groups_all g, jl_zz_ar_tx_categ_all c, ar_vat_tax_all_b gv
 WHERE g.org_id = 824
   AND c.tax_category_id = g.tax_category_id AND c.org_id = g.org_id
   AND gv.vat_tax_id (+) = g.group_tax_id
 GROUP BY gv.tax_code ORDER BY 1;

PROMPT >>> 3. Uso de grupos en facturacion ultimos 90 dias (lineas LINE por codigo de grupo)
SELECT tt.type clase, v.tax_code grupo, COUNT(*) lineas
  FROM ra_customer_trx_all t, ra_cust_trx_types_all tt, ra_customer_trx_lines_all l, ar_vat_tax_all_b v
 WHERE t.org_id = 824 AND t.trx_date >= TRUNC(SYSDATE) - 90
   AND tt.cust_trx_type_id = t.cust_trx_type_id AND tt.org_id = t.org_id
   AND l.customer_trx_id = t.customer_trx_id AND l.line_type = 'LINE'
   AND v.vat_tax_id = l.vat_tax_id
 GROUP BY tt.type, v.tax_code ORDER BY 1, 3 DESC;

PROMPT >>> 4. NC con percepcion IIBB SF ultimos 180 dias (como llegan las percepciones a las NC)
SELECT tt.name tipo_trx, t.batch_source_id, v.tax_code, COUNT(DISTINCT t.customer_trx_id) nc, SUM(l.extended_amount) importe
  FROM ra_customer_trx_all t, ra_cust_trx_types_all tt, ra_customer_trx_lines_all l, ar_vat_tax_all_b v
 WHERE t.org_id = 824 AND t.trx_date >= TRUNC(SYSDATE) - 180
   AND tt.cust_trx_type_id = t.cust_trx_type_id AND tt.org_id = t.org_id AND tt.type = 'CM'
   AND l.customer_trx_id = t.customer_trx_id AND l.line_type = 'TAX'
   AND v.vat_tax_id = l.vat_tax_id AND v.tax_code LIKE 'IIBB%'
 GROUP BY tt.name, t.batch_source_id, v.tax_code ORDER BY 1, 3;

PROMPT >>> 5. Tabla XX_OM_NCPERC_DEV: estructura y ultimos registros
SELECT column_name, data_type, data_length FROM dba_tab_columns
 WHERE owner = 'BOLINF' AND table_name = 'XX_OM_NCPERC_DEV' ORDER BY column_id;
SELECT * FROM (SELECT * FROM bolinf.xx_om_ncperc_dev ORDER BY 1 DESC) WHERE ROWNUM <= 10;

PROMPT >>> 6. Concurrentes / triggers que usan XX_OM_NCPERC_DEV*
SELECT p.concurrent_program_name, t.user_concurrent_program_name, e.execution_file_name, p.enabled_flag
  FROM fnd_concurrent_programs p, fnd_concurrent_programs_tl t, fnd_executables e
 WHERE t.concurrent_program_id = p.concurrent_program_id AND t.application_id = p.application_id AND t.language = 'US'
   AND e.executable_id = p.executable_id AND e.application_id = p.executable_application_id
   AND UPPER(e.execution_file_name) LIKE '%NCPERC%';
SELECT owner, name, type, referenced_name FROM dba_dependencies
 WHERE referenced_name LIKE 'XX_OM_NCPERC_DEV%' AND owner IN ('APPS','BOLINF') ORDER BY 1, 2;

PROMPT >>> 7. Referencias a codigos / categorias de percepcion dentro del fuente
SELECT name, type, line, TRIM(text) texto FROM dba_source
 WHERE owner = 'BOLINF' AND name LIKE 'XX_OM_NCPERC_DEV%'
   AND (UPPER(text) LIKE '%IIBB%' OR UPPER(text) LIKE '%TOP%' OR UPPER(text) LIKE '%TAX_CATEGORY%'
        OR UPPER(text) LIKE '%PERC%IVA%' OR UPPER(text) LIKE '%GLOBAL_ATTRIBUTE1%' OR UPPER(text) LIKE '%GRCRED%')
 ORDER BY 1, 2, 3;

PROMPT ===== FIN =====
SPOOL OFF

SET HEADING OFF
SPOOL D:\soporte_ebs\BUYANOR\AR\SIRCIP\salidas\sircip_paso9_fuente_ncperc.txt
SELECT owner || '|' || name || '|' || type || '|' || LPAD(line, 5) || '| ' || RTRIM(text, CHR(10))
  FROM dba_source
 WHERE owner = 'BOLINF' AND name IN ('XX_OM_NCPERC_DEV_PKG', 'XX_OM_NCPERC_DEV_BXB_PKG')
 ORDER BY name, type, line;
PROMPT ===== FIN =====
SPOOL OFF
SET HEADING ON
