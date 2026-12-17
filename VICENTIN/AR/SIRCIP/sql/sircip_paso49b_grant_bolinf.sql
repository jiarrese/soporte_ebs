/* =====================================================================
   SIRCIP - Vicentin - PASO 49b (TEST): grant de XX_SIRCIP_DDJJ_DET a APPS
   *** Correr CONECTADO COMO BOLINF *** (el 49a dio ORA-01031 en el GRANT).
   Despues volver a correr el paso49 como APPS.
   Salida: D:\soporte_ebs\VICENTIN\AR\SIRCIP\salidas\sircip_paso49b_grant_bolinf.txt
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
SPOOL D:\soporte_ebs\VICENTIN\AR\SIRCIP\salidas\sircip_paso49b_grant_bolinf.txt

PROMPT >>> 1. Usuario conectado (debe ser BOLINF)
SELECT USER usuario FROM dual;

PROMPT >>> 2. Grant a APPS
GRANT ALL ON bolinf.xx_sircip_ddjj_det TO apps;

PROMPT >>> 3. Sinonimo en APPS
CREATE OR REPLACE SYNONYM apps.xx_sircip_ddjj_det FOR bolinf.xx_sircip_ddjj_det;

PROMPT >>> 4. Validacion: grant y sinonimo
SELECT grantee, owner, table_name, privilege
  FROM all_tab_privs
 WHERE table_name = 'XX_SIRCIP_DDJJ_DET'
 ORDER BY 1, 4;
SELECT owner, synonym_name, table_owner, table_name
  FROM all_synonyms
 WHERE synonym_name = 'XX_SIRCIP_DDJJ_DET';

PROMPT ===== FIN =====
SPOOL OFF
