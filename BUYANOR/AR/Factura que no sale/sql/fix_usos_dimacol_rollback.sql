-- =====================================================================
-- ROLLBACK del fix de usos DIMACOL (org 824): reactiva via API los usos
-- inactivados por fix_usos_dimacol_paso1.sql (resultado = 'S' en el log).
-- NO HACE COMMIT: revisar salida y ejecutar COMMIT;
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

SPOOL "D:\soporte_ebs\BUYANOR\AR\Factura que no sale\salidas\fix_usos_dimacol_rollback.txt"

PROMPT >>> 1. Reactivacion via API
DECLARE
  l_empty  hz_cust_account_site_v2pub.cust_site_use_rec_type;
  l_rec    hz_cust_account_site_v2pub.cust_site_use_rec_type;
  l_ovn    NUMBER;
  l_ret    VARCHAR2(1);
  l_cnt    NUMBER;
  l_data   VARCHAR2(4000);
  l_msg    VARCHAR2(4000);
BEGIN
  FOR r IN (SELECT site_use_id FROM bolinf.log_hz_site_uses_20261214 WHERE resultado = 'S') LOOP
    l_msg := NULL;
    SELECT object_version_number INTO l_ovn FROM hz_cust_site_uses_all WHERE site_use_id = r.site_use_id;
    l_rec := l_empty;
    l_rec.site_use_id := r.site_use_id;
    l_rec.status      := 'A';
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
    UPDATE bolinf.log_hz_site_uses_20261214
       SET mensaje = SUBSTR('ROLLBACK ' || l_ret || ': ' || NVL(l_msg,NVL(l_data,'OK')) || ' / ' || mensaje,1,4000)
     WHERE site_use_id = r.site_use_id;
  END LOOP;
END;
/

PROMPT >>> 2. Resultado
SELECT site_use_id, SUBSTR(mensaje,1,300) mensaje FROM bolinf.log_hz_site_uses_20261214 ORDER BY site_use_id;

PROMPT >>> 3. Estado actual vs backup
SELECT su.site_use_id, su.site_use_code, b.status status_backup, su.status status_actual
  FROM hz_cust_site_uses_all su, bolinf.bkp_hz_site_uses_20261214 b
 WHERE b.site_use_id = su.site_use_id
 ORDER BY su.cust_acct_site_id, su.site_use_code, su.site_use_id;

PROMPT >>> Si status_actual = status_backup en todos: COMMIT;
PROMPT ===== FIN =====
SPOOL OFF
