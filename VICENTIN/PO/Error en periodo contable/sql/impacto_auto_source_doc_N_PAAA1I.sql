-- =====================================================================
-- impacto_auto_source_doc_N_PAAA1I.sql
-- Vicentin PAAA1I - org 83
-- Que se veria afectado si PO: Automatic Document Sourcing pasa a N:
-- liberaciones de acuerdos, SC con documento origen sugerido, y que
-- compradores hacen liberaciones y OC desde SC (para decidir el nivel).
-- Solo SELECTs. Ejecutar con F5 en TOAD conectado a PAAA1I.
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

SPOOL "D:\soporte_ebs\VICENTIN\PO\Error en periodo contable\salidas\impacto_auto_source_doc_N_PAAA1I.txt"

PROMPT >>> 1. Liberaciones de acuerdos org 83 por mes (ultimos 12 meses)
SELECT TO_CHAR(TRUNC(pr.creation_date,'MM'),'MM/YYYY') mes, COUNT(*) liberaciones,
       COUNT(DISTINCT pr.po_header_id) acuerdos_distintos
  FROM po_releases_all pr
 WHERE pr.org_id = 83
   AND pr.creation_date >= ADD_MONTHS(TRUNC(SYSDATE,'MM'), -12)
 GROUP BY TRUNC(pr.creation_date,'MM')
 ORDER BY TRUNC(pr.creation_date,'MM');

PROMPT >>> 2. Liberaciones por usuario creador y como se crearon (ultimos 6 meses)
SELECT u.user_name, NVL(pr.document_creation_method,'(sin dato)') metodo, COUNT(*) liberaciones,
       TO_CHAR(MAX(pr.creation_date),'DD/MM/YYYY') ultima
  FROM po_releases_all pr, fnd_user u
 WHERE pr.org_id = 83
   AND pr.creation_date >= ADD_MONTHS(SYSDATE, -6)
   AND u.user_id = pr.created_by
 GROUP BY u.user_name, pr.document_creation_method
 ORDER BY 3 DESC;

PROMPT >>> 3. Lineas de SC org 83 con documento origen sugerido (acuerdo/cotizacion) por mes - ultimos 12 meses
SELECT TO_CHAR(TRUNC(prl.creation_date,'MM'),'MM/YYYY') mes,
       COUNT(*) lineas_sc,
       SUM(CASE WHEN prl.blanket_po_header_id IS NOT NULL AND prl.document_type_code = 'BLANKET' THEN 1 ELSE 0 END) con_acuerdo,
       SUM(CASE WHEN prl.blanket_po_header_id IS NOT NULL AND prl.document_type_code = 'QUOTATION' THEN 1 ELSE 0 END) con_cotizacion,
       SUM(CASE WHEN prl.blanket_po_header_id IS NOT NULL AND NVL(prl.document_type_code,'X') NOT IN ('BLANKET','QUOTATION') THEN 1 ELSE 0 END) con_otro
  FROM po_requisition_lines_all prl
 WHERE prl.org_id = 83
   AND prl.creation_date >= ADD_MONTHS(TRUNC(SYSDATE,'MM'), -12)
 GROUP BY TRUNC(prl.creation_date,'MM')
 ORDER BY TRUNC(prl.creation_date,'MM');

PROMPT >>> 4. Compradores (ultimos 6 meses): OC estandar por AutoCreate vs liberaciones
SELECT u.user_name,
       SUM(CASE WHEN x.tipo = 'OC_AUTOCREATE' THEN x.cant ELSE 0 END) oc_desde_sc,
       SUM(CASE WHEN x.tipo = 'OC_MANUAL' THEN x.cant ELSE 0 END) oc_manual,
       SUM(CASE WHEN x.tipo = 'LIBERACION' THEN x.cant ELSE 0 END) liberaciones
  FROM (SELECT ph.created_by uid_, CASE WHEN ph.document_creation_method = 'AUTOCREATE' THEN 'OC_AUTOCREATE' ELSE 'OC_MANUAL' END tipo, COUNT(*) cant
          FROM po_headers_all ph
         WHERE ph.org_id = 83 AND ph.type_lookup_code = 'STANDARD'
           AND ph.creation_date >= ADD_MONTHS(SYSDATE, -6)
         GROUP BY ph.created_by, CASE WHEN ph.document_creation_method = 'AUTOCREATE' THEN 'OC_AUTOCREATE' ELSE 'OC_MANUAL' END
        UNION ALL
        SELECT pr.created_by, 'LIBERACION', COUNT(*)
          FROM po_releases_all pr
         WHERE pr.org_id = 83 AND pr.creation_date >= ADD_MONTHS(SYSDATE, -6)
         GROUP BY pr.created_by) x,
       fnd_user u
 WHERE u.user_id = x.uid_
 GROUP BY u.user_name
 ORDER BY 4 DESC, 2 DESC;

PROMPT >>> 5. Responsabilidades de Compras activas de esos usuarios (para setear el profile por responsabilidad)
SELECT r.responsibility_name, COUNT(DISTINCT u.user_id) usuarios
  FROM fnd_user u, fnd_user_resp_groups_direct g, fnd_responsibility_vl r
 WHERE g.user_id = u.user_id
   AND r.responsibility_id = g.responsibility_id
   AND r.application_id = g.responsibility_application_id
   AND r.application_id = 201
   AND TRUNC(SYSDATE) BETWEEN NVL(g.start_date, TRUNC(SYSDATE)) AND NVL(g.end_date, TRUNC(SYSDATE))
   AND u.user_id IN (SELECT ph.created_by FROM po_headers_all ph
                      WHERE ph.org_id = 83 AND ph.creation_date >= ADD_MONTHS(SYSDATE, -6)
                     UNION
                     SELECT pr.created_by FROM po_releases_all pr
                      WHERE pr.org_id = 83 AND pr.creation_date >= ADD_MONTHS(SYSDATE, -6))
 GROUP BY r.responsibility_name
 ORDER BY 2 DESC;

PROMPT ===== FIN =====
SPOOL OFF
