BEGIN
    dbms_session.set_nls ('NLS_TERRITORY', '"ARGENTINA"');
    dbms_session.set_nls ('NLS_LANGUAGE', '"LATIN AMERICAN SPANISH"');
    mo_global.set_policy_context ('S', 84);   
END;

SELECT ooha.header_id,
       ooha.org_id,
       hou.name organizacion_operativa,
       oola.line_id
FROM   oe_order_headers_all ooha
       JOIN oe_order_lines_all oola ON oola.header_id = ooha.header_id
       JOIN hr_operating_units hou  ON hou.organization_id = ooha.org_id
WHERE  oola.line_id = 47261636;


-- Reglas RATE de TOPSF SOLO para esa org_id (content_owner_id suele mapear a la LE/OU)
SELECT r.tax_rule_id,
       r.tax_rule_code,
       r.priority,
       r.content_owner_id,
       r.enabled_flag,
       tax
FROM   zx.JL_ZZ_AR_TX_RULES_V r

WHERE  r.tax = 'TOPSF'
AND    r.tax_event_class_code LIKE '%SALES%'
ORDER BY r.content_owner_id, r.priority;


select *
from JL_ZZ_AR_TX_RULES_V
where tax_category = 'TOPSF'

-- Cliente del pedido
SELECT ooha.header_id,
       ooha.sold_to_org_id,
       hp.party_name,
       hca.cust_account_id,
       hca.account_number
FROM   oe_order_headers_all ooha
       JOIN hz_cust_accounts hca ON hca.cust_account_id = ooha.sold_to_org_id
       JOIN hz_parties hp        ON hp.party_id = hca.party_id
WHERE  ooha.header_id = 11860462;


-- Código de excepción de impuesto del cliente (lo que busca GET_CUST_EXC_TX_CODE)
SELECT *
FROM jl_zz_ar_cust_tx_exc_v
WHERE cust_account_id = :p_cust_account_id
AND tax_category = 'TOPSF';


jl_zz_tax.calculate

-- Fecha exacta del pedido
SELECT header_id, 
       TO_CHAR(ordered_date,'DD/MM/YYYY HH24:MI') fecha_pedido,
       TO_CHAR(request_date,'DD/MM/YYYY') fecha_solicitada
FROM   oe_order_headers_all
WHERE  header_id = 11860462;


-- Vigencia exacta del rate IIBB SF 0 para TOPSF
SELECT tax_rate_id, tax_rate_code, tax, percentage_rate,
       active_flag, effective_from, effective_to
FROM   zx.zx_rates_b
WHERE  tax = 'TOPSF'
AND    tax_rate_code = 'IIBB SF 0';


-- Ver si hay MÁS DE UNA fila de excepción con fechas solapadas para este cliente/categoría
-- (esto también puede causar NO_DATA_FOUND si el SELECT INTO espera una sola fila y encuentra 0 o 2+)
SELECT COUNT(*) cantidad,
       MIN(effective_from) desde,
       MAX(NVL(effective_to, TO_DATE('31/12/4712','DD/MM/YYYY'))) hasta
FROM   jl_zz_ar_cust_tx_exc_v
WHERE  cust_account_id = (
         SELECT hca.cust_account_id
         FROM   oe_order_headers_all ooha
                JOIN hz_cust_accounts hca ON hca.cust_account_id = ooha.sold_to_org_id
         WHERE  ooha.header_id = 11860462
       )
AND    tax_category = 'TOPSF'
AND    24-FEB-2025 <= NVL(effective_to, SYSDATE+9999);


SELECT X.*, X.ROWID
FROM AR_VAT_TAX_ALL X
WHERE TAX_CODE = 'IIBB SF 4.00'


120274