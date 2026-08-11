create user usuario_robot identified by "hirIY3C75iipZSpiE";

grant create session to usuario_robot;

grant insert, select on ap.ap_invoices_interface to usuario_robot;

grant insert, select on ap.ap_invoice_lines_interface to usuario_robot;

grant select on ap.ap_interface_rejections to usuario_robot;


GRANT SELECT ON ap.ap_invoices_all              TO usuario_robot;
GRANT SELECT ON ap.ap_invoice_lines_all         TO usuario_robot;
GRANT SELECT ON ap.ap_invoice_distributions_all TO usuario_robot;
GRANT SELECT ON ap.ap_holds_all                 TO usuario_robot;
GRANT SELECT ON ap.ap_suppliers                 TO usuario_robot;
GRANT SELECT ON ap.ap_supplier_sites_all        TO usuario_robot;
GRANT SELECT ON po.po_headers_all               TO usuario_robot;
GRANT SELECT ON po.po_lines_all                 TO usuario_robot;
GRANT SELECT ON po.po_line_locations_all        TO usuario_robot;
GRANT SELECT ON po.rcv_transactions            TO usuario_robot; 
