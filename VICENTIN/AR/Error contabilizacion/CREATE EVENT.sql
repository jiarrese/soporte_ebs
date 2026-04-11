-- FND_GLOBAL.APPS_INITIALIZE(1095, 50265, 222);

DECLARE
  l_event_source_info xla_events_pub_pkg.t_event_source_info;
  l_security_context  xla_events_pub_pkg.t_security;
  l_event_id          NUMBER;
BEGIN
  BEGIN
    dbms_session.set_nls ('NLS_TERRITORY', '"ARGENTINA"');
    dbms_session.set_nls ('NLS_LANGUAGE', '"LATIN AMERICAN SPANISH"');
    mo_global.set_policy_context ('S', 83);
    fnd_global.apps_initialize(1095, 50265, 22);  -- AR   
END;
  
  -- Inicialización específica XLA
  xla_environment_pkg.refresh;

  -- Poblar source info
  l_event_source_info.application_id      := 222;
  l_event_source_info.legal_entity_id     := 82;
  l_event_source_info.ledger_id           := 1001;
  l_event_source_info.entity_type_code    := 'TRANSACTIONS';
  l_event_source_info.transaction_number  := 'B-0059-00005955';
  l_event_source_info.source_id_int_1     := 4660657;

  -- Security context
  l_security_context.security_id_int_1   := 83;

  -- Primero borrar el evento corrupto
  /*xla_events_pub_pkg.delete_event(
    p_event_source_info => l_event_source_info,
    p_event_id          => 221460984,
    p_valuation_method  => NULL,
    p_security_context  => l_security_context
  );
*/
  DBMS_OUTPUT.PUT_LINE('Evento borrado OK');

  -- Recrear el evento
  l_event_id := xla_events_pub_pkg.create_event(
    p_event_source_info  => l_event_source_info,
    p_event_type_code    => 'INV_CREATE',
    p_event_date         => TO_DATE('13/03/2026','DD/MM/YYYY'),
    p_event_status_code  => xla_events_pub_pkg.C_EVENT_UNPROCESSED,
    p_event_number       => 1,
    p_transaction_date   => TO_DATE('13/03/2026','DD/MM/YYYY'),
    p_reference_info     => NULL,
    p_valuation_method   => NULL,
    p_security_context   => l_security_context
  );

  DBMS_OUTPUT.PUT_LINE('Nuevo event_id: ' || l_event_id);
  -- NO commitear todavía, verificar primero

END;
/

-- Verificar el nuevo evento
SELECT xe.event_id,
       xe.event_type_code,
       xe.event_status_code,
       xe.process_status_code,
       xe.event_date,
       xe.event_number,
       xe.on_hold_flag,
       xte.entity_id,
       xte.source_id_int_1
FROM   xla.xla_events              xe
JOIN   xla.xla_transaction_entities xte
       ON xte.entity_id     = xe.entity_id
      AND xte.application_id = xe.application_id
WHERE  xe.event_id       = 222866418
AND    xe.application_id = 222;

-- Confirmar que el evento viejo ya no existe
SELECT COUNT(*) FROM xla_events
WHERE event_id = 221460984;