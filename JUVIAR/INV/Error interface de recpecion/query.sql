BEGIN
    dbms_session.set_nls ('NLS_TERRITORY', '"ARGENTINA"');
    dbms_session.set_nls ('NLS_LANGUAGE', '"LATIN AMERICAN SPANISH"');
    mo_global.set_policy_context ('S', 164);
    fnd_global.apps_initialize(6545,56339,7004);  -- AR   
END;


select ROWID, A.*  from XX_INV_OC_RECEPTIONS_INT A 
where SHIP_TO_LOCATION_CODE = 'JUVIAR MAGUA' AND VENDOR_SITE_CODE = 'G00553'
and status = 'ERROR' 
ORDER BY RECEIPT_DATE DESC



 

select decode(xior.ship_to_location_code , 'ENAV UVA',       DECODE(xior.item_type, 'ORGANICA', 'UVA0'||xior.item_number||'_ORG', 'UVA0'||xior.item_number),
                                                  'JUVIAR CHIMBAS', DECODE(xior.item_type, 'ORGANICA', 'UVA0'||xior.item_number||'_ORG', 'UVA0'||xior.item_number),
                                                                    DECODE(xior.HARVEST_MODE, 'O', 'UVA0'||xior.item_number||'_ORG', 'UVA0'||xior.item_number))  item_number
          ,xior.quantity
          ,xior.receipt_date
		  ,xior.inv_transport_num   receipt_number
          ,xior.waybill_airbill
		  ,xior.reception_t_int_id
 		  -- Campos adicionales
		  ,xior.harvest
          ,xior.inv_transport_num
          ,xior.inv_trip_num
          ,xior.shipment_num_int
          ,xior.item_type
          ,xior.harvest_mode
          ,xior.sugar
          ,xior.brix
          ,xior.gross_wieght
          ,xior.tare_weight
          ,xior.entry_date
          ,xior.ch_pat_no
          ,xior.ac_pat_no
          ,xior.vehicle_model
          ,xior.vehicle_type
          ,xior.driver_name
          ,xior.driver_doc_id
          ,xior.carrier_name
          ,xior.carrier_cuit
          ,xior.com_mode
          ,xior.lagar
          ,xior.neum_press
          ,xior.tank_no
          ,xior.emp_name
		  ,xior.operating_unit
		  ,xior.vendor_site_code
		  ,xior.ship_to_location_code
		  ,xior.taxplayer_id
		  ,xior.ship_to_location_id
    from xx_inv_oc_receptions_int     xior
	where xior.status IN ('NEW', 'ERROR')
	and xior.request_id = :p_request_id        
         
RCV_ENTER_RECEIPTS_ASN_V         


SELECT count(1) INTO l_oc_cerrada
FROM po_line_locations
WHERE line_location_id = r_oc.line_location_id
AND closed_code = 'OPEN';

SELECT *
FROM RCV_SHIPMENT_HEADERS

WHERE RECEIPT_NUM = '55645'

SELECT *
FROM hr_organization_units

XX_INV_OC_RECEPTIONS_PKG


select poh.segment1 po_number
          ,pol.line_num
          ,pll.ship_to_organization_id
          ,pll.line_location_id
          ,pll.ship_to_location_id
          ,hlt.location_code
          ,pol.po_line_id
          ,pol.item_id
          ,pol.unit_meas_lookup_code
   		  ,poh.vendor_id
   		  ,poh.org_id
		  ,aps.segment1
 from po_headers                   poh
        ,po_headers_all_dfv           poh_dfv
        ,po_lines                     pol
        ,po_line_locations            pll
        ,hr_locations_all_tl          hlt
        ,po_vendor_sites_all              pvs
        ,xx_po_cosechas               xpc
        ,hr_organization_units        hou
        ,mtl_system_items             msi
		,ap_suppliers                 aps
    where 1=1
    and poh.rowid = poh_dfv.row_id
    and xpc.cosecha = :p_harvest
    and xpc.cosecha_id = poh_dfv.xx_cosecha
    and poh.po_header_id = pol.po_header_id
    and hou.name = :p_operating_unit
    and poh.org_id = hou.organization_id
    and pvs.vendor_site_code = :p_vendor_site_code
    and pvs.vendor_id = poh.vendor_id
    and msi.segment1 = :p_item_number
    and msi.inventory_item_id = pol.item_id
    and pll.po_header_id = poh.po_header_id
    and pll.po_line_id = pol.po_line_id
    and pll.ship_to_location_id = hlt.location_id
    and pll.closed_code = 'OPEN'
    and pll.cancel_flag = 'N'
    and hlt.language = 'ESA'
    and msi.organization_id = 101 --OMA
    and poh.type_lookup_code = 'STANDARD'
    and poh.authorization_status = 'APPROVED'
    and pol.cancel_flag = 'N'
	and aps.vendor_id = poh.vendor_id
	and aps.segment1 = NVL(:p_taxpayer_id, aps.segment1);

	
	
SELECT *
FROM xx_po_cosechas	
WHERE COSECHA = '2026'


SELECT aps.*
FROM po_headers_ALL                   poh
        ,po_headers_all_dfv           poh_dfv
        ,ap_suppliers APS
        , po_vendor_sites_all              pvs
WHERE POH.ROWID = POH_DFV.ROW_ID
AND POH.VENDOR_ID = APS.VENDOR_ID
and aps.vendor_id = pvs.vendor_id
AND APS.segment1 = '30631982030'
and pvs.vendor_site_code = 'G00553'
AND xx_cosecha IN (21, 22)

ORDER BY SEGMENT1 


SELECT * FROM PO_VENDOR_SITES WHERE vendor_site_code = 'G00553'

select *
from mtl_system_items
where segment1 = 'UVA0310'

select *
from hr_locations_all_tl
where location_id = 284244


JUVIAR MAGUA
JUVIAR MAGUA


select *
from AP_SUPPLIER_SITES

where vendor_site_code = 'G00553'


SELECT count(1)
--          INTO l_oc_cerrada
          FROM po_line_locations
          WHERE line_location_id IN (10499845, 10498633)
		  AND closed_code = 'OPEN'