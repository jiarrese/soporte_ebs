/* =====================================================================
   *** VERSION PROD (carpeta sql\PROD) - salida en salidas\PROD - archivo: 05b_grants_bolinf.sql ***
   SIRCIP - VICENTIN - 05b: GRANTs de los objetos BOLINF a APPS (en PROD APPS no puede otorgarlos: ORA-01031).
   *** CORRER CONECTADO COMO BOLINF *** despues del 05_loader (crea la tabla de staging).
   Despues: volver a correr 03_paquete.sql como APPS (queda VALID).
   Salida: D:\soporte_ebs\VICENTIN\AR\SIRCIP\salidas\PROD\05b_grants_bolinf.txt
   ===================================================================== */
SET ECHO OFF
SET FEEDBACK OFF
SET VERIFY OFF
SET DEFINE OFF
SET TIMING OFF
SET SQLBLANKLINES ON
SET TRIMSPOOL ON
SET LINESIZE 32767
SET PAGESIZE 50000
WHENEVER SQLERROR CONTINUE
SPOOL D:\soporte_ebs\VICENTIN\AR\SIRCIP\salidas\PROD\05b_grants_bolinf.txt

PROMPT >>> 1. Usuario conectado (debe ser BOLINF)
SELECT USER usuario FROM dual;

PROMPT >>> 2. GRANTs a APPS
GRANT ALL ON bolinf.xx_sircip_alicuotas TO apps;
GRANT ALL ON bolinf.xx_sircip_padron TO apps;
GRANT ALL ON bolinf.xx_sircip_log TO apps;
GRANT SELECT ON bolinf.xx_sircip_log_s TO apps;
GRANT SELECT ON bolinf.xx_sircip_padron_v TO apps;
GRANT ALL ON bolinf.xx_sircip_padron_stg TO apps;

PROMPT >>> 3. Validacion: privilegios otorgados a APPS (esperado 6 objetos)
SELECT table_name, LISTAGG(privilege, ', ') WITHIN GROUP (ORDER BY privilege) privilegios
  FROM user_tab_privs_made
 WHERE grantee = 'APPS' AND table_name LIKE 'XX_SIRCIP%'
 GROUP BY table_name ORDER BY 1;

PROMPT ===== FIN =====
SPOOL OFF
