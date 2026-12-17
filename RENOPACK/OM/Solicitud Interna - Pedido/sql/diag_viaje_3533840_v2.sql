-- =====================================================================
-- RENOPACK - Viaje 3533840: "La categoria de documento no tiene una secuencia valida asignada"
-- Compara tipo RPK Fraccionados RRF MI (3576/linea 3575) vs RPK Transferencias Internas (3636/linea 3635)
-- y revisa categorias / secuencias de documentos de Envios (WSH, app 665).
-- Diagnostico (solo SELECT). Ejecutar con F5 en TOAD.
-- Salida: D:\soporte_ebs\RENOPACK\OM\Solicitud Interna - Pedido\salidas\diag_viaje_3533840_v2.txt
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
SET SERVEROUTPUT ON SIZE UNLIMITED
WHENEVER SQLERROR CONTINUE
SPOOL "D:\soporte_ebs\RENOPACK\OM\Solicitud Interna - Pedido\salidas\diag_viaje_3533840_v2.txt"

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

PROMPT >>> 0. Sesion
SELECT name db, fnd_global.user_id usr, fnd_global.resp_id resp, mo_global.get_current_org_id org FROM v$database;

PROMPT >>> 1. Viaje, paradas y entregas (busqueda exacta)
SELECT t.trip_id, t.name trip, t.status_code trip_st, t.ship_method_code, s.stop_id, s.status_code stop_st,
       s.stop_location_id, dl.delivery_id, nd.name entrega, nd.status_code ent_st, nd.organization_id
  FROM wsh_trips t, wsh_trip_stops s, wsh_delivery_legs dl, wsh_new_deliveries nd
 WHERE s.trip_id = t.trip_id AND dl.pick_up_stop_id(+) = s.stop_id AND nd.delivery_id(+) = dl.delivery_id
   AND t.name = '3533840';

PROMPT >>> 2. Pedido / tipo de pedido de las lineas del viaje
SELECT DISTINCT wdd.source_header_number pedido, wdd.source_header_type_id, wdd.source_header_type_name, wdd.organization_id,
       wdd.ship_method_code, wdd.ship_from_location_id
  FROM wsh_delivery_details wdd, wsh_delivery_assignments wda
 WHERE wda.delivery_detail_id = wdd.delivery_detail_id
   AND wda.delivery_id IN (SELECT dl.delivery_id FROM wsh_trips t, wsh_trip_stops s, wsh_delivery_legs dl
                            WHERE s.trip_id = t.trip_id AND dl.pick_up_stop_id = s.stop_id AND t.name = '3533840');

PROMPT >>> 3. Diferencias de columnas: tipo pedido 3576 (Fraccionados) vs 3636 (Transferencias) y tipo linea 3575 vs 3635
DECLARE
  PROCEDURE comparar(p_a NUMBER, p_b NUMBER) IS
    l_a VARCHAR2(4000); l_b VARCHAR2(4000);
  BEGIN
    dbms_output.put_line('--- OE_TRANSACTION_TYPES_ALL '||p_a||' vs '||p_b||' (solo columnas distintas) ---');
    FOR c IN (SELECT column_name FROM all_tab_columns
               WHERE owner = 'ONT' AND table_name = 'OE_TRANSACTION_TYPES_ALL'
                 AND column_name NOT IN ('TRANSACTION_TYPE_ID','CREATION_DATE','CREATED_BY','LAST_UPDATE_DATE',
                                         'LAST_UPDATED_BY','LAST_UPDATE_LOGIN')
               ORDER BY column_id) LOOP
      EXECUTE IMMEDIATE 'SELECT TO_CHAR('||c.column_name||') FROM oe_transaction_types_all WHERE transaction_type_id = :1'
        INTO l_a USING p_a;
      EXECUTE IMMEDIATE 'SELECT TO_CHAR('||c.column_name||') FROM oe_transaction_types_all WHERE transaction_type_id = :1'
        INTO l_b USING p_b;
      IF NVL(l_a,'#NULL#') <> NVL(l_b,'#NULL#') THEN
        dbms_output.put_line(RPAD(c.column_name,32)||' | '||RPAD(NVL(l_a,'(null)'),40)||' | '||NVL(l_b,'(null)'));
      END IF;
    END LOOP;
  END;
BEGIN
  comparar(3576, 3636);
  comparar(3575, 3635);
END;
/

PROMPT >>> 4. Categorias de documento de Envios (WSH_DOC_SEQUENCE_CATEGORIES)
SELECT * FROM wsh_doc_sequence_categories ORDER BY 1;

PROMPT >>> 5. Asignaciones de secuencia de documentos para Envios (app 665) - vigencia y libro
SELECT a.doc_sequence_assignment_id, a.category_code, c.name categoria, a.set_of_books_id, a.method_code,
       a.start_date, a.end_date, s.name secuencia, s.type, s.db_sequence_name, s.start_date seq_ini, s.end_date seq_fin
  FROM fnd_doc_sequence_assignments a, fnd_document_sequences s, fnd_doc_sequence_categories c
 WHERE s.doc_sequence_id(+) = a.doc_sequence_id
   AND c.code(+) = a.category_code AND c.application_id(+) = a.application_id
   AND a.application_id = 665
 ORDER BY a.category_code, a.start_date;

PROMPT >>> 6. Categorias FND de Envios sin asignacion vigente
SELECT c.code, c.name, c.table_name, c.creation_date
  FROM fnd_doc_sequence_categories c
 WHERE c.application_id = 665
   AND NOT EXISTS (SELECT 1 FROM fnd_doc_sequence_assignments a
                    WHERE a.application_id = 665 AND a.category_code = c.code
                      AND SYSDATE BETWEEN a.start_date AND NVL(a.end_date, SYSDATE + 1));

PROMPT >>> 7. Libro de RENOPACK UO
SELECT hou.organization_id, hou.name, hou.set_of_books_id FROM hr_operating_units hou WHERE hou.organization_id = 1839;

PROMPT ===== FIN =====
SPOOL OFF
