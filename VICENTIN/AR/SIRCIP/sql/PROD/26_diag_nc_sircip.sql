/* =====================================================================
   SIRCIP - VICENTIN - PROD 26: Notas de Credito - como llegan hoy las percepciones IIBB a las NC
   Guia COMARB "Tratamiento de Notas de Credito": la NC devuelve la percepcion (tipo 1/4/5),
   montos negativos, campo 15 = cbte original, CRC del periodo original, original declarado
   en SIRCIP en los ultimos 3 meses.
   Este diagnostico mira como se generan las NC en Vicentin (org 83) y como viaja la
   percepcion (TOPSF hoy, TOPSI desde 01/12) para definir el tratamiento.
   Solo SELECT. Correr con F5 en TOAD (en PROD).
   Salida: D:\soporte_ebs\VICENTIN\AR\SIRCIP\salidas\PROD\26_diag_nc_sircip.txt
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
SPOOL D:\soporte_ebs\VICENTIN\AR\SIRCIP\salidas\PROD\26_diag_nc_sircip.txt

PROMPT >>> 1. NC org 83 ultimos 180 dias por tipo y origen - con original, con TOPSF, con TOPSI
SELECT tt.cust_trx_type_id, tt.name tipo, bs.name origen, bs.batch_source_type tipo_origen,
       COUNT(*) nc,
       SUM(CASE WHEN t.previous_customer_trx_id IS NOT NULL THEN 1 ELSE 0 END) con_original,
       SUM(CASE WHEN EXISTS (SELECT 1 FROM ra_customer_trx_lines_all l, ar_vat_tax_all_b v, jl_zz_ar_tx_categ_all c
                              WHERE l.customer_trx_id = t.customer_trx_id AND l.line_type = 'TAX'
                                AND v.vat_tax_id = l.vat_tax_id AND c.tax_category_id = TO_NUMBER(v.global_attribute1)
                                AND c.org_id = v.org_id AND c.tax_category = 'TOPSF' AND l.extended_amount <> 0)
                THEN 1 ELSE 0 END) con_topsf,
       SUM(CASE WHEN EXISTS (SELECT 1 FROM ra_customer_trx_lines_all l, ar_vat_tax_all_b v, jl_zz_ar_tx_categ_all c
                              WHERE l.customer_trx_id = t.customer_trx_id AND l.line_type = 'TAX'
                                AND v.vat_tax_id = l.vat_tax_id AND c.tax_category_id = TO_NUMBER(v.global_attribute1)
                                AND c.org_id = v.org_id AND c.tax_category = 'TOPSI' AND l.extended_amount <> 0)
                THEN 1 ELSE 0 END) con_topsi,
       MIN(t.trx_date) desde, MAX(t.trx_date) hasta
  FROM ra_customer_trx_all t, ra_cust_trx_types_all tt, ra_batch_sources_all bs
 WHERE t.org_id = 83
   AND t.trx_date >= TRUNC(SYSDATE) - 180
   AND tt.cust_trx_type_id = t.cust_trx_type_id AND tt.org_id = t.org_id
   AND tt.type = 'CM'
   AND bs.batch_source_id = t.batch_source_id AND bs.org_id = t.org_id
 GROUP BY tt.cust_trx_type_id, tt.name, bs.name, bs.batch_source_type
 ORDER BY nc DESC;

PROMPT >>> 2. Ultimas 40 NC con TOPSF - percepcion de la NC vs la del original (total o proporcional)
SELECT *
  FROM (SELECT t.trx_number nc, t.trx_date fecha_nc, tt.name tipo, bs.name origen,
               o.trx_number original, o.trx_date fecha_orig,
               TRUNC(MONTHS_BETWEEN(TRUNC(t.trx_date, 'MM'), TRUNC(o.trx_date, 'MM'))) meses_dif,
               v.tax_code, SUM(l.taxable_amount) base_nc, SUM(l.extended_amount) perc_nc,
               (SELECT SUM(ol.extended_amount) FROM ra_customer_trx_lines_all ol
                 WHERE ol.customer_trx_id = o.customer_trx_id AND ol.line_type = 'TAX' AND ol.vat_tax_id = l.vat_tax_id) perc_orig,
               (SELECT SUM(ll.extended_amount) FROM ra_customer_trx_lines_all ll
                 WHERE ll.customer_trx_id = t.customer_trx_id AND ll.line_type = 'LINE') neto_nc,
               (SELECT SUM(ll.extended_amount) FROM ra_customer_trx_lines_all ll
                 WHERE ll.customer_trx_id = o.customer_trx_id AND ll.line_type = 'LINE') neto_orig
          FROM ra_customer_trx_all t, ra_cust_trx_types_all tt, ra_batch_sources_all bs,
               ra_customer_trx_lines_all l, ar_vat_tax_all_b v, jl_zz_ar_tx_categ_all c, ra_customer_trx_all o
         WHERE t.org_id = 83
           AND t.trx_date >= TRUNC(SYSDATE) - 365
           AND tt.cust_trx_type_id = t.cust_trx_type_id AND tt.org_id = t.org_id AND tt.type = 'CM'
           AND bs.batch_source_id = t.batch_source_id AND bs.org_id = t.org_id
           AND l.customer_trx_id = t.customer_trx_id AND l.line_type = 'TAX'
           AND v.vat_tax_id = l.vat_tax_id
           AND c.tax_category_id = TO_NUMBER(v.global_attribute1) AND c.org_id = v.org_id
           AND c.tax_category = 'TOPSF'
           AND o.customer_trx_id (+) = t.previous_customer_trx_id
         GROUP BY t.customer_trx_id, t.trx_number, t.trx_date, tt.name, bs.name, o.customer_trx_id, o.trx_number,
                  o.trx_date, v.tax_code, l.vat_tax_id
         HAVING SUM(l.extended_amount) <> 0
         ORDER BY t.trx_date DESC)
 WHERE ROWNUM <= 40;

PROMPT >>> 3. Reglas del motor Latino para TOPSF y TOPSI por tipo de transaccion (org 83)
SELECT c.tax_category, tt.name tipo_trx, tt.type clase, r.*
  FROM jl_zz_ar_tx_rules_all r, jl_zz_ar_tx_categ_all c, ra_cust_trx_types_all tt
 WHERE r.org_id = 83
   AND c.tax_category_id = r.tax_category_id AND c.org_id = r.org_id
   AND c.tax_category IN ('TOPSF', 'TOPSI')
   AND tt.cust_trx_type_id (+) = r.cust_trx_type_id AND tt.org_id (+) = r.org_id
 ORDER BY c.tax_category, tt.name, r.priority;

PROMPT >>> 4. Tipos de transaccion NC (org 83) - tipo de credito, reglas de cálculo
SELECT tt.cust_trx_type_id, tt.name, tt.description, tt.type, tt.tax_calculation_flag, tt.status,
       tt.start_date, tt.end_date, tt.global_attribute_category, tt.global_attribute1, tt.global_attribute2,
       tt.global_attribute3, tt.global_attribute4, tt.global_attribute5, tt.global_attribute6
  FROM ra_cust_trx_types_all tt
 WHERE tt.org_id = 83 AND tt.type = 'CM'
   AND NVL(tt.end_date, SYSDATE + 1) > SYSDATE
 ORDER BY tt.name;

PROMPT >>> 5. Facturas con TOPSI desde 01/12/2026 y NC que ya las acreditaron
SELECT o.trx_number factura, o.trx_date, v.tax_code, SUM(l.extended_amount) perc_fc,
       t.trx_number nc, t.trx_date fecha_nc, tt.name tipo_nc,
       (SELECT SUM(nl.extended_amount) FROM ra_customer_trx_lines_all nl, ar_vat_tax_all_b nv
         WHERE nl.customer_trx_id = t.customer_trx_id AND nl.line_type = 'TAX'
           AND nv.vat_tax_id = nl.vat_tax_id AND nv.tax_code LIKE 'SIRCIP%') perc_sircip_nc
  FROM ra_customer_trx_all o, ra_customer_trx_lines_all l, ar_vat_tax_all_b v,
       ra_customer_trx_all t, ra_cust_trx_types_all tt
 WHERE o.org_id = 83
   AND o.trx_date >= TO_DATE('01/12/2026', 'DD/MM/YYYY')
   AND l.customer_trx_id = o.customer_trx_id AND l.line_type = 'TAX'
   AND v.vat_tax_id = l.vat_tax_id AND v.tax_code LIKE 'SIRCIP%'
   AND t.previous_customer_trx_id (+) = o.customer_trx_id
   AND tt.cust_trx_type_id (+) = t.cust_trx_type_id AND tt.org_id (+) = t.org_id
 GROUP BY o.customer_trx_id, o.trx_number, o.trx_date, v.tax_code, t.customer_trx_id, t.trx_number, t.trx_date, tt.name
 ORDER BY o.trx_date, o.trx_number;

PROMPT >>> 6. Custom XX OM ARSA Evaluar NC - ejecuciones ultimos 365 dias (para ver si aplica a Vicentin)
SELECT p.concurrent_program_name, r.request_id, r.actual_start_date, r.argument_text,
       rv.responsibility_name, r.phase_code, r.status_code
  FROM fnd_concurrent_requests r, fnd_concurrent_programs p, fnd_responsibility_vl rv
 WHERE p.concurrent_program_id = r.concurrent_program_id
   AND p.application_id = r.program_application_id
   AND p.concurrent_program_name IN ('XXOMNCPERC', 'XXOMNCPERCBXB')
   AND r.requested_start_date >= SYSDATE - 365
   AND rv.responsibility_id (+) = r.responsibility_id
   AND rv.application_id (+) = r.responsibility_application_id
   AND ROWNUM <= 30;

PROMPT >>> 7. Lookup XX_OM_ARSA_REC_PARCIALES (impuestos que se devuelven en devolucion parcial)
SELECT lookup_code, meaning, description, enabled_flag, start_date_active, end_date_active
  FROM fnd_lookup_values
 WHERE lookup_type = 'XX_OM_ARSA_REC_PARCIALES' AND language = 'ESA'
 ORDER BY 1;

PROMPT ===== FIN =====
SPOOL OFF
