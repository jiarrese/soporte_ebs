-- =====================================================================
-- 07_prueba_end_to_end.sql   (APPS, TAAA1I)
-- Simula lo que hará Cisb con una SIC real de TAAA1I y corre el proceso.
--
-- PASO 1: elegir una línea de SIC candidata (aprobada, en pool, sin OC)
-- PASO 2: armar el JSON (formato Sourced) y llamar a recibir_oc  -> lo que hace Cisb
-- PASO 3: correr el proceso (concurrente desde la aplicación, o MAIN desde Toad)
-- PASO 4: ver resultado y la vista que lee Cisb; marcar notificado
-- =====================================================================
SET SERVEROUTPUT ON SIZE UNLIMITED
SET VERIFY OFF

-- ---------------- PASO 1: candidatas ----------------
SELECT rh.segment1 sic, rl.line_num, rl.requisition_line_id, rl.item_id,
       NVL(msi.segment1, '(servicio/descr)') item, SUBSTR(rl.item_description, 1, 40) descr,
       rl.quantity, rl.unit_meas_lookup_code uom, rl.unit_price, rl.currency_code,
       rl.suggested_vendor_name, rl.destination_type_code
  FROM po_requisition_headers_all rh, po_requisition_lines_all rl, mtl_system_items_b msi
 WHERE rh.requisition_header_id = rl.requisition_header_id
   AND rh.org_id = 83
   AND rh.authorization_status = 'APPROVED'
   AND rl.line_location_id IS NULL
   AND NVL(rl.reqs_in_pool_flag, 'N') = 'Y'
   AND NVL(rl.cancel_flag, 'N') = 'N'
   AND NVL(rl.closed_code, 'OPEN') NOT IN ('CLOSED', 'FINALLY CLOSED')
   AND rl.source_type_code = 'VENDOR'
   AND msi.inventory_item_id(+) = rl.item_id
   AND msi.organization_id(+) = rl.destination_organization_id
   AND rh.creation_date > SYSDATE - 180
 ORDER BY rh.creation_date DESC
 FETCH FIRST 30 ROWS ONLY;

-- Proveedor con UN sitio de compra activo en la OU 83 (para no necesitar equivalencia)
SELECT s.segment1, s.vendor_name, s.num_1099 || s.global_attribute12 cuit, COUNT(*) sitios
  FROM ap_suppliers s, ap_supplier_sites_all ss
 WHERE ss.vendor_id = s.vendor_id
   AND ss.org_id = 83
   AND ss.purchasing_site_flag = 'Y'
   AND NVL(ss.inactive_date, SYSDATE + 1) > SYSDATE
   AND NVL(s.end_date_active, SYSDATE + 1) > SYSDATE
 GROUP BY s.segment1, s.vendor_name, s.num_1099 || s.global_attribute12
HAVING COUNT(*) = 1
 FETCH FIRST 20 ROWS ONLY;

-- ---------------- PASO 2: simular el envío de Cisb ----------------
DEFINE req_line_id     = '&requisition_line_id'
DEFINE vendor_segment1 = '&vendor_segment1'
DEFINE precio          = '&precio_unitario'

DECLARE
  l_json   CLOB;
  l_qty    NUMBER;
  l_uom    VARCHAR2(25);
  l_desc   VARCHAR2(240);
  l_sic    VARCHAR2(30);
  l_id     NUMBER := 900000000 + TO_NUMBER(TO_CHAR(SYSDATE, 'DDHH24MISS')); -- id ficticio único
  x_in_id  NUMBER;
  x_status VARCHAR2(30);
  x_msg    VARCHAR2(4000);
