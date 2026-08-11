


SELECT fcr.request_id,
       fcpt.user_concurrent_program_name          AS programa,
       fr.responsibility_name                     AS responsabilidad,
       fu.user_name                                AS usuario,
       fcr.requested_start_date                    AS proxima_ejecucion,
       fcr.resubmit_interval,
       fcr.resubmit_interval_unit_code,
       DECODE(fcr.phase_code, 'P','Pendiente') AS fase,
       DECODE(fcr.status_code, 'I','Programado') AS estado,
       fcr.argument_text
  FROM apps.fnd_concurrent_requests       fcr
  JOIN apps.fnd_responsibility_tl         fr  ON fr.responsibility_id            = fcr.responsibility_id
                                              AND fr.application_id               = fcr.responsibility_application_id
                                              AND fr.language                     = 'ESA'
  JOIN apps.fnd_user                      fu  ON fu.user_id                      = fcr.requested_by
  JOIN apps.fnd_concurrent_programs_tl    fcpt ON fcpt.concurrent_program_id     = fcr.concurrent_program_id
                                              AND fcpt.application_id             = fcr.program_application_id
                                              AND fcpt.language                   = 'ESA'
 WHERE fcr.phase_code  = 'P'   -- Pendiente
   AND fcr.status_code IN ('I', 'Q')   -- Programado (Scheduled / periódico o a horario futuro)
 ORDER BY fr.responsibility_name, fcr.requested_start_date;