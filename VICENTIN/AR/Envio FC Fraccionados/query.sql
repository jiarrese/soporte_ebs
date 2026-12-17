

SELECT fcp.concurrent_program_id,
       fcp.concurrent_program_name,
       fcpt.user_concurrent_program_name,
       fcpt.description,
       fa.application_short_name
FROM fnd_concurrent_programs fcp
JOIN fnd_concurrent_programs_tl fcpt ON fcpt.concurrent_program_id = fcp.concurrent_program_id
JOIN fnd_application fa ON fa.application_id = fcp.application_id
WHERE fcpt.language = 'US'
  AND (UPPER(fcpt.user_concurrent_program_name) LIKE '%FRACCION%'
       OR UPPER(fcpt.description) LIKE '%FRACCION%'
       OR UPPER(fcp.concurrent_program_name) LIKE '%FRACCION%');
       
       
       SELECT fcr.request_id, fcr.requested_start_date, fcpt.user_concurrent_program_name,
       fcr.request_date
FROM fnd_concurrent_requests fcr
JOIN fnd_concurrent_programs_tl fcpt ON fcpt.concurrent_program_id = fcr.concurrent_program_id
WHERE fcpt.language = 'US'
  AND fcr.requested_start_date >= TRUNC(SYSDATE) - 90
  AND (UPPER(fcpt.user_concurrent_program_name) LIKE '%FACTURA%'
       OR UPPER(fcpt.user_concurrent_program_name) LIKE '%FC%'
       OR UPPER(fcpt.user_concurrent_program_name) LIKE '%VENDEDOR%')
ORDER BY fcr.requested_start_date DESC;


select *
from all_objects
where object_name like 'XX%FRAC%'


SELECT *
FROM XX_OM_FRACC_LIQUIDACIONES


SELECT fcp.concurrent_program_id, fcp.concurrent_program_name,
       fcpt.user_concurrent_program_name, fcpt.description, fa.application_short_name
FROM fnd_concurrent_programs fcp
JOIN fnd_concurrent_programs_tl fcpt ON fcpt.concurrent_program_id = fcp.concurrent_program_id
JOIN fnd_application fa ON fa.application_id = fcp.application_id
WHERE fcpt.language = 'US'
  AND fa.application_short_name = 'XBOL'
  AND (UPPER(fcpt.user_concurrent_program_name) LIKE '%FACTURA%'
       OR UPPER(fcpt.user_concurrent_program_name) LIKE '%VEND%'
       OR UPPER(fcpt.user_concurrent_program_name) LIKE '%MAIL%'
       OR UPPER(fcpt.user_concurrent_program_name) LIKE '%ENVIO%'
       OR UPPER(fcpt.user_concurrent_program_name) LIKE '%NOTIF%');
       
       
-- Ver el histórico de ejecución diaria de los 3 candidatos
SELECT fcr.request_id, fcpt.user_concurrent_program_name,
       fcr.actual_start_date, fcr.status_code, fcr.resubmit_interval
FROM fnd_concurrent_requests fcr
JOIN fnd_concurrent_programs_tl fcpt ON fcpt.concurrent_program_id = fcr.concurrent_program_id
WHERE fcpt.language = 'US'
  AND fcr.concurrent_program_id IN (177607, 286870, 283869)
ORDER BY fcr.actual_start_date DESC;       


SELECT fcp.concurrent_program_id, fcp.concurrent_program_name,
       fcpt.user_concurrent_program_name, fcpt.description,
       fa.application_short_name, fcp.enabled_flag--, fcp.end_date_active
FROM fnd_concurrent_programs fcp
JOIN fnd_concurrent_programs_tl fcpt ON fcpt.concurrent_program_id = fcp.concurrent_program_id
JOIN fnd_application fa ON fa.application_id = fcp.application_id
WHERE fcpt.language = 'US'
  AND (UPPER(fcpt.user_concurrent_program_name) LIKE '%FRACCION%'
       OR UPPER(fcpt.description) LIKE '%FRACCION%'
       OR UPPER(fcpt.user_concurrent_program_name) LIKE '%PARCIAL%'
       OR UPPER(fcpt.description) LIKE '%PARCIAL%')
--ORDER BY fcp.enabled_flag, fcp.end_date_active;


SELECT owner, name, type, line, text
FROM all_source
WHERE owner = 'BOLINF'
  AND UPPER(text) LIKE '%FRACCION%'
ORDER BY name, line;

SELECT fcp.concurrent_program_id, fcp.concurrent_program_name,
       fcpt.user_concurrent_program_name, fe.execution_file_name
FROM fnd_concurrent_programs fcp
JOIN fnd_concurrent_programs_tl fcpt ON fcpt.concurrent_program_id = fcp.concurrent_program_id
JOIN fnd_executables fe ON fe.executable_id = fcp.executable_id
WHERE fcpt.language = 'US'
  AND UPPER(fe.execution_file_name) LIKE '%XX_AR_FACTURAS_POR_MAIL%';
  
  
  bolinf.xx_ar_facturas_por_mail_pk.send_mail_fact_call
  
  
  select *
  from XX_AR_COMP_MAIL_ALL
  order by creation_Date desc
  
  SELECT M.ID, M.CUSTOMER_TRX_ID, M.ORG_ID, M.CUSTOMER_NAME, M.TRX_NUMBER,
       M.TIPO, M.EMAIL_ADDRESS, M.MAIL_FROM, M.SUBJECT, M.TEXTO, T.trx_date
FROM   XX_AR_COMP_MAIL_ALL M,
       RA_CUSTOMER_TRX_ALL T
WHERE  Nvl(M.enviar_automatico,'x') = 'Y'
       AND M.fecha_enviado IS NULL
       AND M.CUSTOMER_TRX_ID = T.CUSTOMER_TRX_ID
       AND T.global_attribute17 IS NOT NULL   -- CAE asignado
       AND T.global_attribute18 IS NOT NULL   -- CAE asignado
ORDER BY M.trx_date, M.trx_number;


UPDATE BOLINF.XX_AR_COMP_MAIL_ALL
SET    FECHA_ENVIADO = SYSDATE,
       LAST_UPDATED_BY = fnd_profile.value('USER_ID'),
       LAST_UPDATE_DATE = SYSDATE
WHERE  Nvl(ENVIAR_AUTOMATICO,'x') = 'Y'
       AND FECHA_ENVIADO IS NULL;
       
COMMIT;