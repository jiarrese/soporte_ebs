BEGIN
    dbms_session.set_nls ('NLS_TERRITORY', '"ARGENTINA"');
    dbms_session.set_nls ('NLS_LANGUAGE', '"LATIN AMERICAN SPANISH"');
    mo_global.set_policy_context ('S', 824);
    fnd_global.apps_initialize(6545,56339,7004);  -- AR   
END;


select *
from mtl_parameters
where organization_id = 2060

select *
from mtl_system_items
where inventory_item_id in (
4047567,
2260961
)
and organization_id = 2060
.2380952380952380952380952380952380952381

--Para buscar las lneas con error
select transaction_interface_id, source_line_id, organization_id, inventory_item_id, transaction_quantity, transaction_uom, secondary_uom_code, secondary_transaction_quantity
, round(((1 / 0.238095238095238) * transaction_quantity),5) pp
from mtl_transactions_interface
where 1 = 1
and organization_id = 2060
and source_code = 'ORDER ENTRY';

--Para buscar la conversin del artculo:
select mti.inventory_item_id, mucc.conversion_rate
from mtl_transactions_interface mti, mtl_uom_class_conversions mucc
where mti.inventory_item_id = mucc.inventory_item_id
and mti.organization_id = 2060
group by mti.inventory_item_id, mucc.conversion_rate
order by 1;

--Para corregir los datos en la tabla de interfaz:
update MTL_TRANSACTIONS_INTERFACE
set secondary_transaction_quantity = round(((1 / 0.238095238095238) * transaction_quantity),5)
where inventory_item_id in (2260961)
and organization_id = 2060;

update mtl_transaction_lots_interface
set secondary_transaction_quantity = round(((1 / 0.238095238095238) * transaction_quantity),5)
WHERE transaction_interface_id IN ( SELECT transaction_interface_id
                                    FROM MTL_TRANSACTIONS_INTERFACE
                                    where inventory_item_id in (2260961)
                                    and organization_id = 2060);

update mtl_transactions_interface mti
set    process_flag = 1
     , error_code = null
     , error_explanation = null
     , lock_flag = 2
where organization_id in (2060)
and source_code = 'ORDER ENTRY';



SELECT TRUNC(last_update_date) dia,
       TO_CHAR(last_update_date,'HH24') hora,
       error_code,
       SUBSTR(error_explanation,1,60) error_exp,
       COUNT(*) qty
FROM   mtl_transactions_interface
WHERE  organization_id = 2060
AND    process_flag = 3
GROUP  BY TRUNC(last_update_date), TO_CHAR(last_update_date,'HH24'),
          error_code, SUBSTR(error_explanation,1,60)
ORDER  BY 1,2;


SELECT user_concurrent_queue_name, max_processes target,
       running_processes, enabled_flag, target_node
FROM   fnd_concurrent_queues_vl
WHERE  max_processes > 0
ORDER  BY 1;


-- 1) Identificar el programa del manager en TU instancia
SELECT concurrent_program_id,
       concurrent_program_name        short_name,
       user_concurrent_program_name   nombre
FROM   fnd_concurrent_programs_vl
WHERE  UPPER(user_concurrent_program_name) LIKE '%TRANSAC%MATER%'   -- ES
   OR  UPPER(user_concurrent_program_name) LIKE '%MATERIAL%TRANSAC%' -- EN
   OR  concurrent_program_name LIKE 'INCTM%';   -- candidato, verificá el short_name real
   
   
   -- 2) Manager corriendo + argumentos (target processes / interval) + arranque
SELECT r.request_id,
       p.user_concurrent_program_name,
       r.phase_code,        -- R = Running
       r.status_code,
       r.argument_text,
       r.actual_start_date
FROM   fnd_concurrent_requests   r,
       fnd_concurrent_programs_vl p
WHERE  r.concurrent_program_id = p.concurrent_program_id
AND    p.concurrent_program_name = '&short_name'   -- pegá el de la query 1
AND    r.phase_code = 'R'
ORDER  BY r.actual_start_date DESC;



OE_WF_LINE_ASSIGN_V


wf_activities_vl


select *
from WF_ACTIVITIES_tl