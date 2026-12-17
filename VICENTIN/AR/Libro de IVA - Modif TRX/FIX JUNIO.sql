SET SERVEROUTPUT ON SIZE UNLIMITED;

DECLARE
  TYPE t_trx_list IS TABLE OF VARCHAR2(20);
  v_trx_numbers t_trx_list := t_trx_list(
    'A-0009-00042420','A-0009-00042421','A-0009-00042422','A-0009-00042423',
    'A-0009-00042424','A-0009-00042425','A-0009-00042426','A-0009-00042427',
    'A-0009-00042439','A-0009-00042440','A-0009-00042441','A-0009-00042442',
    'A-0009-00042443','A-0009-00042459','A-0009-00042461','A-0009-00042462',
    'A-0009-00042463','A-0009-00042464','A-0009-00042465','A-0009-00042466',
    'A-0009-00042467','A-0009-00042468','A-0009-00042469','A-0009-00042470',
    'A-0009-00042471','A-0009-00042472','A-0009-00042473','A-0009-00042474',
    'A-0009-00042476','A-0009-00042477','A-0009-00042478','A-0009-00042479',
    'A-0009-00042480','A-0009-00042481','A-0009-00042482','A-0009-00042483',
    'A-0009-00042484','A-0009-00042485','A-0009-00042486','A-0009-00042487',
    'A-0009-00042488','A-0009-00042489','A-0009-00042490','A-0009-00042491',
    'A-0009-00042492','A-0009-00042493','A-0009-00042494','A-0009-00042495',
    'A-0009-00042496','A-0009-00042497','A-0009-00042498','A-0009-00042499',
    'A-0009-00042500','A-0009-00042501','A-0009-00042502','A-0009-00042503',
    'A-0009-00042504','A-0009-00042505','A-0009-00042512','A-0009-00042513',
    'A-0009-00042514','A-0009-00042515','A-0009-00042516','A-0009-00042517',
    'A-0009-00042518','A-0009-00042519'
  );

  c_org_id              CONSTANT NUMBER      := 83;
  c_bill_to_customer_id CONSTANT NUMBER      := 92802;  -- COMMODITIES S.A.
  c_cust_trx_type_id    CONSTANT NUMBER      := 107641; -- NC FC SEC CMD
  c_old_tax_rate_id     CONSTANT NUMBER      := 10011;
  c_new_tax_rate_id     CONSTANT NUMBER      := 10005;
  c_new_tax_rate_cd     CONSTANT VARCHAR2(30):= 'IVA 21% (DV)';
  c_new_pct             CONSTANT NUMBER      := 21;

  v_customer_trx_id ra_customer_trx_all.customer_trx_id%TYPE;
  v_ctl_id          ra_customer_trx_lines_all.customer_trx_line_id%TYPE;
  v_tax_line_id     ra_customer_trx_lines_all.tax_line_id%TYPE;
  v_vat_tax_id      ra_customer_trx_lines_all.vat_tax_id%TYPE;
  v_ctl_tax_rate    ra_customer_trx_lines_all.tax_rate%TYPE;
  v_zx_tax_rate_id  zx_lines.tax_rate_id%TYPE;
  v_zx_tax_rate     zx_lines.tax_rate%TYPE;

  v_fixed NUMBER := 0; v_skipped NUMBER := 0; v_anomaly NUMBER := 0; v_notfound NUMBER := 0;
