-- 1) Header
SELECT customer_trx_id, trx_number, trx_date, org_id, bill_to_customer_id
FROM   ra_customer_trx_all
WHERE  customer_trx_id = 4666195;

-- 2) Líneas de la factura (REV y TAX), con el link entre ellas
SELECT customer_trx_line_id, line_type, link_to_cust_trx_line_id,
       tax_rate, extended_amount, quantity_invoiced, unit_selling_price,
       description
FROM   ra_customer_trx_lines_all
WHERE  customer_trx_id = 4666195
ORDER  BY line_type, link_to_cust_trx_line_id, customer_trx_line_id;

-- 3) ¿Está en eBTax (ZX_LINES)?
SELECT tax_line_id, trx_line_id, tax_rate_code, tax_rate, tax_amt,
       tax_regime_code, tax, tax_status_code
FROM   zx_lines
WHERE  trx_id = 4666195
AND    application_id = 222
AND    entity_code = 'TRANSACTIONS';

-- 4) Si (3) no trae filas, es el motor legacy JL_AR — traigo las columnas antes de asumir estructura
SELECT table_name, column_name
FROM   all_tab_columns
WHERE  table_name IN ('JL_ZZ_AR_TX_CATEG','JL_AR_AP_TAX_LNS_ALL','AR_VAT_TAX_ALL')
ORDER  BY table_name, column_id;


-- 5) Columnas reales de ZX_LINES
SELECT column_name FROM all_tab_columns
WHERE table_name = 'ZX_LINES' ORDER BY column_id;

-- 6) Columnas reales de XLA_AE_HEADERS
SELECT column_name FROM all_tab_columns
WHERE table_name = 'XLA_AE_HEADERS' ORDER BY column_id;


-- 7) Columnas de ZX_RATES_B (para traer la tasa "21%" hermana sin adivinar)
SELECT column_name FROM all_tab_columns
WHERE table_name = 'ZX_RATES_B' ORDER BY column_id;

-- 8) Columnas de RA_CUSTOMER_TRX_LINES_ALL relacionadas a tax/rate
SELECT column_name FROM all_tab_columns
WHERE table_name = 'RA_CUSTOMER_TRX_LINES_ALL'
AND (column_name LIKE '%TAX%' OR column_name LIKE '%RATE%')
ORDER BY column_id;

-- 9) Detalle completo de la línea de tax en ZX_LINES (con las columnas confirmadas)
SELECT tax_line_id, trx_line_id, tax_rate_id, tax_status_id, tax_jurisdiction_id,
       tax_regime_code, tax, tax_status_code, tax_rate_code, tax_rate,
       offset_flag, adjusted_doc_tax_line_id, historical_flag, cancel_flag,
       self_assessed_flag, tax_amt, taxable_amt, tax_rate_type
FROM   zx_lines
WHERE  tax_line_id = 514969530;


-- 10) Candidatos de tasa 21% (mismo regimen/tax/status que la línea actual)
SELECT tax_rate_id, tax_rate_code, tax_status_code, percentage_rate,
       tax_jurisdiction_code, recovery_type_code, effective_from, effective_to, active_flag
FROM   zx_rates_b
WHERE  tax_regime_code = 'ARGENTINA-VAT'
AND    tax = 'VAT'
AND    tax_status_code = 'STANDARD'
AND    percentage_rate = 21
ORDER  BY effective_from DESC;

-- 11) Valores actuales de la línea TAX en RA_CUSTOMER_TRX_LINES_ALL (la 195904927)
SELECT customer_trx_line_id, tax_line_id, vat_tax_id, tax_rate,
       tax_classification_code, taxable_amount, tax_recoverable
FROM   ra_customer_trx_lines_all
WHERE  customer_trx_line_id = 195904927;

-- 12) Qué TAX_RATE_ID de 21% se está usando realmente en comprobantes NC FC SEC CMD recientes, org 83
SELECT zl.tax_rate_id, zl.tax_rate_code, zl.tax_status_id, COUNT(*) cant,
       MIN(rct.trx_date) desde, MAX(rct.trx_date) hasta
FROM   zx_lines zl
JOIN   ra_customer_trx_all rct ON rct.customer_trx_id = zl.trx_id
WHERE  zl.application_id = 222
AND    zl.tax_regime_code = 'ARGENTINA-VAT'
AND    zl.tax = 'VAT'
AND    zl.tax_rate = 21
AND    rct.cust_trx_type_id = 107641
AND    rct.org_id = 83
AND    rct.trx_date >= ADD_MONTHS(SYSDATE, -3)
AND    rct.customer_trx_id <> 4666195
GROUP  BY zl.tax_rate_id, zl.tax_rate_code, zl.tax_status_id
ORDER  BY cant DESC;

-- 13) Tipo de comprobante y org de esta factura, para acotar bien el filtro de arriba
SELECT rct.cust_trx_type_id, ctt.name, rct.org_id
FROM   ra_customer_trx_all rct
JOIN   ra_cust_trx_types_all ctt ON ctt.cust_trx_type_id = rct.cust_trx_type_id
                                  AND ctt.org_id = rct.org_id
WHERE  rct.customer_trx_id = 4666195;