BEGIN
  SELECT rl.quantity, rl.unit_meas_lookup_code, REPLACE(rl.item_description, '"', ''), rh.segment1
    INTO l_qty, l_uom, l_desc, l_sic
    FROM po_requisition_lines_all rl, po_requisition_headers_all rh
   WHERE rl.requisition_line_id = &req_line_id
     AND rh.requisition_header_id = rl.requisition_header_id;

  l_json :=
    '{"id":' || l_id || ',"code":"PO-TEST-' || l_id || '","status":"DRAFT","award_type":"FULL",' ||
    '"supplier_name":"PRUEBA","supplier_id":1,"supplier_external_id":"&vendor_segment1",' ||
    '"supplier_tax_id":null,"supplier_email":null,' ||
    '"total_price":' || TO_CHAR(l_qty * &precio, 'FM999999999990.00', 'NLS_NUMERIC_CHARACTERS=''.,''') || ',' ||
    '"currency":"ARS","delivery_address":null,"delivery_address_code":null,"observations":"Prueba integracion",' ||
    '"delivery_lead_time_days":10,"expected_delivery_date":"' || TO_CHAR(SYSDATE + 10, 'YYYY-MM-DD') || 'T12:00:00Z",' ||
    '"payment_terms_code":null,"awarded_at":"' || TO_CHAR(SYSDATE, 'YYYY-MM-DD') || 'T12:00:00Z",' ||
    '"awarded_by_name":"Prueba","awarded_by_email":null,' ||
    '"created_at":"' || TO_CHAR(SYSDATE, 'YYYY-MM-DD"T"HH24:MI:SS') || 'Z",' ||
    '"updated_at":"' || TO_CHAR(SYSDATE, 'YYYY-MM-DD"T"HH24:MI:SS') || 'Z",' ||
    '"purchase_request_id":1,"requisition_external_id":"' || l_sic || '",' ||
    '"exchange_rate_data":{"date":"' || TO_CHAR(SYSDATE, 'YYYY-MM-DD') || '","usdToArs":1450.0,"arsToUsd":0.00069},' ||
    '"items":[{"description":"' || l_desc || '","quantity":' ||
       TO_CHAR(l_qty, 'FM999999999990.99999', 'NLS_NUMERIC_CHARACTERS=''.,''') || ',' ||
    '"unit_price":' || TO_CHAR(&precio, 'FM999999999990.00', 'NLS_NUMERIC_CHARACTERS=''.,''') || ',' ||
    '"total_price":' || TO_CHAR(l_qty * &precio, 'FM999999999990.00', 'NLS_NUMERIC_CHARACTERS=''.,''') || ',' ||
    '"unit_of_measure":"' || l_uom || '","currency":"ARS",' ||
    '"external_line_id":"&req_line_id","buyer_code":null,"buyer_code_system":null}]}';

  xx_src_po_in_pkg.recibir_oc(l_json, x_in_id, x_status, x_msg);
  DBMS_OUTPUT.put_line('Sourced id=' || l_id || '  in_id=' || x_in_id || '  ' || x_status || ' - ' || x_msg);

  -- reenvío idéntico: debe dar DUPLICADO
  xx_src_po_in_pkg.recibir_oc(l_json, x_in_id, x_status, x_msg);
  DBMS_OUTPUT.put_line('Reenvío: ' || x_status || ' - ' || x_msg);

  -- JSON inválido: debe dar ERROR sin insertar
  xx_src_po_in_pkg.recibir_oc('{"id": 1, "items": [', x_in_id, x_status, x_msg);
  DBMS_OUTPUT.put_line('JSON roto: ' || x_status || ' - ' || x_msg);
END;
/

-- ---------------- PASO 3: correr el proceso ----------------
-- Opción A (recomendada): enviar "XX Sourced - Importar OC desde SIC" desde la responsabilidad de Compras.
-- Opción B: desde Toad, con contexto de una responsabilidad de Compras de la OU 83.
/*
DECLARE
  l_errbuf  VARCHAR2(4000);
  l_retcode VARCHAR2(10);
BEGIN
  fnd_global.apps_initialize(user_id => &user_id, resp_id => &resp_id, resp_appl_id => 201);
  xx_src_po_imp_pkg.main(l_errbuf, l_retcode, p_sourced_po_id => NULL, p_reprocesar_errores => 'N', p_aprobar => 'N');
  DBMS_OUTPUT.put_line('retcode=' || l_retcode || ' ' || l_errbuf);
END;
/
-- user_id / resp_id:
SELECT u.user_id, r.responsibility_id, r.responsibility_name
  FROM fnd_user u, fnd_user_resp_groups_direct g, fnd_responsibility_vl r
 WHERE u.user_name = 'JARRESE' AND g.user_id = u.user_id
   AND r.responsibility_id = g.responsibility_id AND r.application_id = 201
   AND NVL(g.end_date, SYSDATE + 1) > SYSDATE;
*/

-- ---------------- PASO 4: resultado ----------------
SELECT in_id, sourced_po_id, status, error_message, received_date
  FROM xx_src_po_in ORDER BY in_id DESC FETCH FIRST 10 ROWS ONLY;

SELECT sourced_po_id, code, process_status, ebs_segment1, ebs_auth_status, vendor_id, vendor_site_id,
       agent_id, error_message
  FROM xx_src_po_headers ORDER BY last_update_date DESC FETCH FIRST 10 ROWS ONLY;

SELECT sourced_po_id, line_num, external_line_id, requisition_line_id, quantity, req_quantity,
       unit_price, process_status, error_message
  FROM xx_src_po_lines ORDER BY sourced_po_id DESC, line_num FETCH FIRST 20 ROWS ONLY;

-- OC creada y vínculo con la SIC
SELECT ph.segment1 oc, ph.authorization_status, pl.line_num, pl.unit_price, pll.quantity,
       prl.requisition_line_id, prh.segment1 sic
  FROM po_headers_all ph, po_lines_all pl, po_line_locations_all pll,
       po_requisition_lines_all prl, po_requisition_headers_all prh, xx_src_po_headers x
 WHERE x.ebs_po_header_id = ph.po_header_id
   AND pl.po_header_id = ph.po_header_id
   AND pll.po_line_id = pl.po_line_id
   AND prl.line_location_id = pll.line_location_id
   AND prh.requisition_header_id = prl.requisition_header_id
 ORDER BY ph.segment1, pl.line_num;

-- Lo que ve Cisb
SELECT * FROM xx_src_po_result_v WHERE accion_pendiente IS NOT NULL;

-- Simular que Cisb informó CREATED
/*
DECLARE x_status VARCHAR2(30); x_msg VARCHAR2(4000);
BEGIN
  xx_src_po_in_pkg.marcar_notificado(&sourced_po_id, 'CREATED', x_status, x_msg);
  DBMS_OUTPUT.put_line(x_status || ' - ' || x_msg);
END;
/
*/
