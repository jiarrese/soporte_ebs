/* =====================================================================
   SIRCIP - VICENTIN - PASO 48 (TEST): por que la NC A-0059-00036046 (DFF XXRG4540) no encuentra la factura
   Solo SELECT. Correr con F5 en TOAD (en TEST).
   Salida: D:\soporte_ebs\VICENTIN\AR\SIRCIP\salidas\sircip_paso48_diag_nc_dff.txt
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
SPOOL D:\soporte_ebs\VICENTIN\AR\SIRCIP\salidas\sircip_paso48_diag_nc_dff.txt

PROMPT >>> 1. Valores crudos del DFF de la NC
SELECT t.customer_trx_id, t.trx_number, t.org_id, DUMP(t.attribute_category) cat, DUMP(t.attribute5) a5,
       DUMP(t.attribute6) a6, DUMP(t.attribute7) a7, t.previous_customer_trx_id, t.interface_header_attribute6
  FROM ra_customer_trx_all t
 WHERE t.trx_number = 'A-0059-00036046';

PROMPT >>> 2. Numero que arma el paquete y si encuentra la factura
SELECT t.trx_number nc,
       DECODE(t.attribute5, '01', 'A', '02', 'A', '06', 'B', '07', 'B', '11', 'C', '12', 'C', '19', 'E', '20', 'E', '51', 'M', '52', 'M')
         || '-' || LPAD(CASE WHEN REGEXP_LIKE(t.attribute6, '^[0-9]+$') THEN TO_CHAR(TO_NUMBER(t.attribute6)) END, 4, '0')
         || '-' || LPAD(CASE WHEN REGEXP_LIKE(t.attribute7, '^[0-9]+$') THEN TO_CHAR(TO_NUMBER(t.attribute7)) END, 8, '0') armado,
       (SELECT COUNT(*) FROM ra_customer_trx_all o
         WHERE o.org_id = t.org_id AND o.complete_flag = 'Y'
           AND o.trx_number = DECODE(t.attribute5, '01', 'A', '02', 'A', '06', 'B', '07', 'B', '11', 'C', '12', 'C', '19', 'E', '20', 'E', '51', 'M', '52', 'M')
                              || '-' || LPAD(CASE WHEN REGEXP_LIKE(t.attribute6, '^[0-9]+$') THEN TO_CHAR(TO_NUMBER(t.attribute6)) END, 4, '0')
                              || '-' || LPAD(CASE WHEN REGEXP_LIKE(t.attribute7, '^[0-9]+$') THEN TO_CHAR(TO_NUMBER(t.attribute7)) END, 8, '0')) encontradas,
       (SELECT COUNT(*) FROM ra_customer_trx_all o WHERE o.trx_number = 'A-0059-00011561') con_ese_numero_todas_org
  FROM ra_customer_trx_all t
 WHERE t.trx_number = 'A-0059-00036046';

PROMPT >>> 3. Facturas con numero A-0059-00011561 (todas las orgs)
SELECT o.customer_trx_id, o.org_id, o.trx_number, o.trx_date, o.complete_flag, o.batch_source_id
  FROM ra_customer_trx_all o
 WHERE o.trx_number = 'A-0059-00011561';

PROMPT >>> 4. Lineas de impuesto de la NC
SELECT l.customer_trx_line_id, l.line_type, v.tax_code, l.taxable_amount, l.extended_amount, l.link_to_cust_trx_line_id
  FROM ra_customer_trx_all t, ra_customer_trx_lines_all l, ar_vat_tax_all_b v
 WHERE t.trx_number = 'A-0059-00036046'
   AND l.customer_trx_id = t.customer_trx_id
   AND v.vat_tax_id (+) = l.vat_tax_id
 ORDER BY l.line_type, l.customer_trx_line_id;

PROMPT >>> 5. Version compilada del paquete (debe tener el filtro XXRG4540)
SELECT line, text FROM all_source
 WHERE owner = 'APPS' AND name = 'XX_SIRCIP_PKG' AND type = 'PACKAGE BODY'
   AND (UPPER(text) LIKE '%XXRG4540%' OR UPPER(text) LIKE '%FUNCTION BUSCAR_ORIGINAL%')
 ORDER BY line;

PROMPT ===== FIN =====
SPOOL OFF
