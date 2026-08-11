BEGIN
    dbms_session.set_nls ('NLS_TERRITORY', '"ARGENTINA"');
    dbms_session.set_nls ('NLS_LANGUAGE', '"LATIN AMERICAN SPANISH"');
    mo_global.set_policy_context ('S', 83);
    fnd_global.apps_initialize(6545,56339,7004);  -- AR   
END;



SELECT 
    frt.user_request_set_name AS "Nombre del Juego (Request Set)",
    frs.request_set_name AS "Código del Juego",
    fat.application_name AS "Aplicación del Juego",
    fcpt.user_concurrent_program_name AS "Nombre del Programa",
    fcp.concurrent_program_name AS "Código del Programa",
--    frsp.stage_id AS "Etapa (Stage)",
    frsp.sequence AS "Secuencia"
FROM 
    fnd_request_sets frs
JOIN 
    fnd_request_sets_tl frt ON frs.request_set_id = frt.request_set_id 
                           AND frs.application_id = frt.application_id 
                           AND frt.language = userenv('LANG')
JOIN 
    fnd_request_set_programs frsp ON frs.request_set_id = frsp.request_set_id 
                                 AND frs.application_id = frsp.set_application_id
JOIN 
    fnd_concurrent_programs fcp ON frsp.concurrent_program_id = fcp.concurrent_program_id 
                               AND frsp.program_application_id = fcp.application_id
JOIN 
    fnd_concurrent_programs_tl fcpt ON fcp.concurrent_program_id = fcpt.concurrent_program_id 
                                   AND fcp.application_id = fcpt.application_id 
                                   AND fcpt.language = userenv('LANG')
JOIN 
    fnd_application_tl fat ON frs.application_id = fat.application_id 
                          AND fat.language = userenv('LANG')
WHERE 
    fcp.concurrent_program_name = 'XXOMBLNZ';

select *
from fnd_concurrent_programs
where concurrent_program_name = 'XXOMBLNZ'


SELECT 
    frt.user_request_set_name AS "Juego de Concurrentes",
    frs.request_set_name AS "Código del Juego",
    frsp.sequence AS "Secuencia Etapa",
    dfcu.column_seq_num AS "Nro Parámetro",
    dfcu.end_user_column_name AS "Nombre del Parámetro",
    frspa.default_value AS "Valor Configurado en el Juego",
    dfcu.default_value AS "Valor por Defecto General"
FROM 
    apps.fnd_request_sets frs
JOIN 
    apps.fnd_request_sets_tl frt ON frs.request_set_id = frt.request_set_id 
                                AND frs.application_id = frt.application_id 
                                AND frt.language = USERENV('LANG')
JOIN 
    apps.fnd_request_set_programs frsp ON frs.request_set_id = frsp.request_set_id 
                                      AND frs.application_id = frsp.set_application_id
JOIN 
    apps.fnd_concurrent_programs fcp ON frsp.concurrent_program_id = fcp.concurrent_program_id 
                                    AND frsp.program_application_id = fcp.application_id
JOIN 
    apps.fnd_descr_flex_column_usages dfcu ON dfcu.descriptive_flexfield_name = '$SRS$.' || fcp.concurrent_program_name
                                          AND dfcu.application_id = fcp.application_id
LEFT JOIN 
    apps.fnd_request_set_program_args frspa ON frsp.request_set_id = frspa.request_set_id 
                                           AND frsp.set_application_id = frspa.application_id 
                                           AND frsp.request_set_program_id = frspa.request_set_program_id
                                           AND dfcu.application_column_name = frspa.application_column_name
WHERE 
    fcp.concurrent_program_name = 'XXOMBLNZ'
ORDER BY 
    frt.user_request_set_name, frsp.sequence, dfcu.column_seq_num;



SELECT DISTINCT
    frt.user_request_set_name AS "Juego de Concurrentes",
    frs.request_set_name AS "Código del Juego",
    frsp.sequence AS "Secuencia Etapa",
    dfcu.end_user_column_name AS "Nombre del Parámetro",
--    frspa.default_value AS "Valor en el Juego (Busca OMREBA aquí)",
    dfcu.default_value AS "Valor por Defecto del Prog"
FROM 
    apps.fnd_request_set_programs frsp
JOIN 
    apps.fnd_request_sets frs ON frsp.request_set_id = frs.request_set_id 
                             AND frsp.set_application_id = frs.application_id
JOIN 
    apps.fnd_request_sets_tl frt ON frs.request_set_id = frt.request_set_id 
                                AND frs.application_id = frt.application_id 
                                AND frt.language = USERENV('LANG')
JOIN 
    apps.fnd_concurrent_programs fcp ON frsp.concurrent_program_id = fcp.concurrent_program_id
                                    AND frsp.program_application_id = fcp.application_id
LEFT JOIN 
    apps.fnd_descr_flex_column_usages dfcu ON dfcu.descriptive_flexfield_name = '$SRS$.' || fcp.concurrent_program_name
                                          AND dfcu.application_id = fcp.application_id
LEFT JOIN 
    apps.fnd_request_set_program_args frspa ON frsp.request_set_id = frspa.request_set_id 
                                           AND frsp.set_application_id = frspa.application_id 
                                           AND frsp.request_set_program_id = frspa.request_set_program_id
                                           AND dfcu.application_column_name = frspa.application_column_name
WHERE 
    frsp.concurrent_program_id = 278786
ORDER BY 
    frt.user_request_set_name, frsp.sequence;

select *
from FND_DESCR_FLEX_COL_USAGE_VL
where default_value like 'OM%RE%BA%'


select *
from fnd_request_set_program_args
where 


SELECT DISTINCT
    frt.responsibility_name AS "Nombre de la Responsabilidad",
    fr.responsibility_key AS "Código de la Responsabilidad",
    frg.request_group_name AS "Grupo de Solicitudes",
    frst.user_request_set_name AS "Nombre del Juego"
FROM 
    apps.fnd_request_sets frs
JOIN 
    apps.fnd_request_sets_tl frst ON frs.request_set_id = frst.request_set_id 
                                 AND frs.application_id = frst.application_id 
                                 AND frst.language = USERENV('LANG')
-- Cruzamos con los elementos que están dentro de un Request Group (el tipo 'S' significa 'Set')
JOIN 
    apps.fnd_request_group_units frgu ON frs.request_set_id = frgu.request_unit_id 
                                     AND frgu.request_unit_type = 'S' 
-- Cruzamos con la cabecera del Request Group
JOIN 
    apps.fnd_request_groups frg ON frgu.request_group_id = frg.request_group_id 
                               AND frgu.application_id = frg.application_id
-- Cruzamos con las Responsabilidades que tienen asignado ese Request Group
JOIN 
    apps.fnd_responsibility fr ON frg.request_group_id = fr.request_group_id 
                              AND frg.application_id = fr.group_application_id
JOIN 
    apps.fnd_responsibility_tl frt ON fr.responsibility_id = frt.responsibility_id 
                                  AND fr.application_id = frt.application_id 
                                  AND frt.language = USERENV('LANG')
WHERE 
    frs.request_set_name = 'XXOMJPIB'
    AND fr.end_date IS NULL OR fr.end_date > SYSDATE; -- Solo responsabilidades activas