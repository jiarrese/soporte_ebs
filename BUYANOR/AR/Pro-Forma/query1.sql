BEGIN
    dbms_session.set_nls ('NLS_TERRITORY', '"ARGENTINA"');
    dbms_session.set_nls ('NLS_LANGUAGE', '"LATIN AMERICAN SPANISH"');
    mo_global.set_policy_context ('S', 824);
    fnd_global.apps_initialize(6545,56339,7004);  -- AR   
END;


-- 0) Confirmar columnas reales de ZX_RATES_B en este ambiente
SELECT column_name, data_type
FROM   all_tab_columns
WHERE  table_name = 'ZX_RATES_B'
ORDER  BY column_id;


-- 1) Rate IIBB SF 3,5% — sin asumir tax_formula_id
SELECT tax_rate_id, tax_rate_code, tax, tax_regime_code, tax_jurisdiction_code,
       percentage_rate, rate_type_code, effective_from, effective_to
FROM   zx_rates_b
WHERE  tax_rate_code LIKE '%SF%'
AND    (tax_rate_code LIKE '%IIBB%' OR tax LIKE '%IIBB%');

-- 2) Reglas de determinación de base imponible para ese impuesto
SELECT rule_id, tax_regime_code, tax, rule_type_code, result_type_code,
       tax_formula_code, rule_order, effective_from, effective_to
FROM   zx_rules_b
WHERE  tax_regime_code = '&tax_regime_code'
AND    tax             = '&tax'
AND    rule_type_code  = 'DETERMINE_TAXABLE_BASIS'
ORDER  BY rule_order;


-- 1) Filas del schedule con el flag y la fórmula de base imponible
SELECT tax_rate_id, tax_rate_code, schedule_based_rate_flag,
       taxable_basis_formula_code, percentage_rate,
       effective_from, effective_to, active_flag
FROM   zx_rates_b
WHERE  tax = 'TOPSF'
AND    schedule_based_rate_flag = 'Y'
ORDER  BY effective_from DESC;


-- 2) Si el paso 1 no da nada, revisar TODAS las filas TOPSF vigentes hoy
--    (puede que el flag esté en 'N' porque el schedule cuelga de la línea
--    de la tasa base 3.50/3.60 vigente, no de una fila "maestra" separada)
SELECT tax_rate_id, tax_rate_code, schedule_based_rate_flag,
       taxable_basis_formula_code, percentage_rate,
       effective_from, effective_to
FROM   zx_rates_b
WHERE  tax = 'TOPSF'
AND    TRUNC(SYSDATE) BETWEEN effective_from AND NVL(effective_to, TRUNC(SYSDATE)+1)
ORDER  BY percentage_rate;


-- 3) Descubrir el nombre real de la tabla de tramos del schedule
--    (no asumo ZX_RATE_RANGE — reviso el diccionario)
SELECT table_name
FROM   all_tables
WHERE  table_name LIKE 'ZX%SCHED%'
    OR table_name LIKE 'ZX%RANGE%';
    
-- 4) Columnas reales de ZX_RULES_B (para no repetir el error de rule_type_code)
SELECT column_name, data_type
FROM   all_tab_columns
WHERE  table_name = 'ZX_RULES_B'
ORDER  BY column_id;    



-- 1) Todas las reglas del impuesto TOPSF, con las columnas reales
SELECT tax_rule_id, tax_rule_code, tax, tax_regime_code,
       tax_event_class_code, det_factor_templ_code, priority,
       enabled_flag, effective_from, effective_to
FROM   zx_rules_b
WHERE  tax = 'TOPSF'
ORDER  BY priority;

-- 2) Tabla de tipos de regla, para saber cuál es "Determine Tax Rate"
SELECT table_name FROM all_tables WHERE table_name LIKE 'ZX_RULE_TYPE%';

-- 3) Determining Factor Set / Condition Sets asociados al template de la regla
--    (una vez que tengas det_factor_templ_code del paso 1)
SELECT *
FROM   zx_condition_sets_b
WHERE  det_factor_templ_code = '&det_factor_templ_code';


-- 4) Búsqueda directa del literal en todo el código PL/SQL accesible
SELECT owner, name, type, line, text
FROM   all_source
WHERE  UPPER(text) LIKE '%360000%'
   OR  UPPER(text) LIKE '%360.000%'
ORDER  BY owner, name, line;

-- 5) Por si el custom referencia el código del impuesto/tasa
SELECT owner, name, type, line, text
FROM   all_source
WHERE  UPPER(text) LIKE '%TOPSF%'
ORDER  BY owner, name, line;


