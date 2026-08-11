BEGIN
    dbms_session.set_nls ('NLS_TERRITORY', '"ARGENTINA"');
    dbms_session.set_nls ('NLS_LANGUAGE', '"LATIN AMERICAN SPANISH"');
    mo_global.set_policy_context ('S', 83);
    fnd_global.apps_initialize(6545,56339,7004);  -- AR   
END;


xx_po_liq_transportistas_pkg.check_balanza


select *
from po_lines_interface
where creation_date like sysdate


select *
from po_headers_all
where po_headeR_id = 1451484


SELECT interface_header_id, interface_line_id, table_name,
       column_name, error_message, creation_date
FROM   po_interface_errors
where creation_date like sysdate

WHERE  interface_header_id = 1755040
ORDER  BY creation_date, interface_line_id;


SELECT interface_header_id, process_code, po_header_id
FROM   po_headers_interface
WHERE  interface_header_id = 1755040;

SELECT interface_line_id, line_num, shipment_num, line_type_id, item_id,
       uom_code, quantity, unit_price, ship_to_organization_id, process_code
FROM   po_lines_interface
WHERE  interface_header_id = 1755040;

SELECT *
FROM MTL_SYSTEM_ITEMS
WHERE INVENTORY_ITEM_ID = 4050696

AND ORGANIZATION_ID = 107


select *
from mtl_parameters
where organization_id = 1818


select *
from hr_operating_units

where organization_id = 1818


SELECT pf.full_name, pcl.document_type_code, pcl.amount_limit, pch.control_group_name
FROM   po_agents,
       per_all_people_f   pf,
       po_position_controls_v pcl,   -- según uses jerarquía de posiciones o de empleados
       po_control_groups  pch
WHERE  pa.agent_id = 4663
AND    pa.agent_id = pf.person_id
AND    SYSDATE BETWEEN pf.effective_start_date AND pf.effective_end_date


select *
from per_all_people_f
where person_id = 4663


select *
from rcv_headers_interface

where creation_date like sysdate-1

where group_id = 857591

857590

select *
from po_distributions_interface
order by creation_date desc

where interface_header_id = 857588

SELECT segment1 FROM po_headers_all WHERE po_header_id = 1382610;

select *
from rcv_transactions_interface
where group_id = 857591

select *
from po_interface_errors
where creation_date like sysdate

SELECT interface_type, interface_transaction_id, column_name,
       error_message_name, error_message, creation_date
FROM   po_interface_errors
WHERE  interface_transaction_id = 4768272      -- la rcv_transactions_interface
   OR  interface_header_id      = 857590       -- la rcv_headers_interface
ORDER  BY creation_date;


SELECT COUNT(*) AS cant_dist
FROM   po_distributions_all
WHERE  line_location_id = 3353225;

SELECT po_distribution_id, distribution_num, destination_type_code,
       deliver_to_location_id, deliver_to_person_id, quantity_ordered
FROM   po_distributions_all
WHERE  line_location_id = 3353225;

update (
SELECT wtd.xx_oc_liquidacion, ph.po_header_id , ph.vendor_id , ph.segment1 , ph.org_id, wtv.creation_date
FROM   wsh_trips_v wtv, wsh_trips_dfv wtd, po_headers  ph
WHERE  wtv.row_id = wtd.rowid
AND    wtd.xx_oc_liquidacion is NOT NULL
AND    ph.po_header_id = wtd.xx_oc_liquidacion
AND    NOT EXISTS (SELECT 1 FROM rcv_shipment_headers rsh, rcv_shipment_lines rsl
                    WHERE rsh.shipment_header_id = rsl.shipment_header_id
                    AND   rsl.po_header_id = ph.po_header_id)
and ph.segment1 = '221133'
) set 

-- distribucion/shipment de la 221133
SELECT pll.line_location_id, pll.ship_to_location_id, pll.ship_to_organization_id,
       pd.po_distribution_id, pd.destination_type_code,
       pd.deliver_to_location_id, pd.deliver_to_person_id