BEGIN
  FOR i IN 1 .. v_trx_numbers.COUNT LOOP
    BEGIN
      SELECT customer_trx_id INTO v_customer_trx_id
      FROM   ra_customer_trx_all
      WHERE  trx_number = v_trx_numbers(i)
      AND    org_id = c_org_id
      AND    bill_to_customer_id = c_bill_to_customer_id
      AND    cust_trx_type_id = c_cust_trx_type_id;
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        DBMS_OUTPUT.PUT_LINE('NO ENCONTRADA (o pertenece a otro cliente/tipo comprobante): ' || v_trx_numbers(i));
        v_notfound := v_notfound + 1;
        GOTO next_iter;
      WHEN TOO_MANY_ROWS THEN
        DBMS_OUTPUT.PUT_LINE('AMBIGUA - mas de una trx con ese numero para este cliente/tipo (revisar manual): ' || v_trx_numbers(i));
        v_anomaly := v_anomaly + 1;
        GOTO next_iter;
    END;

    BEGIN
      SELECT customer_trx_line_id, tax_line_id, vat_tax_id, tax_rate
      INTO   v_ctl_id, v_tax_line_id, v_vat_tax_id, v_ctl_tax_rate
      FROM   ra_customer_trx_lines_all
      WHERE  customer_trx_id = v_customer_trx_id AND line_type = 'TAX';
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        DBMS_OUTPUT.PUT_LINE('SIN LINEA TAX: ' || v_trx_numbers(i));
        v_anomaly := v_anomaly + 1;
        GOTO next_iter;
      WHEN TOO_MANY_ROWS THEN
        DBMS_OUTPUT.PUT_LINE('MULTIPLES LINEAS TAX (revisar manual): ' || v_trx_numbers(i));
        v_anomaly := v_anomaly + 1;
        GOTO next_iter;
    END;

    SELECT tax_rate_id, tax_rate INTO v_zx_tax_rate_id, v_zx_tax_rate
    FROM   zx_lines WHERE tax_line_id = v_tax_line_id;

    IF v_vat_tax_id = c_new_tax_rate_id AND v_zx_tax_rate_id = c_new_tax_rate_id THEN
      DBMS_OUTPUT.PUT_LINE('YA CORREGIDA: ' || v_trx_numbers(i));
      v_skipped := v_skipped + 1;
      GOTO next_iter;
    END IF;

    IF v_vat_tax_id <> c_old_tax_rate_id OR v_zx_tax_rate_id <> c_old_tax_rate_id THEN
      DBMS_OUTPUT.PUT_LINE('ANOMALIA - origen inesperado (revisar manual): ' || v_trx_numbers(i) ||
                            ' vat_tax_id=' || v_vat_tax_id || ' zx_tax_rate_id=' || v_zx_tax_rate_id);
      v_anomaly := v_anomaly + 1;
      GOTO next_iter;
    END IF;

    INSERT INTO bolinf.bkp_zx_lines_iva_fix SELECT * FROM zx_lines WHERE tax_line_id = v_tax_line_id;
    INSERT INTO bolinf.bkp_ra_ctl_iva_fix   SELECT * FROM ra_customer_trx_lines_all WHERE customer_trx_line_id = v_ctl_id;

    UPDATE zx_lines
    SET tax_rate_id = c_new_tax_rate_id, tax_rate_code = c_new_tax_rate_cd, tax_rate = c_new_pct,
        last_updated_by = 6545, last_update_date = SYSDATE, last_update_login = 228004935
    WHERE tax_line_id = v_tax_line_id AND tax_rate_id = c_old_tax_rate_id;

    UPDATE ra_customer_trx_lines_all
    SET vat_tax_id = c_new_tax_rate_id, tax_rate = c_new_pct,
        last_updated_by = 6545, last_update_date = SYSDATE, last_update_login = 228004935
    WHERE customer_trx_line_id = v_ctl_id AND vat_tax_id = c_old_tax_rate_id;

    DBMS_OUTPUT.PUT_LINE('CORREGIDA: ' || v_trx_numbers(i) || ' (customer_trx_id=' || v_customer_trx_id || ')');
    v_fixed := v_fixed + 1;

    <<next_iter>>
    NULL;
  END LOOP;

  DBMS_OUTPUT.PUT_LINE('---------------------------------------------');
  DBMS_OUTPUT.PUT_LINE('Corregidas: ' || v_fixed || ' | Ya OK: ' || v_skipped ||
                        ' | Anomalías: ' || v_anomaly || ' | No encontradas/otro cliente: ' || v_notfound);
  DBMS_OUTPUT.PUT_LINE('NO se hizo COMMIT. Revisar el resumen. Si está OK: COMMIT. Si no: ROLLBACK.');
END;
/