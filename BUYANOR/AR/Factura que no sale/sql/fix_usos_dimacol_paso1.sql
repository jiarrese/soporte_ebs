-- =====================================================================
-- FIX paso 1: DIMACOL S.R.L. (CONSIGNACIONES) - cuenta 73163 - org 824
-- Deja un solo uso BILL_TO / SHIP_TO activo por site para que AutoInvoice
-- facture el pedido 104060 ("Sucursales de facturacion/envio duplicadas").
--   Site 111630 (17000774)     : queda BILL_TO 325137 y SHIP_TO 382204 (principales)
--   Site 149202 (17000774-001) : queda SHIP_TO 348195 (principal) y BILL_TO 325141 (unico)
-- Inactiva via HZ_CUST_ACCOUNT_SITE_V2PUB.UPDATE_CUST_SITE_USE.
-- Orden: 1) este script (F5)  2) revisar salida  3) COMMIT;  4) AutoInvoice
-- Rollback: fix_usos_dimacol_rollback.sql
-- NO HACE COMMIT.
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

BEGIN
  dbms_session.set_nls('NLS_TERRITORY','"ARGENTINA"');
  dbms_session.set_nls('NLS_LANGUAGE','"LATIN AMERICAN SPANISH"');
  mo_global.set_policy_context('S', 824);
  fnd_global.apps_initialize(6545,56339,7004);
END;
/
ALTER SESSION SET NLS_DATE_FORMAT = 'DD/MM/YYYY HH24:MI:SS';

SPOOL "D:\soporte_ebs\BUYANOR\AR\Factura que no sale\salidas\fix_usos_dimacol_paso1.txt"

PROMPT >>> 1. Backup de los usos de ambos sites
CREATE TABLE bolinf.bkp_hz_site_uses_20261214 AS
SELECT * FROM hz_cust_site_uses_all WHERE cust_acct_site_id IN (111630,149202);

SELECT COUNT(*) filas_backup FROM bolinf.bkp_hz_site_uses_20261214;

PROMPT >>> 2. Tabla de log del fix
CREATE TABLE bolinf.log_hz_site_uses_20261214
( site_use_id NUMBER, ovn_antes NUMBER, ovn_despues NUMBER,
  resultado VARCHAR2(1), mensaje VARCHAR2(4000), fecha DATE );

PROMPT >>> 3. PRE: usos activos y referencias (bill_to_site_use_id de los SHIP_TO, pedidos abiertos)
SELECT su.site_use_id, su.cust_acct_site_id, su.site_use_code, su.status, su.primary_flag,
       su.bill_to_site_use_id, su.object_version_number,
       (SELECT COUNT(*) FROM oe_order_headers_all h
         WHERE (h.invoice_to_org_id = su.site_use_id OR h.ship_to_org_id = su.site_use_id)
           AND h.open_flag = 'Y') ped_abiertos
  FROM hz_cust_site_uses_all su
 WHERE su.cust_acct_site_id IN (111630,149202)
 ORDER BY su.cust_acct_site_id, su.site_use_code, su.site_use_id;

PROMPT >>> 4. Inactivacion via API
DECLARE
  TYPE t_ids IS TABLE OF NUMBER;
  l_ids    t_ids := t_ids(192745,                                  -- BILL_TO site 111630
                          192746, 325130, 325139, 339801, 348193,  -- SHIP_TO site 111630
                          239647, 325132, 334004, 336677, 339803, 342187); -- SHIP_TO site 149202
  l_empty  hz_cust_account_site_v2pub.cust_site_use_rec_type;
  l_rec    hz_cust_account_site_v2pub.cust_site_use_rec_type;
  l_ovn    NUMBER;
  l_ovn0   NUMBER;
  l_ret    VARCHAR2(1);
  l_cnt    NUMBER;
  l_data   VARCHAR2(4000);
  l_msg    VARCHAR2(4000);
BEGIN
  FOR i IN 1 .. l_ids.COUNT LOOP
    l_msg := NULL;
    BEGIN
      SELECT object_version_number INTO l_ovn
        FROM hz_cust_site_uses_all
       WHERE site_use_id = l_ids(i) AND status = 'A';
      l_ovn0 := l_ovn;
      l_rec  := l_empty;
      l_rec.site_use_id := l_ids(i);
      l_rec.status      := 'I';
      hz_cust_account_site_v2pub.update_cust_site_use(
          p_init_msg_list         => fnd_api.g_true
         ,p_cust_site_use_rec     => l_rec
         ,p_object_version_number => l_ovn
         ,x_return_status         => l_ret
         ,x_msg_count             => l_cnt
         ,x_msg_data              => l_data);
      IF l_ret <> 'S' THEN
        FOR j IN 1 .. NVL(l_cnt,0) LOOP
          l_msg := SUBSTR(l_msg || fnd_msg_pub.get(j, fnd_api.g_false) || ' | ', 1, 3900);
        END LOOP;
      END IF;
      INSERT INTO bolinf.log_hz_site_uses_20261214
      VALUES (l_ids(i), l_ovn0, l_ovn, l_ret, NVL(l_msg, NVL(l_data,'OK')), SYSDATE);
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        INSERT INTO bolinf.log_hz_site_uses_20261214
        VALUES (l_ids(i), NULL, NULL, 'N', 'No estaba activo / no existe - sin cambios', SYSDATE);
      WHEN OTHERS THEN
        l_msg := SUBSTR(SQLERRM,1,3900);
        INSERT INTO bolinf.log_hz_site_uses_20261214
        VALUES (l_ids(i), NULL, NULL, 'U', l_msg, SYSDATE);
    END;
  END LOOP;
END;
/

PROMPT >>> 5. Resultado por uso (todos deben dar S)
SELECT site_use_id, ovn_antes, ovn_despues, resultado, SUBSTR(mensaje,1,300) mensaje
  FROM bolinf.log_hz_site_uses_20261214 ORDER BY site_use_id;

PROMPT >>> 6. POST: estado de los usos
SELECT su.site_use_id, su.cust_acct_site_id, su.site_use_code, su.status, su.primary_flag,
       su.last_update_date, su.object_version_number
  FROM hz_cust_site_uses_all su
 WHERE su.cust_acct_site_id IN (111630,149202)
 ORDER BY su.cust_acct_site_id, su.site_use_code, su.status, su.site_use_id;

PROMPT >>> 7. POST: activos por site y uso (debe dar 1 en cada fila)
SELECT su.cust_acct_site_id, su.site_use_code, COUNT(*) activos
  FROM hz_cust_site_uses_all su
 WHERE su.cust_acct_site_id IN (111630,149202) AND su.status = 'A'
   AND su.site_use_code IN ('BILL_TO','SHIP_TO')
 GROUP BY su.cust_acct_site_id, su.site_use_code
 ORDER BY 1,2;

PROMPT >>> Si el punto 5 da todo S y el 7 da 1 en cada fila: ejecutar COMMIT;  Si no: ROLLBACK;
PROMPT ===== FIN =====
SPOOL OFF
