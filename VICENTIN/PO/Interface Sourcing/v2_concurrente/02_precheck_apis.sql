-- =====================================================================
-- 02_precheck_apis.sql   (APPS, TAAA1I)  -- SOLO LECTURA
-- Confirma que las APIs y columnas que usa XX_SRC_PO_IMP_PKG existen con
-- esa firma en esta instancia, ANTES de compilar.
-- Cualquier fila con FALTA = avisar antes de compilar el paquete.
-- =====================================================================

-- 1. Firma de PO_INTERFACE_S.CREATE_DOCUMENTS (Autocreate)
SELECT a.overload, a.position, a.argument_name, a.data_type, a.in_out, a.defaulted
  FROM all_arguments a
 WHERE a.owner = 'APPS'
   AND a.package_name = 'PO_INTERFACE_S'
   AND a.object_name  = 'CREATE_DOCUMENTS'
 ORDER BY a.overload, a.position;
-- Se usan: P_API_VERSION, X_RETURN_STATUS, X_MSG_COUNT, X_MSG_DATA, P_BATCH_ID,
--          P_REQ_OPERATING_UNIT_ID, P_PURCH_OPERATING_UNIT_ID, X_DOCUMENT_ID,
--          X_NUMBER_LINES, X_DOCUMENT_NUMBER, P_DOCUMENT_CREATION_METHOD

-- 2. Firma de PO_REQAPPROVAL_INIT1.START_WF_PROCESS (solo si APROBAR = Y)
SELECT a.position, a.argument_name, a.data_type, a.in_out, a.defaulted
  FROM all_arguments a
 WHERE a.owner = 'APPS'
   AND a.package_name = 'PO_REQAPPROVAL_INIT1'
   AND a.object_name  = 'START_WF_PROCESS'
 ORDER BY a.overload, a.position;

-- 3. Columnas de interfaz que se insertan
WITH req AS (
  SELECT 'PO_HEADERS_INTERFACE' t, c FROM (
    SELECT 'INTERFACE_HEADER_ID' c FROM dual UNION ALL SELECT 'BATCH_ID' FROM dual UNION ALL
    SELECT 'INTERFACE_SOURCE_CODE' FROM dual UNION ALL SELECT 'ACTION' FROM dual UNION ALL
    SELECT 'ORG_ID' FROM dual UNION ALL SELECT 'DOCUMENT_TYPE_CODE' FROM dual UNION ALL
    SELECT 'DOCUMENT_SUBTYPE' FROM dual UNION ALL SELECT 'AGENT_ID' FROM dual UNION ALL
    SELECT 'VENDOR_ID' FROM dual UNION ALL SELECT 'VENDOR_SITE_ID' FROM dual UNION ALL
    SELECT 'CURRENCY_CODE' FROM dual UNION ALL SELECT 'RATE_TYPE_CODE' FROM dual UNION ALL
    SELECT 'RATE_DATE' FROM dual UNION ALL SELECT 'RATE' FROM dual UNION ALL
    SELECT 'TERMS_ID' FROM dual UNION ALL SELECT 'GROUP_CODE' FROM dual UNION ALL
    SELECT 'COMMENTS' FROM dual UNION ALL SELECT 'CREATION_DATE' FROM dual UNION ALL
    SELECT 'CREATED_BY' FROM dual UNION ALL SELECT 'LAST_UPDATE_DATE' FROM dual UNION ALL
    SELECT 'LAST_UPDATED_BY' FROM dual)
  UNION ALL
  SELECT 'PO_LINES_INTERFACE', c FROM (
    SELECT 'INTERFACE_LINE_ID' c FROM dual UNION ALL SELECT 'INTERFACE_HEADER_ID' FROM dual UNION ALL
    SELECT 'LINE_NUM' FROM dual UNION ALL SELECT 'LINE_TYPE_ID' FROM dual UNION ALL
    SELECT 'ITEM_ID' FROM dual UNION ALL SELECT 'ITEM_REVISION' FROM dual UNION ALL
    SELECT 'CATEGORY_ID' FROM dual UNION ALL SELECT 'ITEM_DESCRIPTION' FROM dual UNION ALL
    SELECT 'UNIT_OF_MEASURE' FROM dual UNION ALL SELECT 'QUANTITY' FROM dual UNION ALL
    SELECT 'UNIT_PRICE' FROM dual UNION ALL SELECT 'REQUISITION_LINE_ID' FROM dual UNION ALL
    SELECT 'NEED_BY_DATE' FROM dual UNION ALL SELECT 'SHIP_TO_ORGANIZATION_ID' FROM dual UNION ALL
    SELECT 'SHIP_TO_LOCATION_ID' FROM dual UNION ALL SELECT 'CREATION_DATE' FROM dual UNION ALL
    SELECT 'CREATED_BY' FROM dual UNION ALL SELECT 'LAST_UPDATE_DATE' FROM dual UNION ALL
    SELECT 'LAST_UPDATED_BY' FROM dual)
)
SELECT req.t tabla, req.c columna,
       CASE WHEN tc.column_name IS NULL THEN 'FALTA' ELSE 'OK' END estado
  FROM req
  LEFT JOIN all_tab_columns tc
         ON tc.owner = 'PO' AND tc.table_name = req.t AND tc.column_name = req.c
 ORDER BY 3, 1, 2;

-- 4. Secuencias usadas
SELECT sequence_owner, sequence_name
  FROM all_sequences
 WHERE sequence_name IN ('PO_HEADERS_INTERFACE_S','PO_LINES_INTERFACE_S','PO_WF_ITEMKEY_S');

-- 5. Value sets para los parámetros del concurrente
SELECT flex_value_set_name FROM fnd_flex_value_sets
 WHERE flex_value_set_name IN ('FND_NUMBER','Yes_No');

-- 6. Aplicación XBOL
SELECT application_id, application_short_name FROM fnd_application WHERE application_short_name = 'XBOL';

-- 7. Moneda funcional de la OU
SELECT fsp.org_id, gl.currency_code moneda_funcional, fsp.inventory_organization_id
  FROM financials_system_params_all fsp, gl_ledgers gl
 WHERE fsp.org_id = 83
   AND gl.ledger_id = fsp.set_of_books_id;
