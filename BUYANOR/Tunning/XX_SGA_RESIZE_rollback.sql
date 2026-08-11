-- =============================================================================
-- SCRIPT: XX_SGA_RESIZE_rollback.sql
-- OBJETIVO: Volver la SGA a los valores originales (64 GB)
-- USO: Solo si hay problemas post-bounce (swap excesivo, ORA-04031, etc.)
-- REQUIERE: Bounce de instancia para que tome efecto
-- =============================================================================

SET SERVEROUTPUT ON SIZE UNLIMITED;
SET ECHO ON;

PROMPT >> Revirtiendo parametros al valor original en SPFILE...

ALTER SYSTEM SET sga_max_size         = 64G SCOPE=SPFILE;
ALTER SYSTEM SET sga_target           = 64G SCOPE=SPFILE;
ALTER SYSTEM SET pga_aggregate_target = 10G SCOPE=SPFILE;

PROMPT >> Verificando SPFILE...
SELECT name, ROUND(value/1024/1024/1024,2) AS valor_gb
FROM   v$spparameter
WHERE  name IN ('sga_max_size','sga_target','pga_aggregate_target')
ORDER BY name;

PROMPT >> Valores grabados. Realizar BOUNCE para que tomen efecto:
PROMPT    SHUTDOWN IMMEDIATE;
PROMPT    STARTUP;
