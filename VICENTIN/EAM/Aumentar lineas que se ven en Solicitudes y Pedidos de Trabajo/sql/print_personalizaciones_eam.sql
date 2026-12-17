-- =====================================================================
-- Contenido de las personalizaciones EAM tocadas hoy + vista de Gaston (TEST)
-- Solo lectura. Correr en TEST (TAAA1I) con F5 en TOAD.
-- Salida: ..\salidas\print_personalizaciones_eam.txt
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
SET SERVEROUTPUT ON SIZE UNLIMITED
WHENEVER SQLERROR CONTINUE
COLUMN user_name FORMAT A20
COLUMN description FORMAT A40
COLUMN responsabilidad FORMAT A50

SPOOL "D:\soporte_ebs\VICENTIN\EAM\Aumentar lineas que se ven en Solicitudes y Pedidos de Trabajo\salidas\print_personalizaciones_eam.txt"

PROMPT >>> 1. Site - Solicitudes (EAM_WR_VIEW_REQUEST)
EXEC jdr_utils.printdocument('/oracle/apps/eam/workrequest/webui/customizations/site/0/EAM_WR_VIEW_REQUEST', 400);

PROMPT >>> 2. Org 83 - Solicitudes (EAM_WR_VIEW_REQUEST)
EXEC jdr_utils.printdocument('/oracle/apps/eam/workrequest/webui/customizations/org/83/EAM_WR_VIEW_REQUEST', 400);

PROMPT >>> 3. Resp 56659 - Solicitudes (EAM_WR_VIEW_REQUEST)
EXEC jdr_utils.printdocument('/oracle/apps/eam/workrequest/webui/customizations/responsibility/56659/EAM_WR_VIEW_REQUEST', 400);

PROMPT >>> 4. Org 83 - Pedidos de Trabajo (EAM_EW_START_PAGE)
EXEC jdr_utils.printdocument('/oracle/apps/eam/workorder/webui/customizations/org/83/EAM_EW_START_PAGE', 400);

PROMPT >>> 5. Org 83 - Materiales OT (WorkOrderDetailsPG)
EXEC jdr_utils.printdocument('/oracle/apps/eam/toolbelt/webui/customizations/org/83/WorkOrderDetailsPG', 400);

PROMPT >>> 6. Vista propia del usuario 2360 - Solicitudes
EXEC jdr_utils.printdocument('/oracle/apps/eam/workrequest/webui/customizations/user/2360/EAM_WR_VIEW_REQUEST', 400);

PROMPT >>> 7. Usuario 2360 y responsabilidad 56659
SELECT u.user_id, u.user_name, u.description FROM fnd_user u WHERE u.user_id = 2360;
SELECT DISTINCT rt.responsibility_id, rt.language, rt.responsibility_name responsabilidad
  FROM fnd_responsibility_tl rt
 WHERE rt.responsibility_id = 56659;

PROMPT >>> 8. Responsabilidades EAM activas del usuario 2360
SELECT DISTINCT g.responsibility_id, rt.responsibility_name responsabilidad
  FROM fnd_user_resp_groups_direct g
  JOIN fnd_responsibility_tl rt
    ON rt.responsibility_id = g.responsibility_id
   AND rt.application_id    = g.responsibility_application_id
 WHERE g.user_id = 2360
   AND SYSDATE BETWEEN g.start_date AND NVL(g.end_date, SYSDATE + 1)
   AND UPPER(rt.responsibility_name) LIKE '%EAM%';

PROMPT ===== FIN =====
SPOOL OFF
