/* =====================================================================
   BUYANOR (org_id 824) - Bultos con decimales - PASO 3 (pre-chequeo)
   Ubicar de donde leen remito / factura para corregir solo cantidades.
   Factura 10100089 linea 270132304 / Entrega 12033943 detalle 24859810
   Solo SELECT. Ejecutar con F5 en TOAD.
   Salida: D:\soporte_ebs\BUYANOR\OM\Bultos con decimales\salidas\diag_bultos_103239_paso3.txt
   ===================================================================== */
SET ECHO OFF
SET FEEDBACK OFF
SET VERIFY OFF
SET DEFINE OFF
SET TIMING OFF
SET SQLBLANKLINES ON
SET TRIMSPOOL ON
SET LINESIZE 4000
SET PAGESIZE 50000
SET SERVEROUTPUT ON SIZE UNLIMITED
WHENEVER SQLERROR CONTINUE

SPOOL "D:\soporte_ebs\BUYANOR\OM\Bultos con decimales\salidas\diag_bultos_103239_paso3.txt"

BEGIN
  dbms_session.set_nls('NLS_TERRITORY','"ARGENTINA"');
  dbms_session.set_nls('NLS_LANGUAGE','"LATIN AMERICAN SPANISH"');
  mo_global.set_policy_context('S', 824);
  fnd_global.apps_initialize(6545,56339,7004);
END;
/

PROMPT >>> 1. Ejecutables de los programas de remito / factura / FE / COT
SELECT p.concurrent_program_name, p.user_concurrent_program_name, e.executable_name,
       e.execution_method_code, e.execution_file_name, p.output_file_type
  FROM fnd_concurrent_programs_vl p, fnd_executables e
 WHERE e.executable_id = p.executable_id
   AND e.application_id = p.executable_application_id
   AND p.concurrent_program_name IN ('XXOMINVR','XXARFEPI','XXARFEPG','XXARXNPR','XXARCOTA');

PROMPT >>> 2. Plantillas BI Publisher asociadas
SELECT t.data_source_code, t.template_code, t.template_type_code, t.default_language
  FROM xdo_templates_b t
 WHERE t.data_source_code IN ('XXOMINVR','XXARFEPI','XXARFEPG','XXARXNPR','XXARCOTA');

PROMPT >>> 3. Tablas XX% que referencian la factura / linea / entrega / detalle
DECLARE
  v_cnt NUMBER;
  v_val NUMBER;
BEGIN
  FOR c IN (SELECT owner, table_name, column_name
              FROM all_tab_columns
             WHERE owner IN ('BOLINF','APPS','XBOL')
               AND table_name LIKE 'XX%'
               AND table_name NOT LIKE '%BK%'
               AND table_name NOT LIKE '%BKP%'
               AND data_type = 'NUMBER'
               AND column_name IN ('CUSTOMER_TRX_ID','CUSTOMER_TRX_LINE_ID','DELIVERY_ID','DELIVERY_DETAIL_ID','TRX_ID','TRX_LINE_ID')
               AND (owner, table_name) IN (SELECT owner, table_name FROM all_tables)) LOOP
    v_val := CASE c.column_name
               WHEN 'CUSTOMER_TRX_ID'      THEN 10100089
               WHEN 'TRX_ID'               THEN 10100089
               WHEN 'CUSTOMER_TRX_LINE_ID' THEN 270132304
               WHEN 'TRX_LINE_ID'          THEN 270132304
               WHEN 'DELIVERY_ID'          THEN 12033943
               WHEN 'DELIVERY_DETAIL_ID'   THEN 24859810
             END;
    BEGIN
      EXECUTE IMMEDIATE 'SELECT COUNT(*) FROM '||c.owner||'.'||c.table_name||' WHERE '||c.column_name||' = :v'
        INTO v_cnt USING v_val;
      IF v_cnt > 0 THEN
        dbms_output.put_line(c.owner||'.'||c.table_name||'.'||c.column_name||' = '||v_val||' -> '||v_cnt||' filas');
      END IF;
    EXCEPTION WHEN OTHERS THEN NULL;
    END;
  END LOOP;
END;
/

PROMPT >>> 4. Tablas XX% con texto del comprobante (A-0041-00014314 / R-0039-00072025)
DECLARE
  v_cnt NUMBER;
BEGIN
  FOR c IN (SELECT owner, table_name, column_name
              FROM all_tab_columns
             WHERE owner IN ('BOLINF','APPS','XBOL')
               AND table_name LIKE 'XX%'
               AND table_name NOT LIKE '%BK%'
               AND data_type = 'VARCHAR2'
               AND data_length BETWEEN 15 AND 100
               AND (column_name LIKE '%TRX_NUMBER%' OR column_name LIKE '%REMITO%' OR column_name LIKE '%WAYBILL%' OR column_name LIKE '%COMPROBANTE%' OR column_name LIKE '%NRO%')
               AND (owner, table_name) IN (SELECT owner, table_name FROM all_tables)) LOOP
    BEGIN
      EXECUTE IMMEDIATE 'SELECT COUNT(*) FROM '||c.owner||'.'||c.table_name||' WHERE '||c.column_name||' IN (''A-0041-00014314'',''R-0039-00072025'')'
        INTO v_cnt;
      IF v_cnt > 0 THEN
        dbms_output.put_line(c.owner||'.'||c.table_name||'.'||c.column_name||' -> '||v_cnt||' filas');
      END IF;
    EXCEPTION WHEN OTHERS THEN NULL;
    END;
  END LOOP;
END;
/

PROMPT >>> 5. Linea de factura actual (valores a modificar)
SELECT customer_trx_line_id, quantity_invoiced, quantity_ordered, quantity_credited, unit_selling_price,
       unit_standard_price, extended_amount, revenue_amount, uom_code
  FROM ra_customer_trx_lines_all
 WHERE customer_trx_line_id = 270132304;

PROMPT >>> 6. Detalle de entrega actual (valores a modificar)
SELECT delivery_detail_id, requested_quantity, shipped_quantity, requested_quantity2, shipped_quantity2,
       picked_quantity, picked_quantity2, src_requested_quantity, src_requested_quantity2
  FROM wsh_delivery_details
 WHERE delivery_detail_id = 24859810;

PROMPT ===== FIN =====
SPOOL OFF
