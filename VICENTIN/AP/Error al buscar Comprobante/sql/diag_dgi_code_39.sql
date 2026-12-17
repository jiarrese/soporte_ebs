/* =====================================================================
   Vicentin - Error GDF "El valor 39 ... no existe en JLAR_AP_DGI_CODE"
   Banco de Trabajo Factura - comprobantes 3301-% (Final LPG Corredor)
   Diagnostico SOLO LECTURA. Ejecutar con F5 en TOAD.
   Salida: D:\soporte_ebs\VICENTIN\AP\Error al buscar Comprobante\salidas\diag_dgi_code_39.txt
   ===================================================================== */
SET ECHO OFF
SET FEEDBACK OFF
SET VERIFY OFF
SET DEFINE OFF
SET TIMING OFF
SET SQLBLANKLINES ON
SET TRIMSPOOL ON
SET LINESIZE 400
SET PAGESIZE 50000
SET LONG 4000
SET SERVEROUTPUT ON SIZE UNLIMITED
WHENEVER SQLERROR CONTINUE
SPOOL "D:\soporte_ebs\VICENTIN\AP\Error al buscar Comprobante\salidas\diag_dgi_code_39.txt"

PROMPT >>> 1. Definicion del juego de valores JLAR_AP_DGI_CODE
SELECT flex_value_set_id, flex_value_set_name, validation_type, format_type, maximum_size
  FROM fnd_flex_value_sets
 WHERE flex_value_set_name = 'JLAR_AP_DGI_CODE';

PROMPT >>> 2. Si es validado por tabla: tabla / columnas / where
SELECT t.application_table_name, t.value_column_name, t.id_column_name,
       t.meaning_column_name, t.additional_where_clause
  FROM fnd_flex_validation_tables t, fnd_flex_value_sets s
 WHERE t.flex_value_set_id = s.flex_value_set_id
   AND s.flex_value_set_name = 'JLAR_AP_DGI_CODE';

PROMPT >>> 3. Si es independiente: valores cargados (incluye deshabilitados / vencidos)
SELECT v.flex_value, v.description, v.enabled_flag,
       TO_CHAR(v.start_date_active,'DD/MM/YYYY') desde,
       TO_CHAR(v.end_date_active,'DD/MM/YYYY')   hasta
  FROM fnd_flex_values_vl v, fnd_flex_value_sets s
 WHERE v.flex_value_set_id = s.flex_value_set_id
   AND s.flex_value_set_name = 'JLAR_AP_DGI_CODE'
 ORDER BY v.flex_value;

PROMPT >>> 4. Segmentos de flexfield que usan JLAR_AP_DGI_CODE
SELECT u.application_id, u.descriptive_flexfield_name, u.descriptive_flex_context_code,
       u.application_column_name, u.end_user_column_name, u.enabled_flag, u.required_flag
  FROM fnd_descr_flex_column_usages u, fnd_flex_value_sets s
 WHERE u.flex_value_set_id = s.flex_value_set_id
   AND s.flex_value_set_name = 'JLAR_AP_DGI_CODE'
 ORDER BY 2,3;

PROMPT >>> 5. Datos: distribucion del codigo DGI, detalle 3301-% nov-2026 e interface
DECLARE
  l_ctx  fnd_descr_flex_column_usages.descriptive_flex_context_code%TYPE;
  l_col  fnd_descr_flex_column_usages.application_column_name%TYPE;
  TYPE rc IS REF CURSOR;
  c      rc;
  l_line VARCHAR2(1000);
