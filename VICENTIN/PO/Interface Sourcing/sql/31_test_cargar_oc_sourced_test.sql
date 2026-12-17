-- =====================================================================
-- 31_test_cargar_oc_sourced_test.sql   (APPS, SOLO TAAA1I)  -- F5 en Toad
-- Prueba punta a punta (paso 2): simula al conector. Envía a recibir_oc UNA OC (PO-4592829A, id 349, ARS, NET30, SC 109536-L1) de las bajadas
-- del ambiente de TEST de Sourced (api-dev.gosourced.ai) con el 30_sourced_test_bajar_oc.ps1.
-- Generado desde salidas\sourced_test_po_pagina_1.json. Re-ejecutable (DUPLICADO si ya se recibió).
-- Corta si no se ejecuta en TAAA1I.
-- Después: paso 3 = correr el 19 (procesa, crea, aprueba y lanza el PDF) y volver a correrlo
-- unos minutos después (carga el PDF).
-- Salida: D:\soporte_ebs\VICENTIN\PO\Interface Sourcing\salidas\31_test_cargar_oc_sourced_test.txt
-- =====================================================================
SET ECHO OFF
SET FEEDBACK OFF
SET VERIFY OFF
SET DEFINE OFF
SET TIMING OFF
SET SQLBLANKLINES ON
SET TRIMSPOOL ON
SET LINESIZE 300
SET PAGESIZE 50000
COLUMN sourced_code  FORMAT A12
COLUMN status        FORMAT A10
COLUMN error_message FORMAT A100
COLUMN res           FORMAT A200
WHENEVER SQLERROR CONTINUE
SPOOL "D:\soporte_ebs\VICENTIN\PO\Interface Sourcing\salidas\31_test_cargar_oc_sourced_test.txt"

PROMPT >>> 1. Envío de las OC (recibir_oc)
VARIABLE res VARCHAR2(4000)
DECLARE
  l_json   CLOB;
  l_in_id  NUMBER;
  l_status VARCHAR2(30);
  l_msg    VARCHAR2(4000);
  PROCEDURE enviar (p_code VARCHAR2) IS
  BEGIN
    bolinf.xx_src_po_in_pkg.recibir_oc(l_json, l_in_id, l_status, l_msg);
    :res := SUBSTR(:res || p_code || '=' || l_status || CASE WHEN l_msg IS NOT NULL AND l_status <> 'OK' THEN ' (' || SUBSTR(l_msg, 1, 80) || ')' END || ' | ', 1, 4000);
  END;
BEGIN
  :res := NULL;
  IF SYS_CONTEXT('USERENV', 'DB_NAME') <> 'TAAA1I' THEN
    :res := 'ABORTADO: este script es solo para TAAA1I';
    RETURN;
  END IF;
  DBMS_LOB.createtemporary(l_json, TRUE);
  -- PO-4592829A (id 349)
  DBMS_LOB.trim(l_json, 0);
  DBMS_LOB.writeappend(l_json, 900, '{"id":349,"code":"PO-4592829A","external_id":null,"status":"DRAFT","award_type":"PARTIAL","supplier_name":"LA CASA DE LAS COMUNICACIONES S.R.L.","supplier_id":11728,"supplier_external_id":null,"supplier_tax_id":"30693644662","supplier_email":"proveedor-30693644662@example.com","total_price":1270000.0,"currency":"ARS","delivery_address":"Ricardone, RN A012 64, Ricardone, Santa Fe, Argentina - 2000","delivery_address_code":"002","observations":null,"delivery_lead_time_days":1,"expected_delivery_date":"2026-11-20T10:11:54.057987+00:00","payment_terms_code":"NET30","payment_plan":{"summary":"A 30 d\u00edas fecha factura","exact_terms_match":true,"installments":[{"number":1,"percentage":100.0,"method":null,"cheque_origin":null,"days":30,"base":"INVOICE","amount":1270000.0}]},"awarded_at":"2026-11-19T10:11:54.057987+00:00","awarded_by_name":"German Guerzoni","awarded_by_email":"german.guerzoni');
  DBMS_LOB.writeappend(l_json, 900, '@vicentin.com.ar","created_at":"2026-11-19T10:11:54.014896+00:00","updated_at":"2026-11-19T10:11:54.014896+00:00","purchase_request_id":2889,"requisition_external_id":"109536","exchange_rate_data":{"base":"USD","date":"2026-11-19","rates":{"ARS":1559.5,"BRL":5.8346,"COP":3326.96,"EUR":0.90966976,"GBP":0.75884049,"PEN":3.41939,"PYG":6251.825119,"UYU":40.594846},"arsToUsd":null,"eurToUsd":null,"usdToArs":null,"usdToEur":null},"total_nominal_savings":null,"total_real_savings":null,"savings_currency":null,"items":[{"description":"EQUIPO TRANSMISOR PORTATIL (HANDY) USADO O REPARADO","quantity":8.0,"unit_price":158750.0,"total_price":1270000.0,"unit_of_measure":"EA","currency":"ARS","delivery_lead_time_days":1,"expected_delivery_date":"2026-11-20T10:11:54.057987+00:00","external_line_id":"109536-L1","delivery_address_code":"002","delivery_address":"Ricardone, RN A012 64, Ricardone, Santa Fe, A');
  DBMS_LOB.writeappend(l_json, 452, 'rgentina - 2000","id":684,"erp_po_line_position":null,"erp_line_position":"1","erp_requisition_ref":"109536","cost_center":null,"purchasing_group":null,"item_category":{"code":"VARIOS.N/A","label":"VARIOS.N/A"},"custom_fields":{},"buyer_code":"EQUIPO_11_0049","buyer_code_system":"ORACLE_CLOUD","buyer_code_description":null,"manufacturer_code":null,"manufacturer_name":null,"manufacturer_description":null,"technical_specs":null,"requirements":null}]}');
  enviar('PO-4592829A');

  DBMS_LOB.freetemporary(l_json);
END;
/
PRINT res

PROMPT >>> 2. Recibidas en XX_SRC_PO_IN
SELECT in_id, sourced_po_id, sourced_code, status, SUBSTR(error_message, 1, 100) error_message
  FROM bolinf.xx_src_po_in
 ORDER BY in_id;

PROMPT ===== FIN =====
SPOOL OFF