-- ¿Existe un IVA 21% (DF) con el mismo TAX_STATUS_ID que se use en algún lado?
SELECT COUNT(*) 
FROM zx_lines 
WHERE tax_rate_id IN (SELECT tax_rate_id FROM zx_rates_b 
                       WHERE tax_rate_code = 'IVA 21% (DF)' AND tax_status_code='STANDARD');
                       
                       
SELECT rct.org_id, rct.trx_number, rct.trx_date, rct.bill_to_customer_id,
       zl.tax_line_id, zl.trx_id AS trx_id_ref, zl.trx_line_id,
       zl.tax_rate_id, zl.tax_rate_code, zl.tax_rate AS tasa_declarada,
       zl.taxable_amt, zl.tax_amt,
       ROUND(ABS(zl.tax_amt) / ABS(zl.taxable_amt) * 100, 2) AS tasa_implicita
FROM   zx_lines zl
JOIN   ra_customer_trx_all rct ON rct.customer_trx_id = zl.trx_id
                                AND zl.application_id = 222
WHERE  zl.tax_regime_code = 'ARGENTINA-VAT'
AND    zl.tax = 'VAT'
AND    zl.taxable_amt <> 0
AND    NVL(zl.cancel_flag,'N') = 'N'
AND    NVL(zl.historical_flag,'N') = 'N'
AND    ABS(ROUND(ABS(zl.tax_amt) / ABS(zl.taxable_amt) * 100, 2) - zl.tax_rate) > 1
AND rct.org_id = 83
AND rct.trx_date >= to_date('01/04/2026', 'dd/mm/yyyy')
ORDER  BY rct.trx_date DESC, rct.trx_number;


SELECT tax_line_id, trx_line_id, line_amt, taxable_amt, unrounded_taxable_amt,
       tax_amt, trx_line_quantity, mrc_tax_line_flag, compounding_tax_flag,
       ref_doc_trx_id, ref_doc_line_id, adjusted_doc_tax_line_id
FROM   zx_lines
WHERE  tax_line_id = 514969530;


SELECT rct.org_id, rct.trx_number, rct.trx_date, rct.bill_to_customer_id,
       zl.tax_line_id, zl.trx_id AS trx_id_ref, zl.trx_line_id,
       zl.tax_rate_id, zl.tax_rate_code, zl.tax_rate AS tasa_declarada,
       zl.line_amt, zl.tax_amt,
       ROUND(ABS(zl.tax_amt) / ABS(zl.line_amt) * 100, 2) AS tasa_implicita
FROM   zx_lines zl
JOIN   ra_customer_trx_all rct ON rct.customer_trx_id = zl.trx_id
                                AND zl.application_id = 222
WHERE  zl.tax_regime_code = 'ARGENTINA-VAT'
AND    zl.tax = 'VAT'
AND    zl.line_amt <> 0
AND    NVL(zl.cancel_flag,'N') = 'N'
AND    NVL(zl.historical_flag,'N') = 'N'
AND    ABS(ROUND(ABS(zl.tax_amt) / ABS(zl.line_amt) * 100, 2) - zl.tax_rate) > 1
AND rct.org_id = 83
AND rct.trx_date >= to_date('01/04/2026', 'dd/mm/yyyy')
ORDER  BY rct.trx_date DESC, rct.trx_number;


SELECT column_name FROM all_tab_columns
WHERE table_name = 'RA_CUSTOMER_TRX_ALL'
AND (column_name LIKE '%SOURCE%' OR column_name LIKE '%ORIG%' OR column_name LIKE '%BATCH%')
ORDER BY column_id;


SELECT rct.org_id, rct.trx_number, rct.trx_date, rct.bill_to_customer_id,
       rct.cust_trx_type_id, rct.batch_source_id,
       zl.tax_line_id, zl.trx_id AS trx_id_ref, zl.trx_line_id,
       zl.tax_rate_id, zl.tax_rate_code, zl.tax_rate AS tasa_declarada,
       zl.line_amt, zl.tax_amt,
       ROUND(ABS(zl.tax_amt) / ABS(zl.line_amt) * 100, 2) AS tasa_implicita
FROM   zx_lines zl
JOIN   ra_customer_trx_all rct ON rct.customer_trx_id = zl.trx_id
                                AND zl.application_id = 222
WHERE  zl.tax_regime_code = 'ARGENTINA-VAT'
AND    zl.tax = 'VAT'
AND    zl.line_amt <> 0
AND    ABS(zl.tax_amt) > 1
AND    NVL(zl.cancel_flag,'N') = 'N'
AND    NVL(zl.historical_flag,'N') = 'N'
AND    rct.bill_to_customer_id = 92802      -- Commodities
AND    rct.cust_trx_type_id = 107641        -- tipo de transacción
AND    rct.batch_source_id = 129236         -- origen
AND    ABS(ROUND(ABS(zl.tax_amt) / ABS(zl.line_amt) * 100, 2) - zl.tax_rate) > 1
ORDER  BY rct.trx_date, rct.trx_number;

CREATE TABLE bolinf.bkp_zx_lines_iva_fix   AS SELECT * FROM zx_lines WHERE 1=0;
CREATE TABLE bolinf.bkp_ra_ctl_iva_fix     AS SELECT * FROM ra_customer_trx_lines_all WHERE 1=0;