BEGIN
  SELECT u.descriptive_flex_context_code, u.application_column_name
    INTO l_ctx, l_col
    FROM fnd_descr_flex_column_usages u, fnd_flex_value_sets s
   WHERE u.flex_value_set_id = s.flex_value_set_id
     AND s.flex_value_set_name = 'JLAR_AP_DGI_CODE'
     AND u.descriptive_flexfield_name = 'JG_AP_INVOICES'
     AND ROWNUM = 1;

  dbms_output.put_line('Contexto GDF: '||l_ctx||'  /  Columna: '||l_col);
  dbms_output.put_line(' ');

  dbms_output.put_line('--- 5a. Facturas 2026 por ORG / ORIGEN / CODIGO DGI ---');
  dbms_output.put_line('ORG_ID|SOURCE|COD_DGI|CANT|MIN_FECHA|MAX_FECHA');
  OPEN c FOR
    'SELECT org_id||''|''||source||''|''||'||l_col||'||''|''||COUNT(*)||''|''||'||
    'TO_CHAR(MIN(invoice_date),''DD/MM/YYYY'')||''|''||TO_CHAR(MAX(invoice_date),''DD/MM/YYYY'') '||
    '  FROM ap_invoices_all '||
    ' WHERE global_attribute_category = :ctx '||
    '   AND invoice_date >= DATE ''2026-01-01'' '||
    ' GROUP BY org_id, source, '||l_col||
    ' ORDER BY org_id, source, '||l_col USING l_ctx;
  LOOP FETCH c INTO l_line; EXIT WHEN c%NOTFOUND; dbms_output.put_line(l_line); END LOOP;
  CLOSE c;

  dbms_output.put_line(' ');
  dbms_output.put_line('--- 5b. Comprobantes 3301-% con fecha 01/11/2026 a 30/11/2026 ---');
  dbms_output.put_line('INVOICE_ID|ORG_ID|NRO|TIPO|PROVEEDOR|FECHA|SOURCE|COD_DGI|CREADO|CREADO_POR|DESCRIPCION');
  OPEN c FOR
    'SELECT i.invoice_id||''|''||i.org_id||''|''||i.invoice_num||''|''||i.invoice_type_lookup_code||''|''||'||
    '       v.vendor_name||''|''||TO_CHAR(i.invoice_date,''DD/MM/YYYY'')||''|''||i.source||''|''||'||
    '       i.'||l_col||'||''|''||TO_CHAR(i.creation_date,''DD/MM/YYYY HH24:MI'')||''|''||u.user_name||''|''||'||
    '       SUBSTR(i.description,1,60) '||
    '  FROM ap_invoices_all i, ap_suppliers v, fnd_user u '||
    ' WHERE i.vendor_id = v.vendor_id '||
    '   AND i.created_by = u.user_id(+) '||
    '   AND i.invoice_num LIKE ''3301-%'' '||
    '   AND i.invoice_date BETWEEN DATE ''2026-11-01'' AND DATE ''2026-11-30'' '||
    ' ORDER BY i.invoice_date, i.invoice_num';
  LOOP FETCH c INTO l_line; EXIT WHEN c%NOTFOUND; dbms_output.put_line(l_line); END LOOP;
  CLOSE c;

  dbms_output.put_line(' ');
  dbms_output.put_line('--- 5c. Codigo DGI usado en 3301-% (todo 2026) ---');
  OPEN c FOR
    'SELECT NVL('||l_col||',''<null>'')||'' -> ''||COUNT(*) FROM ap_invoices_all '||
    ' WHERE invoice_num LIKE ''3301-%'' AND invoice_date >= DATE ''2026-01-01'' '||
    ' GROUP BY '||l_col||' ORDER BY 1';
  LOOP FETCH c INTO l_line; EXIT WHEN c%NOTFOUND; dbms_output.put_line(l_line); END LOOP;
  CLOSE c;

  dbms_output.put_line(' ');
  dbms_output.put_line('--- 5d. Interface AP con codigo 39 (origen de la carga diaria) ---');
  dbms_output.put_line('SOURCE|STATUS|CANT|MIN_CREACION|MAX_CREACION');
  BEGIN
    OPEN c FOR
      'SELECT source||''|''||NVL(status,''<null>'')||''|''||COUNT(*)||''|''||'||
      'TO_CHAR(MIN(creation_date),''DD/MM/YYYY'')||''|''||TO_CHAR(MAX(creation_date),''DD/MM/YYYY'') '||
      '  FROM ap_invoices_interface WHERE '||l_col||' = ''39'' '||
      ' GROUP BY source, status ORDER BY 1';
    LOOP FETCH c INTO l_line; EXIT WHEN c%NOTFOUND; dbms_output.put_line(l_line); END LOOP;
    CLOSE c;
  EXCEPTION WHEN OTHERS THEN dbms_output.put_line('Interface: '||SQLERRM);
  END;
EXCEPTION
  WHEN NO_DATA_FOUND THEN
    dbms_output.put_line('No se encontro uso de JLAR_AP_DGI_CODE en JG_AP_INVOICES - ver bloque 4');
  WHEN OTHERS THEN
    dbms_output.put_line('ERROR: '||SQLERRM);
END;
/

PROMPT >>> 6. Lookups / tipos de comprobante JL que mencionen LPG o granos
SELECT lookup_type, lookup_code, meaning, enabled_flag, TO_CHAR(end_date_active,'DD/MM/YYYY') hasta
  FROM fnd_lookup_values
 WHERE language = 'ESA'
   AND lookup_type LIKE 'JL%'
   AND (UPPER(meaning) LIKE '%GRANO%' OR UPPER(meaning) LIKE '%LPG%' OR lookup_code IN ('33','39'))
 ORDER BY 1,2;

PROMPT ===== FIN =====
SPOOL OFF
