/* =====================================================================
   RENOPACK - Cambio de Nro de Remito en una entrega
   PASO 1 de 2 : DIAGNOSTICO (solo lectura, no modifica nada)
   Entrega    : 3796714  (viaje 3532971, org RRF)
   Remito hoy : T-9999-00000154
   Objetivo   : confirmar en que tablas/columnas esta grabado el remito
                (entrega WSH y factura AR) antes de correr el paso 2.
   Ejecutar   : TOAD, F5 (Ejecutar secuencia de comandos)
   ===================================================================== */
SET ECHO OFF
SET FEEDBACK OFF
SET VERIFY OFF
SET DEFINE OFF
SET TIMING OFF
SET SQLBLANKLINES ON
SET TRIMSPOOL ON
SET LINESIZE 400
SET PAGESIZE 5000
SET SERVEROUTPUT ON SIZE UNLIMITED
WHENEVER SQLERROR CONTINUE
SPOOL "D:\soporte_ebs\RENOPACK\OM\Cambiar nro de remito\salidas\paso1_diag_remito.txt"

PROMPT >>> 1. Entrega
SELECT wnd.delivery_id, wnd.name, wnd.status_code, wnd.waybill,
       wnd.organization_id, mp.organization_code,
       wnd.attribute_category, wnd.attribute1, wnd.attribute2, wnd.attribute3,
       wnd.global_attribute_category, wnd.global_attribute1, wnd.global_attribute2, wnd.global_attribute3,
       wnd.last_update_date, wnd.last_updated_by
  FROM wsh.wsh_new_deliveries wnd, inv.mtl_parameters mp
 WHERE mp.organization_id = wnd.organization_id
   AND wnd.name = '3796714';

PROMPT >>> 2. Facturas AR generadas desde la entrega
SELECT DISTINCT rct.customer_trx_id, rct.org_id, rct.trx_number, rct.trx_date,
       rct.waybill_number, rct.interface_header_attribute3 delivery_hdr,
       rct.global_attribute_category, rct.status_trx
  FROM ar.ra_customer_trx_all rct, ar.ra_customer_trx_lines_all rctl
 WHERE rctl.customer_trx_id = rct.customer_trx_id
   AND rctl.interface_line_context = 'ORDER ENTRY'
   AND rctl.interface_line_attribute3 = '3796714';

PROMPT >>> 3. Documentos de envio (WSH_DOCUMENT_INSTANCES)
SELECT di.document_instance_id, di.document_type, di.entity_name, di.entity_id,
       di.sequence_number, di.status, di.creation_date
  FROM wsh.wsh_document_instances di, wsh.wsh_new_deliveries wnd
 WHERE wnd.name = '3796714'
   AND (   (di.entity_name = 'WSH_NEW_DELIVERIES' AND di.entity_id = wnd.delivery_id)
        OR (di.entity_name = 'WSH_DELIVERY_LEGS'
            AND di.entity_id IN (SELECT dl.delivery_leg_id FROM wsh.wsh_delivery_legs dl
                                  WHERE dl.delivery_id = wnd.delivery_id)));

PROMPT >>> 4. Barrido: columnas que contienen el remito actual (T-9999-00000154 / 00000154)
DECLARE
   c_entrega   CONSTANT VARCHAR2(30) := '3796714';
   v_delivery  NUMBER;
   v_hits      NUMBER := 0;

   PROCEDURE scan (p_owner VARCHAR2, p_table VARCHAR2, p_where VARCHAR2) IS
      v_cnt NUMBER;
      v_val VARCHAR2(4000);
   BEGIN
      FOR c IN (SELECT column_name
                  FROM all_tab_columns
                 WHERE owner = p_owner
                   AND table_name = p_table
                   AND data_type IN ('VARCHAR2', 'CHAR')
                 ORDER BY column_id) LOOP
         EXECUTE IMMEDIATE 'SELECT COUNT(*), MAX(' || c.column_name || ') FROM ' || p_owner || '.' || p_table
                        || ' WHERE (' || p_where || ') AND ' || c.column_name || ' LIKE ''%00000154%'''
            INTO v_cnt, v_val;
         IF v_cnt > 0 THEN
            v_hits := v_hits + 1;
            DBMS_OUTPUT.put_line(RPAD(p_table || '.' || c.column_name, 55) || ' filas=' || v_cnt || '  valor=' || v_val);
         END IF;
      END LOOP;
   EXCEPTION
      WHEN OTHERS THEN
         DBMS_OUTPUT.put_line('ERROR barriendo ' || p_table || ': ' || SQLERRM);
   END;
BEGIN
   SELECT delivery_id INTO v_delivery FROM wsh.wsh_new_deliveries WHERE name = c_entrega;

   scan('WSH', 'WSH_NEW_DELIVERIES',   'delivery_id = ' || v_delivery);
   scan('WSH', 'WSH_DELIVERY_LEGS',    'delivery_id = ' || v_delivery);
   scan('WSH', 'WSH_TRIPS',            'trip_id IN (SELECT ts.trip_id FROM wsh.wsh_trip_stops ts, wsh.wsh_delivery_legs dl'
                                    || ' WHERE dl.pick_up_stop_id = ts.stop_id AND dl.delivery_id = ' || v_delivery || ')');
   scan('WSH', 'WSH_DELIVERY_DETAILS', 'delivery_detail_id IN (SELECT wda.delivery_detail_id FROM wsh.wsh_delivery_assignments wda'
                                    || ' WHERE wda.delivery_id = ' || v_delivery || ')');
   scan('WSH', 'WSH_DOCUMENT_INSTANCES', '(entity_name = ''WSH_NEW_DELIVERIES'' AND entity_id = ' || v_delivery || ')'
                                    || ' OR (entity_name = ''WSH_DELIVERY_LEGS'' AND entity_id IN (SELECT delivery_leg_id'
                                    || ' FROM wsh.wsh_delivery_legs WHERE delivery_id = ' || v_delivery || '))');
   scan('AR',  'RA_CUSTOMER_TRX_ALL',  'customer_trx_id IN (SELECT customer_trx_id FROM ar.ra_customer_trx_lines_all'
                                    || ' WHERE interface_line_context = ''ORDER ENTRY'' AND interface_line_attribute3 = ''' || c_entrega || ''')');
   scan('AR',  'RA_CUSTOMER_TRX_LINES_ALL', 'interface_line_context = ''ORDER ENTRY'' AND interface_line_attribute3 = ''' || c_entrega || '''');
   scan('AR',  'RA_INTERFACE_LINES_ALL', 'interface_line_attribute3 = ''' || c_entrega || '''');

   IF v_hits = 0 THEN
      DBMS_OUTPUT.put_line('Sin coincidencias en las tablas barridas.');
   END IF;
EXCEPTION
   WHEN NO_DATA_FOUND THEN DBMS_OUTPUT.put_line('No existe la entrega ' || c_entrega);
   WHEN TOO_MANY_ROWS THEN DBMS_OUTPUT.put_line('Hay mas de una entrega con nombre ' || c_entrega);
END;
/

PROMPT >>> 5. Entregas que ya usan el remito nuevo (deberia no devolver filas)
SELECT delivery_id, name, waybill, organization_id
  FROM wsh.wsh_new_deliveries
 WHERE waybill LIKE '%0003-00006603%';

PROMPT ===== FIN =====
SPOOL OFF
