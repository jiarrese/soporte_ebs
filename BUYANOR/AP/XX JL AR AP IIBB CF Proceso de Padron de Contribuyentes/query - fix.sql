


SELECT s.sid, s.serial#, s.username, s.status, s.blocking_session,
       s.event, s.seconds_in_wait, s.wait_class,
       s.sql_id, s.sql_child_number, s.last_call_et,
       s.machine, s.module
FROM v$session s
WHERE s.sql_id = 'abdu57vnqn8r6'
ORDER BY s.last_call_et DESC;

SELECT sid, serial#, username, status, sql_id, event, machine, program
FROM v$session
WHERE sid = &blocking_session;


SELECT sid, event, state, seconds_in_wait, p1, p2, p3
FROM v$session
WHERE sql_id = 'abdu57vnqn8r6';


SELECT sid, opname, target, sofar, totalwork,
       ROUND(sofar/totalwork*100,2) pct_done,
       elapsed_seconds, time_remaining
FROM v$session_longops
WHERE sql_id = '&SQL_ID'
AND sofar != totalwork
ORDER BY start_time DESC;


SELECT sid, opname, target, sofar, totalwork,
       ROUND(sofar/totalwork*100,2) pct_done,
       elapsed_seconds, time_remaining
FROM v$session_longops
WHERE sid = 1369
AND sofar != totalwork
ORDER BY start_time DESC;


SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY_CURSOR('abdu57vnqn8r6', 0, 'ALLSTATS LAST'));

SELECT index_name, column_name, column_position
FROM all_ind_columns
WHERE index_name = 'IDX$$_1B13C0010'
ORDER BY column_position;

SELECT index_name, table_name, generated, index_type
FROM all_indexes
WHERE index_name = 'IDX$$_1B13C0010';

SELECT sid, opname, target, sofar, totalwork, elapsed_seconds
FROM v$session_longops WHERE sid = 1369;


SELECT sid, event, p1 file_id, p2 block_id, seconds_in_wait
FROM v$session
WHERE sid = 1369;


/* crear */


CREATE INDEX bolinf.xx_ap_invoices_org_vendor_n1
ON ap.ap_invoices_all(org_id, vendor_id)
TABLESPACE intfx
PARALLEL 4;

ALTER INDEX bolinf.xx_ap_invoices_org_vendor_n1 NOPARALLEL;

BEGIN
  DBMS_STATS.GATHER_INDEX_STATS(
    ownname => 'BOLINF',
    indname => 'XX_AP_INVOICES_ORG_VENDOR_N1'
  );
END;
/


SELECT event, total_waits, time_waited, average_wait
FROM v$system_event
WHERE event = 'db file sequential read';


SELECT sql_id, executions_delta, elapsed_time_delta/1000000 elapsed_sec,
       buffer_gets_delta, disk_reads_delta
FROM dba_hist_sqlstat
WHERE sql_id = 'abdu57vnqn8r6'
ORDER BY snap_id DESC;


SHOW PARAMETER sga_target;
SHOW PARAMETER db_cache_size;


SELECT sn.snap_id, sn.begin_interval_time,
       st.executions_delta, st.elapsed_time_delta/1000000 elapsed_sec,
       st.buffer_gets_delta, st.disk_reads_delta
FROM dba_hist_sqlstat st
JOIN dba_hist_snapshot sn ON sn.snap_id = st.snap_id
WHERE st.sql_id = 'abdu57vnqn8r6'
AND sn.begin_interval_time < TRUNC(SYSDATE) - 60  -- ajustar para caer en la corrida del mes pasado
ORDER BY sn.snap_id;


SELECT request_id, actual_start_date, actual_completion_date,
       (actual_completion_date - actual_start_date) * 24 * 60 duracion_minutos,
       status_code, phase_code
FROM fnd_concurrent_requests
WHERE concurrent_program_id = (
    SELECT concurrent_program_id FROM fnd_concurrent_programs_tl
    WHERE user_concurrent_program_name = 'XXJLARAPPIBCF'  -- o el nombre exacto del programa
    AND language = 'US'
)
ORDER BY actual_start_date DESC;

IDX$$_1B13C0010


SELECT sid, event, p1 file_id, p2 block_id, seconds_in_wait, sql_id, last_call_et
FROM v$session
WHERE sid = 1369;

SELECT sid, event, p1 file_id, p2 block_id, seconds_in_wait, sql_id, last_call_et
FROM v$session
WHERE sid = 7952;

SELECT column_name, column_position
FROM all_ind_columns
WHERE index_name = 'XX_JL_AR_IIBB_CF_CONT_TEMP_N1'
ORDER BY column_position;


SELECT sid, serial#, blocking_session, event, state, p1 file_id, p2 block_id, seconds_in_wait, sql_id, last_call_et
FROM v$session
WHERE sid = 7952;

SELECT * FROM TABLE(DBMS_XPLAN.DISPLAY_CURSOR('gf8b1sm77anfd', 0));


CREATE INDEX bolinf.xx_jl_ar_iibb_cf_cont_temp_n6
ON bolinf.xx_jl_ar_iibb_cf_cont_temp(status, request_id, supp_awt_type_id, org_id, rate_awt);

TABLESPACE intfx
PARALLEL 4;

ALTER INDEX bolinf.xx_jl_ar_iibb_cf_cont_temp_n6 NOPARALLEL;


SELECT sql_id, child_number, plan_hash_value, is_shareable, first_load_time
FROM v$sql
WHERE sql_id = 'gf8b1sm77anfd'
ORDER BY child_number;

SELECT sql_id, address, hash_value FROM v$sql WHERE sql_id = 'gf8b1sm77anfd';

SELECT index_name, num_rows, distinct_keys, last_analyzed
FROM all_indexes
WHERE index_name = 'XX_JL_AR_IIBB_CF_CONT_TEMP_N6';

SELECT index_name, column_name, column_position
FROM all_ind_columns
WHERE index_name = 'XX_JL_AR_IIBB_CF_CONT_TEMP_N6'
ORDER BY column_position;

BEGIN
  DBMS_SHARED_POOL.PURGE('00000013935F7330,3463795149', 'C');
END;
/


BEGIN
  DBMS_STATS.GATHER_INDEX_STATS(
    ownname => 'BOLINF',
    indname => 'XX_JL_AR_IIBB_CF_CONT_TEMP_N6'
  );
END;
/

SELECT sid, serial# FROM v$session WHERE sid = 7952;

ALTER SYSTEM KILL SESSION '7952,42053' IMMEDIATE;


SELECT sid, status FROM v$session WHERE sid = 7952;


SELECT sql_id, plan_hash_value FROM v$sql
WHERE sql_text LIKE 'UPDATE JL_ZZ_AP_SUP_AWT_CD_ALL%'
ORDER BY last_active_time DESC;

SELECT index_name, num_rows, distinct_keys, last_analyzed
FROM all_indexes
WHERE index_name = 'XX_JL_AR_IIBB_CF_CONT_TEMP_N6';

SELECT sql_id, child_number, plan_hash_value, first_load_time, last_load_time, executions
FROM v$sql
WHERE sql_id = 'gf8b1sm77anfd';


BEGIN
  DBMS_SHARED_POOL.PURGE('00000013935F7330,3463795149', 'C');
END;
/