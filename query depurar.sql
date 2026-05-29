BEGIN
    dbms_session.set_nls ('NLS_TERRITORY', '"ARGENTINA"');
    dbms_session.set_nls ('NLS_LANGUAGE', '"LATIN AMERICAN SPANISH"');
    mo_global.set_policy_context ('S', 824);
    fnd_global.apps_initialize(6545,56339,7004);  -- AR   
END;


WITH xds_counts AS (
   SELECT source_application_id,
          COUNT(*) AS row_count
   FROM   xla_diag_sources
   GROUP BY source_application_id
)
SELECT xds_counts.source_application_id,
      fa.application_name AS application,
      xds_counts.row_count
FROM   xds_counts
      LEFT JOIN fnd_application_tl fa
        ON fa.application_id = xds_counts.source_application_id
       AND fa.language = USERENV('LANG')
ORDER BY xds_counts.row_count DESC;


