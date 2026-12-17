-- =====================================================================
-- Diagnostico: filas visibles en paginas EAM (OAF) - Vicentin
-- Solo lectura. Ejecutar con F5 en TOAD.
-- Salida: ..\salidas\diag_eam_personalizaciones.txt
-- =====================================================================
SET ECHO OFF
SET FEEDBACK OFF
SET VERIFY OFF
SET DEFINE OFF
SET TIMING OFF
SET SQLBLANKLINES ON
SET TRIMSPOOL ON
SET LINESIZE 400
SET PAGESIZE 5000
WHENEVER SQLERROR CONTINUE
COLUMN documento FORMAT A150
COLUMN perfil FORMAT A45
COLUMN nombre FORMAT A50
COLUMN valor FORMAT A20
COLUMN nivel FORMAT A12
COLUMN level_value FORMAT 9999999999

SPOOL "D:\soporte_ebs\VICENTIN\EAM\Aumentar lineas que se ven en Solicitudes y Pedidos de Trabajo\salidas\diag_eam_personalizaciones.txt"

PROMPT >>> 1. Perfiles de personalizacion OAF (todos los niveles)
SELECT o.profile_option_name perfil,
       t.user_profile_option_name nombre,
       DECODE(v.level_id,10001,'SITIO',10002,'APLICACION',10003,'RESP',10004,'USUARIO',v.level_id) nivel,
       v.level_value,
       v.profile_option_value valor,
       TO_CHAR(v.last_update_date,'DD/MM/YYYY HH24:MI') ult_modif
  FROM fnd_profile_options o
  JOIN fnd_profile_options_tl t
    ON t.profile_option_name = o.profile_option_name
   AND t.language = USERENV('LANG')
  LEFT JOIN fnd_profile_option_values v
    ON v.profile_option_id = o.profile_option_id
   AND v.application_id   = o.application_id
 WHERE o.profile_option_name IN ('FND_DISABLE_OA_CUSTOMIZATIONS',
                                 'FND_CUSTOM_OA_DEFINTION',
                                 'FND_PERSONALIZATION_REGION_LINK_ENABLED',
                                 'VO_MAX_FETCH_SIZE')
 ORDER BY o.profile_option_name, v.level_id, v.level_value;

PROMPT >>> 2. Personalizaciones existentes sobre paginas EAM
SELECT jdr_mds_internal.getdocumentname(p.path_docid) documento,
       TO_CHAR(p.last_update_date,'DD/MM/YYYY HH24:MI') ult_modif,
       p.last_updated_by
  FROM jdr_paths p
 WHERE p.path_type = 'DOCUMENT'
   AND jdr_mds_internal.getdocumentname(p.path_docid) LIKE '/oracle/apps/eam/%/customizations/%'
 ORDER BY p.last_update_date DESC;

PROMPT ===== FIN =====
SPOOL OFF
