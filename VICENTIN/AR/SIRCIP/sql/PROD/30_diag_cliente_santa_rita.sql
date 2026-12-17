/* =====================================================================
   SIRCIP - VICENTIN - PROD 30: Diagnostico cliente SANTA RITA S.R.L. (pedido 10874)
   El pedido calcula TOPSF = IIBB SF 0 (0%) y TOPSI = SIRCIP 0.10.
   Nora: clase C-RI-PIVA-FSA-L, no le percibe y no tiene excepciones.
   Revisa: CUIT y sitios, clase de contribuyente, excepciones TOPSF/TOPSI, padron Santa Fe,
   padron SIRCIP, facturas anteriores (que percepcion SF tenian) y ultimas corridas del padron SF.
   Solo SELECT. Correr con F5 en TOAD (en PROD).
   Salida: D:\soporte_ebs\VICENTIN\AR\SIRCIP\salidas\PROD\30_diag_cliente_santa_rita.txt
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
SPOOL D:\soporte_ebs\VICENTIN\AR\SIRCIP\salidas\PROD\30_diag_cliente_santa_rita.txt

PROMPT >>> 1. Cliente, CUIT, clase de contribuyente (cuenta) y sitios de la org 83
SELECT hp.party_id, hp.party_name, hp.jgzz_fiscal_code || hca.global_attribute12 cuit, hca.cust_account_id,
       hca.account_number, hca.global_attribute_category, hca.global_attribute8, hca.global_attribute9,
       hca.global_attribute10, hca.global_attribute11
  FROM hz_parties hp, hz_cust_accounts_all hca
 WHERE hca.party_id = hp.party_id
   AND hp.party_name LIKE 'SANTA RITA S.R.L.%';

SELECT hca.account_number, s.cust_acct_site_id address_id, su.site_use_id, su.site_use_code, su.location,
       su.status, hl.address1, hl.city, hl.province, s.org_id
  FROM hz_parties hp, hz_cust_accounts_all hca, hz_cust_acct_sites_all s, hz_cust_site_uses_all su,
       hz_party_sites ps, hz_locations hl
 WHERE hca.party_id = hp.party_id
   AND hp.party_name LIKE 'SANTA RITA S.R.L.%'
   AND s.cust_account_id = hca.cust_account_id AND s.org_id = 83
   AND su.cust_acct_site_id = s.cust_acct_site_id
   AND ps.party_site_id = s.party_site_id AND hl.location_id = ps.location_id
 ORDER BY su.site_use_code, su.site_use_id;

PROMPT >>> 2. Condiciones de contribuyente por sitio (TOPSF / TOPSI)
SELECT s.cust_acct_site_id address_id, c.tax_category, cc.*
  FROM hz_parties hp, hz_cust_accounts_all hca, hz_cust_acct_sites_all s,
       jl_zz_ar_tx_cus_cls_all cc, jl_zz_ar_tx_categ_all c
 WHERE hca.party_id = hp.party_id
   AND hp.party_name LIKE 'SANTA RITA S.R.L.%'
   AND s.cust_account_id = hca.cust_account_id AND s.org_id = 83
   AND cc.address_id = s.cust_acct_site_id
   AND c.tax_category_id = cc.tax_category_id AND c.org_id = cc.org_id
   AND c.tax_category IN ('TOPSF', 'TOPSI')
 ORDER BY 1, 2;

PROMPT >>> 3. Excepciones por sitio TOPSF / TOPSI (todas las fechas)
SELECT e.address_id, c.tax_category, v.tax_code, e.start_date_active, e.end_date_active,
       e.attribute1, e.attribute2, e.attribute3, e.attribute4, e.creation_date, e.last_update_date
  FROM hz_parties hp, hz_cust_accounts_all hca, hz_cust_acct_sites_all s,
       jl_zz_ar_tx_exc_cus_all e, jl_zz_ar_tx_categ_all c, ar_vat_tax_all_b v
 WHERE hca.party_id = hp.party_id
   AND hp.party_name LIKE 'SANTA RITA S.R.L.%'
   AND s.cust_account_id = hca.cust_account_id AND s.org_id = 83
   AND e.address_id = s.cust_acct_site_id
   AND c.tax_category_id = e.tax_category_id AND c.org_id = e.org_id
   AND c.tax_category IN ('TOPSF', 'TOPSI')
   AND v.vat_tax_id (+) = e.tax_code_id
 ORDER BY c.tax_category, e.start_date_active DESC;

PROMPT >>> 4. Padron SIRCIP del CUIT
SELECT p.periodo, p.cuit, p.razon_social, p.jurisdiccion_sede, p.crc, p.letra, p.campo7
  FROM bolinf.xx_sircip_padron p
 WHERE p.cuit IN (SELECT hp.jgzz_fiscal_code || hca.global_attribute12
                    FROM hz_parties hp, hz_cust_accounts_all hca
                   WHERE hca.party_id = hp.party_id AND hp.party_name LIKE 'SANTA RITA S.R.L.%')
 ORDER BY p.periodo;

PROMPT >>> 5. Tablas del padron Santa Fe (para ubicar donde buscar el CUIT)
SELECT owner, table_name, num_rows, last_analyzed
  FROM all_tables
 WHERE (table_name LIKE '%IBSF%' OR table_name LIKE '%PADRON%SF%' OR table_name LIKE '%SF%PADRON%')
 ORDER BY 1, 2;

PROMPT >>> 6. Ultimas corridas del padron Santa Fe (XXARIIBBSF) y su resultado
SELECT *
  FROM (SELECT r.request_id, r.actual_start_date, r.actual_completion_date, r.phase_code, r.status_code,
               r.argument_text, r.completion_text
          FROM fnd_concurrent_requests r, fnd_concurrent_programs p
         WHERE p.concurrent_program_id = r.concurrent_program_id
           AND p.application_id = r.program_application_id
           AND p.concurrent_program_name = 'XXARIIBBSF'
         ORDER BY r.request_id DESC)
 WHERE ROWNUM <= 10;

PROMPT >>> 7. Facturas del cliente ultimos 6 meses - percepciones IIBB (que le venia percibiendo)
SELECT t.trx_number, t.trx_date, tt.name tipo, c.tax_category, v.tax_code, SUM(l.extended_amount) importe
  FROM hz_parties hp, hz_cust_accounts_all hca, ra_customer_trx_all t, ra_cust_trx_types_all tt,
       ra_customer_trx_lines_all l, ar_vat_tax_all_b v, jl_zz_ar_tx_categ_all c
 WHERE hca.party_id = hp.party_id
   AND hp.party_name LIKE 'SANTA RITA S.R.L.%'
   AND t.bill_to_customer_id = hca.cust_account_id AND t.org_id = 83
   AND t.trx_date >= ADD_MONTHS(TRUNC(SYSDATE), -6)
   AND tt.cust_trx_type_id = t.cust_trx_type_id AND tt.org_id = t.org_id
   AND l.customer_trx_id = t.customer_trx_id AND l.line_type = 'TAX'
   AND v.vat_tax_id = l.vat_tax_id
   AND c.tax_category_id = TO_NUMBER(v.global_attribute1) AND c.org_id = v.org_id
   AND c.tax_regime = 'PROVINCIAL'
 GROUP BY t.trx_number, t.trx_date, tt.name, c.tax_category, v.tax_code
 ORDER BY t.trx_date DESC, t.trx_number;

PROMPT >>> 8. Log del proceso SIRCIP para este CUIT
SELECT l.request_id, l.proceso, l.nivel, l.accion, l.periodo, l.address_id, l.jurisdiccion, l.tax_code, l.mensaje
  FROM bolinf.xx_sircip_log l
 WHERE l.cuit IN (SELECT hp.jgzz_fiscal_code || hca.global_attribute12
                    FROM hz_parties hp, hz_cust_accounts_all hca
                   WHERE hca.party_id = hp.party_id AND hp.party_name LIKE 'SANTA RITA S.R.L.%')
 ORDER BY l.log_id DESC;

PROMPT ===== FIN =====
SPOOL OFF
