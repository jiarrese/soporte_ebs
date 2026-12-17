-- =====================================================================
-- 21_param_aprobar.sql   (APPS, TAAA1I / PAAA1I)  -- F5 en Toad
-- Integración Sourced: las OC nacen con la cadena de aprobación (APROBAR = Y).
-- Actualiza el Tag del valor APROBAR de la lookup XX_SRC_PARAMETROS en todos los
-- idiomas (equivale a cambiarlo en Desarrollador de Aplicaciones > Lookups).
-- Para volver atrás: cambiar 'Y' por 'N' y volver a correr.
-- Salida: D:\soporte_ebs\VICENTIN\PO\Interface Sourcing\salidas\21_param_aprobar.txt
-- =====================================================================
SET ECHO OFF
SET FEEDBACK OFF
SET VERIFY OFF
SET DEFINE OFF
SET TIMING OFF
SET SQLBLANKLINES ON
SET TRIMSPOOL ON
SET LINESIZE 300
SET PAGESIZE 50000
COLUMN lookup_code FORMAT A20
COLUMN tag         FORMAT A10
COLUMN language    FORMAT A8
COLUMN instancia   FORMAT A15
WHENEVER SQLERROR CONTINUE
SPOOL "D:\soporte_ebs\VICENTIN\PO\Interface Sourcing\salidas\21_param_aprobar.txt"

PROMPT >>> 1. Instancia
SELECT SYS_CONTEXT('USERENV', 'DB_NAME') instancia, USER usuario, SYSDATE fecha FROM dual;

PROMPT >>> 2. Valor antes del cambio
SELECT lookup_code, language, tag, last_update_date
  FROM fnd_lookup_values
 WHERE lookup_type = 'XX_SRC_PARAMETROS' AND lookup_code = 'APROBAR'
   AND security_group_id = 0 AND view_application_id = 3
 ORDER BY language;

PROMPT >>> 3. Cambio APROBAR = Y
UPDATE fnd_lookup_values
   SET tag = 'Y',
       last_update_date = SYSDATE,
       last_updated_by  = (SELECT NVL(MAX(user_id), 0) FROM fnd_user WHERE user_name = 'JARRESE')
 WHERE lookup_type = 'XX_SRC_PARAMETROS' AND lookup_code = 'APROBAR'
   AND security_group_id = 0 AND view_application_id = 3;
COMMIT;

PROMPT >>> 4. Valor después del cambio (debe ser Y en todos los idiomas)
SELECT lookup_code, language, tag, last_update_date
  FROM fnd_lookup_values
 WHERE lookup_type = 'XX_SRC_PARAMETROS' AND lookup_code = 'APROBAR'
   AND security_group_id = 0 AND view_application_id = 3
 ORDER BY language;

PROMPT ===== FIN =====
SPOOL OFF
