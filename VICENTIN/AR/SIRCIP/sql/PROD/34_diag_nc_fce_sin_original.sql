/* =====================================================================
   SIRCIP - VICENTIN - PROD 34: NC FCE A-0077-00000225 / 226 sin factura original en la DDJJ
   Revisa como se vinculan a la factura: comprobante original, DFF, aplicaciones (como el
   registro 20 FCE del CAE) y lineas, para que la DDJJ las encuentre.
   Solo SELECT. Correr con F5 en TOAD (en PROD).
   Salida: D:\soporte_ebs\VICENTIN\AR\SIRCIP\salidas\PROD\34_diag_nc_fce_sin_original.txt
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
SPOOL D:\soporte_ebs\VICENTIN\AR\SIRCIP\salidas\PROD\34_diag_nc_fce_sin_original.txt

PROMPT >>> 1. Cabecera de las NC
SELECT t.customer_trx_id, t.trx_number, t.trx_date, tt.name tipo, t.complete_flag, t.previous_customer_trx_id,
       t.attribute_category, t.attribute5, t.attribute6, t.attribute7, t.attribute8, t.ct_reference,
       t.interface_header_context, t.interface_header_attribute1, t.interface_header_attribute6,
       t.global_attribute_category, t.comments
  FROM ra_customer_trx_all t, ra_cust_trx_types_all tt
 WHERE t.org_id = 83 AND t.trx_number IN ('A-0077-00000225', 'A-0077-00000226')
   AND tt.cust_trx_type_id = t.cust_trx_type_id AND tt.org_id = t.org_id;

PROMPT >>> 2. Aplicaciones de las NC (todas, cualquier estado)
SELECT t.trx_number nc, a.receivable_application_id, a.application_type, a.status, a.display,
       a.applied_customer_trx_id, o.trx_number aplicada_a, o.trx_date fecha_fc, a.amount_applied,
       a.apply_date, a.gl_date
  FROM ra_customer_trx_all t, ar_receivable_applications_all a, ra_customer_trx_all o
 WHERE t.org_id = 83 AND t.trx_number IN ('A-0077-00000225', 'A-0077-00000226')
   AND a.customer_trx_id = t.customer_trx_id
   AND o.customer_trx_id (+) = a.applied_customer_trx_id
 ORDER BY 1, 2;

PROMPT >>> 3. Lineas de las NC
SELECT t.trx_number nc, l.line_number, l.line_type, l.description, l.extended_amount, v.tax_code,
       l.previous_customer_trx_id, l.previous_customer_trx_line_id, l.interface_line_attribute1,
       l.interface_line_attribute6
  FROM ra_customer_trx_all t, ra_customer_trx_lines_all l, ar_vat_tax_all_b v
 WHERE t.org_id = 83 AND t.trx_number IN ('A-0077-00000225', 'A-0077-00000226')
   AND l.customer_trx_id = t.customer_trx_id
   AND v.vat_tax_id (+) = l.vat_tax_id
 ORDER BY 1, l.line_type, l.line_number;

PROMPT >>> 4. Facturas del cliente 30526712729 con SIRCIP en diciembre (candidatas a original)
SELECT o.trx_number, o.trx_date, tt.name tipo, v.tax_code, SUM(l.extended_amount) percepcion
  FROM ra_customer_trx_all o, ra_cust_trx_types_all tt, ra_customer_trx_lines_all l, ar_vat_tax_all_b v,
       hz_cust_accounts_all hca, hz_parties hp
 WHERE o.org_id = 83
   AND o.trx_date >= TO_DATE('01/12/2026', 'DD/MM/YYYY')
   AND tt.cust_trx_type_id = o.cust_trx_type_id AND tt.org_id = o.org_id AND tt.type = 'INV'
   AND hca.cust_account_id = o.bill_to_customer_id AND hp.party_id = hca.party_id
   AND hp.jgzz_fiscal_code || hca.global_attribute12 = '30526712729'
   AND l.customer_trx_id = o.customer_trx_id AND l.line_type = 'TAX'
   AND v.vat_tax_id = l.vat_tax_id AND v.tax_code LIKE 'SIRCIP%'
 GROUP BY o.trx_number, o.trx_date, tt.name, v.tax_code
 ORDER BY o.trx_date, o.trx_number;

PROMPT ===== FIN =====
SPOOL OFF
