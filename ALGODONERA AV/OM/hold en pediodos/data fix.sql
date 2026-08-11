-- ============================================================
-- BAJA fuente de retención 1041
-- Hold 1001 "Retencion de Creditos" | Almacén AHT (org 641)
-- ============================================================

-- 0) CONTROL PREVIO
SELECT released_flag, COUNT(*) FROM oe_hold_sources_all
WHERE  hold_source_id = 1041 GROUP BY released_flag;

SELECT released_flag, COUNT(*) FROM oe_order_holds_all
WHERE  hold_source_id = 1041 GROUP BY released_flag;

-- 1) BACKUP
CREATE TABLE bolinf.bkp_hsrc_1041_20260616  AS
SELECT * FROM oe_hold_sources_all WHERE hold_source_id = 1041;

CREATE TABLE bolinf.bkp_oholds_1041_20260616 AS
SELECT * FROM oe_order_holds_all  WHERE hold_source_id = 1041 AND released_flag = 'N';

-- 2) LIBERAR APLICACIONES ABIERTAS (los pedidos que hoy están en hold)
UPDATE oe_order_holds_all
SET    released_flag     = 'Y',
       last_update_date  = SYSDATE,
       last_updated_by   = 6545,
       last_update_login = -1
WHERE  hold_source_id = 1041
  AND  released_flag  = 'N';
-- anotá el rowcount 

-- 3) LIBERAR LA FUENTE (corta el automatismo para pedidos NUEVOS)
UPDATE oe_hold_sources_all
SET    released_flag     = 'Y',
       last_update_date  = SYSDATE,
       last_updated_by   = 6545,
       last_update_login = -1
WHERE  hold_source_id = 1041
  AND  released_flag  = 'N';

-- 4) CONTROL POSTERIOR (antes de commitear: la fuente y las aplicaciones deben quedar en 'Y')
SELECT released_flag, COUNT(*) FROM oe_hold_sources_all WHERE hold_source_id = 1041 GROUP BY released_flag;
SELECT released_flag, COUNT(*) FROM oe_order_holds_all  WHERE hold_source_id = 1041 GROUP BY released_flag;

-- 5) si todo OK:
-- COMMIT;