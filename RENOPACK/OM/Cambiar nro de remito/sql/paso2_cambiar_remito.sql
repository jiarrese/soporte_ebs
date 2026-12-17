/* =====================================================================
   RENOPACK - Cambio de Nro de Remito en una entrega (reutilizable)
   PASO 2 de 2 : ACTUALIZACION  (correr despues del paso 1)

   Que hace:
     - Cambia WSH_NEW_DELIVERIES.WAYBILL (columna "Remito" de
       Transacciones de Envio) de la entrega indicada.
     - Si la entrega ya esta facturada, cambia tambien
       RA_CUSTOMER_TRX_ALL.WAYBILL_NUMBER de las facturas generadas
       desde esa entrega (solo donde tenian el remito anterior).
     - Guarda el valor anterior en BOLINF.XX_BKP_CAMBIO_REMITO
       (la crea la primera vez) para poder volver atras.
   Validaciones: la entrega existe y es unica; el remito nuevo no esta
     usado en otra entrega. Si algo falla, no se modifica nada.

   Uso: completar las 3 constantes del bloque y ejecutar con F5 en TOAD.
        Revisar el txt de salida y recien ahi ejecutar COMMIT;
        (si algo no cierra: ROLLBACK;)

   Volver atras (rollback de datos ya commiteados): ver al final.
   ===================================================================== */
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
SPOOL "D:\soporte_ebs\RENOPACK\OM\Cambiar nro de remito\salidas\paso2_cambiar_remito.txt"

PROMPT >>> 1. Tabla de backup (se crea solo la primera vez)
BEGIN
   EXECUTE IMMEDIATE
      'CREATE TABLE bolinf.xx_bkp_cambio_remito ('
   || '  fecha           DATE,'
   || '  delivery_id     NUMBER,'
   || '  delivery_name   VARCHAR2(30),'
   || '  tabla           VARCHAR2(30),'
   || '  pk_id           NUMBER,'
   || '  valor_anterior  VARCHAR2(240),'
   || '  valor_nuevo     VARCHAR2(240),'
   || '  usuario_db      VARCHAR2(30),'
   || '  last_updated_by NUMBER)';
   DBMS_OUTPUT.put_line('Tabla BOLINF.XX_BKP_CAMBIO_REMITO creada.');
EXCEPTION
   WHEN OTHERS THEN
      IF SQLCODE = -955 THEN
         DBMS_OUTPUT.put_line('Tabla BOLINF.XX_BKP_CAMBIO_REMITO ya existe.');
      ELSE
         RAISE;
      END IF;
END;
/

PROMPT >>> 2. Cambio de remito
DECLARE
   /* ======== COMPLETAR ======== */
   c_entrega        CONSTANT VARCHAR2(30)  := '3796714';          -- Nombre de la entrega
   c_remito_nuevo   CONSTANT VARCHAR2(240) := 'R-0003-00006603';  -- Remito nuevo (mismo formato que el actual)
   c_user_id        CONSTANT NUMBER        := 6545;               -- FND_USER.USER_ID de quien ejecuta
   /* =========================== */

   v_delivery_id    wsh.wsh_new_deliveries.delivery_id%TYPE;
   v_org_id         wsh.wsh_new_deliveries.organization_id%TYPE;
   v_remito_ant     wsh.wsh_new_deliveries.waybill%TYPE;
   v_cnt            NUMBER;
