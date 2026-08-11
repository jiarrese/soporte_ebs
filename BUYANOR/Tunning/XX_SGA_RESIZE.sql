-- =============================================================================
-- SCRIPT: XX_SGA_RESIZE.sql
-- OBJETIVO: Ampliar SGA de 64 GB a 80 GB (Buffer Cache via ASMM)
-- AMBIENTE: Oracle EBS R12.1.3 / PAAA1I
-- MODO: ASMM activo (sga_target>0, memory_target=0)
-- EJECUTAR: Fuera de horario productivo - requiere bounce de instancia
-- =============================================================================

SET SERVEROUTPUT ON SIZE UNLIMITED;
SET TIMING ON;
SET ECHO ON;

PROMPT
PROMPT =============================================================================
PROMPT PASO 0 - VERIFICACION PREVIA (no modifica nada)
PROMPT =============================================================================
PROMPT

-- 0.1 Estado actual de parametros clave
PROMPT >> Parametros de memoria actuales...
SELECT name,
       ROUND(value/1024/1024/1024, 2) AS valor_gb
FROM   v$parameter
WHERE  name IN ('sga_max_size','sga_target','pga_aggregate_target','memory_target')
ORDER BY name;

-- 0.2 Componentes actuales de la SGA
PROMPT >> Componentes actuales de la SGA...
SELECT component,
       ROUND(current_size/1024/1024, 0) AS current_mb
FROM   v$sga_dynamic_components
WHERE  current_size > 0
ORDER BY current_size DESC;

-- 0.3 Confirmar que sga_max_size es 64 GB (si es menor, el paso 1 es mandatorio)
PROMPT >> Verificando sga_max_size actual...
SELECT ROUND(value/1024/1024/1024,2) AS sga_max_size_gb,
       CASE WHEN value < 85899345920  -- 80 GB en bytes
            THEN '*** REQUIERE BOUNCE PARA CAMBIAR sga_max_size ***'
            ELSE 'sga_max_size ya es suficiente'
       END AS status
FROM   v$parameter
WHERE  name = 'sga_max_size';

PROMPT
PROMPT =============================================================================
PROMPT PASO 1 - MODIFICAR PARAMETROS EN SPFILE (solo SPFILE, sin efecto inmediato)
PROMPT          Estos cambios se activan recien al siguiente STARTUP
PROMPT =============================================================================
PROMPT

-- Subir sga_max_size al nuevo techo (solo SPFILE - no se puede cambiar en memoria)
ALTER SYSTEM SET sga_max_size = 80G SCOPE=SPFILE;

-- Subir sga_target al nuevo valor (ASMM redistribuira internamente, priorizando Buffer Cache)
ALTER SYSTEM SET sga_target   = 78G SCOPE=SPFILE;

-- PGA: dejar en 12 GB (sube levemente para aprovechar el margen de RAM)
ALTER SYSTEM SET pga_aggregate_target = 12G SCOPE=SPFILE;

PROMPT >> Parametros grabados en SPFILE. Verificando...
SELECT name,
       ROUND(value/1024/1024/1024, 2)          AS valor_actual_gb,
       ROUND(display_value::number * CASE WHEN display_value LIKE '%G' THEN 1
             ELSE 0 END, 2)                    AS dummy
FROM   v$parameter
WHERE  name IN ('sga_max_size','sga_target','pga_aggregate_target');

-- Forma mas directa: ver el SPFILE directamente
SELECT name,
       ROUND(value/1024/1024/1024, 2) AS valor_gb,
       description
FROM   v$spparameter
WHERE  name IN ('sga_max_size','sga_target','pga_aggregate_target')
ORDER BY name;

PROMPT
PROMPT =============================================================================
PROMPT PASO 2 - BOUNCE DE LA INSTANCIA
PROMPT          Ejecutar en sqlplus como SYSDBA. Dura aprox 5-15 minutos.
PROMPT          AVISAR A USUARIOS ANTES DE EJECUTAR.
PROMPT =============================================================================
PROMPT

-- SHUTDOWN: usar IMMEDIATE (espera que terminen transacciones activas)
-- Si demora mas de 10 minutos, usar SHUTDOWN ABORT (forzado, igualmente seguro)
SHUTDOWN IMMEDIATE;

-- Una vez que el prompt regresa, iniciar la instancia
STARTUP;

PROMPT
PROMPT =============================================================================
PROMPT PASO 3 - VERIFICACION POST-BOUNCE
PROMPT          Ejecutar luego del STARTUP, antes de habilitar usuarios
PROMPT =============================================================================
PROMPT

-- 3.1 Confirmar que los nuevos parametros quedaron activos
PROMPT >> Parametros de memoria post-bounce...
SELECT name,
       ROUND(value/1024/1024/1024, 2) AS valor_gb
FROM   v$parameter
WHERE  name IN ('sga_max_size','sga_target','pga_aggregate_target','memory_target')
ORDER BY name;

-- Valores esperados:
--   sga_max_size          = 80 GB
--   sga_target            = 78 GB
--   pga_aggregate_target  = 12 GB
--   memory_target         =  0 GB (no debe cambiar)

-- 3.2 Ver como ASMM redistribuyo los componentes
PROMPT >> Componentes de SGA post-bounce...
SELECT component,
       ROUND(current_size/1024/1024, 0) AS current_mb,
       ROUND(max_size/1024/1024, 0)     AS max_mb
FROM   v$sga_dynamic_components
WHERE  current_size > 0
ORDER BY current_size DESC;

-- Buffer Cache deberia haberse expandido de ~57 GB a ~70+ GB

-- 3.3 Verificar que la instancia esta abierta y sin errores
PROMPT >> Estado de la instancia...
SELECT instance_name, status, database_status, logins
FROM   v$instance;

-- 3.4 Verificar que no hay alertas criticas en el alert log reciente
PROMPT >> Ultimos errores ORA en alert log (si existe acceso a v$diag_alert_ext)...
SELECT originating_timestamp, message_text
FROM   v$diag_alert_ext
WHERE  originating_timestamp >= SYSDATE - 1/24   -- ultima hora
  AND  message_text LIKE '%ORA-%'
ORDER BY originating_timestamp DESC
FETCH FIRST 10 ROWS ONLY;

PROMPT
PROMPT =============================================================================
PROMPT PASO 4 - MONITOREO POST-BOUNCE (ejecutar 1-2 horas despues)
PROMPT          El Buffer Cache arranca vacio; la mejora se aprecia gradualmente
PROMPT =============================================================================
PROMPT

-- Hit Ratio del Buffer Cache (meta: > 95%)
SELECT ROUND(
           (1 - (phys.value / NULLIF(cons.value + gets.value, 0))) * 100, 2
       ) AS buffer_cache_hit_pct
FROM   v$sysstat phys, v$sysstat cons, v$sysstat gets
WHERE  phys.name = 'physical reads'
  AND  cons.name = 'db block gets'
  AND  gets.name = 'consistent gets';

-- Componentes de SGA: ver como crece el Buffer Cache con el uso
SELECT component,
       ROUND(current_size/1024/1024, 0) AS current_mb
FROM   v$sga_dynamic_components
WHERE  current_size > 0
ORDER BY current_size DESC;

-- Advisory actualizado (si el hit ratio bajo por cache fria, es normal)
SELECT size_for_estimate        AS cache_mb,
       estd_physical_read_factor,
       ROUND((1-estd_physical_read_factor)*100,1) AS mejora_pct
FROM   v$db_cache_advice
ORDER BY size_for_estimate;

PROMPT
PROMPT =============================================================================
PROMPT FIN DEL SCRIPT
PROMPT =============================================================================