FROM   po_line_locations_all pll, po_distributions_all pd
WHERE  pll.po_header_id = 1451484
AND    pd.line_location_id = pll.line_location_id;

-- la fila de interfaz en error (anotá group_id)
SELECT group_id, interface_transaction_id, processing_status_code, transaction_status_code,
       po_line_location_id, po_distribution_id, destination_type_code,
       deliver_to_location_id, deliver_to_person_id, ship_to_location_id, employee_id, quantity
FROM   rcv_transactions_interface
WHERE  po_header_id = 1451484
ORDER  BY creation_date DESC;


UPDATE rcv_transactions_interface rti
   SET rti.po_distribution_id     = (SELECT pd.po_distribution_id
                                        FROM po_distributions_all pd
                                       WHERE pd.line_location_id = rti.po_line_location_id
                                         AND ROWNUM = 1),
       rti.destination_type_code  = 'EXPENSE',
       rti.deliver_to_location_id = (SELECT pll.ship_to_location_id
                                        FROM po_line_locations_all pll
                                       WHERE pll.line_location_id = rti.po_line_location_id),
       rti.deliver_to_person_id   = NVL(rti.deliver_to_person_id, rti.employee_id),
       rti.processing_status_code  = 'PENDING',
       rti.transaction_status_code = 'PENDING',
       rti.last_update_date        = SYSDATE,
       rti.last_updated_by         = 6545
 WHERE rti.po_header_id = 1451484
   AND rti.processing_status_code = 'ERROR';

-- limpiar el error previo de esa transaccion
DELETE FROM po_interface_errors
 WHERE interface_transaction_id IN
       (SELECT interface_transaction_id FROM rcv_transactions_interface WHERE po_header_id = 1451484);
-- COMMIT;  (tras revisar)


SELECT interface_header_id, interface_transaction_id, column_name,
       error_message_name, error_message
FROM   po_interface_errors
WHERE  interface_header_id = 857590
ORDER  BY creation_date;

SELECT header_interface_id, group_id, processing_status_code,
       receipt_source_code, transaction_type, ship_to_organization_id, vendor_id
FROM   rcv_headers_interface
WHERE  header_interface_id = 857590;

-- cabecera: a PENDING y completar la organizacion ship-to desde el PO
UPDATE rcv_headers_interface rhi
   SET rhi.processing_status_code  = 'PENDING',
       rhi.ship_to_organization_id = NVL(rhi.ship_to_organization_id,
            (SELECT pll.ship_to_organization_id
               FROM po_line_locations_all pll
              WHERE pll.po_header_id = 1451484 AND ROWNUM = 1)),
       rhi.last_update_date = SYSDATE,
       rhi.last_updated_by  = 6545
 WHERE rhi.header_interface_id = 857590;

-- transaccion(es) de esa cabecera: de vuelta a PENDING
UPDATE rcv_transactions_interface
   SET processing_status_code  = 'PENDING',
       transaction_status_code = 'PENDING',
       last_update_date = SYSDATE,
       last_updated_by  = 6545
 WHERE header_interface_id = 857590;

-- limpiar TODOS los errores de esa cabecera (cabecera + lineas)
DELETE FROM po_interface_errors WHERE interface_header_id = 857590;
-- COMMIT;  (tras revisar)


SELECT group_id FROM rcv_headers_interface WHERE header_interface_id = 857590;