BEGIN
   -- Entrega
   SELECT delivery_id, organization_id, waybill
     INTO v_delivery_id, v_org_id, v_remito_ant
     FROM wsh.wsh_new_deliveries
    WHERE name = c_entrega
      FOR UPDATE;

   DBMS_OUTPUT.put_line('Entrega ' || c_entrega || ' (delivery_id ' || v_delivery_id || ')');
   DBMS_OUTPUT.put_line('Remito anterior: ' || NVL(v_remito_ant, '<vacio>'));
   DBMS_OUTPUT.put_line('Remito nuevo   : ' || c_remito_nuevo);

   IF NVL(v_remito_ant, '#') = c_remito_nuevo THEN
      RAISE_APPLICATION_ERROR(-20001, 'La entrega ya tiene ese remito. No se modifica nada.');
   END IF;

   -- Remito nuevo no usado en otra entrega
   SELECT COUNT(*) INTO v_cnt
     FROM wsh.wsh_new_deliveries
    WHERE waybill = c_remito_nuevo
      AND delivery_id <> v_delivery_id;
   IF v_cnt > 0 THEN
      RAISE_APPLICATION_ERROR(-20002, 'El remito ' || c_remito_nuevo || ' ya esta usado en otra entrega. No se modifica nada.');
   END IF;

   -- Backup + update entrega
   INSERT INTO bolinf.xx_bkp_cambio_remito
   VALUES (SYSDATE, v_delivery_id, c_entrega, 'WSH_NEW_DELIVERIES', v_delivery_id,
           v_remito_ant, c_remito_nuevo, USER, c_user_id);

   UPDATE wsh.wsh_new_deliveries
      SET waybill          = c_remito_nuevo,
          last_update_date = SYSDATE,
          last_updated_by  = c_user_id
    WHERE delivery_id = v_delivery_id;
   DBMS_OUTPUT.put_line('WSH_NEW_DELIVERIES actualizadas: ' || SQL%ROWCOUNT);

   -- Backup + update facturas AR de la entrega (solo las que tenian el remito anterior)
   INSERT INTO bolinf.xx_bkp_cambio_remito
   SELECT SYSDATE, v_delivery_id, c_entrega, 'RA_CUSTOMER_TRX_ALL', rct.customer_trx_id,
          rct.waybill_number, c_remito_nuevo, USER, c_user_id
     FROM ar.ra_customer_trx_all rct
    WHERE rct.waybill_number = v_remito_ant
      AND rct.customer_trx_id IN (SELECT rctl.customer_trx_id
                                    FROM ar.ra_customer_trx_lines_all rctl
                                   WHERE rctl.interface_line_context = 'ORDER ENTRY'
                                     AND rctl.interface_line_attribute3 = c_entrega);

   UPDATE ar.ra_customer_trx_all rct
      SET rct.waybill_number   = c_remito_nuevo,
          rct.last_update_date = SYSDATE,
          rct.last_updated_by  = c_user_id
    WHERE rct.waybill_number = v_remito_ant
      AND rct.customer_trx_id IN (SELECT rctl.customer_trx_id
                                    FROM ar.ra_customer_trx_lines_all rctl
                                   WHERE rctl.interface_line_context = 'ORDER ENTRY'
                                     AND rctl.interface_line_attribute3 = c_entrega);
   DBMS_OUTPUT.put_line('RA_CUSTOMER_TRX_ALL actualizadas: ' || SQL%ROWCOUNT);

   DBMS_OUTPUT.put_line('OK. Revisar los controles y ejecutar COMMIT;');
EXCEPTION
   WHEN NO_DATA_FOUND THEN
      DBMS_OUTPUT.put_line('ERROR: no existe la entrega ' || c_entrega || '. No se modifica nada.');
   WHEN TOO_MANY_ROWS THEN
      DBMS_OUTPUT.put_line('ERROR: hay mas de una entrega con nombre ' || c_entrega || '. No se modifica nada.');
   WHEN OTHERS THEN
      ROLLBACK;
      DBMS_OUTPUT.put_line('ERROR: ' || SQLERRM);
END;
/

PROMPT >>> 3. Control: entrega
SELECT delivery_id, name, status_code, waybill, last_update_date, last_updated_by
  FROM wsh.wsh_new_deliveries
 WHERE name = '3796714';

PROMPT >>> 4. Control: facturas de la entrega
SELECT DISTINCT rct.customer_trx_id, rct.trx_number, rct.trx_date, rct.waybill_number, rct.last_update_date
  FROM ar.ra_customer_trx_all rct, ar.ra_customer_trx_lines_all rctl
 WHERE rctl.customer_trx_id = rct.customer_trx_id
   AND rctl.interface_line_context = 'ORDER ENTRY'
   AND rctl.interface_line_attribute3 = '3796714';

PROMPT >>> 5. Control: backup de esta ejecucion
SELECT *
  FROM bolinf.xx_bkp_cambio_remito
 WHERE delivery_name = '3796714'
 ORDER BY fecha DESC;

PROMPT ===== FIN (sin COMMIT: revisar y ejecutar COMMIT; o ROLLBACK;) =====
SPOOL OFF

/* ---------------------------------------------------------------------
   VOLVER ATRAS (si ya se hizo COMMIT) - reemplazar la entrega:
   UPDATE wsh.wsh_new_deliveries wnd
      SET wnd.waybill = (SELECT b.valor_anterior FROM bolinf.xx_bkp_cambio_remito b
                          WHERE b.tabla = 'WSH_NEW_DELIVERIES' AND b.pk_id = wnd.delivery_id
                            AND b.fecha = (SELECT MAX(b2.fecha) FROM bolinf.xx_bkp_cambio_remito b2
                                            WHERE b2.tabla = b.tabla AND b2.pk_id = b.pk_id))
    WHERE wnd.name = '3796714';
   UPDATE ar.ra_customer_trx_all rct
      SET rct.waybill_number = (SELECT b.valor_anterior FROM bolinf.xx_bkp_cambio_remito b
                                 WHERE b.tabla = 'RA_CUSTOMER_TRX_ALL' AND b.pk_id = rct.customer_trx_id
                                   AND b.fecha = (SELECT MAX(b2.fecha) FROM bolinf.xx_bkp_cambio_remito b2
                                                   WHERE b2.tabla = b.tabla AND b2.pk_id = b.pk_id))
    WHERE rct.customer_trx_id IN (SELECT b.pk_id FROM bolinf.xx_bkp_cambio_remito b
                                   WHERE b.tabla = 'RA_CUSTOMER_TRX_ALL' AND b.delivery_name = '3796714');
   COMMIT;
   --------------------------------------------------------------------- */
