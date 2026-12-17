-- ============================================================
-- FIX IVA: customer_trx_id 4666195 (línea TAX 195904927)
-- Corrige tax_rate_id 10011 (IVA 10.50% DF) -> 10005 (IVA 21% DV)
-- El importe (TAX_AMT) NO se toca: ya está calculado al 21% correcto
-- A nivel contable no hace falta tocar nada (confirmado: misma cuenta 1022)
-- ============================================================

-- 0) Backup acumulativo (crear las tablas una sola vez; después solo INSERT)
CREATE TABLE bolinf.bkp_zx_lines_iva_fix   AS SELECT * FROM zx_lines WHERE 1=0;
CREATE TABLE bolinf.bkp_ra_ctl_iva_fix     AS SELECT * FROM ra_customer_trx_lines_all WHERE 1=0;

INSERT INTO bolinf.bkp_zx_lines_iva_fix
SELECT * FROM zx_lines WHERE tax_line_id = 514969530;

INSERT INTO bolinf.bkp_ra_ctl_iva_fix
SELECT * FROM ra_customer_trx_lines_all WHERE customer_trx_line_id = 195904927;

COMMIT;

-- 1) Pre-verificación
SELECT tax_line_id, tax_rate_id, tax_rate_code, tax_rate, tax_amt
FROM zx_lines WHERE tax_line_id = 514969530;

SELECT customer_trx_line_id, vat_tax_id, tax_rate
FROM ra_customer_trx_lines_all WHERE customer_trx_line_id = 195904927;

-- 2) UPDATE (con guarda: solo pisa si sigue en el valor viejo esperado — evita re-aplicar un fix ya corrido)
UPDATE zx_lines
SET tax_rate_id      = 10005,
    tax_rate_code    = 'IVA 21% (DV)',
    tax_rate         = 21,
    last_updated_by  = 6545,
    last_update_date = SYSDATE,
    last_update_login = 228004935
WHERE tax_line_id = 514969530
AND   tax_rate_id = 10011;

UPDATE ra_customer_trx_lines_all
SET vat_tax_id       = 10005,
    tax_rate         = 21,
    last_updated_by  = 6545,
    last_update_date = SYSDATE,
    last_update_login = 228004935
WHERE customer_trx_line_id = 195904927
AND   vat_tax_id = 10011;

-- 3) Post-verificación (esperado: tax_rate_id=10005, tax_rate_code='IVA 21% (DV)', tax_rate=21, tax_amt SIN CAMBIOS)
SELECT tax_line_id, tax_rate_id, tax_rate_code, tax_rate, tax_amt
FROM zx_lines WHERE tax_line_id = 514969530;

SELECT customer_trx_line_id, vat_tax_id, tax_rate
FROM ra_customer_trx_lines_all WHERE customer_trx_line_id = 195904927;

-- Si post-verificación OK:
COMMIT;

-- ============================================================
-- ROLLBACK (si algo no cierra, restaurar desde backup, ANTES del commit)
-- ============================================================
-- UPDATE zx_lines z
-- SET (tax_rate_id, tax_rate_code, tax_rate, last_updated_by, last_update_date, last_update_login) =
--     (SELECT tax_rate_id, tax_rate_code, tax_rate, last_updated_by, last_update_date, last_update_login
--      FROM bolinf.bkp_zx_lines_iva_fix b WHERE b.tax_line_id = z.tax_line_id)
-- WHERE z.tax_line_id = 514969530;
--
-- UPDATE ra_customer_trx_lines_all r
-- SET (vat_tax_id, tax_rate, last_updated_by, last_update_date, last_update_login) =
--     (SELECT vat_tax_id, tax_rate, last_updated_by, last_update_date, last_update_login
--      FROM bolinf.bkp_ra_ctl_iva_fix b WHERE b.customer_trx_line_id = r.customer_trx_line_id)
-- WHERE r.customer_trx_line_id = 195904927;
-- COMMIT;