select * from po_interface_errors
order by creation_date desc

 WHERE request_id = 132423905
 
 
 select *
 from po_headers_all
 where segment1 = 221136
 
 
 select *
 from po_agents
 where agent_id = 4663
 
 
 SELECT DECODE(pov.level_id, 10001,'SITIO',
                            10002,'APLICACION',
                            10003,'RESPONSABILIDAD',
                            10004,'USUARIO',
                            10005,'SERVIDOR',
                            10006,'ORG',
                            TO_CHAR(pov.level_id))                 AS nivel,
       pov.level_value,
       CASE pov.level_id
         WHEN 10001 THEN 'SITIO'
         WHEN 10002 THEN (SELECT application_short_name FROM fnd_application
                           WHERE application_id = pov.level_value)
         WHEN 10003 THEN (SELECT responsibility_name FROM fnd_responsibility_tl
                           WHERE responsibility_id = pov.level_value
                             AND language = USERENV('LANG'))
         WHEN 10004 THEN (SELECT user_name FROM fnd_user
                           WHERE user_id = pov.level_value)
         WHEN 10005 THEN (SELECT node_name FROM fnd_nodes
                           WHERE node_id = pov.level_value)
         ELSE NULL
       END                                                        AS nivel_valor,
       pov.profile_option_value                                   AS valor_agent_id,
       (SELECT ppf.full_name
          FROM per_all_people_f ppf
         WHERE ppf.person_id = TO_NUMBER(pov.profile_option_value)
           AND SYSDATE BETWEEN ppf.effective_start_date AND ppf.effective_end_date
           AND ROWNUM = 1)                                        AS comprador_persona,
       pov.last_update_date,
       (SELECT user_name FROM fnd_user
         WHERE user_id = pov.last_updated_by)                     AS actualizado_por
FROM   fnd_profile_options        po,
       fnd_profile_option_values  pov
WHERE  po.profile_option_name = 'XX_PO_AGENT_FLETE_FRACC'
AND    po.profile_option_id   = pov.profile_option_id
AND    po.application_id      = pov.application_id
ORDER  BY pov.level_id;


-- 1) ¿El body quedó compilado y VALID? (fecha de ultima compilacion)
SELECT object_name, object_type, status, last_ddl_time
FROM   all_objects
WHERE  object_name = 'XX_PO_LIQ_TRANSPORTISTAS_PKG'
AND    object_type = 'PACKAGE BODY';

-- 2) Que genero la ultima corrida: sobre que OC, cuantas trx por shipment,
--    y si po_distribution_id viene poblado (CLAVE)
SELECT interface_transaction_id, group_id, processing_status_code,
       transaction_type, auto_transact_code, destination_type_code,
       po_header_id, po_line_id, po_line_location_id, po_distribution_id,
       quantity, deliver_to_location_id, deliver_to_person_id, shipment_num
FROM   rcv_transactions_interface
WHERE  creation_date >= SYSDATE - 2/24          -- ultimas 2 hs; ajustá si hace falta
ORDER  BY group_id, po_line_location_id, interface_transaction_id;

-- 3) El error real de esas transacciones
SELECT interface_transaction_id, interface_header_id, column_name,
       error_message_name, error_message, creation_date
FROM   po_interface_errors
WHERE  creation_date >= SYSDATE - 2/24
ORDER  BY creation_date;

-- 4) Sobre la OC que proceso (reemplazá :po_hdr por el po_header_id de la query 2):
--    cuantas line_locations tiene cada linea y cuantas distribuciones cada shipment
SELECT pll.po_line_id, pll.line_location_id, pll.shipment_num,
       (SELECT COUNT(*) FROM po_distributions_all pd
         WHERE pd.line_location_id = pll.line_location_id) AS dist_x_shipment,
       (SELECT COUNT(*) FROM po_line_locations_all p2
         WHERE p2.po_line_id = pll.po_line_id)             AS shipments_x_linea
FROM   po_line_locations_all pll
WHERE  pll.po_header_id = :po_hdr
ORDER  BY pll.po_line_id, pll.line_location_id;


SELECT pd.distribution_num, pd.po_distribution_id,
       pd.quantity_ordered, pd.destination_type_code,
       pd.deliver_to_location_id, pd.deliver_to_person_id, pd.code_combination_id
FROM   po_distributions_all pd
WHERE  pd.line_location_id = 3603481
ORDER  BY pd.distribution_num;

-- la suma debe dar la quantity del shipment
SELECT pll.quantity                              AS qty_shipment,
       (SELECT SUM(pd.quantity_ordered) FROM po_distributions_all pd
         WHERE pd.line_location_id = pll.line_location_id) AS suma_dist,
       pll.ship_to_location_id, pll.ship_to_organization_id
FROM   po_line_locations_all pll
WHERE  pll.line_location_id = 3603481;


