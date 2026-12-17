-- =====================================================================
-- JUVIAR - Org JBO (Rosario) - Error 95277 Create Accounting Cost Mgmt
-- Recepciones 286/287/288/289 (OC 11425/11426) con cuenta Insp. Recepcion
-- en compania 09 (corresponde 05).
-- PASO 1: DIAGNOSTICO (solo SELECT). Despues correr paso2 (se entrega luego).
-- Ejecutar con F5 en TOAD.
-- =====================================================================
SET ECHO OFF
SET FEEDBACK OFF
SET VERIFY OFF
SET DEFINE OFF
SET TIMING OFF
SET SQLBLANKLINES ON
SET TRIMSPOOL ON
SET LINESIZE 400
SET PAGESIZE 500
WHENEVER SQLERROR CONTINUE
SPOOL "D:\soporte_ebs\JUVIAR\GL\Organizacion JBO\salidas\JBO_paso1_diag.txt"

PROMPT >>> 1. Organizacion JBO y parametros de recepcion (cuenta actual)
SELECT mp.organization_id, mp.organization_code,
       rp.receiving_account_id, gcc.concatenated_segments rcv_account,
       rp.last_update_date, rp.last_updated_by
FROM   mtl_parameters mp, rcv_parameters rp, gl_code_combinations_kfv gcc
WHERE  mp.organization_code = 'JBO'
AND    rp.organization_id   = mp.organization_id
AND    gcc.code_combination_id (+) = rp.receiving_account_id;

PROMPT >>> 2. Ledger / plan de cuentas de JUVIAR SA
SELECT ledger_id, name, chart_of_accounts_id, currency_code, ledger_category_code
FROM   gl_ledgers
WHERE  name LIKE 'JUVIAR SA%';

PROMPT >>> 3. Transacciones de recepcion 286-289 en JBO
SELECT rsh.receipt_num, rt.transaction_id, rt.parent_transaction_id, rt.transaction_type,
       rt.destination_type_code, rt.transaction_date, rt.quantity, rt.po_unit_price,
       ph.segment1 oc, rt.po_distribution_id
FROM   rcv_shipment_headers rsh, rcv_transactions rt, po_headers_all ph, mtl_parameters mp
WHERE  mp.organization_code = 'JBO'
AND    rsh.ship_to_org_id   = mp.organization_id
AND    rsh.receipt_num IN ('286','287','288','289')
AND    rt.shipment_header_id = rsh.shipment_header_id
AND    ph.po_header_id (+) = rt.po_header_id
ORDER  BY rsh.receipt_num, rt.transaction_id;

PROMPT >>> 4. RCV_ACCOUNTING_EVENTS de esas transacciones (cuentas debito/credito)
SELECT rsh.receipt_num, rae.accounting_event_id, rae.rcv_transaction_id, rae.event_type_id,
       rae.debit_account_id,  gd.concatenated_segments debit_account,
       rae.credit_account_id, gc.concatenated_segments credit_account,
       rae.transaction_date
FROM   rcv_shipment_headers rsh, rcv_transactions rt, rcv_accounting_events rae,
       gl_code_combinations_kfv gd, gl_code_combinations_kfv gc, mtl_parameters mp
WHERE  mp.organization_code = 'JBO'
AND    rsh.ship_to_org_id   = mp.organization_id
AND    rsh.receipt_num IN ('286','287','288','289')
AND    rt.shipment_header_id = rsh.shipment_header_id
AND    rae.rcv_transaction_id = rt.transaction_id
AND    gd.code_combination_id (+) = rae.debit_account_id
AND    gc.code_combination_id (+) = rae.credit_account_id
ORDER  BY rsh.receipt_num, rae.accounting_event_id;

PROMPT >>> 5. RCV_RECEIVING_SUB_LEDGER de esas transacciones
SELECT rsh.receipt_num, rrsl.rcv_sub_ledger_id, rrsl.rcv_transaction_id, rrsl.accounting_event_id,
       rrsl.accounting_line_type, rrsl.code_combination_id, g.concatenated_segments cuenta,
       rrsl.entered_dr, rrsl.entered_cr, rrsl.accounted_dr, rrsl.accounted_cr,
       rrsl.accounting_date, rrsl.set_of_books_id
FROM   rcv_shipment_headers rsh, rcv_transactions rt, rcv_receiving_sub_ledger rrsl,
       gl_code_combinations_kfv g, mtl_parameters mp
WHERE  mp.organization_code = 'JBO'
AND    rsh.ship_to_org_id   = mp.organization_id
AND    rsh.receipt_num IN ('286','287','288','289')
AND    rt.shipment_header_id = rsh.shipment_header_id
AND    rrsl.rcv_transaction_id = rt.transaction_id
AND    g.code_combination_id (+) = rrsl.code_combination_id
ORDER  BY rsh.receipt_num, rrsl.rcv_transaction_id, rrsl.rcv_sub_ledger_id;