-- 1) DFF de la tasa NI 3.50/3.60 vigente hoy (revisar las activas: 16326 y 16048/13372)
SELECT tax_rate_id, tax_rate_code, attribute_category,
       attribute1, attribute2, attribute3, attribute4, attribute5,
       attribute6, attribute7, attribute8, attribute9, attribute10
FROM   zx_rates_b
WHERE  tax_rate_id IN (16326, 16048, 13372, 10887, 16309, 16308);


-- 2) Buscar tablas/paquetes custom relacionados a IIBB o "tope" en BOLINF
SELECT object_name, object_type
FROM   all_objects
WHERE  owner = 'BOLINF'
AND    (UPPER(object_name) LIKE '%IIBB%'
     OR UPPER(object_name) LIKE '%TOPE%'
     OR UPPER(object_name) LIKE '%TOPSF%')
ORDER  BY object_type, object_name;


-- 3) Traer el cuerpo completo del paquete que sí referencia TOPSF,
--    para ver si contiene la lógica del umbral (no solo el archivo AFIP)
SELECT line, text
FROM   all_source
WHERE  owner = 'BOLINF'
AND    name   = 'XX_AR_ARCHIVO_IIBB_SF_PK'
AND    type   = 'PACKAGE BODY'
ORDER  BY line;

-- 4) Por si el umbral está nombrado distinto a "360000" (ej. con separador
--    de miles, variable, o como "minimo no imponible" / "monto exento")
SELECT owner, name, type, line, text
FROM   all_source
WHERE  owner = 'BOLINF'
AND    (UPPER(text) LIKE '%TOPE%'
     OR UPPER(text) LIKE '%MINIMO%'
     OR UPPER(text) LIKE '%NO_IMPONIBLE%'
     OR UPPER(text) LIKE '%MONTO_EXENTO%'
     OR UPPER(text) LIKE '%UMBRAL%')
ORDER  BY owner, name, line;




-- 1) Código completo del paquete que sí calcula (no el de archivo/reporte)
SELECT line, text
FROM   all_source
WHERE  owner = 'BOLINF'
AND    name   = 'XX_JL_AR_IIBB_CF_CONT_PK'
AND    type   = 'PACKAGE BODY'
ORDER  BY line;


-- 2) Estructura de la tabla de acumulado — para ver granularidad
--    (por cliente+día, por cliente+mes, por header_id, por line_id...)
SELECT column_name, data_type, data_length
FROM   all_tab_columns
WHERE  table_name = 'XX_JL_AR_IIBB_CF_CONT'
ORDER  BY column_id;


-- 3) Ver si este pedido puntual dejó registros en la tabla/temp de acumulado
--    (reemplazar &header_id por el header_id del pedido de las 15 líneas)
SELECT *
FROM   xx_jl_ar_iibb_cf_cont_temp
WHERE  ROWNUM <= 50
ORDER  BY 1;


-- 4) Buscar en qué evento/trigger/hook de OM se invoca este paquete
--    (Workflow, Process, custom.pll, trigger de la línea, etc.)
SELECT owner, name, type, line, text
FROM   all_source
WHERE  UPPER(text) LIKE '%XX_JL_AR_IIBB_CF_CONT_PK%'
AND    name <> 'XX_JL_AR_IIBB_CF_CONT_PK'
ORDER  BY owner, name, line;


XX_JL_AR_IIBB_CF_CONT_PK


-- 1) tax_code vigente del bill-to del pedido (así se resolvió por el padrón)
SELECT hcsu.site_use_id, hcsu.tax_code, hcsu.global_attribute19, hcsu.global_attribute20
FROM   hz_cust_site_uses_all hcsu
JOIN   oe_order_headers_all  oh ON oh.invoice_to_org_id = hcsu.site_use_id
WHERE  oh.header_id = &header_id;

-- 2) Fiscal classification / tax_status de CADA línea del pedido, para ver si
--    las líneas en 0 difieren de las que sí calculan en algo (categoría, UOM,
--    org, tax_exemption, etc.) — esto es más confiable que seguir el código
SELECT ol.line_number, ol.line_id, ol.inventory_item_id, ol.tax_code,
       ol.tax_exempt_flag, ol.tax_exempt_number, ol.tax_exempt_reason_code,
       ol.tax_point_code, ol.tax_value, ol.ship_from_org_id
FROM   oe_order_lines_all ol
WHERE  ol.header_id = &header_id
ORDER  BY ol.line_number;


