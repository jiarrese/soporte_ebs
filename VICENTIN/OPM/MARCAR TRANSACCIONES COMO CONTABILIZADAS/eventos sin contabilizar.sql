
select *
from XLA_EVENTS
where request_id = 132420127 

UPDATE xla_events
SET 
    event_status_code = 'P',
    process_status_code = 'P',
    last_update_date = SYSDATE,
    last_updated_by = -1  -- Opcional: podés poner tu ID de usuario de Oracle si prefieren dejar rastros de auditoría
WHERE 
    request_id = 132420127
    AND application_id = 555
    AND event_status_code = 'U';

COMMIT;