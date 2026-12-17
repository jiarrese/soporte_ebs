/* =====================================================================
   SIRCIP - VICENTIN (org 83) - PASO 31: De donde sale la leyenda de percepcion en la factura impresa
   (ej. A-0058-00035214 "Percepcion IIBB SIRCIP 2%"). Solo SELECT.
   Correr con F5 en TOAD.
   Salida: D:\soporte_ebs\VICENTIN\AR\SIRCIP\salidas\sircip_paso31_origen_leyenda.txt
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
SPOOL D:\soporte_ebs\VICENTIN\AR\SIRCIP\salidas\sircip_paso31_origen_leyenda.txt

PROMPT >>> 1. Factura y lineas de impuesto
SELECT t.customer_trx_id, t.trx_number, t.trx_date, tt.name tipo_trx, l.line_number, l.extended_amount,
       v.tax_code, v.tax_rate, v.description desc_codigo, c.tax_category, c.description desc_categ,
       l.global_attribute_category, l.global_attribute1, l.global_attribute2, l.global_attribute3
  FROM ra_customer_trx_all t, ra_cust_trx_types_all tt, ra_customer_trx_lines_all l, ar_vat_tax_all_b v,
       jl_zz_ar_tx_categ_all c
 WHERE t.org_id = 83
   AND t.trx_number LIKE '%0058%35214%'
   AND tt.cust_trx_type_id = t.cust_trx_type_id AND tt.org_id = t.org_id
   AND l.customer_trx_id = t.customer_trx_id AND l.line_type = 'TAX'
   AND v.vat_tax_id (+) = l.vat_tax_id
   AND c.tax_category_id (+) = TO_NUMBER(v.global_attribute1) AND c.org_id (+) = v.org_id
 ORDER BY l.line_number;

PROMPT >>> 2. Descripcion de las categorias de percepcion en el lookup (TOPSI vs la de IVA)
SELECT lookup_code, language, meaning, description, tag
  FROM fnd_lookup_values
 WHERE lookup_type = 'JLZZ_AR_TX_CATEGRY'
   AND lookup_code IN (SELECT tax_category FROM jl_zz_ar_tx_categ_all WHERE org_id = 83
                        AND (tax_category LIKE 'TOP%' OR tax_category LIKE '%IVA%' OR tax_category LIKE 'VAT%'))
 ORDER BY lookup_code, language;

PROMPT >>> 3. Concurrentes ejecutados hoy (impresion de la factura)
SELECT r.request_id, TO_CHAR(r.actual_start_date, 'DD/MM HH24:MI') inicio, p.concurrent_program_name programa,
       pt.user_concurrent_program_name nombre, e.executable_name, e.execution_file_name, e.execution_method_code,
       SUBSTR(r.argument_text, 1, 200) argumentos
  FROM fnd_concurrent_requests r, fnd_concurrent_programs p, fnd_concurrent_programs_tl pt, fnd_executables e
 WHERE r.actual_start_date >= TRUNC(SYSDATE)
   AND p.concurrent_program_id = r.concurrent_program_id AND p.application_id = r.program_application_id
   AND pt.concurrent_program_id = p.concurrent_program_id AND pt.application_id = p.application_id
   AND pt.language = USERENV('LANG')
   AND e.executable_id = p.executable_id AND e.application_id = p.executable_application_id
   AND (UPPER(pt.user_concurrent_program_name) LIKE '%FACT%' OR UPPER(pt.user_concurrent_program_name) LIKE '%IMPR%'
        OR UPPER(pt.user_concurrent_program_name) LIKE '%INVOICE%' OR UPPER(pt.user_concurrent_program_name) LIKE '%PRINT%'
        OR UPPER(p.concurrent_program_name) LIKE '%INV%' OR r.argument_text LIKE '%35214%')
 ORDER BY r.request_id DESC;

PROMPT >>> 4. Codigo PL/SQL custom que arma textos de percepcion
SELECT owner, name, type, line, SUBSTR(TRIM(text), 1, 250) texto
  FROM dba_source
 WHERE owner IN ('APPS', 'BOLINF')
   AND (name LIKE 'XX%' OR name LIKE 'BOL%')
   AND (UPPER(text) LIKE '%PERCEPCION DE IVA%' OR UPPER(text) LIKE '%PERCEPCION IIBB%'
        OR UPPER(text) LIKE '%JLZZ_AR_TX_CATEGRY%')
 ORDER BY owner, name, type, line;

PROMPT >>> 5. Vistas custom que arman textos de percepcion
SELECT owner, view_name FROM dba_views
 WHERE owner IN ('APPS', 'BOLINF') AND view_name LIKE 'XX%'
   AND view_name IN (SELECT name FROM dba_dependencies WHERE referenced_name = 'JLZZ_AR_TX_CATEGRY' OR referenced_name = 'JL_ZZ_AR_TX_CATEG_ALL');

PROMPT ===== FIN =====
SPOOL OFF
