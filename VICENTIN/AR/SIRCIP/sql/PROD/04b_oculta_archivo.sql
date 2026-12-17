/* =====================================================================
   *** VERSION PROD (carpeta sql\PROD) - salida en salidas\PROD - archivo: 04b_oculta_archivo.sql ***
   SIRCIP - Vicentin - PASO 4b: Ocultar parametro "Archivo padron" del concurrente
   XXARSIRCIPPAD (la carga se hace con el loader XXARSIRCIPLDR).
   El parametro sigue existiendo (vacio) para no cambiar la firma del procedimiento.
   Salida: D:\soporte_ebs\VICENTIN\AR\SIRCIP\salidas\PROD\sircip_paso4b_oculta_archivo.txt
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
SPOOL D:\soporte_ebs\VICENTIN\AR\SIRCIP\salidas\PROD\sircip_paso4b_oculta_archivo.txt

PROMPT >>> 1. Ocultar P_ARCHIVO y hacer obligatorio P_PERIODO
UPDATE fnd_descr_flex_column_usages u
   SET u.display_flag = 'N', u.default_value = NULL, u.default_type = NULL,
       u.last_update_date = SYSDATE, u.last_updated_by = 6545
 WHERE u.descriptive_flexfield_name = '$SRS$.XXARSIRCIPPAD'
   AND u.end_user_column_name = 'P_ARCHIVO';
UPDATE fnd_descr_flex_column_usages u
   SET u.required_flag = 'Y',
       u.last_update_date = SYSDATE, u.last_updated_by = 6545
 WHERE u.descriptive_flexfield_name = '$SRS$.XXARSIRCIPPAD'
   AND u.end_user_column_name = 'P_PERIODO';
COMMIT;

PROMPT >>> 2. POST
SELECT u.column_seq_num, u.end_user_column_name, u.display_flag, u.required_flag, u.default_type, u.default_value
  FROM fnd_descr_flex_column_usages u
 WHERE u.descriptive_flexfield_name = '$SRS$.XXARSIRCIPPAD'
 ORDER BY 1;

PROMPT ===== FIN =====
SPOOL OFF
