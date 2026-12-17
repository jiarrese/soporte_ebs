-- =====================================================================
-- SR 4-0004499130 - Buscar factura para reproducir ORA-01400
-- (pago rapido con retencion de Ganancias) - Vicentin org 83 - TEST
-- v4: retenciones por localizacion Argentina (tablas JL_ZZ_AP_*)
-- Solo lectura. Ejecutar con F5 en TOAD (en TEST).
-- =====================================================================
SET ECHO OFF
SET FEEDBACK OFF
SET VERIFY OFF
SET DEFINE OFF
SET TIMING OFF
SET SQLBLANKLINES ON
SET TRIMSPOOL ON
SET LINESIZE 400
SET PAGESIZE 5000
WHENEVER SQLERROR CONTINUE
SPOOL "D:\soporte_ebs\VICENTIN\AP\XX AP Proceso Principal de Orden de Pago\sr_4-0004499130_buscar_factura.txt"

PROMPT >>> Base / fecha
SELECT SYS_CONTEXT('USERENV','DB_NAME') db, TO_CHAR(SYSDATE,'DD/MM/YYYY HH24:MI:SS') fecha FROM dual;

PROMPT >>> 0. Columnas de las tablas JL usadas (control)
COLUMN table_name  FORMAT A30
COLUMN column_name FORMAT A30
SELECT table_name, column_name
  FROM all_tab_columns
 WHERE owner = 'JL'
   AND table_name = 'JL_ZZ_AP_SUP_AWT_CD_ALL'
 ORDER BY table_name, column_id;

PROMPT >>> 1. Tipos de retencion definidos
COLUMN awt_type_code        FORMAT A20
COLUMN description FORMAT A60
SELECT awt_type_code, description, jurisdiction_type, end_date_active
  FROM jl_zz_ap_awt_types
 ORDER BY awt_type_code;

PROMPT >>> 2. Facturas impagas org 83 (6 meses) con retencion asignada, por tipo
SELECT t.awt_type_code, COUNT(DISTINCT w.invoice_id) facturas
  FROM jl_zz_ap_inv_dis_wh_all w,
       jl_zz_ap_sup_awt_cd_all     c,
       jl_zz_ap_supp_awt_types t,
       ap_invoices_all         ai
 WHERE c.supp_awt_code_id  = w.supp_awt_code_id
   AND t.supp_awt_type_id  = c.supp_awt_type_id
   AND ai.invoice_id       = w.invoice_id
   AND ai.org_id           = 83
   AND ai.cancelled_date   IS NULL
   AND ai.payment_status_flag = 'N'
   AND ai.invoice_date    >= ADD_MONTHS(SYSDATE, -6)
 GROUP BY t.awt_type_code
 ORDER BY 2 DESC;

PROMPT >>> 3. Candidatas con Ganancias (validadas, sin holds, sin AWT calculada)
COLUMN proveedor   FORMAT A40
COLUMN site        FORMAT A15
COLUMN invoice_num FORMAT A25
COLUMN tipos_ret   FORMAT A40
SELECT *
  FROM (
SELECT pv.vendor_name                         proveedor,
       pv.segment1                            nro_prov,
       ss.vendor_site_code                    site,
       ai.invoice_id,
       ai.invoice_num,
       TO_CHAR(ai.invoice_date,'DD/MM/YYYY')  fecha_fact,
       ai.invoice_currency_code               moneda,
       ai.invoice_amount,
       ps.amount_remaining                    saldo,
       (SELECT LISTAGG(x.awt_type_code, ',') WITHIN GROUP (ORDER BY x.awt_type_code)
          FROM (SELECT DISTINCT t2.awt_type_code
                  FROM jl_zz_ap_inv_dis_wh_all w2, jl_zz_ap_sup_awt_cd_all c2,
                       jl_zz_ap_supp_awt_types t2
                 WHERE w2.invoice_id = ai.invoice_id
                   AND c2.supp_awt_code_id = w2.supp_awt_code_id
                   AND t2.supp_awt_type_id = c2.supp_awt_type_id) x) tipos_ret
  FROM ap_invoices_all          ai,
       ap_payment_schedules_all ps,
       ap_suppliers             pv,
       ap_supplier_sites_all    ss
 WHERE ai.org_id                = 83
   AND ai.cancelled_date        IS NULL
   AND ai.payment_status_flag   = 'N'
   AND ai.invoice_date         >= ADD_MONTHS(SYSDATE, -6)
   AND ai.invoice_amount        > 0
   AND ps.invoice_id            = ai.invoice_id
   AND ps.amount_remaining      > 0
   AND pv.vendor_id             = ai.vendor_id
   AND ss.vendor_site_id        = ai.vendor_site_id
   AND EXISTS (SELECT 1
                 FROM jl_zz_ap_inv_dis_wh_all w, jl_zz_ap_sup_awt_cd_all c,
                      jl_zz_ap_supp_awt_types t
                WHERE w.invoice_id = ai.invoice_id
                  AND c.supp_awt_code_id = w.supp_awt_code_id
                  AND t.supp_awt_type_id = c.supp_awt_type_id
                  AND (UPPER(t.awt_type_code) LIKE '%GAN%' OR EXISTS (SELECT 1 FROM jl_zz_ap_awt_types ty WHERE ty.awt_type_code = t.awt_type_code AND UPPER(ty.description) LIKE '%GANANC%')))
   AND NOT EXISTS (SELECT 1 FROM ap_holds_all h
                    WHERE h.invoice_id = ai.invoice_id
                      AND h.release_lookup_code IS NULL)
   AND NOT EXISTS (SELECT 1 FROM ap_invoice_distributions_all d
                    WHERE d.invoice_id = ai.invoice_id
                      AND d.line_type_lookup_code = 'AWT')
   AND NOT EXISTS (SELECT 1 FROM ap_invoice_distributions_all d
                    WHERE d.invoice_id = ai.invoice_id
                      AND NVL(d.match_status_flag,'N') <> 'A')
   AND EXISTS (SELECT 1 FROM ap_invoice_distributions_all d
                WHERE d.invoice_id = ai.invoice_id)
 ORDER BY CASE WHEN UPPER(pv.vendor_name) LIKE '%CAMATO%' THEN 1 ELSE 2 END,
          ai.invoice_date DESC
       )
 WHERE ROWNUM <= 20;

PROMPT ===== FIN =====
SPOOL OFF
