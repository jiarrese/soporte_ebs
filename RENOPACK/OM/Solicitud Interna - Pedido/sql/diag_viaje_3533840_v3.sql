-- =====================================================================
-- RENOPACK - Viaje 3533840 / Entrega 3797519: secuencia de documentos de envio
-- Compara documentos (remito / packing slip / BOL) de la entrega trabada vs ultimas entregas OK de org 2140 (RRF)
-- Diagnostico (solo SELECT). Ejecutar con F5 en TOAD.
-- Salida: D:\soporte_ebs\RENOPACK\OM\Solicitud Interna - Pedido\salidas\diag_viaje_3533840_v3.txt
-- =====================================================================
SET ECHO OFF
SET FEEDBACK OFF
SET VERIFY OFF
SET DEFINE OFF
SET TIMING OFF
SET SQLBLANKLINES ON
SET TRIMSPOOL ON
SET LINESIZE 400
SET PAGESIZE 5000
WHENEVER SQLERROR CONTINUE
SPOOL "D:\soporte_ebs\RENOPACK\OM\Solicitud Interna - Pedido\salidas\diag_viaje_3533840_v3.txt"

DECLARE
  l_user_id NUMBER; l_resp_id NUMBER; l_appl_id NUMBER;
BEGIN
  dbms_session.set_nls('NLS_TERRITORY','"ARGENTINA"');
  dbms_session.set_nls('NLS_LANGUAGE','"LATIN AMERICAN SPANISH"');
  SELECT user_id INTO l_user_id FROM fnd_user WHERE user_name = 'ELBUSEGHIN';
  SELECT responsibility_id, application_id INTO l_resp_id, l_appl_id
    FROM fnd_responsibility_vl WHERE responsibility_name = 'RPK OM Ventas Fraccionados' AND ROWNUM = 1;
  mo_global.set_policy_context('S', 1839);
  fnd_global.apps_initialize(l_user_id, l_resp_id, l_appl_id);
  mo_global.set_policy_context('S', 1839);
END;
/

PROMPT >>> 1. Ultimas 5 entregas confirmadas OK en org 2140 (referencia)
SELECT * FROM (
  SELECT nd.delivery_id, nd.name, nd.status_code, nd.confirm_date, nd.ship_method_code,
         (SELECT MAX(wdd.source_header_type_name) FROM wsh_delivery_details wdd, wsh_delivery_assignments wda
           WHERE wda.delivery_detail_id = wdd.delivery_detail_id AND wda.delivery_id = nd.delivery_id) tipo_pedido
    FROM wsh_new_deliveries nd
   WHERE nd.organization_id = 2140 AND nd.status_code IN ('CL','IT') AND nd.confirm_date IS NOT NULL
   ORDER BY nd.confirm_date DESC)
 WHERE ROWNUM <= 5;

PROMPT >>> 2. Documentos de envio (WSH_DOCUMENT_INSTANCES) de la entrega trabada 3797519 y de las 5 de referencia
SELECT di.entity_id delivery_id, di.document_type, di.sequence_number, di.status, di.doc_sequence_category_id,
       dsc.category_code, dsc.location_id, di.creation_date, fu.user_name
  FROM wsh_document_instances di, wsh_doc_sequence_categories dsc, fnd_user fu
 WHERE dsc.doc_sequence_category_id(+) = di.doc_sequence_category_id
   AND fu.user_id(+) = di.created_by
   AND di.entity_name = 'WSH_NEW_DELIVERIES'
   AND di.entity_id IN (SELECT 3797519 FROM dual
                        UNION ALL
                        SELECT delivery_id FROM (
                          SELECT nd.delivery_id FROM wsh_new_deliveries nd
                           WHERE nd.organization_id = 2140 AND nd.status_code IN ('CL','IT') AND nd.confirm_date IS NOT NULL
                           ORDER BY nd.confirm_date DESC) WHERE ROWNUM <= 5)
 ORDER BY di.entity_id, di.document_type;

PROMPT >>> 3. Cabecera de la entrega trabada vs referencia (DFF / waybill / datos de remito)
SELECT nd.delivery_id, nd.name, nd.waybill, nd.attribute_category, nd.attribute1, nd.attribute2, nd.attribute3,
       nd.attribute4, nd.attribute5, nd.attribute6, nd.attribute7, nd.attribute8, nd.attribute9, nd.attribute10,
       nd.global_attribute_category, nd.global_attribute1, nd.global_attribute2, nd.global_attribute3
  FROM wsh_new_deliveries nd
 WHERE nd.delivery_id IN (SELECT 3797519 FROM dual
                          UNION ALL
                          SELECT delivery_id FROM (
                            SELECT nd2.delivery_id FROM wsh_new_deliveries nd2
                             WHERE nd2.organization_id = 2140 AND nd2.status_code IN ('CL','IT') AND nd2.confirm_date IS NOT NULL
                             ORDER BY nd2.confirm_date DESC) WHERE ROWNUM <= 5);

PROMPT >>> 4. Diferencias tipo pedido 3576 (Fraccionados) vs 3636 (Transferencias) - DFF y atributos globales
SELECT transaction_type_id, context, attribute1, attribute2, attribute3, attribute4, attribute5, attribute6, attribute7,
       attribute8, attribute9, attribute10, attribute11, attribute12, attribute13, attribute14, attribute15,
       global_attribute_category, global_attribute1, global_attribute2, global_attribute3, global_attribute4,
       global_attribute5, global_attribute6, global_attribute7, global_attribute8, cust_trx_type_id, invoice_source_id
  FROM oe_transaction_types_all
 WHERE transaction_type_id IN (3576, 3636, 3575, 3635)
 ORDER BY transaction_type_id;

PROMPT ===== FIN =====
SPOOL OFF
