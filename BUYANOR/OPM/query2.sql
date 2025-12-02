/* === ¿En qué responsabilidades puedo ejecutar un concurrent program? ===
   Opcional: filtrar por usuario para ver SOLO sus responsabilidades.
   Si tu esquema no tiene sinónimos APPS, prefijá tablas (APPS.FND_...).
*/

WITH prog AS (
  SELECT fcp.concurrent_program_id,
         fcp.application_id                 AS cp_app_id,
         fcp.concurrent_program_name        AS cp_short_name,
         fcpt.user_concurrent_program_name  AS cp_user_name
  FROM   fnd_concurrent_programs fcp
  JOIN   fnd_concurrent_programs_tl fcpt
         ON fcpt.concurrent_program_id = fcp.concurrent_program_id
        AND fcpt.language = USERENV('LANG')
  WHERE  ( :p_prog_name  IS NULL
           OR UPPER(fcpt.user_concurrent_program_name) LIKE UPPER(:p_prog_name) )
     OR  ( :p_prog_short IS NOT NULL
           AND UPPER(fcp.concurrent_program_name) = UPPER(:p_prog_short) )
),
-- Responsabilidades (todas o solo las del usuario)
resp_base AS (
  SELECT fr.responsibility_id,
         fr.application_id                AS resp_app_id
  FROM   fnd_responsibility fr
  WHERE  SYSDATE BETWEEN NVL(fr.start_date, SYSDATE-1)
                     AND NVL(fr.end_date,  SYSDATE+1)
),
resp_user AS (
  SELECT DISTINCT r.responsibility_id, r.resp_app_id
  FROM (
      SELECT responsibility_id,
             responsibility_application_id AS resp_app_id
      FROM   fnd_user_resp_groups_direct durg
      JOIN   fnd_user fu ON fu.user_id = durg.user_id
      WHERE  :p_username IS NOT NULL
        AND  fu.user_name = :p_username
        AND  SYSDATE BETWEEN NVL(durg.start_date, SYSDATE-1)
                          AND NVL(durg.end_date,  SYSDATE+1)
      UNION
      SELECT responsibility_id,
             responsibility_application_id
      FROM   fnd_user_resp_groups urg
      JOIN   fnd_user fu ON fu.user_id = urg.user_id
      WHERE  :p_username IS NOT NULL
        AND  fu.user_name = :p_username
        AND  SYSDATE BETWEEN NVL(urg.start_date, SYSDATE-1)
                          AND NVL(urg.end_date,  SYSDATE+1)
  ) r
),
resps AS (
  SELECT /* si :p_username viene NULL => uso todas; si no, solo las del user */
         CASE WHEN :p_username IS NULL THEN rb.responsibility_id ELSE ru.responsibility_id END AS responsibility_id,
         CASE WHEN :p_username IS NULL THEN rb.resp_app_id       ELSE ru.resp_app_id       END AS resp_app_id
  FROM   resp_base rb
  LEFT   JOIN resp_user ru ON 1=1
  WHERE  :p_username IS NULL
  UNION
  SELECT ru.responsibility_id, ru.resp_app_id
  FROM   resp_user ru
  WHERE  :p_username IS NOT NULL
)
-- Directo por PROGRAM en el Request Group
, direct_prog AS (
  SELECT fr.responsibility_id,
         fr.application_id               AS resp_app_id,
         frt.responsibility_name,
         fr.request_group_id,
         fr.request_group_application_id AS rg_app_id,
         frgt.request_group_name,
         p.concurrent_program_id,
         p.cp_app_id,
         p.cp_user_name,
         p.cp_short_name,
         'PROGRAM' AS available_via,
         NULL      AS request_set_name
  FROM   fnd_responsibility fr
  JOIN   resps rr
         ON rr.responsibility_id = fr.responsibility_id
        AND rr.resp_app_id       = fr.application_id
  JOIN   fnd_responsibility_tl frt
         ON frt.responsibility_id = fr.responsibility_id
        AND frt.language = USERENV('LANG')
  JOIN   fnd_request_groups frg
         ON frg.request_group_id = fr.request_group_id
        AND frg.application_id   = fr.request_group_application_id
  JOIN   fnd_request_groups_tl frgt
         ON frgt.request_group_id = frg.request_group_id
        AND frgt.language = USERENV('LANG')
  JOIN   prog p ON 1=1
  JOIN   fnd_request_group_units frgu
         ON frgu.request_group_id    = frg.request_group_id
        AND frgu.application_id      = frg.application_id
        AND frgu.request_unit_type   = 'P'                  -- Programa
        AND frgu.request_unit_id     = p.concurrent_program_id
        AND frgu.unit_application_id = p.cp_app_id
),
-- Indirecto por REQUEST SET que contiene al programa
via_set AS (
  SELECT fr.responsibility_id,
         fr.application_id               AS resp_app_id,
         frt.responsibility_name,
         fr.request_group_id,
         fr.request_group_application_id AS rg_app_id,
         frgt.request_group_name,
         p.concurrent_program_id,
         p.cp_app_id,
         p.cp_user_name,
         p.cp_short_name,
         'REQUEST_SET' AS available_via,
         rset_tl.user_request_set_name   AS request_set_name
  FROM   fnd_responsibility fr
  JOIN   resps rr
         ON rr.responsibility_id = fr.responsibility_id
        AND rr.resp_app_id       = fr.application_id
  JOIN   fnd_responsibility_tl frt
         ON frt.responsibility_id = fr.responsibility_id
        AND frt.language = USERENV('LANG')
  JOIN   fnd_request_groups frg
         ON frg.request_group_id = fr.request_group_id
        AND frg.application_id   = fr.request_group_application_id
  JOIN   fnd_request_groups_tl frgt
         ON frgt.request_group_id = frg.request_group_id
        AND frgt.language = USERENV('LANG')
  JOIN   prog p ON 1=1
  JOIN   fnd_request_group_units frgu
         ON frgu.request_group_id  = frg.request_group_id
        AND frgu.application_id    = frg.application_id
        AND frgu.request_unit_type = 'S'            -- Set
  JOIN   fnd_request_sets rset
         ON rset.request_set_id    = frgu.request_unit_id
        AND rset.application_id    = frgu.unit_application_id
  JOIN   fnd_request_sets_tl rset_tl
         ON rset_tl.request_set_id = rset.request_set_id
        AND rset_tl.language       = USERENV('LANG')
  JOIN   fnd_request_set_programs frsp
         ON frsp.request_set_id        = rset.request_set_id
        AND frsp.program_application_id= p.cp_app_id
        AND frsp.concurrent_program_id = p.concurrent_program_id
)
SELECT DISTINCT
       responsibility_name,
       request_group_name,
       available_via,
       NVL(request_set_name, '(Directo)') AS request_set_name,
       cp_user_name                        AS program_name,
       cp_short_name                       AS program_short_name
FROM (
  SELECT * FROM direct_prog
  UNION ALL
  SELECT * FROM via_set
)
ORDER BY responsibility_name, available_via, request_set_name;



XLA_00555_AAD_C_011113_PKG