select *
from po_headers_all
where po_header_id = 1451487

SELECT pha.agent_id, ppf.full_name
FROM   po_headers_all pha, per_all_people_f ppf
WHERE  pha.po_header_id = (SELECT po_header_id FROM po_line_locations_all
                            WHERE line_location_id = 3603481)
AND    pha.agent_id = ppf.person_id
AND    SYSDATE BETWEEN ppf.effective_start_date AND ppf.effective_end_date;



-- Reemplazá :grp por el group_id de la corrida (o filtrá por creation_date reciente)
SELECT rti.po_line_location_id,
       COUNT(*)                                    AS trx_generadas,
       (SELECT COUNT(*) FROM po_distributions_all pd
         WHERE pd.line_location_id = rti.po_line_location_id) AS dist_esperadas,
       SUM(rti.quantity)                           AS suma_qty_interface,
       (SELECT pll.quantity FROM po_line_locations_all pll
         WHERE pll.line_location_id = rti.po_line_location_id) AS qty_shipment,
       COUNT(rti.po_distribution_id)               AS con_distribucion,
       SUM(CASE WHEN rti.po_distribution_id IS NULL THEN 1 ELSE 0 END) AS sin_distribucion,
       SUM(CASE WHEN rti.deliver_to_location_id IS NULL THEN 1 ELSE 0 END) AS sin_deliver_loc,
       SUM(CASE WHEN rti.deliver_to_person_id IS NULL THEN 1 ELSE 0 END)   AS sin_deliver_pers
FROM   rcv_transactions_interface rti
WHERE  creation_date like sysdate
GROUP  BY rti.po_line_location_id;


SELECT DISTINCT rsl.po_header_id
FROM   rcv_shipment_lines rsl
WHERE  rsl.po_header_id IN (
         SELECT po_header_id FROM po_line_locations_all
          WHERE line_location_id IN (3603481, 3603683, 3603681));
-- Esperado: sin filas -> las OC siguen pendientes y el proceso las re-toma


SELECT DISTINCT group_id, header_interface_id
FROM   rcv_transactions_interface
WHERE  po_line_location_id IN (3603481, 3603683, 3603681);

-- con ese group (&grp):
CREATE TABLE xx_rti_bkp_old AS SELECT * FROM rcv_transactions_interface WHERE group_id in (858441
,858443
,858439
);
CREATE TABLE xx_rhi_bkp_old AS SELECT * FROM rcv_headers_interface      WHERE group_id in (858441
,858443
,858439)
;

DELETE FROM po_interface_errors
 WHERE interface_transaction_id IN (SELECT interface_transaction_id FROM xx_rti_bkp_old);
DELETE FROM rcv_transactions_interface WHERE group_id in (858441
,858443
,858439
);
DELETE FROM rcv_headers_interface      WHERE group_id in (858441
,858443
,858439
);
-- COMMIT;  (tras verificar)


-- group_id de las transacciones en error
SELECT DISTINCT group_id, processing_status_code
FROM   rcv_transactions_interface
WHERE  po_line_location_id IN (3603481, 3603683, 3603681);

-- reset transacciones -> PENDING
UPDATE rcv_transactions_interface
   SET processing_status_code  = 'PENDING',
       transaction_status_code = 'PENDING',
       last_update_date        = SYSDATE,
       last_updated_by         = 6545
 WHERE group_id = &grp
   AND processing_status_code = 'ERROR';

-- reset cabecera(s) -> PENDING  (si no, las lineas vuelven con RCV_HEADER_IS_ERROR)
UPDATE rcv_headers_interface
   SET processing_status_code = 'PENDING',
       last_update_date       = SYSDATE,
       last_updated_by        = 6545
 WHERE group_id = &grp
   AND processing_status_code = 'ERROR';

-- limpiar errores previos del group
DELETE FROM po_interface_errors
 WHERE interface_transaction_id IN
       (SELECT interface_transaction_id FROM rcv_transactions_interface WHERE group_id = &grp);
-- COMMIT;   <-- tras verificar


select *
from po_interface_errors
order by creation_date desc


