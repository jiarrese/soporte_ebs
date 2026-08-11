

select x.*, x.rowid
from fnd_concurrent_requests x
where request_id = 132490745


SELECT    'alter system kill session '''
       || SUBSTR (l.session_id, 1, 5)
       || ','
       || s.serial#
       || ''' immediate;'
           killer_command,
       DECODE (l.locked_mode,
               0, 'NONE',
               1, 'NULL',
               2, 'ROW SHARE',
               3, 'ROW EXCLUSIVE',
               4, 'SHARE',
               5, 'SHARE ROW EXCLUSIVE',
               6, 'EXCLUSIVE',
               NULL)
           lock_mode,
       s.*,
       o.object_name
  FROM sys.gv_$locked_object  l,
       all_objects            o,
       sys.gv_$session        s
 WHERE     l.object_id = o.object_id
       AND l.inst_id = s.inst_id
       AND l.session_id = s.sid
--       AND o.object_name = 'XX_OM_ARSA_REM_FORM_TEMP'
       and SQL_ID = 'fnpyvpk41nd5s'
      ORDER BY S.SQL_EXEC_START DESC;
       
       AND s.status = 'INACTIVE';


alter system kill session '7908,12131' immediate;
