update (
select CONCURRENT_QUEUE_NAME, target_node, control_code, x.rowid
from FND_CONCURRENT_QUEUES x
where control_code = 'N'
) set control_code = null , target_node = 'EBSAPPTEST'