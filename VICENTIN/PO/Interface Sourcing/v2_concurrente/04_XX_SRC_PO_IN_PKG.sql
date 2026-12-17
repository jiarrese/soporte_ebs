-- =====================================================================
-- 04_XX_SRC_PO_IN_PKG.sql   Ejecutar como BOLINF en TAAA1I / PAAA1I.
-- Interfaz de entrada para Cisb. No usa APIs de EBS.
-- Cisb se conecta como BOLINF y usa SOLO este paquete y la vista XX_SRC_PO_RESULT_V
-- (no inserta ni actualiza directamente las tablas XX_SRC_*).
--
--   recibir_oc        : recibe el JSON de UNA OC de Sourced y lo deja en XX_SRC_PO_IN.
--   marcar_notificado : Cisb confirma que informó el estado a Sourced.
--
-- Ambos procedimientos hacen COMMIT. x_status:
--   OK            recibido
--   DUPLICADO     misma OC y mismo updated_at ya recibidos (no se vuelve a cargar)
--   YA_PROCESADO  la OC ya fue creada en EBS; se registra pero no se reprocesa
--   ERROR         ver x_msg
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
COLUMN object_name FORMAT A30
COLUMN text        FORMAT A100
WHENEVER SQLERROR CONTINUE
SPOOL "D:\soporte_ebs\VICENTIN\PO\Interface Sourcing\salidas\04_XX_SRC_PO_IN_PKG.txt"

PROMPT >>> 1. Compilación de BOLINF.XX_SRC_PO_IN_PKG
CREATE OR REPLACE PACKAGE bolinf.xx_src_po_in_pkg AUTHID DEFINER AS

  PROCEDURE recibir_oc (p_json    IN  CLOB,
                        x_in_id   OUT NUMBER,
                        x_status  OUT VARCHAR2,
                        x_msg     OUT VARCHAR2);

  -- p_status_enviado: CREATED | CONFIRMED (estado enviado a Sourced) | PDF (PDF de la OC subido)
  PROCEDURE marcar_notificado (p_sourced_po_id  IN  NUMBER,
                               p_status_enviado IN  VARCHAR2,
                               x_status         OUT VARCHAR2,
                               x_msg            OUT VARCHAR2);

END xx_src_po_in_pkg;
/