PROMPT >>> 6. Eventos XLA (707) y estado de asientos
SELECT xte.source_id_int_1 rcv_transaction_id, xte.source_id_int_2, xte.source_id_int_3,
       xe.event_id, xe.event_type_code, xe.event_status_code, xe.process_status_code,
       xe.event_date, xah.ae_header_id, xah.ledger_id, xah.accounting_entry_status_code,
       xah.gl_transfer_status_code
FROM   xla.xla_transaction_entities xte, xla_events xe, xla_ae_headers xah
WHERE  xte.application_id = 707
AND    xte.entity_code    = 'RCV_ACCOUNTING_EVENTS'
AND    xte.source_id_int_1 IN (SELECT rt.transaction_id
                               FROM rcv_shipment_headers rsh, rcv_transactions rt, mtl_parameters mp
                               WHERE mp.organization_code = 'JBO'
                               AND rsh.ship_to_org_id = mp.organization_id
                               AND rsh.receipt_num IN ('286','287','288','289')
                               AND rt.shipment_header_id = rsh.shipment_header_id)
AND    xe.application_id  = 707
AND    xe.entity_id       = xte.entity_id
AND    xah.application_id (+) = 707
AND    xah.event_id (+)   = xe.event_id
ORDER  BY xte.source_id_int_1, xe.event_id, xah.ledger_id;

PROMPT >>> 7. Errores XLA de esos eventos
SELECT xae.event_id, xae.ae_header_id, xae.ledger_id, xae.message_number,
       SUBSTR(xae.encoded_msg,1,200) msg
FROM   xla_accounting_errors xae
WHERE  xae.application_id = 707
AND    xae.event_id IN (SELECT xe.event_id
                        FROM xla.xla_transaction_entities xte, xla_events xe
                        WHERE xte.application_id = 707
                        AND xte.entity_code = 'RCV_ACCOUNTING_EVENTS'
                        AND xe.application_id = 707
                        AND xe.entity_id = xte.entity_id
                        AND xte.source_id_int_1 IN (SELECT rt.transaction_id
                               FROM rcv_shipment_headers rsh, rcv_transactions rt, mtl_parameters mp
                               WHERE mp.organization_code = 'JBO'
                               AND rsh.ship_to_org_id = mp.organization_id
                               AND rsh.receipt_num IN ('286','287','288','289')
                               AND rt.shipment_header_id = rsh.shipment_header_id))
ORDER  BY xae.event_id;

PROMPT >>> 8. Existe la cuenta destino 05.10501002.38.00000.0000.00 ?
SELECT gcc.code_combination_id, gcc.concatenated_segments, gcc.enabled_flag,
       gcc.detail_posting_allowed, gcc.chart_of_accounts_id, gcc.end_date_active
FROM   gl_code_combinations_kfv gcc
WHERE  gcc.concatenated_segments IN ('05.10501002.38.00000.0000.00','09.10501002.38.00000.0000.00');

PROMPT >>> 9. Otras transacciones de JBO con cuenta compania 09 en RRSL (alcance total)
SELECT g.concatenated_segments cuenta, rrsl.accounting_line_type, COUNT(*) lineas,
       COUNT(DISTINCT rrsl.rcv_transaction_id) trx, MIN(rrsl.accounting_date) desde,
       MAX(rrsl.accounting_date) hasta
FROM   rcv_receiving_sub_ledger rrsl, rcv_transactions rt, gl_code_combinations_kfv g, mtl_parameters mp
WHERE  mp.organization_code = 'JBO'
AND    rt.organization_id   = mp.organization_id
AND    rrsl.rcv_transaction_id = rt.transaction_id
AND    g.code_combination_id = rrsl.code_combination_id
AND    g.segment1 = '09'
GROUP  BY g.concatenated_segments, rrsl.accounting_line_type;

PROMPT >>> 10. Eventos 707 de JBO sin contabilizar (no solo las 4 recepciones)
SELECT xe.event_type_code, xe.event_status_code, xe.process_status_code,
       COUNT(*) eventos, MIN(xe.event_date) desde, MAX(xe.event_date) hasta
FROM   xla.xla_transaction_entities xte, xla_events xe, rcv_transactions rt, mtl_parameters mp
WHERE  mp.organization_code = 'JBO'
AND    xte.application_id = 707
AND    xte.entity_code    = 'RCV_ACCOUNTING_EVENTS'
AND    rt.transaction_id  = xte.source_id_int_1
AND    rt.organization_id = mp.organization_id
AND    xe.application_id  = 707
AND    xe.entity_id       = xte.entity_id
AND    xe.event_status_code <> 'P'
GROUP  BY xe.event_type_code, xe.event_status_code, xe.process_status_code;

PROMPT ===== FIN =====
SPOOL OFF
