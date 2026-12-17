SET SERVEROUTPUT ON SIZE UNLIMITED;

-- Backups (crear una sola vez si no existen de corridas anteriores)
-- CREATE TABLE bolinf.bkp_zx_lines_iva_fix AS SELECT * FROM zx_lines WHERE 1=0;
-- CREATE TABLE bolinf.bkp_ra_ctl_iva_fix   AS SELECT * FROM ra_customer_trx_lines_all WHERE 1=0;

DECLARE
  CURSOR c_detect IS
    SELECT rct.trx_number, rct.customer_trx_id,
           zl.tax_line_id, rctl.customer_trx_line_id,
           zl.tax_rate_id AS old_tax_rate_id, zl.tax_rate_code AS old_tax_rate_code
    FROM   zx_lines zl
    JOIN   ra_customer_trx_all rct        ON rct.customer_trx_id = zl.trx_id AND zl.application_id = 222
    JOIN   ra_customer_trx_lines_all rctl ON rctl.tax_line_id = zl.tax_line_id AND rctl.line_type = 'TAX'
    WHERE  zl.tax_regime_code = 'ARGENTINA-VAT'
    AND    zl.tax = 'VAT'
    AND    zl.line_amt <> 0
    AND    ABS(zl.tax_amt) > 1
    AND    NVL(zl.cancel_flag,'N') = 'N'
    AND    NVL(zl.historical_flag,'N') = 'N'
    AND    rct.bill_to_customer_id = 92802    -- Commodities
    AND    rct.cust_trx_type_id    = 107641   -- tipo de transacción
    AND    rct.batch_source_id     = 129236   -- origen
    AND    ABS(ROUND(ABS(zl.tax_amt) / ABS(zl.line_amt) * 100, 2) - zl.tax_rate) > 1;

  c_new_tax_rate_id CONSTANT NUMBER       := 10005;
  c_new_tax_rate_cd CONSTANT VARCHAR2(30) := 'IVA 21% (DV)';
  c_new_pct         CONSTANT NUMBER       := 21;

  v_fixed NUMBER := 0;
BEGIN
  FOR r IN c_detect LOOP

    INSERT INTO bolinf.bkp_zx_lines_iva_fix SELECT * FROM zx_lines WHERE tax_line_id = r.tax_line_id;
    INSERT INTO bolinf.bkp_ra_ctl_iva_fix   SELECT * FROM ra_customer_trx_lines_all WHERE customer_trx_line_id = r.customer_trx_line_id;

    UPDATE zx_lines
    SET tax_rate_id = c_new_tax_rate_id, tax_rate_code = c_new_tax_rate_cd, tax_rate = c_new_pct,
        last_updated_by = 6545, last_update_date = SYSDATE, last_update_login = 228004935
    WHERE tax_line_id = r.tax_line_id
    AND   tax_rate_id = r.old_tax_rate_id;

    UPDATE ra_customer_trx_lines_all
    SET vat_tax_id = c_new_tax_rate_id, tax_rate = c_new_pct,
        last_updated_by = 6545, last_update_date = SYSDATE, last_update_login = 228004935
    WHERE customer_trx_line_id = r.customer_trx_line_id
    AND   vat_tax_id = r.old_tax_rate_id;

    DBMS_OUTPUT.PUT_LINE('CORREGIDA: ' || r.trx_number || ' (customer_trx_id=' || r.customer_trx_id ||
                          ', origen ' || r.old_tax_rate_code || ' -> ' || c_new_tax_rate_cd || ')');
    v_fixed := v_fixed + 1;
  END LOOP;

  DBMS_OUTPUT.PUT_LINE('---------------------------------------------');
  DBMS_OUTPUT.PUT_LINE('Total corregidas: ' || v_fixed);
  DBMS_OUTPUT.PUT_LINE('NO se hizo COMMIT. Revisar. Si está OK: COMMIT. Si no: ROLLBACK.');
END;
/