CREATE OR REPLACE PACKAGE BODY bolinf.xx_src_po_in_pkg AS

  PROCEDURE recibir_oc (p_json    IN  CLOB,
                        x_in_id   OUT NUMBER,
                        x_status  OUT VARCHAR2,
                        x_msg     OUT VARCHAR2)
  IS
    l_is_json    NUMBER;
    l_id         NUMBER;
    l_code       VARCHAR2(50);
    l_upd        VARCHAR2(40);
    l_has_data   NUMBER;
    l_has_items  NUMBER;
    l_dup_id     NUMBER;
    l_hdr_status VARCHAR2(20);
  BEGIN
    x_status := 'ERROR';

    IF p_json IS NULL OR DBMS_LOB.getlength(p_json) = 0 THEN
      x_msg := 'JSON vacío';
      RETURN;
    END IF;

    SELECT COUNT(*) INTO l_is_json FROM dual WHERE p_json IS JSON;
    IF l_is_json = 0 THEN
      x_msg := 'JSON mal formado';
      RETURN;
    END IF;

    SELECT JSON_VALUE(p_json, '$.id' RETURNING NUMBER),
           JSON_VALUE(p_json, '$.code'),
           JSON_VALUE(p_json, '$.updated_at'),
           CASE WHEN JSON_EXISTS(p_json, '$.data')  THEN 1 ELSE 0 END,
           CASE WHEN JSON_EXISTS(p_json, '$.items') THEN 1 ELSE 0 END
      INTO l_id, l_code, l_upd, l_has_data, l_has_items
      FROM dual;

    IF l_has_data = 1 THEN
      x_msg := 'Se recibió una página (data[]). Enviar una OC por llamada.';
      RETURN;
    END IF;
    IF l_id IS NULL THEN
      x_msg := 'Falta $.id (id de la OC en Sourced)';
      RETURN;
    END IF;
    IF l_has_items = 0 THEN
      x_msg := 'La OC ' || l_id || ' no trae $.items';
      RETURN;
    END IF;

    -- Duplicado exacto (misma versión)
    BEGIN
      SELECT MAX(in_id) INTO l_dup_id
        FROM xx_src_po_in
       WHERE sourced_po_id = l_id
         AND NVL(src_updated_at, '#') = NVL(l_upd, '#')
         AND status <> 'ERROR';
    END;
    IF l_dup_id IS NOT NULL THEN
      x_in_id  := l_dup_id;
      x_status := 'DUPLICADO';
      x_msg    := 'OC ' || l_id || ' ya recibida con updated_at ' || l_upd;
      RETURN;
    END IF;

    -- ¿Ya creada en EBS?
    BEGIN
      SELECT process_status INTO l_hdr_status
        FROM xx_src_po_headers WHERE sourced_po_id = l_id;
    EXCEPTION WHEN NO_DATA_FOUND THEN l_hdr_status := NULL;
    END;

    SELECT xx_src_po_in_s.NEXTVAL INTO x_in_id FROM dual;

    INSERT INTO xx_src_po_in (in_id, sourced_po_id, sourced_code, src_updated_at, payload, status, error_message)
    VALUES (x_in_id, l_id, l_code, l_upd, p_json,
            CASE WHEN l_hdr_status = 'CREADO' THEN 'IGNORADO' ELSE 'RECIBIDO' END,
            CASE WHEN l_hdr_status = 'CREADO' THEN 'OC ya creada en EBS. Cambios posteriores: gestión manual.' END);
    COMMIT;

    IF l_hdr_status = 'CREADO' THEN
      x_status := 'YA_PROCESADO';
      x_msg    := 'OC ' || l_id || ' ya creada en EBS; se registra sin reprocesar';
    ELSE
      x_status := 'OK';
      x_msg    := 'OC ' || l_id || ' recibida';
    END IF;

  EXCEPTION
    WHEN OTHERS THEN
      ROLLBACK;
      x_status := 'ERROR';
      x_msg    := SUBSTR(SQLERRM, 1, 4000);
  END recibir_oc;


  PROCEDURE marcar_notificado (p_sourced_po_id  IN  NUMBER,
                               p_status_enviado IN  VARCHAR2,
                               x_status         OUT VARCHAR2,
                               x_msg            OUT VARCHAR2)
  IS
  BEGIN
    x_status := 'ERROR';

    IF UPPER(p_status_enviado) = 'CREATED' THEN
      UPDATE xx_src_po_headers
         SET notif_created_date = NVL(notif_created_date, SYSDATE),
             last_update_date   = SYSDATE
       WHERE sourced_po_id  = p_sourced_po_id
         AND process_status = 'CREADO';
    ELSIF UPPER(p_status_enviado) = 'CONFIRMED' THEN
      -- CONFIRMED implica CREATED (Sourced admite DRAFT -> CONFIRMED)
      UPDATE xx_src_po_headers
         SET notif_created_date   = NVL(notif_created_date, SYSDATE),
             notif_confirmed_date = NVL(notif_confirmed_date, SYSDATE),
             last_update_date     = SYSDATE
       WHERE sourced_po_id  = p_sourced_po_id
         AND process_status = 'CREADO';
    ELSIF UPPER(p_status_enviado) = 'PDF' THEN
      UPDATE xx_src_po_headers
         SET notif_pdf_date   = NVL(notif_pdf_date, SYSDATE),
             last_update_date = SYSDATE
       WHERE sourced_po_id  = p_sourced_po_id
         AND pdf_status     = 'GENERADO';
    ELSE
      x_msg := 'p_status_enviado inválido: ' || p_status_enviado || ' (CREATED | CONFIRMED | PDF)';
      RETURN;
    END IF;

    IF SQL%ROWCOUNT = 0 THEN
      ROLLBACK;
      x_msg := 'OC ' || p_sourced_po_id || ' no existe o no está creada en EBS';
      RETURN;
    END IF;

    COMMIT;
    x_status := 'OK';
    x_msg    := 'OC ' || p_sourced_po_id || ' marcada ' || UPPER(p_status_enviado);
  EXCEPTION
    WHEN OTHERS THEN
      ROLLBACK;
      x_status := 'ERROR';
      x_msg    := SUBSTR(SQLERRM, 1, 4000);
  END marcar_notificado;

END xx_src_po_in_pkg;
/

PROMPT >>> 2. Grant y sinónimo para APPS
GRANT EXECUTE ON bolinf.xx_src_po_in_pkg TO apps;
CREATE OR REPLACE SYNONYM apps.xx_src_po_in_pkg FOR bolinf.xx_src_po_in_pkg;

PROMPT >>> 3. Estado del paquete (PACKAGE y PACKAGE BODY en VALID)
SELECT object_name, object_type, status, last_ddl_time
  FROM all_objects
 WHERE owner = 'BOLINF' AND object_name = 'XX_SRC_PO_IN_PKG';

PROMPT >>> 4. Errores de compilación (debe volver vacío)
SELECT type, line, position, text
  FROM all_errors
 WHERE owner = 'BOLINF' AND name = 'XX_SRC_PO_IN_PKG'
 ORDER BY type, sequence;

PROMPT ===== FIN =====
SPOOL OFF