-- 1) Lo que eBTax calculó realmente para cada línea de este pedido
SELECT zl.trx_line_id, zl.tax_line_no, zl.tax, zl.tax_rate_code,
       zl.tax_rate, zl.taxable_basis, zl.tax_amt, zl.tax_status_code,
       zl.creation_date
FROM   zx_lines zl
WHERE  zl.trx_id          = &header_id
AND    zl.application_id  = 660          -- Order Management
ORDER  BY zl.tax_line_no;


-- 2) Mismo query pero ordenado por creation_date, para comparar
--    si el orden de creación real coincide con line_number o no
--    (así confirmamos/descartamos definitivamente la hipótesis de orden)
SELECT zl.trx_line_id, zl.tax_line_no, zl.taxable_basis, zl.tax_amt,
       zl.creation_date
FROM   zx_lines zl
WHERE  zl.trx_id          = &header_id
AND    zl.application_id  = 660
ORDER  BY zl.creation_date;


-- Columnas reales de ZX_LINES en este ambiente
SELECT column_name, data_type
FROM   all_tab_columns
WHERE  table_name = 'ZX_LINES'
ORDER  BY column_id;


SELECT ol.line_number, zl.*
FROM   zx_lines zl
JOIN   oe_order_lines_all ol
       ON ol.line_id = zl.trx_line_id
WHERE  ol.header_id      = &header_id
AND    zl.application_id = 660
ORDER  BY ol.line_number;


-- 1) Lo que eBTax calculó realmente, línea por línea, en el orden visible del pedido
SELECT zl.trx_line_number, zl.tax_line_number, zl.tax_rate_code, zl.tax_rate,
       zl.taxable_amt, zl.line_assessable_value, zl.tax_amt,
       zl.thresh_result_id, zl.basis_result_id, zl.rate_result_id,
       zl.creation_date
FROM   zx_lines zl
WHERE  zl.trx_id          = &header_id
AND    zl.application_id  = 660        -- Order Management
ORDER  BY zl.trx_line_number;


-- 2) Mismo dato pero ordenado por creation_date real del registro,
--    para confirmar si el motor las procesó en otro orden interno
SELECT zl.trx_line_number, zl.taxable_amt, zl.line_assessable_value,
       zl.tax_amt, zl.creation_date
FROM   zx_lines zl
WHERE  zl.trx_id          = &header_id
AND    zl.application_id  = 660
ORDER  BY zl.creation_date;

-- 3) Ubicar la tabla de configuración/resultado de Thresholds
--    (no asumo el nombre, lo busco en el diccionario)
SELECT table_name
FROM   all_tables
WHERE  table_name LIKE 'ZX%THRESH%';

-- 4) Reglas de tipo threshold para este impuesto (ahora sabemos que
--    ZX_RULES_B no tenía filas para TOPSF — confirmar si el threshold
--    está a nivel de TAX en vez de a nivel de RATE/RULE)
SELECT *
FROM   zx_rules_b
WHERE  tax = 'TOPSF'
OR     tax_regime_code = 'ARGENTINA-VAT';



-- 1) Confirmar que efectivamente no hay NADA en ZX_LINES para este header,
--    sin filtrar por application_id (por si OM no es 660 en este ambiente)
SELECT trx_id, application_id, entity_code, event_class_code, COUNT(*)
FROM   zx_lines
WHERE  trx_id = &header_id
GROUP  BY trx_id, application_id, entity_code, event_class_code;


-- 2) Buscar el impuesto directamente en la tabla legacy AR_VAT_TAX
SELECT vat_tax_id, tax_code, tax_rate, tax_class, tax_type,
       global_attribute1, global_attribute_category, enabled_flag
FROM   ar_vat_tax
WHERE  tax_rate = 3.5
AND    UPPER(tax_code) LIKE '%SF%';

-- 3) Ver qué guarda oe_order_lines_all directamente sobre el impuesto de línea
--    (más allá de tax_code=GRDEB que ya vimos) — columnas de importe de tax
SELECT column_name
FROM   all_tab_columns
WHERE  table_name = 'OE_ORDER_LINES_ALL'
AND    (UPPER(column_name) LIKE '%TAX%' OR UPPER(column_name) LIKE '%VAT%')
ORDER  BY column_id;


-- 4) Buscar en jl_zz_ar_tx_categ la categoría IIBB SF y su tax_category_id
--    (la misma tabla que usaba el paquete de archivo)
SELECT tax_category_id, tax_category, description
FROM   jl_zz_ar_tx_categ
WHERE  UPPER(description) LIKE '%IIBB%'
OR     UPPER(description) LIKE '%SANTA FE%'
OR     UPPER(tax_category) LIKE '%SF%';

