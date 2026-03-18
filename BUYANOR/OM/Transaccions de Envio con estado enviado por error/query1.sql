BEGIN
    dbms_session.set_nls ('NLS_TERRITORY', '"ARGENTINA"');
    dbms_session.set_nls ('NLS_LANGUAGE', '"LATIN AMERICAN SPANISH"');
    mo_global.set_policy_context ('S', 2401);
    fnd_global.apps_initialize(6545,56339,7004);  -- AR   
END;




-- Verificar antes de borrar
SELECT * 
FROM mtl_reservations 
WHERE reservation_id IN (
27574758,
27491794);

-- Eliminar la reserva huérfana
DELETE FROM mtl_reservations 
WHERE reservation_id IN (
27574758,
27491794);

COMMIT;