BEGIN
    dbms_session.set_nls ('NLS_TERRITORY', '"ARGENTINA"');
    dbms_session.set_nls ('NLS_LANGUAGE', '"LATIN AMERICAN SPANISH"');
    mo_global.set_policy_context ('S', 1727);
    fnd_global.apps_initialize(6545,56267,401);  --- ARSA INV Super Usuario    
END;

FINALLY CLOSED

select x.closed_code, x.rowid
from po_headers_all x
where po_header_id = 2728717

select *
from PO_HEADERS_INQ_V 
where po_header_id = 2728717


select x.closed_code, x.rowid
from po_lines_all x
where po_header_id = 2728717
