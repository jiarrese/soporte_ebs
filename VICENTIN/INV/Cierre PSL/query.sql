

select *
from mtl_parameters
where organization_code = 'PSL';



SELECT costed_flag, error_code, SUBSTR(error_explanation,1,100) err, COUNT(*)
FROM   mtl_material_transactions
WHERE  organization_id = &org
AND    costed_flag IN ('N','E')
GROUP BY costed_flag, error_code, SUBSTR(error_explanation,1,100);


SELECT fcr.request_id, fcr.phase_code, fcr.status_code,
       fcr.actual_start_date, fcr.argument_text
FROM   fnd_concurrent_requests fcr
JOIN   fnd_concurrent_programs fcp
  ON   fcp.concurrent_program_id = fcr.concurrent_program_id
 AND   fcp.application_id = fcr.program_application_id
WHERE  fcp.concurrent_program_name IN ('CMCTCM','CMCLCW')
AND    fcr.requested_start_date > SYSDATE - 1
ORDER BY fcr.request_id DESC;


SELECT organization_id, costed_flag, error_code,
       MIN(transaction_date) desde, MIN(transaction_id) min_id, COUNT(*)
FROM   mtl_material_transactions
WHERE  costed_flag IN ('N','E')
GROUP BY organization_id, costed_flag, error_code;


SELECT mmt.transaction_id, mmt.organization_id, mmt.transaction_date,
       mmt.transaction_type_id, mmt.acct_period_id,
       we.wip_entity_name, wdj.status_type,
       wdj.date_released, wdj.scheduled_start_date, we.wip_entity_id
FROM   mtl_material_transactions mmt
JOIN   wip_entities      we  ON we.wip_entity_id  = mmt.transaction_source_id
JOIN   wip_discrete_jobs wdj ON wdj.wip_entity_id = we.wip_entity_id
WHERE  mmt.costed_flag = 'E'
AND    mmt.error_code  = 'CST_INVALID_JOB_DATE';


SELECT wpb.acct_period_id, oap.period_name
FROM   wip_period_balances wpb
JOIN   org_acct_periods oap
  ON   oap.acct_period_id = wpb.acct_period_id
 AND   oap.organization_id = wpb.organization_id
WHERE  wpb.wip_entity_id = &wip_entity_id;

select *
from fnd_user
where user_id = 1095

-- Backup
CREATE TABLE bolinf.xx_wdj_bkp_95092 AS
SELECT * FROM wip_discrete_jobs WHERE wip_entity_id = &wip_entity_id;

CREATE TABLE bolinf.xx_mmt_bkp_128626068 AS
SELECT * FROM mtl_material_transactions WHERE transaction_id = 128626068;

-- 1) Llevar la liberación a antes de la transacción
UPDATE wip_discrete_jobs
SET    date_released    = TO_DATE('14/09/2026 13:40:00','DD/MM/YYYY HH24:MI:SS'),
       last_update_date = SYSDATE,
       last_updated_by  = 1095
WHERE  wip_entity_id = &wip_entity_id
AND    organization_id = 103
AND    date_released = TO_DATE('14/09/2026 13:42:00','DD/MM/YYYY HH24:MI:SS');
-- esperado: 1 fila

-- 2) Resetear la transacción para que la tome el Cost Manager
UPDATE mtl_material_transactions
SET    costed_flag          = 'N',
       error_code           = NULL,
       error_explanation    = NULL,
       transaction_group_id = NULL,
       last_update_date     = SYSDATE,
       last_updated_by      = 1095
WHERE  transaction_id = 128626068
AND    costed_flag = 'E';
-- esperado: 1 fila

COMMIT;
