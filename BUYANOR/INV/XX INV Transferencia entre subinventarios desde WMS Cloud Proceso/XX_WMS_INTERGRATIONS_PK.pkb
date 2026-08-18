CREATE OR REPLACE PACKAGE BODY BOLINF.xx_wms_intergrations_pk AS
/*=========================================================================+
|                                                                          |
| Public Function                                                          |
|    procesa_transferencias                                                |
|                                                                          |
| Description                                                              |
|    Proceso para procesar las transferencias desde tablas de interfaz     |
|                                                                          |
|                                                                          |
+=========================================================================*/
PROCEDURE procesa_transferencias(errbuf                  OUT     VARCHAR2
                                ,retcode                 OUT     NUMBER
                                ,p_source_code           IN      VARCHAR2
                                ) IS
  l_etapa                        VARCHAR2(200);
  l_encabezado                    VARCHAR2(30) := 'PROCESA_TRANSFERENCIAS - ';
  l_return_value                  VARCHAR2(50);
  l_pt_return_status              VARCHAR2 (10);
  l_msg_idx_cnt                   NUMBER;
  l_pt_msg_data                   VARCHAR2 (4000);
  l_trans_count                   NUMBER;
  l_transaction_interface_id      NUMBER := 68701612;
  l_error_trans_manager           VARCHAR2(2000);

BEGIN
    xx_debug_pk.force_on
                      (p_output          => 'CONC_LOG'
                      ,p_level           => 1
                      ,p_directory       => NULL
                      ,p_file            => NULL
                      ,p_other_statement => NULL
                      ,p_message_length  => 4000
                      );

  l_etapa := ('Ejecuto el proceso inv_txn_manager_pub.process_transactions');
  xx_debug_pk.debug(l_encabezado||l_etapa,'1');
  l_return_value := inv_txn_manager_pub.process_transactions (p_api_version     => 1.0,
                                                              x_return_status   => l_pt_return_status,
                                                              x_msg_count       => l_msg_idx_cnt,
                                                              x_msg_data        => l_pt_msg_data,
                                                              x_trans_count     => l_trans_count,
                                                              p_table           => 1,
                                                              p_header_id       => l_transaction_interface_id
                                                             );
  xx_debug_pk.debug(l_encabezado||'l_pt_return_status = '||l_pt_return_status,'1');
  IF NVL (l_pt_return_status, 'E') = 'E' THEN
    SELECT error_explanation
    INTO l_error_trans_manager
    FROM mtl_transactions_interface
    WHERE transaction_interface_id = l_transaction_interface_id
	;
	xx_debug_pk.debug(l_encabezado||'l_error_trans_manager = '||l_error_trans_manager,'1');
  END IF;
  retcode := 0; -- Termina normal
EXCEPTION
  WHEN OTHERS THEN
    xx_debug_pk.debug(l_encabezado||l_etapa||' - '||sqlerrm,'1');
    retcode := 2; -- Termina con error (rojo)
END procesa_transferencias;



/*=========================================================================+
|                                                                          |
| Public Function                                                          |
|    asn_file_gen                                                          |
|                                                                          |
| Description                                                              |
|    Proceso para cargar generar archivo de interfaz de ASN desde OC       |
|                                                                          |
|                                                                          |
+=========================================================================*/
PROCEDURE asn_file_gen_oc(errbuf                  OUT     VARCHAR2
                         ,retcode                 OUT     NUMBER
                         ,p_po_header_id          IN      NUMBER
                         ,p_debug_flag            IN      VARCHAR2
                         )IS

  output_file                    utl_file.file_type;
  max_linesize                   NUMBER := 32000;
  l_file_name                    VARCHAR2(60);
  l_xml_header                   VARCHAR2(4000);
  l_ListOfIbShipments            VARCHAR2(4000);
  l_ib_shipment_hdr              VARCHAR2(4000);
  l_ib_shipment_dtl              VARCHAR2(4000);
  l_footer                       VARCHAR2(4000);
  l_etapa                        VARCHAR2(200);
  l_po_header_id_corriente       NUMBER;
  --l_company_code                 VARCHAR2(50);
  l_file_opened                  VARCHAR2(1);
  l_cont_lin                     NUMBER;
  l_cabecera_grabada             VARCHAR2(1);
  l_genera_wms_asn               VARCHAR2(1);

  CURSOR c_ppal IS
  SELECT '[H1]'                                        headings_head
          ,mp_dfv.xx_wms_cloud_facility_code           facility_code_h  --(organizacion de inventario R12)
          ,ph.org_id
          ,hou_dfv.xx_wms_company_code                 company_code_h
		  ,NVL(hou_dfv.xx_genera_asn_wms, 'N')         genera_wms_asn
		  ,'PROVEEDOR'                                 vendor_code_h
          --ph.po_num                                    po_nbr
		  ,SUBSTR(pv.vendor_name, 1, 30)               trailer_nbr
          ,ph.segment1                                 shipment_nbr_h   -- po_num ,'ASN'||xx_inv_asn_nro_s.NEXTVAL              shipment_nbr
		  ,ph.revision_num                             revision_num_h
          ,TO_CHAR(SYSDATE, 'YYYYMMDD')                shipped_date_h
          ,'OC'                                        shipment_type_h  -- (OC = Orden de compra   PT = Producto terminado)
          ,'CREATE'                                    action_code_h
		  ,NULL                                        dept_code_h
		  ,NULL                                        cust_nbr_h
          ,NULL                                        cust_name_h
          ,NULL                                        cust_addr_h
          ,NULL                                        cust_addr2_h
          ,NULL                                        cust_addr3_h
          ,NULL                                        rma_nbr_h
          ,NULL                                        ref_nbr_h
          ,NULL                                        load_nbr_h
          ,NULL                                        manifest_nbr_h
          ,NULL                                        trailer_type_h
          ,NULL                                        vendor_info_h
          ,NULL                                        origin_info_h
          ,NULL                                        origin_code_h
          ,NULL                                        orig_shipped_units_h
          ,NULL                                        lock_code_h
          ,NULL                                        orig_shipped_lpns_h
          ,ph.vendor_id                                cust_field_h1
          ,ph.po_header_id                             cust_field_h2
		  ,NULL                                        cust_field_h3
          ,DECODE(ph.org_id, 824, SUBSTR(pv.vendor_name, 1, 30), NULL)  vendor_name_special -- Si es buyanor le paso el nombre del proveedor
          ,NULL                                        cust_field_h4
          ,NULL                                        cust_field_h5
          ,NULL                                        sold_to_legal_name_h
          ,ph.po_header_id
          --------------------------------------------------------------------------------
          ,'[H2]'                               headings_line
          ,pl.line_num                          seq_nbr_l
            ,'CREATE'                             action_code_l
            ,NULL                                 lpn_nbr_l
            ,NULL                                 lpn_weight_l
            ,NULL                                 lpn_volume_l
            ,NULL                                 item_alternate_code_l
            ,NVL(msi.segment1, mc.segment1)       item_part_a_l
            ,NULL                                 item_part_b_l
            ,NULL                                 item_part_c_l
            ,NULL                                 item_part_d_l
            ,NULL                                 item_part_e_l
            ,NULL                                 item_part_f_l
            ,NULL                                 pre_pack_code_l
            ,NULL                                 pre_pack_ratio_l
            ,NULL                                 pre_pack_total_units_l
            ,NULL                                 invn_attr_a_l
            ,NULL                                 invn_attr_b_l   --ph.vendor_name                       invn_attr_b_l
            ,NULL                                 invn_attr_c_l --msi.description   invn_attr_c_l
			,NVL(muom_dfv.xx_unidad_medida_wms, pl.unit_meas_lookup_code)  invn_attr_d_l
            ----,pl.quantity                          shipped_qty_l
			,pll.quantity                         shipped_qty_l
            ,NULL                                 priority_date_l
            ,NULL                                 po_nbr_l
            ,NULL                                 pallet_nbr_l
            ,NULL                                 putaway_type_l
            ,NULL                                 expiry_date_l
            ,NULL                                 batch_nbr_l
            ,NULL                                 recv_xdock_facility_code_l
            ,pl.unit_meas_lookup_code             cust_field_1_l
            ,pl.po_line_id                        cust_field_2_l
            ,pll.line_location_id                 cust_field_3_l
            ,NULL                                 cust_field_4_l
            ,NULL                                 cust_field_5_l
            ,NULL                                 lpn_is_physical_pallet_flg_l
            ,NULL                                 po_seq_nbr_l
            ,NULL                                 pre_pack_ratio_seq_l
			,'LC'                                 lpn_lock_code_l
            ,pl.po_line_id
			,NULL                                 unit_cost_l
            ,NULL                                 vendor_item_code_l
            ,NULL                                 internal_misc_n1_l
            ,NULL                                 internal_misc_a1_l
            ,NULL                                 unit_retail_l
            ,NULL                                 line_schedule_nbrs_l
    FROM --po_headers_inq_v                ph  -----------
	    po_headers_all                  ph
        --,po_lines_inq_v                  pl
		,po_lines_all                    pl
		,po_vendors                      pv
        ,mtl_categories                  mc
        ,mtl_system_items                msi
        ,po_line_locations_all           pll
        ,mtl_parameters                  mp
        ,mtl_parameters_dfv              mp_dfv
        ,fnd_lookup_values_vl            flv
        ,po_line_types                   plt
        ,po_line_types_b_dfv             plt_dfv
		,mtl_units_of_measure_tl         muom
		,mtl_units_of_measure_tl_dfv     muom_dfv
		,hr_organization_units           hou
        ,hr_all_organization_units_dfv   hou_dfv
    WHERE ph.po_header_id                             = NVL(p_po_header_id, ph.po_header_id)
	      AND hou.row_id                              = hou_dfv.row_id
		  AND hou.organization_id                     = ph.org_id
          AND pl.po_header_id                         = ph.po_header_id ---------
		  AND pv.vendor_id (+)                        = ph.vendor_id
          AND mc.category_id                          = pl.category_id
          AND msi.inventory_item_id                   = pl.item_id  -- Se quito outer join del lado de msi porque siempre debe tener articulo
          AND msi.organization_id                     = 101 -- OMA  -- Se quito outer join del lado de msi porque siempre debe tener articulo
          AND NVL(msi.inventory_item_flag, 'N')       = 'Y'
          AND NVL(pl.attribute15, 'N')                = 'N'
          AND pll.ship_to_organization_id             = mp.organization_id
          AND flv.lookup_type                         = 'XX_WMS_ASN_ORG_ENABLED'
          AND mp.organization_code                    = flv.lookup_code
          AND NVL(flv.enabled_flag, 'N')              = 'Y'
          AND trunc(nvl(flv.end_date_active,sysdate)) >= trunc(sysdate)
          AND pll.po_line_id                          = pl.po_line_id
          AND pl.line_type_id                         = plt.line_type_id
          AND plt.row_id                              = plt_dfv.row_id
          AND NVL(plt_dfv.xx_wms_cloud_enabled, 'N')  = 'Y'
          AND mp.rowid                                = mp_dfv.row_id
          AND ph.authorization_status                 = 'APPROVED'
          --AND ph.closed_code                          = 'OPEN'
          AND mp_dfv.xx_wms_cloud_facility_code IS NOT NULL
          --AND ph.creation_date > TO_DATE('01/04/2019', 'DD/MM/YYYY')
		  AND ((ph.org_id = 824 AND ph.creation_date > TO_DATE('30/06/2019', 'DD/MM/YYYY'))
		      OR (ph.org_id <> 824 AND ph.creation_date > TO_DATE('01/04/2019', 'DD/MM/YYYY'))
			  )
		  AND pl.unit_meas_lookup_code                = muom.unit_of_measure
		  AND muom.language                           = userenv('LANG')
		  AND muom.rowid                              = muom_dfv.row_id
		  -- Agregado al reemplazar vistas --------------------------------------------------------------------------------
        AND ( ( nvl(ph.global_agreement_flag, 'N') = 'Y'
                AND ( ( ph.org_id IN (
            SELECT
                psp.org_id
            FROM
                po_system_parameters psp
        ) )
                      OR ( EXISTS (
            SELECT
                'ENABLED IN CURRENT OU'
            FROM
                po_ga_org_assignments poga
            WHERE
                ph.po_header_id = poga.po_header_id
                AND NVL(poga.enabled_flag, 'N') = 'Y'
                AND ( ( poga.organization_id IN (
                    SELECT
                        psp.org_id
                    FROM
                        po_system_parameters_all psp
                ) )
                      OR ( poga.purchasing_org_id IN (
                    SELECT
                        psp.org_id
                    FROM
                        po_system_parameters_all psp
                ) ) )
        )
                           AND ph.authorization_status = 'APPROVED'
                           AND nvl(ph.closed_code, 'OPEN') <> 'FINALLY CLOSED'
                           AND nvl(ph.cancel_flag, 'N') = 'N'
                           AND nvl(ph.frozen_flag, 'N') = 'N'
                           AND ( trunc(SYSDATE) BETWEEN nvl(trunc(ph.start_date), trunc(SYSDATE) - 1) AND nvl(trunc(ph.end_date
                           ), trunc(SYSDATE) + 1)
                                 OR ( trunc(ph.start_date) IS NOT NULL
                                      AND SYSDATE <= ph.start_date ) )
                           AND trunc(SYSDATE) <= nvl(trunc(pl.expiration_date), trunc(SYSDATE))
                           AND nvl(pl.closed_code, 'OPEN') <> 'FINALLY CLOSED'
                           AND nvl(pl.cancel_flag, 'N') = 'N' ) ) )
              OR ( nvl(ph.global_agreement_flag, 'N') = 'N'
                   AND ( ( pl.org_id IN (
            SELECT
                psp.org_id
            FROM
                po_system_parameters_all psp
        ) )
                         OR EXISTS (
            SELECT
                prl.org_id
            FROM
                po_line_locations_all pll,
                po_requisition_lines_all prl,
                po_system_parameters_all psp
            WHERE
                prl.line_location_id = pll.line_location_id
                AND pll.po_line_id = pl.po_line_id
                AND psp.org_id = prl.org_id
        ) ) ) )

    ORDER BY ph.po_header_id, pl.po_line_id
    ;


BEGIN
  savepoint s_ppal;
  IF p_debug_flag = 'Y' THEN
    xx_debug_pk.force_on
                    (p_output          => 'CONC_LOG'
                    ,p_level           => 1
                    ,p_directory       => NULL
                    ,p_file            => NULL
                    ,p_other_statement => NULL
                    ,p_message_length  => 4000
                    );
  END IF;
  xx_debug_pk.debug('Comienzo');

  -- Busco empresa para WMS
  /*
  l_etapa := 'Busqueda de mapeo de Compania.';
  xx_debug_pk.debug('Busqueda de mapeo de Compania.');
  SELECT NVL(hou_dfv.xx_genera_asn_wms, 'N')
  INTO l_genera_wms_asn
  FROM hr_organization_units          hou
      ,hr_all_organization_units_dfv  hou_dfv
  WHERE hou.row_id = hou_dfv.row_id
  AND hou.organization_id = fnd_global.org_id
  ;

  xx_debug_pk.debug('l_genera_wms_asn = '||l_genera_wms_asn);
  */

  --l_xml_header        := '<?xml version="1.0" encoding="utf-8"?><LgfData><Header><DocumentVersion>8.0.0</DocumentVersion><OriginSystem>R12</OriginSystem><ClientEnvCode>R12</ClientEnvCode><ParentCompanyCode>'||l_company_code||'</ParentCompanyCode><Entity>ib_shipment</Entity><TimeStamp></TimeStamp><MessageId>R12</MessageId></Header>';
  l_ib_shipment_hdr   := '';

  xx_debug_pk.debug('Paso 1');
  l_etapa                  := 'Cursor de cabecera.';
  l_po_header_id_corriente := NULL;
  l_file_opened            := 'N';
  l_cont_lin               := 0;
  l_cabecera_grabada       := 'N';

  FOR r_ppal IN c_ppal
  LOOP
    l_cont_lin := l_cont_lin + 1;

    IF r_ppal.genera_wms_asn = 'N' THEN
      -- La genera en WMS como OC
      l_ListOfIbShipments := '<ListOfPurchaseOrders><purchase_order>';
      l_footer            := '</purchase_order></ListOfPurchaseOrders></LgfData>';
    ELSE
      -- La genera en WMS como ASN
      l_ListOfIbShipments := '<ListOfIbShipments><ib_shipment>';
      l_footer            := '</ib_shipment></ListOfIbShipments></LgfData>';
    END IF; --r_ppal.genera_wms_asn = 'N'

    xx_debug_pk.debug('Paso 2.1 l_cont_lin = '||l_cont_lin);
    xx_debug_pk.debug('Paso 2.2 r_ppal.po_header_id = '||r_ppal.po_header_id);
    xx_debug_pk.debug('Paso 2.3 l_po_header_id_corriente = '||l_po_header_id_corriente);
    IF ((r_ppal.po_header_id <> NVL(l_po_header_id_corriente,0)) OR (l_cont_lin = 1)) THEN
      xx_debug_pk.debug('Paso 2.4');
      l_po_header_id_corriente := r_ppal.po_header_id;
      IF l_file_opened = 'N' THEN
        xx_debug_pk.debug('Paso 2.5');
        l_etapa := 'Apertura de archivo.';
        l_file_name := 'ASNOC'||r_ppal.shipment_nbr_h||TO_CHAR(r_ppal.revision_num_h)||to_char(sysdate, 'YYYYMMDDHH24MISS')||'.txt';
        xx_debug_pk.debug('Paso 2.6 l_file_name = '||l_file_name);
        output_file := utl_file.fopen ('XX_INTEG_CLOUD', l_file_name, 'W', max_linesize);

		IF r_ppal.genera_wms_asn = 'N' THEN
		  -- La genera en WMS como OC
		  l_xml_header := '<?xml version="1.0" encoding="utf-8"?><LgfData><Header><DocumentVersion>8.0.0</DocumentVersion><OriginSystem>R12</OriginSystem><ClientEnvCode>R12</ClientEnvCode><ParentCompanyCode>'||r_ppal.company_code_h||'</ParentCompanyCode><Entity>purchase_order</Entity><TimeStamp></TimeStamp><MessageId>R12</MessageId></Header>';
		ELSE
          -- La genera en WMS como ASN
	      l_xml_header := '<?xml version="1.0" encoding="utf-8"?><LgfData><Header><DocumentVersion>8.0.0</DocumentVersion><OriginSystem>R12</OriginSystem><ClientEnvCode>R12</ClientEnvCode><ParentCompanyCode>'||r_ppal.company_code_h||'</ParentCompanyCode><Entity>ib_shipment</Entity><TimeStamp></TimeStamp><MessageId>R12</MessageId></Header>';
        END IF;	 --r_ppal.genera_wms_asn = 'N'

        utl_file.put(output_file, l_xml_header||l_ListOfIbShipments);
        l_file_opened      := 'Y';
        l_cabecera_grabada := 'N';
      ELSE
        l_etapa := 'Cierre de archivo.';
        xx_debug_pk.debug('Cierre de archivo');
        utl_file.put(output_file, l_footer);
        utl_file.fclose(output_file);

        l_etapa := 'Apertura de archivo siguiente.';
        l_file_name := 'ASNOC'||r_ppal.shipment_nbr_h||TO_CHAR(r_ppal.revision_num_h)||to_char(sysdate, 'YYYYMMDDHH24MISS')||'.txt';
        xx_debug_pk.debug('Paso 2.6 l_file_name = '||l_file_name);
        output_file := utl_file.fopen ('XX_INTEG_CLOUD', l_file_name, 'W', max_linesize);
        utl_file.put(output_file, l_xml_header||l_ListOfIbShipments);
        l_file_opened      := 'Y';
        l_cabecera_grabada := 'N';
      END IF;
    END IF;

    IF l_cabecera_grabada = 'N' THEN
      l_etapa := 'Grabacion de cabecera en archivo.';
	  IF r_ppal.genera_wms_asn = 'N' THEN
	    -- La genera en WMS como OC
	    l_ib_shipment_hdr := '<purchase_order_hdr>';
        xx_debug_pk.debug('Paso 3 po_header_id = '||r_ppal.po_header_id);

        l_ib_shipment_hdr := l_ib_shipment_hdr||'<po_nbr>'||NVL(r_ppal.shipment_nbr_h||TO_CHAR(r_ppal.revision_num_h),'')||'</po_nbr>';
        l_ib_shipment_hdr := l_ib_shipment_hdr||'<facility_code>'||NVL(r_ppal.facility_code_h,'')||'</facility_code>';
        l_ib_shipment_hdr := l_ib_shipment_hdr||'<company_code>'||NVL(r_ppal.company_code_h,'')||'</company_code>';
        l_ib_shipment_hdr := l_ib_shipment_hdr||'<vendor_code>'||NVL(r_ppal.vendor_code_h,'')||'</vendor_code>';
        l_ib_shipment_hdr := l_ib_shipment_hdr||'<action_code>'||NVL(r_ppal.action_code_h,'')||'</action_code>';
	    l_ib_shipment_hdr := l_ib_shipment_hdr||'<ord_date>'||NVL(r_ppal.shipped_date_h,'')||'</ord_date>';
	    ----l_ib_shipment_hdr := l_ib_shipment_hdr||'<trailer_nbr>'||NVL(r_ppal.trailer_nbr,'')||'</trailer_nbr>';
        l_ib_shipment_hdr := l_ib_shipment_hdr||'<ref_nbr>'||NVL(r_ppal.ref_nbr_h,'')||'</ref_nbr>';
        l_ib_shipment_hdr := l_ib_shipment_hdr||'<po_type>'||NVL(r_ppal.shipment_type_h,'')||'</po_type>';
        l_ib_shipment_hdr := l_ib_shipment_hdr||'<delivery_date>'||NVL(r_ppal.shipped_date_h,'')||'</delivery_date>';
	    l_ib_shipment_hdr := l_ib_shipment_hdr||'<dept_code>'||NVL(r_ppal.dept_code_h,'')||'</dept_code>';
	    ----l_ib_shipment_hdr := l_ib_shipment_hdr||'<ship_date>'||NVL(r_ppal.shipped_date_h,'')||'</ship_date>';
	    l_ib_shipment_hdr := l_ib_shipment_hdr||'<cancel_date>'||NVL(r_ppal.shipped_date_h,'')||'</cancel_date>';
        ----l_ib_shipment_hdr := l_ib_shipment_hdr||'<load_nbr>'||NVL(r_ppal.load_nbr_h,'')||'</load_nbr>';
        ----l_ib_shipment_hdr := l_ib_shipment_hdr||'<manifest_nbr>'||NVL(r_ppal.manifest_nbr_h,'')||'</manifest_nbr>';
        ----l_ib_shipment_hdr := l_ib_shipment_hdr||'<trailer_type>'||NVL(r_ppal.trailer_type_h,'')||'</trailer_type>';
        ----l_ib_shipment_hdr := l_ib_shipment_hdr||'<vendor_info>'||NVL(r_ppal.vendor_info_h,'')||'</vendor_info>';
        ----l_ib_shipment_hdr := l_ib_shipment_hdr||'<origin_info>'||NVL(r_ppal.origin_info_h,'')||'</origin_info>';
        ----l_ib_shipment_hdr := l_ib_shipment_hdr||'<origin_code>'||NVL(r_ppal.origin_code_h,'')||'</origin_code>';
        ----l_ib_shipment_hdr := l_ib_shipment_hdr||'<orig_shipped_units>'||NVL(r_ppal.orig_shipped_units_h,'')||'</orig_shipped_units>';
        ----l_ib_shipment_hdr := l_ib_shipment_hdr||'<lock_code>'||NVL(r_ppal.lock_code_h,'')||'</lock_code>';
        l_ib_shipment_hdr := l_ib_shipment_hdr||'<cust_field_1>'||NVL(r_ppal.cust_field_h1,'')||'</cust_field_1>';
        l_ib_shipment_hdr := l_ib_shipment_hdr||'<cust_field_2>'||NVL(r_ppal.cust_field_h2,'')||'</cust_field_2>';
        l_ib_shipment_hdr := l_ib_shipment_hdr||'<cust_field_3>'||NVL(r_ppal.vendor_name_special,'')||'</cust_field_3>';
        l_ib_shipment_hdr := l_ib_shipment_hdr||'<cust_field_4>'||NVL(r_ppal.cust_field_h4,'')||'</cust_field_4>';
        l_ib_shipment_hdr := l_ib_shipment_hdr||'<cust_field_5>'||NVL(r_ppal.cust_field_h5,'')||'</cust_field_5>';
	    l_ib_shipment_hdr := l_ib_shipment_hdr||'<cust_nbr>'||NVL(r_ppal.cust_nbr_h,'')||'</cust_nbr>';
	    l_ib_shipment_hdr := l_ib_shipment_hdr||'<cust_name>'||NVL(r_ppal.cust_name_h,'')||'</cust_name>';
	    l_ib_shipment_hdr := l_ib_shipment_hdr||'<cust_addr>'||NVL(r_ppal.cust_addr_h,'')||'</cust_addr>';
	    l_ib_shipment_hdr := l_ib_shipment_hdr||'<cust_addr2>'||NVL(r_ppal.cust_addr2_h,'')||'</cust_addr2>';
	    l_ib_shipment_hdr := l_ib_shipment_hdr||'<cust_addr3>'||NVL(r_ppal.cust_addr3_h,'')||'</cust_addr3>';
	    l_ib_shipment_hdr := l_ib_shipment_hdr||'<rma_nbr>'||NVL(r_ppal.rma_nbr_h,'')||'</rma_nbr>';
        l_ib_shipment_hdr := l_ib_shipment_hdr||'<sold_to_legal_name>'||NVL(r_ppal.sold_to_legal_name_h,'')||'</sold_to_legal_name>';
        ----l_ib_shipment_hdr := l_ib_shipment_hdr||'<shipped_date>'||NVL(r_ppal.shipped_date_h,'')||'</shipped_date>';
        ----l_ib_shipment_hdr := l_ib_shipment_hdr||'<orig_shipped_lpns>'||NVL(r_ppal.orig_shipped_lpns_h,'')||'</orig_shipped_lpns>';
        l_ib_shipment_hdr := l_ib_shipment_hdr||'</purchase_order_hdr>';
      ELSE
	    -- La genera en WMS como ASN
        l_ib_shipment_hdr := '<ib_shipment_hdr>';

        xx_debug_pk.debug('Paso 3 po_header_id = '||r_ppal.po_header_id);

        l_ib_shipment_hdr := l_ib_shipment_hdr||'<shipment_nbr>'||NVL(r_ppal.shipment_nbr_h||TO_CHAR(r_ppal.revision_num_h),'')||'</shipment_nbr>';
        l_ib_shipment_hdr := l_ib_shipment_hdr||'<facility_code>'||NVL(r_ppal.facility_code_h,'')||'</facility_code>';
        l_ib_shipment_hdr := l_ib_shipment_hdr||'<company_code>'||NVL(r_ppal.company_code_h,'')||'</company_code>';
	    l_ib_shipment_hdr := l_ib_shipment_hdr||'<trailer_nbr>'||NVL(r_ppal.trailer_nbr,'')||'</trailer_nbr>';
        l_ib_shipment_hdr := l_ib_shipment_hdr||'<action_code>'||NVL(r_ppal.action_code_h,'')||'</action_code>';
        l_ib_shipment_hdr := l_ib_shipment_hdr||'<ref_nbr>'||NVL(r_ppal.ref_nbr_h,'')||'</ref_nbr>';
        l_ib_shipment_hdr := l_ib_shipment_hdr||'<shipment_type>'||NVL(r_ppal.shipment_type_h,'')||'</shipment_type>';
        l_ib_shipment_hdr := l_ib_shipment_hdr||'<load_nbr>'||NVL(r_ppal.load_nbr_h,'')||'</load_nbr>';
        l_ib_shipment_hdr := l_ib_shipment_hdr||'<manifest_nbr>'||NVL(r_ppal.manifest_nbr_h,'')||'</manifest_nbr>';
        l_ib_shipment_hdr := l_ib_shipment_hdr||'<trailer_type>'||NVL(r_ppal.trailer_type_h,'')||'</trailer_type>';
        l_ib_shipment_hdr := l_ib_shipment_hdr||'<vendor_info>'||NVL(r_ppal.vendor_info_h,'')||'</vendor_info>';
        l_ib_shipment_hdr := l_ib_shipment_hdr||'<origin_info>'||NVL(r_ppal.origin_info_h,'')||'</origin_info>';
        l_ib_shipment_hdr := l_ib_shipment_hdr||'<origin_code>'||NVL(r_ppal.origin_code_h,'')||'</origin_code>';
        l_ib_shipment_hdr := l_ib_shipment_hdr||'<orig_shipped_units>'||NVL(r_ppal.orig_shipped_units_h,'')||'</orig_shipped_units>';
        l_ib_shipment_hdr := l_ib_shipment_hdr||'<lock_code>'||NVL(r_ppal.lock_code_h,'')||'</lock_code>';
        l_ib_shipment_hdr := l_ib_shipment_hdr||'<shipped_date>'||NVL(r_ppal.shipped_date_h,'')||'</shipped_date>';
        l_ib_shipment_hdr := l_ib_shipment_hdr||'<orig_shipped_lpns>'||NVL(r_ppal.orig_shipped_lpns_h,'')||'</orig_shipped_lpns>';
        l_ib_shipment_hdr := l_ib_shipment_hdr||'<cust_field_1>'||NVL(r_ppal.cust_field_h1,'')||'</cust_field_1>';
        l_ib_shipment_hdr := l_ib_shipment_hdr||'<cust_field_2>'||NVL(r_ppal.cust_field_h2,'')||'</cust_field_2>';
        l_ib_shipment_hdr := l_ib_shipment_hdr||'<cust_field_3>'||NVL(r_ppal.cust_field_h3,'')||'</cust_field_3>';
        l_ib_shipment_hdr := l_ib_shipment_hdr||'<cust_field_4>'||NVL(r_ppal.cust_field_h4,'')||'</cust_field_4>';
        l_ib_shipment_hdr := l_ib_shipment_hdr||'<cust_field_5>'||NVL(r_ppal.cust_field_h5,'')||'</cust_field_5>';
        l_ib_shipment_hdr := l_ib_shipment_hdr||'<sold_to_legal_name>'||NVL(r_ppal.sold_to_legal_name_h,'')||'</sold_to_legal_name>';
        l_ib_shipment_hdr := l_ib_shipment_hdr||'</ib_shipment_hdr>';

	  END IF;  --r_ppal.genera_wms_asn = 'N'

      utl_file.put(output_file, l_ib_shipment_hdr);
      l_cabecera_grabada := 'Y';
    END IF;  --l_cabecera_grabada = 'N'

      l_ib_shipment_dtl := '';
      l_etapa := 'Grabacion de lineas en archivo.';
      xx_debug_pk.debug('Paso 4');

      IF r_ppal.genera_wms_asn = 'N' THEN
        -- La genera en WMS como OC
       l_ib_shipment_dtl := '<purchase_order_dtl>';

       l_ib_shipment_dtl := l_ib_shipment_dtl||'<seq_nbr>'||NVL(r_ppal.seq_nbr_l,'')||'</seq_nbr>';
       l_ib_shipment_dtl := l_ib_shipment_dtl||'<action_code>'||NVL(r_ppal.action_code_l,'')||'</action_code>';
       l_ib_shipment_dtl := l_ib_shipment_dtl||'<item_alternate_code>'||NVL(r_ppal.item_alternate_code_l,'')||'</item_alternate_code>';
       ----l_ib_shipment_dtl := l_ib_shipment_dtl||'<lpn_nbr>'||NVL(r_ppal.lpn_nbr_l,'')||'</lpn_nbr>';
       ----l_ib_shipment_dtl := l_ib_shipment_dtl||'<lpn_weight>'||NVL(r_ppal.lpn_weight_l,'')||'</lpn_weight>';
       ----l_ib_shipment_dtl := l_ib_shipment_dtl||'<lpn_volume>'||NVL(r_ppal.lpn_volume_l,'')||'</lpn_volume>';
       l_ib_shipment_dtl := l_ib_shipment_dtl||'<item_part_a>'||NVL(r_ppal.item_part_a_l,'')||'</item_part_a>';
       l_ib_shipment_dtl := l_ib_shipment_dtl||'<item_part_b>'||NVL(r_ppal.item_part_b_l,'')||'</item_part_b>';
       l_ib_shipment_dtl := l_ib_shipment_dtl||'<item_part_c>'||NVL(r_ppal.item_part_c_l,'')||'</item_part_c>';
       l_ib_shipment_dtl := l_ib_shipment_dtl||'<item_part_d>'||NVL(r_ppal.item_part_d_l,'')||'</item_part_d>';
       l_ib_shipment_dtl := l_ib_shipment_dtl||'<item_part_e>'||NVL(r_ppal.item_part_e_l,'')||'</item_part_e>';
       l_ib_shipment_dtl := l_ib_shipment_dtl||'<item_part_f>'||NVL(r_ppal.item_part_f_l,'')||'</item_part_f>';
       l_ib_shipment_dtl := l_ib_shipment_dtl||'<pre_pack_code>'||NVL(r_ppal.pre_pack_code_l,'')||'</pre_pack_code>';
       l_ib_shipment_dtl := l_ib_shipment_dtl||'<pre_pack_ratio>'||NVL(r_ppal.pre_pack_ratio_l,'')||'</pre_pack_ratio>';
       l_ib_shipment_dtl := l_ib_shipment_dtl||'<pre_pack_total_units>'||NVL(r_ppal.pre_pack_total_units_l,'')||'</pre_pack_total_units>';
       l_ib_shipment_dtl := l_ib_shipment_dtl||'<ord_qty>'||NVL(r_ppal.shipped_qty_l,'')||'</ord_qty>';
	    l_ib_shipment_dtl := l_ib_shipment_dtl||'<unit_cost>'||NVL(r_ppal.unit_cost_l,'')||'</unit_cost>';
	    l_ib_shipment_dtl := l_ib_shipment_dtl||'<vendor_item_code>'||NVL(r_ppal.vendor_item_code_l,'')||'</vendor_item_code>';
	    l_ib_shipment_dtl := l_ib_shipment_dtl||'<internal_misc_n1>'||NVL(r_ppal.internal_misc_n1_l,'')||'</internal_misc_n1>';
	    l_ib_shipment_dtl := l_ib_shipment_dtl||'<internal_misc_a1>'||NVL(r_ppal.internal_misc_a1_l,'')||'</internal_misc_a1>';
	    l_ib_shipment_dtl := l_ib_shipment_dtl||'<unit_retail>'||NVL(r_ppal.unit_retail_l,'')||'</unit_retail>';
       l_ib_shipment_dtl := l_ib_shipment_dtl||'<cust_field_1>'||NVL(r_ppal.cust_field_1_l,'')||'</cust_field_1>';
       l_ib_shipment_dtl := l_ib_shipment_dtl||'<cust_field_2>'||NVL(r_ppal.cust_field_2_l,'')||'</cust_field_2>';
       l_ib_shipment_dtl := l_ib_shipment_dtl||'<cust_field_3>'||NVL(r_ppal.cust_field_3_l,'')||'</cust_field_3>';
       l_ib_shipment_dtl := l_ib_shipment_dtl||'<cust_field_4>'||NVL(r_ppal.cust_field_4_l,'')||'</cust_field_4>';
       l_ib_shipment_dtl := l_ib_shipment_dtl||'<cust_field_5>'||NVL(r_ppal.cust_field_5_l,'')||'</cust_field_5>';
       l_ib_shipment_dtl := l_ib_shipment_dtl||'<pre_pack_ratio_seq>'||NVL(r_ppal.pre_pack_ratio_seq_l,'')||'</pre_pack_ratio_seq>';
       l_ib_shipment_dtl := l_ib_shipment_dtl||'<invn_attr_a>'||NVL(r_ppal.invn_attr_a_l,'')||'</invn_attr_a>';
       l_ib_shipment_dtl := l_ib_shipment_dtl||'<invn_attr_b>'||NVL(r_ppal.invn_attr_b_l,'')||'</invn_attr_b>';
       l_ib_shipment_dtl := l_ib_shipment_dtl||'<invn_attr_c>'||NVL(r_ppal.invn_attr_c_l,'')||'</invn_attr_c>';
       l_ib_shipment_dtl := l_ib_shipment_dtl||'<invn_attr_d>'||NVL(r_ppal.invn_attr_d_l,'')||'</invn_attr_d>';
       ----l_ib_shipment_dtl := l_ib_shipment_dtl||'<priority_date>'||NVL(r_ppal.priority_date_l,'')||'</priority_date>';
       ----l_ib_shipment_dtl := l_ib_shipment_dtl||'<po_nbr>'||NVL(r_ppal.po_nbr_l,'')||'</po_nbr>';
       ----l_ib_shipment_dtl := l_ib_shipment_dtl||'<pallet_nbr>'||NVL(r_ppal.pallet_nbr_l,'')||'</pallet_nbr>';
       ----l_ib_shipment_dtl := l_ib_shipment_dtl||'<putaway_type>'||NVL(r_ppal.putaway_type_l,'')||'</putaway_type>';
       ----l_ib_shipment_dtl := l_ib_shipment_dtl||'<expiry_date>'||NVL(r_ppal.expiry_date_l,'')||'</expiry_date>';
       ----l_ib_shipment_dtl := l_ib_shipment_dtl||'<batch_nbr>'||NVL(r_ppal.batch_nbr_l,'')||'</batch_nbr>';
       ----l_ib_shipment_dtl := l_ib_shipment_dtl||'<recv_xdock_facility_code>'||NVL(r_ppal.recv_xdock_facility_code_l,'')||'</recv_xdock_facility_code>';
       ----l_ib_shipment_dtl := l_ib_shipment_dtl||'<lpn_is_physical_pallet_flg>'||NVL(r_ppal.lpn_is_physical_pallet_flg_l,'')||'</lpn_is_physical_pallet_flg>';
       ----l_ib_shipment_dtl := l_ib_shipment_dtl||'<po_seq_nbr>'||NVL(r_ppal.po_seq_nbr_l,'')||'</po_seq_nbr>';
       ----l_ib_shipment_dtl := l_ib_shipment_dtl||'<lpn_lock_code>'||NVL(r_ppal.lpn_lock_code_l,'')||'</lpn_lock_code>';
	    l_ib_shipment_dtl := l_ib_shipment_dtl||'<line_schedule_nbrs>'||NVL(r_ppal.line_schedule_nbrs_l,'')||'</line_schedule_nbrs>';
        l_ib_shipment_dtl := l_ib_shipment_dtl||'</purchase_order_dtl>';
      ELSE
        -- La genera en WMS como ASN
        l_ib_shipment_dtl := '<ib_shipment_dtl>';

        l_ib_shipment_dtl := l_ib_shipment_dtl||'<seq_nbr>'||NVL(r_ppal.seq_nbr_l,'')||'</seq_nbr>';
        l_ib_shipment_dtl := l_ib_shipment_dtl||'<action_code>'||NVL(r_ppal.action_code_l,'')||'</action_code>';
        l_ib_shipment_dtl := l_ib_shipment_dtl||'<lpn_nbr>'||NVL(r_ppal.lpn_nbr_l,'')||'</lpn_nbr>';
        l_ib_shipment_dtl := l_ib_shipment_dtl||'<lpn_weight>'||NVL(r_ppal.lpn_weight_l,'')||'</lpn_weight>';
        l_ib_shipment_dtl := l_ib_shipment_dtl||'<lpn_volume>'||NVL(r_ppal.lpn_volume_l,'')||'</lpn_volume>';
        l_ib_shipment_dtl := l_ib_shipment_dtl||'<item_alternate_code>'||NVL(r_ppal.item_alternate_code_l,'')||'</item_alternate_code>';
        l_ib_shipment_dtl := l_ib_shipment_dtl||'<item_part_a>'||NVL(r_ppal.item_part_a_l,'')||'</item_part_a>';
        l_ib_shipment_dtl := l_ib_shipment_dtl||'<item_part_b>'||NVL(r_ppal.item_part_b_l,'')||'</item_part_b>';
        l_ib_shipment_dtl := l_ib_shipment_dtl||'<item_part_c>'||NVL(r_ppal.item_part_c_l,'')||'</item_part_c>';
        l_ib_shipment_dtl := l_ib_shipment_dtl||'<item_part_d>'||NVL(r_ppal.item_part_d_l,'')||'</item_part_d>';
        l_ib_shipment_dtl := l_ib_shipment_dtl||'<item_part_e>'||NVL(r_ppal.item_part_e_l,'')||'</item_part_e>';
        l_ib_shipment_dtl := l_ib_shipment_dtl||'<item_part_f>'||NVL(r_ppal.item_part_f_l,'')||'</item_part_f>';
        l_ib_shipment_dtl := l_ib_shipment_dtl||'<pre_pack_code>'||NVL(r_ppal.pre_pack_code_l,'')||'</pre_pack_code>';
        l_ib_shipment_dtl := l_ib_shipment_dtl||'<pre_pack_ratio>'||NVL(r_ppal.pre_pack_ratio_l,'')||'</pre_pack_ratio>';
        l_ib_shipment_dtl := l_ib_shipment_dtl||'<pre_pack_total_units>'||NVL(r_ppal.pre_pack_total_units_l,'')||'</pre_pack_total_units>';
        l_ib_shipment_dtl := l_ib_shipment_dtl||'<invn_attr_a>'||NVL(r_ppal.invn_attr_a_l,'')||'</invn_attr_a>';
        l_ib_shipment_dtl := l_ib_shipment_dtl||'<invn_attr_b>'||NVL(r_ppal.invn_attr_b_l,'')||'</invn_attr_b>';
        l_ib_shipment_dtl := l_ib_shipment_dtl||'<invn_attr_c>'||NVL(r_ppal.invn_attr_c_l,'')||'</invn_attr_c>';
        l_ib_shipment_dtl := l_ib_shipment_dtl||'<invn_attr_d>'||NVL(r_ppal.invn_attr_d_l,'')||'</invn_attr_d>';
        l_ib_shipment_dtl := l_ib_shipment_dtl||'<shipped_qty>'||NVL(r_ppal.shipped_qty_l,'')||'</shipped_qty>';
        l_ib_shipment_dtl := l_ib_shipment_dtl||'<priority_date>'||NVL(r_ppal.priority_date_l,'')||'</priority_date>';
        l_ib_shipment_dtl := l_ib_shipment_dtl||'<po_nbr>'||NVL(r_ppal.po_nbr_l,'')||'</po_nbr>';
        l_ib_shipment_dtl := l_ib_shipment_dtl||'<pallet_nbr>'||NVL(r_ppal.pallet_nbr_l,'')||'</pallet_nbr>';
        l_ib_shipment_dtl := l_ib_shipment_dtl||'<putaway_type>'||NVL(r_ppal.putaway_type_l,'')||'</putaway_type>';
        l_ib_shipment_dtl := l_ib_shipment_dtl||'<expiry_date>'||NVL(r_ppal.expiry_date_l,'')||'</expiry_date>';
        l_ib_shipment_dtl := l_ib_shipment_dtl||'<batch_nbr>'||NVL(r_ppal.batch_nbr_l,'')||'</batch_nbr>';
        l_ib_shipment_dtl := l_ib_shipment_dtl||'<recv_xdock_facility_code>'||NVL(r_ppal.recv_xdock_facility_code_l,'')||'</recv_xdock_facility_code>';
        l_ib_shipment_dtl := l_ib_shipment_dtl||'<cust_field_1>'||NVL(r_ppal.cust_field_1_l,'')||'</cust_field_1>';
        l_ib_shipment_dtl := l_ib_shipment_dtl||'<cust_field_2>'||NVL(r_ppal.cust_field_2_l,'')||'</cust_field_2>';
        l_ib_shipment_dtl := l_ib_shipment_dtl||'<cust_field_3>'||NVL(r_ppal.cust_field_3_l,'')||'</cust_field_3>';
        l_ib_shipment_dtl := l_ib_shipment_dtl||'<cust_field_4>'||NVL(r_ppal.cust_field_4_l,'')||'</cust_field_4>';
        l_ib_shipment_dtl := l_ib_shipment_dtl||'<cust_field_5>'||NVL(r_ppal.cust_field_5_l,'')||'</cust_field_5>';
        l_ib_shipment_dtl := l_ib_shipment_dtl||'<lpn_is_physical_pallet_flg>'||NVL(r_ppal.lpn_is_physical_pallet_flg_l,'')||'</lpn_is_physical_pallet_flg>';
        l_ib_shipment_dtl := l_ib_shipment_dtl||'<po_seq_nbr>'||NVL(r_ppal.po_seq_nbr_l,'')||'</po_seq_nbr>';
        l_ib_shipment_dtl := l_ib_shipment_dtl||'<lpn_lock_code>'||NVL(r_ppal.lpn_lock_code_l,'')||'</lpn_lock_code>';
        l_ib_shipment_dtl := l_ib_shipment_dtl||'<pre_pack_ratio_seq>'||NVL(r_ppal.pre_pack_ratio_seq_l,'')||'</pre_pack_ratio_seq>';

        l_ib_shipment_dtl := l_ib_shipment_dtl||'</ib_shipment_dtl>';
      END IF;  --r_ppal.genera_wms_asn = 'N'

      utl_file.put(output_file, l_ib_shipment_dtl);

      l_etapa := 'Actualizo linea OC como enviada.';
      xx_debug_pk.debug('Paso 5');
      UPDATE po_lines_all
      SET attribute15 = 'Y'
      WHERE po_header_id = r_ppal.po_header_id
      AND   po_line_id   = r_ppal.po_line_id
      ;

      xx_debug_pk.debug('Paso 6');
  END LOOP; --r_ppal

  IF l_file_opened = 'Y' THEN
    l_etapa := 'Cierre de archivo.';
    xx_debug_pk.debug('Cierre de archivo final');
    utl_file.put(output_file, l_footer);
    utl_file.fclose(output_file);
  END IF;

  xx_debug_pk.debug('Paso 7');
  COMMIT;
  --FND_FILE.Put_Line( FND_FILE.OUTPUT, 'CARGA DE ACTIVOS DE UN LIBRO A OTRO:');
  --FND_FILE.Put_Line( FND_FILE.OUTPUT, '------------------------------------------------------------------------------------');
  --FND_FILE.Put_Line( FND_FILE.OUTPUT, '');
  --FND_FILE.Put_Line( FND_FILE.OUTPUT, 'Cant. Procesados OK = '||v_cont_procesados_ok);
  --FND_FILE.Put_Line( FND_FILE.OUTPUT, 'Cant. Procesados Mal = '||v_cont_procesados_mal);

  xx_debug_pk.debug('Fin');

  retcode := 0;  -- Termina OK
EXCEPTION
  WHEN OTHERS THEN
    ROLLBACK TO s_ppal;
    xx_debug_pk.debug('Error inesperado durante '||l_etapa||' - '||SQLERRM);
    retcode := 2; -- Termina con error (rojo)

END asn_file_gen_oc;



/*=========================================================================+
|                                                                          |
| Public Function                                                          |
|    transf_organizaciones                                                 |
|                                                                          |
| Description                                                              |
|    Transferencia entre organizaciones (Se invoca desde asn_file_gen_tm). |
|                                                                          |
| Parameters                                                               |
| P_MESG_ERROR          OUT    varchar2                                    |
+=========================================================================*/
FUNCTION transf_organizaciones(p_organization_id_orig        IN   NUMBER
                              ,p_subinv_orig                 IN   VARCHAR2
							  ,p_inventory_item_id           IN   NUMBER
							  ,p_primary_qty                 IN   NUMBER
							  ,p_secondary_qty               IN   NUMBER
							  ,p_primary_uom_code            IN   VARCHAR2
							  ,p_secondary_uom_code          IN   VARCHAR2
							  ,p_lot_control_code            IN   VARCHAR2
							  ,p_lot_number                  IN   VARCHAR2
							  ,p_parent_lot_number           IN   VARCHAR2
							  ,p_transaction_source_type_id  IN   NUMBER
                              ,p_mesg_error                  OUT  VARCHAR2
                              ) RETURN VARCHAR2
IS
  l_encabezado                    VARCHAR2(30) := 'TRANSF_ORGANIZACIONES - ';
  l_etapa                         VARCHAR2(200);
  l_child_lot_flag                VARCHAR2(10);
  l_lot_control_code              NUMBER;
  l_parent_child_generation_flag  VARCHAR2(10);
  l_inventory_item_id             NUMBER;
  l_organiz_dest                  VARCHAR2(50);
  l_organiz_dest_id               NUMBER;
  l_subinv_dest                   VARCHAR2(50);
  l_transaction_interface_id      NUMBER;
  l_error_trans_manager           VARCHAR2(500);
  l_return_value                  NUMBER;
  l_pt_return_status              VARCHAR2 (10);
  l_msg_idx_cnt                   NUMBER;
  l_pt_msg_data                   VARCHAR2 (4000);
  l_trans_count                   NUMBER;
  l_subinv_orig_usa_localiz       VARCHAR2(1);
  l_locator_id_orig               NUMBER;

BEGIN
  xx_debug_pk.debug(l_encabezado||'Comienzo.');

  l_etapa := 'Busco organizacion y subinventario destino.';
  xx_debug_pk.debug(l_encabezado||l_etapa);
  SELECT mp_dfv.xx_org_dest_transf_organiz_tm
        ,mp2.organization_id
  INTO l_organiz_dest
      ,l_organiz_dest_id
  FROM mtl_parameters       mp
      ,mtl_parameters_dfv   mp_dfv
      ,mtl_parameters       mp2
  WHERE mp.rowid              = mp_dfv.row_id
  AND   mp2.organization_code = mp_dfv.xx_org_dest_transf_organiz_tm
  AND   mp.organization_id    = p_organization_id_orig
  ;

  SELECT msi_dfv.xx_subinv_dest_transf_org_tm
  INTO l_subinv_dest
  FROM mtl_secondary_inventories       msi
      ,mtl_secondary_inventories_dfv   msi_dfv
  WHERE msi.rowid = msi_dfv.row_id
  AND msi.organization_id = p_organization_id_orig
  AND msi.secondary_inventory_name = p_subinv_orig
  ;

  l_etapa := 'Busco si el subinventario origen maneja localizador.';
  xx_debug_pk.debug(l_encabezado||l_etapa);
  SELECT DECODE(msi.locator_type, 1, 'N', 'Y')
  INTO l_subinv_orig_usa_localiz
  FROM mtl_secondary_inventories_fk_v  msi
  WHERE secondary_inventory_name = p_subinv_orig
  AND organization_id = p_organization_id_orig
  ;
  xx_debug_pk.debug(l_encabezado||'Subinventario origen = '||p_subinv_orig);

  IF NVL(l_subinv_orig_usa_localiz, 'N') = 'Y' THEN
    l_etapa := 'Busco el localizador origen.';
    xx_debug_pk.debug(l_encabezado||l_etapa);
    SELECT inventory_location_id
    INTO l_locator_id_orig
    FROM MTL_ITEM_LOCATIONS
    WHERE organization_id = p_organization_id_orig
    AND subinventory_code = p_subinv_orig
    ;
	  xx_debug_pk.debug(l_encabezado||'Locator origen = '||l_locator_id_orig);
  ELSE
    l_locator_id_orig := NULL;
  END IF;


  l_etapa := 'Grabacion en tabla mtl_transactions_interface.';
  xx_debug_pk.debug(l_encabezado||l_etapa);
  l_transaction_interface_id := mtl_material_transactions_s.NEXTVAL;
  INSERT INTO mtl_transactions_interface (transaction_interface_id,
                                          transaction_header_id,
                                          inventory_item_id,
                                          source_code,
                                          source_header_id,
                                          source_line_id,
                                          process_flag,
                                          transaction_mode,
                                          transaction_quantity,
										  primary_quantity,
										  secondary_transaction_quantity,
                                          organization_id,
                                          subinventory_code,----  subinventario origen
                                          locator_id,
                                          transfer_organization,
                                          transfer_subinventory,----  subinventario destino
                                          --transfer_locator,
                                          transaction_type_id,
                                          transaction_date,
                                          transaction_uom,
										  secondary_uom_code,
                                          created_by,
                                          creation_date,
                                          last_updated_by,
                                          last_update_date,
                                          transaction_reference,
										  lock_flag,
										  transaction_action_id,
										  transaction_source_type_id)
             VALUES (
                       l_transaction_interface_id             --transaction_interface_id
                       ,l_transaction_interface_id            --transaction_header_id
                       ,p_inventory_item_id                   --inventory_item_id
                       ,'WMS_ORGANIZ_TRANSF'                  --source_code
                       ,l_transaction_interface_id            --source_header_id
                       ,l_transaction_interface_id            --source_line_id
                       ,1                                     --process_flag
                       ,3                                     --transaction_mode  para que lo ejecute el transaction manager polling process (Interface de transacción de proceso)
                       ,p_primary_qty                         --transaction_quantity
					   ,p_primary_qty                         --primary_quantity
					   ,p_secondary_qty                       --secondary_transaction_quantity
                       ,p_organization_id_orig                --organization_id  Organizacion origen
                       ,p_subinv_orig                         --subinventory_code Subinventario origen
                       ,l_locator_id_orig                     --locator_id  localizador origen
                       ,l_organiz_dest_id                     --transfer_organization
                       ,l_subinv_dest                         --transfer_subinventory  subinventario destino
                       --,l_locator_id_dest                     --transfer_locator    localizador destino
                       ,2568                                  --transaction_type_id  (Direct Org Transfer. Sale de tabla mtl_transaction_types) Transferencia Directa TOALLITAS
                       ,SYSDATE                               --transaction_date
                       ,p_primary_uom_code                    --transaction_uom
					   ,p_secondary_uom_code                  --secondary_uom_code
                       ,FND_GLOBAL.user_id                    --created_by
                       ,SYSDATE                               --creation_date
                       ,FND_GLOBAL.user_id                    --last_updated_by
                       ,SYSDATE                               --last_update_date
                       ,'Transferencia entre organizaciones por envio TM a WMS'     --transaction_reference
					   ,2                                     --lock_flag
					   ,3                                     --transaction_action_id
					   ,p_transaction_source_type_id          --transaction_source_type_id
		   );


  IF p_lot_control_code = 2 THEN
    l_etapa := 'Insercion en tablas de interfaz lote.';
    xx_debug_pk.debug(l_encabezado||l_etapa);
    INSERT INTO MTL_TRANSACTION_LOTS_INTERFACE (transaction_interface_id
                                               ,last_update_date
                                               ,last_updated_by
                                               ,creation_date
                                               ,created_by
                                               ,lot_number
 									           ,parent_lot_number
                                               ,transaction_quantity
											   ,primary_quantity
											   ,secondary_transaction_quantity
                                               )
    VALUES (l_transaction_interface_id       --transaction_interface_id
           ,SYSDATE                          --last_update_date
           ,FND_GLOBAL.user_id               --last_updated_by
           ,SYSDATE                          --creation_date
           ,FND_GLOBAL.user_id               --created_by
           ,p_lot_number                     --lot_number
 	       ,p_parent_lot_number              --parent_lot_number
           ,p_primary_qty                    --transaction_quantity
		   ,p_primary_qty                    --primary_quantity
		   ,p_secondary_qty                  --secondary_transaction_quantity
           );

  END IF;

  COMMIT;
/*
  l_etapa := 'Llamo al Inventory Transaction Manager para la transaccion.';
  xx_debug_pk.debug(l_encabezado||l_etapa,'1');

  l_return_value := inv_txn_manager_pub.process_transactions (p_api_version      => 1.0,
                                                              p_init_msg_list    => Fnd_Api.g_true,
															  p_commit           => Fnd_Api.g_false,
															  p_validation_level => Fnd_Api.g_valid_level_full,
                                                              x_return_status    => l_pt_return_status,
                                                              x_msg_count        => l_msg_idx_cnt,
                                                              x_msg_data         => l_pt_msg_data,
                                                              x_trans_count      => l_trans_count,
                                                              p_table            => 1,
                                                              p_header_id        => l_transaction_interface_id
                                                             );
   l_etapa := 'Respuesta de la API - '||l_pt_return_status;
   xx_debug_pk.debug(l_encabezado||l_etapa,'1');
   xx_debug_pk.debug(l_encabezado||' l_return_value = '||l_return_value,'1');
   xx_debug_pk.debug(l_encabezado||' l_msg_idx_cnt = '||l_msg_idx_cnt,'1');
   xx_debug_pk.debug(l_encabezado||' l_pt_msg_data = '||l_pt_msg_data,'1');
   xx_debug_pk.debug(l_encabezado||' l_trans_count = '||l_trans_count,'1');

   IF NVL (l_pt_return_status, 'E') = 'E' THEN
     l_etapa := 'Busco error en tabla de interfaz mtl_transactions_interface.';
	 xx_debug_pk.debug(l_encabezado||l_etapa,'1');
     SELECT error_explanation
     INTO l_error_trans_manager
     FROM mtl_transactions_interface
     WHERE transaction_interface_id = l_transaction_interface_id
	 ;

     xx_debug_pk.debug(l_encabezado||l_etapa||' - '||l_error_trans_manager,'1');
	 p_mesg_error := l_encabezado||l_etapa||' - '||l_error_trans_manager;
	 RETURN 'E';
   END IF;
*/

  xx_debug_pk.debug(l_encabezado||'Fin.');
  p_mesg_error := NULL;
  RETURN 'S';

EXCEPTION
  WHEN OTHERS THEN
    xx_debug_pk.debug(l_encabezado||l_etapa||' - '||sqlerrm,'1');
    p_mesg_error := l_etapa||' - '||SQLERRM;
    RETURN 'E';

END transf_organizaciones;



/*=========================================================================+
|                                                                          |
| Public Function                                                          |
|    asn_file_gen_tm                                                       |
|                                                                          |
| Description                                                              |
|    Proceso para cargar generar archivo de interfaz de LPN desde          |
|    transacciones de material                                             |
|                                                                          |
+=========================================================================*/
PROCEDURE asn_file_gen_tm(errbuf                  OUT     VARCHAR2
                         ,retcode                 OUT     NUMBER
                         ,p_transaction_id        IN      NUMBER
                         ,p_debug_flag            IN      VARCHAR2
                         )
IS

  l_company_code                 VARCHAR2(100);
  l_xml_header                   VARCHAR2(4000);
  l_footer                       VARCHAR2(4000);
  l_ib_shipment_hdr              VARCHAR2(4000);
  l_etapa                        VARCHAR2(200);
  l_archivo_creado               VARCHAR2(1);
  output_file                    utl_file.file_type;
  max_linesize                   NUMBER := 32000;
  l_file_name                    VARCHAR2(60);
  l_mesg_error                   VARCHAR2(1000);
  l_resp_transf                  VARCHAR2(1);
  l_cont_error_transferencias    NUMBER := 0;


  CURSOR c_ppal IS
  SELECT mmt.transaction_id
        ,mtlv.lot_number                       lpn_nbr
        ,mtlv.secondary_transaction_quantity   qty
		,mtlv.transaction_quantity             primary_transaction_quantity
	    --,l_company_code                        company_code
		,mp.organization_code                  facility_code
		,msi.segment1                          item_barcode
		,'false'                               xdock_lpn_flg
		,mtlv.parent_lot_number                batch_number
		,'LC'                                  lock_code
		,mmt.organization_id
		,mmt.subinventory_code
		,msi.inventory_item_id
		,msi.primary_uom_code
		,msi.secondary_uom_code
		,msi.lot_control_code
		,mmt.transaction_source_type_id
  FROM mtl_material_transactions          mmt
      ,mtl_material_transactions_dfv    mmt_dfv
      ,mtl_system_items                 msi
      ,mtl_parameters                   mp
      ,fnd_lookup_values_vl             flv
      ,mtl_transaction_types            mtt
      ,mtl_transaction_types_dfv        mtt_dfv
      ,mtl_transaction_lot_numbers      mtln
	  ,mtl_transaction_lot_val_v        mtlv
  WHERE mmt.inventory_item_id                  = msi.inventory_item_id
  AND   mmt.organization_id                    = msi.organization_id
  AND   mmt.organization_id                    = mp.organization_id
  AND   mmt.transaction_id                     = NVL(p_transaction_id, mmt.transaction_id)
  AND   mmt.rowid                              = mmt_dfv.row_id
  AND   NVL(mmt_dfv.xx_enviado_wms, 'N')       = 'N'
  AND   flv.lookup_type                        = 'XX_WMS_ASN_ORG_ENABLED'
  AND   mp.organization_code                   = flv.lookup_code
  AND   NVL(flv.enabled_flag, 'N')             = 'Y'
  AND   trunc(nvl(flv.end_date_active,sysdate)) >= trunc(sysdate)
  AND   mmt.transaction_type_id                = mtt.transaction_type_id
  AND   mtt.rowid                              = mtt_dfv.row_id
  AND   NVL(mtt_dfv.xx_wms_cloud_enabled, 'N') = 'Y'
  AND   mmt.transaction_id                     = mtln.transaction_id
  --AND   mmt.creation_date > TO_DATE('01/05/2019', 'DD/MM/YYYY')
  AND   mmt.creation_date > TO_DATE('03/11/2019', 'DD/MM/YYYY')
  AND   mtlv.transaction_id                    = mmt.transaction_id
  AND   mtlv.inventory_item_id                 = msi.inventory_item_id
  AND   mtlv.organization_id                   = msi.organization_id
  AND   mtlv.parent_lot_number                 IS NOT NULL
  ;


BEGIN
  IF p_debug_flag = 'Y' THEN
    xx_debug_pk.force_on
                      (p_output          => 'CONC_LOG'
                      ,p_level           => 1
                      ,p_directory       => NULL
                      ,p_file            => NULL
                      ,p_other_statement => NULL
                      ,p_message_length  => 4000
                      );
  END IF;

  xx_debug_pk.debug('Comienzo');

  -- Busco empresa para WMS
  /*
  l_etapa := 'Busqueda de mapeo de Compania.';
  xx_debug_pk.debug('Busqueda de mapeo de Compania.');
  SELECT hou_dfv.xx_wms_company_code
  INTO l_company_code
  FROM hr_organization_units          hou
      ,hr_all_organization_units_dfv  hou_dfv
  WHERE hou.row_id = hou_dfv.row_id
  AND hou.organization_id = fnd_global.org_id
  ;
  */

  l_xml_header        := '<?xml version="1.0" encoding="utf-8"?><LgfData>';
  l_footer            := '</LgfData>';
  l_archivo_creado    := 'N';

  xx_debug_pk.debug('Inicializo variables.');
  l_etapa := 'Cursor de cabecera.';
  FOR r_ppal IN c_ppal
  LOOP
    xx_debug_pk.debug('Cursor encontro registros. Transaction_id = '||r_ppal.transaction_id);

    l_etapa := 'Busqueda de mapeo de Compania.';
    xx_debug_pk.debug('Busqueda de mapeo de Compania.');
	l_company_code := NULL;

    SELECT hou_dfv.xx_wms_company_code
	INTO l_company_code
    FROM hr_operating_units             hou
        ,org_organization_definitions   ood
        ,hr_organization_units          houn
        ,hr_all_organization_units_dfv  hou_dfv
    WHERE 1 = 1
    AND hou.organization_id = ood.operating_unit
    AND houn.organization_id = ood.organization_id
    AND houn.row_id = hou_dfv.row_id
    AND ood.organization_id = r_ppal.organization_id
    ;

	l_ib_shipment_hdr   := '';
	IF l_archivo_creado = 'N' THEN
	  xx_debug_pk.debug('Abro archivo.');
	  l_file_name      := 'LPNTM'||r_ppal.lpn_nbr||substr(to_char(sysdate, 'YYYYMMDDHH24MISS'),5)||'.txt';
	  output_file := utl_file.fopen ('XX_INTEG_CLOUD', l_file_name, 'W', max_linesize);
	  utl_file.put_line (output_file, l_xml_header);
	  l_archivo_creado := 'Y';
    END IF;

	l_ib_shipment_hdr := l_ib_shipment_hdr || '<create_lpn>';
	l_ib_shipment_hdr := l_ib_shipment_hdr || '<lpn_nbr>' || NVL(r_ppal.lpn_nbr, '') || '</lpn_nbr>';
	l_ib_shipment_hdr := l_ib_shipment_hdr || '<qty>' || NVL(r_ppal.qty, '') || '</qty>';
	l_ib_shipment_hdr := l_ib_shipment_hdr || '<company_code>' || NVL(l_company_code, '') || '</company_code>';
	l_ib_shipment_hdr := l_ib_shipment_hdr || '<facility_code>' || NVL(r_ppal.facility_code, '') || '</facility_code>';
	l_ib_shipment_hdr := l_ib_shipment_hdr || '<item_barcode>' || NVL(r_ppal.item_barcode, '') || '</item_barcode>';
	l_ib_shipment_hdr := l_ib_shipment_hdr || '<xdock_lpn_flg>' || NVL(r_ppal.xdock_lpn_flg, '') || '</xdock_lpn_flg>';
	l_ib_shipment_hdr := l_ib_shipment_hdr || '<batch_number>' || NVL(r_ppal.batch_number, '') || '</batch_number>';
	l_ib_shipment_hdr := l_ib_shipment_hdr || '<lock_code>' || NVL(r_ppal.lock_code, '') || '</lock_code>';
	l_ib_shipment_hdr := l_ib_shipment_hdr || '</create_lpn>';

	utl_file.put_line (output_file, l_ib_shipment_hdr);

    l_etapa := 'Actualizo transaccion de inventario como enviada.';
    xx_debug_pk.debug('Actualizo transaccion de inventario como enviada.');
    UPDATE mtl_material_transactions
    SET attribute15 = 'Y'
    WHERE transaction_id = r_ppal.transaction_id
    ;

    l_etapa := 'Realizo transferencia entre organizaciones.';
    xx_debug_pk.debug('Realizo transferencia entre organizaciones.');
    l_resp_transf := transf_organizaciones(p_organization_id_orig        => r_ppal.organization_id
	                                      ,p_subinv_orig                 => r_ppal.subinventory_code
										  ,p_inventory_item_id           => r_ppal.inventory_item_id
										  ,p_primary_qty                 => r_ppal.primary_transaction_quantity
										  ,p_secondary_qty               => r_ppal.qty
										  ,p_primary_uom_code            => r_ppal.primary_uom_code
										  ,p_secondary_uom_code          => r_ppal.secondary_uom_code
										  ,p_lot_control_code            => r_ppal.lot_control_code
										  ,p_lot_number                  => r_ppal.lpn_nbr
										  ,p_parent_lot_number           => r_ppal.batch_number
										  ,p_transaction_source_type_id  => r_ppal.transaction_source_type_id
	                                      ,p_mesg_error                  => l_mesg_error
										  );
    IF l_resp_transf = 'E' THEN
     -- Fallo al hacer la transferencia entre organizaciones
     xx_debug_pk.debug('Fallo al hacer la transferencia entre organizaciones - '||l_mesg_error);
	 l_cont_error_transferencias := l_cont_error_transferencias + 1;
    END IF;
  END LOOP;

  IF l_archivo_creado = 'Y' THEN
    l_etapa := 'Cierro el archivo.';
    xx_debug_pk.debug('Cierro el archivo.');
	utl_file.put_line (output_file, l_footer);
    utl_file.fclose(output_file);
  END IF;

  IF l_cont_error_transferencias > 0 THEN
    retcode := 1;  -- Termina en warning (amarillo)
  ELSE
    retcode := 0;  -- Termina OK
  END IF;
  xx_debug_pk.debug('Fin');

EXCEPTION
  WHEN OTHERS THEN
    xx_debug_pk.debug('Error inesperado durante '||l_etapa||' - '||SQLERRM);
    retcode := 2; -- Termina con error (rojo)

END asn_file_gen_tm;



PROCEDURE asn_file_gen_tm_old(errbuf                  OUT     VARCHAR2
                             ,retcode                 OUT     NUMBER
                             ,p_transaction_id        IN      NUMBER
                             ,p_debug_flag            IN      VARCHAR2
                             )
IS
  output_file                    utl_file.file_type;
  max_linesize                   NUMBER := 32000;
  l_file_name                    VARCHAR2(60);
  l_xml_header                   VARCHAR2(4000);
  l_ListOfIbShipments            VARCHAR2(4000);
  l_ib_shipment_hdr              VARCHAR2(4000);
  l_ib_shipment_dtl              VARCHAR2(4000);
  l_footer                       VARCHAR2(4000);
  l_etapa                        VARCHAR2(200);
  l_company_code                 VARCHAR2(100);
  l_new_shipment_num             VARCHAR2(60);
  l_resp_transf                  VARCHAR2(1);

  CURSOR c_ppal IS
  SELECT '[H1]'                                    headings
      ,'CREATE'                                    action_code
      ,mp.organization_code                        facility_code
      ,l_company_code                              company_code
      ,TO_CHAR(SYSDATE, 'YYYYMMDD')                shipped_date
      ,ABS(mmt.secondary_transaction_quantity)     shipped_qty
      ,'PT'                                        shipment_type
      ,msi.segment1                                item_part_a
      ,mmt.transaction_set_id                      shipment_nbr
      ,NULL                                        ref_nbr
      ,NULL                                        load_nbr
      ,NULL                                        manifest_nbr
      ,NULL                                        trailer_type
      ,NULL                                        vendor_info
      ,NULL                                        origin_info
      ,NULL                                        origin_code
      ,NULL                                        orig_shipped_units
      ,NULL                                        lock_code
      ,NULL                                        orig_shipped_lpns
      ,mtln.parent_lot_number                      cust_field_1
      ,NULL                                        cust_field_2
      ,NULL                                        cust_field_3
      ,NULL                                        cust_field_4
      ,NULL                                        cust_field_5
      ,NULL                                        sold_to_legal_name
      ,mmt.transaction_id
  FROM mtl_material_transactions        mmt
      ,mtl_material_transactions_dfv    mmt_dfv
      ,mtl_system_items                 msi
      ,mtl_parameters                   mp
      ,fnd_lookup_values_vl             flv
      ,mtl_transaction_types            mtt
      ,mtl_transaction_types_dfv        mtt_dfv
      ,mtl_transaction_lot_numbers      mtln
  WHERE mmt.inventory_item_id                  = msi.inventory_item_id
  AND   mmt.organization_id                    = msi.organization_id
  AND   mmt.organization_id                    = mp.organization_id
  AND   mmt.transaction_id                     = NVL(p_transaction_id, mmt.transaction_id)
  AND   mmt.rowid                              = mmt_dfv.row_id
  AND   NVL(mmt_dfv.xx_enviado_wms, 'N')       = 'N'
  AND   flv.lookup_type                        = 'XX_WMS_ASN_ORG_ENABLED'
  AND   mp.organization_code                   = flv.lookup_code
  AND   NVL(flv.enabled_flag, 'N')             = 'Y'
  AND   trunc(nvl(flv.end_date_active,sysdate)) >= trunc(sysdate)
  AND   mmt.transaction_type_id                = mtt.transaction_type_id
  AND   mtt.rowid                              = mtt_dfv.row_id
  AND   NVL(mtt_dfv.xx_wms_cloud_enabled, 'N') = 'Y'
  AND   mmt.transaction_id                     = mtln.transaction_id
  AND   mmt.creation_date > TO_DATE('01/05/2019', 'DD/MM/YYYY')
  ;


  CURSOR c_dtl (p_transaction_id NUMBER) IS
  select '[H2]'                     headings
         ,mtlv.transaction_id       seq_nbr
         ,'CREATE'                  action_code
         ,mtlv.lot_number           lpn_nbr
         ,NULL                      lpn_weight
         ,NULL                      lpn_volume
         ,NULL                      item_alternate_code
         ,msi.segment1              item_part_a
         ,mtlv.inventory_item_id
         ,mtlv.organization_id
         ,NULL                      item_part_b
         ,NULL                      item_part_c
         ,NULL                      item_part_d
         ,NULL                      item_part_e
         ,NULL                      item_part_f
         ,NULL                      pre_pack_code
         ,NULL                      pre_pack_ratio
         ,NULL                      pre_pack_total_units
         ,NULL                      invn_attr_a
         ,NULL                      invn_attr_b
         ,NULL                      invn_attr_c
         ,mtlv.secondary_transaction_quantity   shipped_qty
         ,NULL                      priority_date
         ,NULL                      po_nbr
         ,NULL                      pallet_nbr
         ,NULL                      putaway_type
         ,TO_CHAR(mtlv.expiration_date, 'YYYYMMDD')      expiry_date
         ,mtlv.parent_lot_number    batch_nbr
         ,NULL                      recv_xdock_facility_code
         ,msi.secondary_uom_code    cust_field_1
         ,mtlv.parent_lot_number    cust_field_2
         ,NULL                      cust_field_3
         ,NULL                      cust_field_4
         ,NULL                      cust_field_5
         ,NULL                      lpn_is_physical_pallet_flg
         ,NULL                      po_seq_nbr
         ,NULL                      pre_pack_ratio_seq
  from mtl_transaction_lot_val_v      mtlv
      ,mtl_system_items               msi
  where mtlv.transaction_id = p_transaction_id
  and  mtlv.inventory_item_id = msi.inventory_item_id
  and  mtlv.organization_id = msi.organization_id
  ;


BEGIN
  IF p_debug_flag = 'Y' THEN
    xx_debug_pk.force_on
                      (p_output          => 'CONC_LOG'
                      ,p_level           => 1
                      ,p_directory       => NULL
                      ,p_file            => NULL
                      ,p_other_statement => NULL
                      ,p_message_length  => 4000
                      );
  END IF;

  xx_debug_pk.debug('Comienzo');

  -- Busco empresa para WMS
  l_etapa := 'Busqueda de mapeo de Compania.';
  xx_debug_pk.debug('Busqueda de mapeo de Compania.');
  SELECT hou_dfv.xx_wms_company_code
  INTO l_company_code
  FROM hr_organization_units          hou
      ,hr_all_organization_units_dfv  hou_dfv
  WHERE hou.row_id = hou_dfv.row_id
  AND hou.organization_id = fnd_global.org_id
  ;


  l_xml_header        := '<?xml version="1.0" encoding="utf-8"?><LgfData><Header><DocumentVersion>8.0.0</DocumentVersion><OriginSystem>R12</OriginSystem><ClientEnvCode>R12</ClientEnvCode><ParentCompanyCode>'||l_company_code||'</ParentCompanyCode><Entity>ib_shipment</Entity><TimeStamp></TimeStamp><MessageId>R12</MessageId></Header>';
  l_ListOfIbShipments := '<ListOfIbShipments><ib_shipment>';
  l_footer            := '</ib_shipment></ListOfIbShipments></LgfData>';
  l_ib_shipment_hdr   := '';

  xx_debug_pk.debug('Paso 1');
  l_etapa := 'Cursor de cabecera.';
  FOR r_ppal IN c_ppal
  LOOP
    xx_debug_pk.debug('Paso 2');
	l_new_shipment_num := 'ASNTM'||r_ppal.shipment_nbr||to_char(sysdate, 'YYYYMMDDHH24MISS');
    l_file_name := l_new_shipment_num||'.txt';
    l_ib_shipment_hdr := '<ib_shipment_hdr>';

    l_ib_shipment_hdr := l_ib_shipment_hdr||'<shipment_nbr>'||NVL(l_new_shipment_num,'')||'</shipment_nbr>';
    l_ib_shipment_hdr := l_ib_shipment_hdr||'<facility_code>'||NVL(r_ppal.facility_code,'')||'</facility_code>';
    l_ib_shipment_hdr := l_ib_shipment_hdr||'<company_code>'||NVL(r_ppal.company_code,'')||'</company_code>';
    l_ib_shipment_hdr := l_ib_shipment_hdr||'<action_code>'||NVL(r_ppal.action_code,'')||'</action_code>';
    l_ib_shipment_hdr := l_ib_shipment_hdr||'<ref_nbr>'||NVL(r_ppal.ref_nbr,'')||'</ref_nbr>';
    l_ib_shipment_hdr := l_ib_shipment_hdr||'<shipment_type>'||NVL(r_ppal.shipment_type,'')||'</shipment_type>';
    l_ib_shipment_hdr := l_ib_shipment_hdr||'<load_nbr>'||NVL(r_ppal.load_nbr,'')||'</load_nbr>';
    l_ib_shipment_hdr := l_ib_shipment_hdr||'<manifest_nbr>'||NVL(r_ppal.manifest_nbr,'')||'</manifest_nbr>';
    l_ib_shipment_hdr := l_ib_shipment_hdr||'<trailer_type>'||NVL(r_ppal.trailer_type,'')||'</trailer_type>';
    l_ib_shipment_hdr := l_ib_shipment_hdr||'<vendor_info>'||NVL(r_ppal.vendor_info,'')||'</vendor_info>';
    l_ib_shipment_hdr := l_ib_shipment_hdr||'<origin_info>'||NVL(r_ppal.origin_info,'')||'</origin_info>';
    l_ib_shipment_hdr := l_ib_shipment_hdr||'<origin_code>'||NVL(r_ppal.origin_code,'')||'</origin_code>';
    l_ib_shipment_hdr := l_ib_shipment_hdr||'<orig_shipped_units>'||NVL(r_ppal.orig_shipped_units,'')||'</orig_shipped_units>';
    l_ib_shipment_hdr := l_ib_shipment_hdr||'<lock_code>'||NVL(r_ppal.lock_code,'')||'</lock_code>';
    l_ib_shipment_hdr := l_ib_shipment_hdr||'<shipped_date>'||NVL(r_ppal.shipped_date,'')||'</shipped_date>';
    l_ib_shipment_hdr := l_ib_shipment_hdr||'<orig_shipped_lpns>'||NVL(r_ppal.orig_shipped_lpns,'')||'</orig_shipped_lpns>';
    l_ib_shipment_hdr := l_ib_shipment_hdr||'<cust_field_1>'||NVL(r_ppal.cust_field_1,'')||'</cust_field_1>';
    l_ib_shipment_hdr := l_ib_shipment_hdr||'<cust_field_2>'||NVL(r_ppal.cust_field_2,'')||'</cust_field_2>';
    l_ib_shipment_hdr := l_ib_shipment_hdr||'<cust_field_3>'||NVL(r_ppal.cust_field_3,'')||'</cust_field_3>';
    l_ib_shipment_hdr := l_ib_shipment_hdr||'<cust_field_4>'||NVL(r_ppal.cust_field_4,'')||'</cust_field_4>';
    l_ib_shipment_hdr := l_ib_shipment_hdr||'<cust_field_5>'||NVL(r_ppal.cust_field_5,'')||'</cust_field_5>';
    l_ib_shipment_hdr := l_ib_shipment_hdr||'<sold_to_legal_name>'||NVL(r_ppal.sold_to_legal_name,'')||'</sold_to_legal_name>';

    l_ib_shipment_dtl := '';
    l_etapa := 'Cursor de lineas.';
    FOR r_dtl IN c_dtl (r_ppal.transaction_id)
    LOOP
      xx_debug_pk.debug('Paso 3');
      l_ib_shipment_dtl := '<ib_shipment_dtl>';

      l_ib_shipment_dtl := l_ib_shipment_dtl||'<seq_nbr>'||NVL(r_dtl.seq_nbr,'')||'</seq_nbr>';
      l_ib_shipment_dtl := l_ib_shipment_dtl||'<action_code>'||NVL(r_dtl.action_code,'')||'</action_code>';
      l_ib_shipment_dtl := l_ib_shipment_dtl||'<lpn_nbr>'||NVL(r_dtl.lpn_nbr,'')||'</lpn_nbr>';
      l_ib_shipment_dtl := l_ib_shipment_dtl||'<lpn_weight>'||NVL(r_dtl.lpn_weight,'')||'</lpn_weight>';
      l_ib_shipment_dtl := l_ib_shipment_dtl||'<lpn_volume>'||NVL(r_dtl.lpn_volume,'')||'</lpn_volume>';
      l_ib_shipment_dtl := l_ib_shipment_dtl||'<item_alternate_code>'||NVL(r_dtl.item_alternate_code,'')||'</item_alternate_code>';
      l_ib_shipment_dtl := l_ib_shipment_dtl||'<item_part_a>'||NVL(r_dtl.item_part_a,'')||'</item_part_a>';
      l_ib_shipment_dtl := l_ib_shipment_dtl||'<item_part_b>'||NVL(r_dtl.item_part_b,'')||'</item_part_b>';
      l_ib_shipment_dtl := l_ib_shipment_dtl||'<item_part_c>'||NVL(r_dtl.item_part_c,'')||'</item_part_c>';
      l_ib_shipment_dtl := l_ib_shipment_dtl||'<item_part_d>'||NVL(r_dtl.item_part_d,'')||'</item_part_d>';
      l_ib_shipment_dtl := l_ib_shipment_dtl||'<item_part_e>'||NVL(r_dtl.item_part_e,'')||'</item_part_e>';
      l_ib_shipment_dtl := l_ib_shipment_dtl||'<item_part_f>'||NVL(r_dtl.item_part_f,'')||'</item_part_f>';
      l_ib_shipment_dtl := l_ib_shipment_dtl||'<pre_pack_code>'||NVL(r_dtl.pre_pack_code,'')||'</pre_pack_code>';
      l_ib_shipment_dtl := l_ib_shipment_dtl||'<pre_pack_ratio>'||NVL(r_dtl.pre_pack_ratio,'')||'</pre_pack_ratio>';
      l_ib_shipment_dtl := l_ib_shipment_dtl||'<pre_pack_total_units>'||NVL(r_dtl.pre_pack_total_units,'')||'</pre_pack_total_units>';
      l_ib_shipment_dtl := l_ib_shipment_dtl||'<invn_attr_a>'||NVL(r_dtl.invn_attr_a,'')||'</invn_attr_a>';
      l_ib_shipment_dtl := l_ib_shipment_dtl||'<invn_attr_b>'||NVL(r_dtl.invn_attr_b,'')||'</invn_attr_b>';
      l_ib_shipment_dtl := l_ib_shipment_dtl||'<invn_attr_c>'||NVL(r_dtl.invn_attr_c,'')||'</invn_attr_c>';
      l_ib_shipment_dtl := l_ib_shipment_dtl||'<shipped_qty>'||NVL(r_dtl.shipped_qty,'')||'</shipped_qty>';
      l_ib_shipment_dtl := l_ib_shipment_dtl||'<priority_date>'||NVL(r_dtl.priority_date,'')||'</priority_date>';
      l_ib_shipment_dtl := l_ib_shipment_dtl||'<po_nbr>'||NVL(r_dtl.po_nbr,'')||'</po_nbr>';
      l_ib_shipment_dtl := l_ib_shipment_dtl||'<pallet_nbr>'||NVL(r_dtl.pallet_nbr,'')||'</pallet_nbr>';
      l_ib_shipment_dtl := l_ib_shipment_dtl||'<putaway_type>'||NVL(r_dtl.putaway_type,'')||'</putaway_type>';
      l_ib_shipment_dtl := l_ib_shipment_dtl||'<expiry_date>'||NVL(r_dtl.expiry_date,'')||'</expiry_date>';
      l_ib_shipment_dtl := l_ib_shipment_dtl||'<batch_nbr>'||NVL(r_dtl.batch_nbr,'')||'</batch_nbr>';
      l_ib_shipment_dtl := l_ib_shipment_dtl||'<recv_xdock_facility_code>'||NVL(r_dtl.recv_xdock_facility_code,'')||'</recv_xdock_facility_code>';
      l_ib_shipment_dtl := l_ib_shipment_dtl||'<cust_field_1>'||NVL(r_dtl.cust_field_1,'')||'</cust_field_1>';
      l_ib_shipment_dtl := l_ib_shipment_dtl||'<cust_field_2>'||NVL(r_dtl.cust_field_2,'')||'</cust_field_2>';
      l_ib_shipment_dtl := l_ib_shipment_dtl||'<cust_field_3>'||NVL(r_dtl.cust_field_3,'')||'</cust_field_3>';
      l_ib_shipment_dtl := l_ib_shipment_dtl||'<cust_field_4>'||NVL(r_dtl.cust_field_4,'')||'</cust_field_4>';
      l_ib_shipment_dtl := l_ib_shipment_dtl||'<cust_field_5>'||NVL(r_dtl.cust_field_5,'')||'</cust_field_5>';
      l_ib_shipment_dtl := l_ib_shipment_dtl||'<lpn_is_physical_pallet_flg>'||NVL(r_dtl.lpn_is_physical_pallet_flg,'')||'</lpn_is_physical_pallet_flg>';
      l_ib_shipment_dtl := l_ib_shipment_dtl||'<po_seq_nbr>'||NVL(r_dtl.po_seq_nbr,'')||'</po_seq_nbr>';
      l_ib_shipment_dtl := l_ib_shipment_dtl||'<pre_pack_ratio_seq>'||NVL(r_dtl.pre_pack_ratio_seq,'')||'</pre_pack_ratio_seq>';

      l_ib_shipment_dtl := l_ib_shipment_dtl||'</ib_shipment_dtl>';
    END LOOP;
    l_ib_shipment_hdr := l_ib_shipment_hdr||'</ib_shipment_hdr>';
    output_file := utl_file.fopen ('XX_INTEG_CLOUD', l_file_name, 'W', max_linesize);
    xx_debug_pk.debug('Paso 3.1');
    utl_file.put_line (output_file, l_xml_header||l_ListOfIbShipments||l_ib_shipment_hdr||l_ib_shipment_dtl||l_footer);
    xx_debug_pk.debug('Paso 3.2');
    utl_file.fclose(output_file);

    l_etapa := 'Actualizo transaccion de inventario como enviada.';
    xx_debug_pk.debug('Paso 3.3');
    UPDATE mtl_material_transactions
    SET attribute15 = 'Y'
    WHERE transaction_id = r_ppal.transaction_id
    ;

  END LOOP;
  xx_debug_pk.debug('Paso 4');


  --FND_FILE.Put_Line( FND_FILE.OUTPUT, 'CARGA DE ACTIVOS DE UN LIBRO A OTRO:');
  --FND_FILE.Put_Line( FND_FILE.OUTPUT, '------------------------------------------------------------------------------------');
  --FND_FILE.Put_Line( FND_FILE.OUTPUT, '');
  --FND_FILE.Put_Line( FND_FILE.OUTPUT, 'Cant. Procesados OK = '||v_cont_procesados_ok);
  --FND_FILE.Put_Line( FND_FILE.OUTPUT, 'Cant. Procesados Mal = '||v_cont_procesados_mal);


  xx_debug_pk.debug('Fin');

  retcode := 0;  -- Termina OK
EXCEPTION
  WHEN OTHERS THEN
    xx_debug_pk.debug('Error inesperado durante '||l_etapa||' - '||SQLERRM);
    retcode := 2; -- Termina con error (rojo)

END asn_file_gen_tm_old;


/*=========================================================================+
|                                                                          |
| Private Function                                                         |
|    update_status                                                         |
|                                                                          |
| Description                                                              |
|    Funcion privada que actualiza el error en tabla de cabecera           |
|                                                                          |
| Parameters                                                               |
|    p_reception_t_int_id  IN      NUMBER   ID de registro                 |
|    p_status              IN      VARCHAR2 estado a grabar                |
|    p_error               IN      VARCHAR2 Mensaje de error a grabar      |
|    p_request_id          IN      NUMBER   ID de concurrente              |
|    p_mesg_error          OUT     VARCHAR2 Mensaje de error.              |
|                                                                          |
+=========================================================================*/
FUNCTION update_status(p_reception_t_int_id   IN      NUMBER,
                       p_error                IN      VARCHAR2,
                       p_status               IN      VARCHAR2,
                       p_request_id           IN      NUMBER,
                       p_mesg_error           OUT     VARCHAR2
                      ) RETURN VARCHAR2
IS

BEGIN
  xx_debug_pk.debug('update_status. inicio','1');
  IF p_status = 'PROCESSED' THEN
    xx_debug_pk.debug('update_status 1. Cambio estado '||p_status||' - request_id = '||p_request_id,'1');
    UPDATE xx_po_oc_receptions_wms_int
        SET status     = p_status,
            errormsg   = NULL
    WHERE request_id = p_request_id
    ;
  ELSIF p_status = 'ERROR' THEN
    xx_debug_pk.debug('update_status 2. Cambio estado '||p_status||' - p_reception_t_int_id = '||p_reception_t_int_id,'1');
    UPDATE xx_po_oc_receptions_wms_int
    SET status     = p_status,
        errormsg   = p_error,
        request_id = p_request_id
    WHERE reception_t_int_id = p_reception_t_int_id
    ;
  ELSIF p_status = 'ERROR_VALIDATE' THEN
    --Fallo al validar alguna recepcion del lote. Deja con estado NEW las validadas OK para que las vuelva a tomar en la siguiente ejecucion.
    UPDATE xx_po_oc_receptions_wms_int
        SET status     = 'NEW',
            errormsg   = NULL
    WHERE request_id = p_request_id
    AND   status = 'VALIDATED'
    ;
  ELSIF p_status = 'VALIDATED' THEN
    xx_debug_pk.debug('p_request_id = '||p_request_id,'1');
    xx_debug_pk.debug('p_reception_t_int_id = '||p_reception_t_int_id,'1');
    UPDATE xx_po_oc_receptions_wms_int
    SET status     = p_status,
        errormsg   = NULL,
        request_id = p_request_id
    WHERE reception_t_int_id = p_reception_t_int_id
    ;
  END IF;
  xx_debug_pk.debug('update_status. post update cant. regs. = '||NVL(sql%ROWCOUNT,0),'1');
  xx_debug_pk.debug('update_status. Fin','1');
  RETURN 'Y';

EXCEPTION
  WHEN OTHERS THEN
    p_mesg_error := 'xx_inv_oc_receptions_pkg.update_error_status Error inesperado - '||SQLERRM;
    xx_debug_pk.debug('update_status. '||p_mesg_error,'1');
    RETURN 'N';
END update_status;


/*=========================================================================+
|                                                                          |
| Private Function                                                         |
|    insert_interface_data                                                 |
|                                                                          |
| Description                                                              |
|    Funcion privada que inserta registros en tabla de interfaz            |
|                                                                          |
|                                                                          |
| Parameters                                                               |
|    p_request_id      IN      NUMBER                                      |
|    p_mesg_error      OUT     VARCHAR2 Mensaje de error.                  |
|                                                                          |
+=========================================================================*/
FUNCTION insert_interface_data(p_request_id            IN      NUMBER,
                               p_nro_recepcion         IN      VARCHAR2,
                               p_mesg_error            OUT     VARCHAR2
                              ) RETURN BOOLEAN
IS
    v_calling_sequence           varchar2(2000);
    e_cust_exep                  EXCEPTION;
    l_insert_user_id             NUMBER:=FND_GLOBAL.user_id;
    l_resp_func                  VARCHAR2(1);
    --l_po_line_id                 NUMBER;
    --l_item_id                    NUMBER;
    l_exist_header               VARCHAR2(1) := 'N';
    --l_line_location_id           NUMBER;
    l_to_organization_id         NUMBER;
    l_existe_dadic               VARCHAR2(1);
    l_reception_t_int_id         NUMBER;
    l_errormsg                   VARCHAR2(1000);
    l_existe_transac             VARCHAR2(1) := 'N';
    l_existe_oc                  VARCHAR2(1) := 'N';
    l_cant_valid                 NUMBER := 0;
    l_header_interface_id        NUMBER;
    l_group_id                   NUMBER;
    l_qty_rcv_tolerance          NUMBER;
    l_receive_close_tolerance    NUMBER;
    l_quantity_oc_tol            NUMBER;
    l_quantity_oc                NUMBER;
    l_quantity_received          NUMBER;
    l_operating_unit             VARCHAR2(240);
    l_parent_lot_number          VARCHAR2(80);
    l_child_lot_flag             VARCHAR2(10);
    l_lot_control_code           NUMBER;
    l_parent_child_generation_flag VARCHAR2(10);
	l_po_line_id_b               NUMBER;
	l_cant_restante_asignar      NUMBER := 0;
	l_cant_disponible            NUMBER := 0;
	l_cant_asignada              NUMBER := 0;
	l_po_header_id_corr          VARCHAR2(15);
	l_item_segment_corr          VARCHAR2(150);
	l_cant_envio_location_temp   NUMBER := 0;

    CURSOR c_transactions IS
       SELECT xior.cust_field_h2       po_header_id
             ,xior.reception_t_int_id
             ,xior.cust_field_l2   po_line_id
             ,xior.ship_to_organization_id
			 ,xior.item_part_a         item_segment
			 ,xior.shipped_qty
			 ,xior.request_id
           /*
           xior.item_part_a  item_number
          ,xior.quantity
          ,xior.receipt_date
          ,xior.inv_transport_num   receipt_number
          ,xior.waybill_airbill
          ,xior.reception_t_int_id
           -- Campos adicionales
          ,xior.inv_transport_num
          ,xior.operating_unit
          ,xior.vendor_site_code
          ,xior.ship_to_location_code
          ,xior.taxplayer_id
          ,xior.ship_to_location_id
          */
    FROM xx_po_oc_receptions_wms_int     xior
    WHERE xior.status IN ('NEW', 'ERROR')
    AND xior.request_id = p_request_id
	ORDER BY xior.cust_field_h2, xior.item_part_a
    ;


    --CURSOR c_oc (p_operating_unit VARCHAR2, p_vendor_site_code VARCHAR2, p_item_number VARCHAR, p_taxpayer_id  VARCHAR2) IS
    CURSOR c_oc (p_po_header_id  NUMBER, p_po_line_id  NUMBER) IS
    select poh.segment1 po_number
          ,pol.line_num
          ,pll.ship_to_organization_id
          ,pll.line_location_id
          ,pll.ship_to_location_id
          ,hlt.location_code        ship_to_location_code
          ,hlt.location_code
          ,pol.po_line_id
          ,pol.item_id
          ,pol.unit_meas_lookup_code
          ,poh.vendor_id
          ,poh.org_id
          ,aps.segment1
          ,msi.inventory_item_id
          ,pll.quantity
          ,pll.quantity_received
		  ,pll.creation_date   fecha_order
    from po_headers_all               poh
        ,po_headers_all_dfv           poh_dfv
        ,po_lines_all                 pol
        ,po_line_locations_all        pll
        ,hr_locations_all_tl          hlt
        ,po_vendor_sites_all          pvs
        ,hr_organization_units        hou
        ,mtl_system_items             msi
        ,ap_suppliers                 aps
    where 1=1
    and poh.rowid                = poh_dfv.row_id
    and poh.po_header_id         = pol.po_header_id
    --and hou.name = p_operating_unit
    and poh.org_id               = hou.organization_id
    --and pvs.vendor_site_code = p_vendor_site_code
    and pvs.vendor_id            = poh.vendor_id
	and pvs.org_id               = poh.org_id
    --and msi.segment1 = p_item_number
    and msi.inventory_item_id    = pol.item_id
    and pll.po_header_id         = poh.po_header_id
	and pll.org_id               = poh.org_id
    and pll.po_line_id           = pol.po_line_id
    and pll.ship_to_location_id  = hlt.location_id
    --and pll.closed_code = 'OPEN'
    and NVL(pll.cancel_flag, 'N')  = 'N'
    and hlt.language             = fnd_global.current_language
    and msi.organization_id      = 101 --OMA
    and poh.type_lookup_code     = 'STANDARD'
    and poh.authorization_status = 'APPROVED'
    and NVL(pol.cancel_flag, 'N')  = 'N'
    and aps.vendor_id            = poh.vendor_id
    --and aps.segment1 = NVL(p_taxpayer_id, aps.segment1)
    AND pvs.vendor_site_id       = poh.vendor_site_id
    AND poh.po_header_id         = p_po_header_id
    AND pol.po_line_id           = p_po_line_id
    --ORDER BY pll.ship_to_location_id
	ORDER BY pll.creation_date
	;


    CURSOR c_transactions_valid IS
       select xior.item_part_a  item_number
          ,xior.shipped_qty
          ,xior.receipt_date
          ,xior.lpn_nbr    receipt_number
          ,xior.waybill_airbill
          ,xior.reception_t_int_id
		  ,ABS(xior_disp.quantity)  quantity
          ,xior.operating_unit
          ,xior.vendor_site_code
          ,xior_disp.ship_to_location_code
          ,xior.taxplayer_id
          ,xior_disp.ship_to_organization_id
          ,xior_disp.vendor_id
          ,xior.unit_meas_lookup_code
          ,xior_disp.ship_to_location_id
          ,xior_disp.po_number
          ,xior_disp.line_number
          ,xior.shipped_date
          ,xior.facility_code
          ,xior_disp.child_lot_flag
          ,xior_disp.lot_control_code
          ,xior_disp.parent_child_generation_flag
          ,xior.invn_attr_d   parent_lot_number
          ,xior.invn_attr_a   remito
		  ,xior.cust_field_l3
		  ,xior.subinventory
		  ,xior.locator
		  ,xior_disp.line_location_id
    from xx_po_oc_receptions_wms_int     xior
	    ,xx_po_oc_recep_disp             xior_disp
    where xior.request_id         = p_request_id
	and   xior.reception_t_int_id = xior_disp.reception_t_int_id
	and   xior.request_id         = xior_disp.request_id
    and   xior.status             = 'VALIDATED'
    ;


	CURSOR c_env_loc (p_po_header_id  NUMBER, p_po_line_id  NUMBER, p_request_id NUMBER) IS
	SELECT vendor_id
          ,po_number
          ,line_num
          ,ship_to_location_id
          ,ship_to_location_code
          ,ship_to_organization_id
          ,line_location_id
          ,location_code
          ,po_line_id
          ,item_id
          ,unit_meas_lookup_code
          ,org_id
          ,segment1
          ,inventory_item_id
          ,quantity
          ,quantity_received
          ,disponible
          ,request_id
	FROM xx_envio_location_temp
	WHERE request_id = p_request_id
	AND po_header_id = p_po_header_id
	AND po_line_id = p_po_line_id
	--ORDER BY disponible desc
	ORDER BY fecha_order
	;

BEGIN
    -- ---------------------------------------------------------------------------
    -- Inicializo variables Grales de Ejecucion.
    -- ---------------------------------------------------------------------------
    v_calling_sequence := 'XX_INV_OC_RECEPTIONS_PKG.INSERT_INTERFACE_DATA';
    xx_debug_pk.debug(v_calling_sequence,'1');

    --Busco nombre de la unidad operativa
    xx_debug_pk.debug(v_calling_sequence||' Busco nombre de la unidad operativa.','1');
    SELECT hou_dfv.xx_wms_company_code
    INTO l_operating_unit
    FROM hr_organization_units          hou
        ,hr_all_organization_units_dfv  hou_dfv
    WHERE hou.row_id = hou_dfv.row_id
    AND hou.organization_id = fnd_global.org_id
    ;
    xx_debug_pk.debug(v_calling_sequence||' unidad operativa l_operating_unit = '||l_operating_unit,'1');

    --Marco request_id de registros a procesar
    xx_debug_pk.debug(v_calling_sequence||' Marco request_id de registros a procesar.','1');

    UPDATE xx_po_oc_receptions_wms_int
    SET request_id = p_request_id
    WHERE status IN ('NEW', 'ERROR')
    --AND company_code = l_operating_unit
    AND shipment_nbr = NVL(p_nro_recepcion, shipment_nbr)
    ;
    xx_debug_pk.debug(v_calling_sequence||' Cant. registros marcados = '||sql%rowcount,'1');

    --recorro cursor
    FOR r_transactions IN c_transactions
    LOOP
      BEGIN
        l_existe_transac          := 'Y';
        l_existe_oc               := 'N';
        l_reception_t_int_id      := r_transactions.reception_t_int_id;
        l_errormsg                := NULL;
	    l_po_line_id_b            := NULL;
		l_cant_restante_asignar   := NVL(r_transactions.shipped_qty, 0);
        xx_debug_pk.DEBUG('Paso 1','1');
		IF (NVL(l_po_header_id_corr, 'NULL') <> r_transactions.po_header_id OR NVL(l_item_segment_corr, 'NULL') <> r_transactions.item_segment) THEN
		  xx_debug_pk.DEBUG('Paso 2','1');
		  l_po_header_id_corr := r_transactions.po_header_id;
		  l_item_segment_corr := r_transactions.item_segment;
		  l_cant_disponible         := 0;
		  xx_debug_pk.DEBUG('Paso 3','1');
        END IF;

        IF r_transactions.po_line_id IS NULL THEN
          v_calling_sequence := 'XX_INV_OC_RECEPTIONS_PKG.INSERT_INTERFACE_DATA'
                               || ' Busco ID de linea de OC en base a cabecera y articulo';
          xx_debug_pk.DEBUG(v_calling_sequence,'1');

		  BEGIN
		    SELECT pl.po_line_id
		    INTO l_po_line_id_b
            FROM po_lines_all       pl
                ,mtl_system_items   msi
            WHERE 1=1
            AND pl.item_id = msi.inventory_item_id
            AND msi.organization_id = 101
            AND msi.segment1 = r_transactions.item_segment
            AND pl.po_header_id = r_transactions.po_header_id
            ;

			v_calling_sequence := 'XX_INV_OC_RECEPTIONS_PKG.INSERT_INTERFACE_DATA'
                               || ' Encontro l_po_line_id_b = '||l_po_line_id_b;
            xx_debug_pk.DEBUG(v_calling_sequence,'1');
		  EXCEPTION
		    WHEN OTHERS THEN
			  l_errormsg := 'Error inesperado buscando linea OC  header_id = '||r_transactions.po_header_id||' - item = '||r_transactions.item_segment||' - '||sqlerrm;
			  RAISE e_cust_exep;
		  END;
        ELSE
		  l_po_line_id_b := r_transactions.po_line_id;
		END IF;

        v_calling_sequence := 'XX_INV_OC_RECEPTIONS_PKG.INSERT_INTERFACE_DATA'
                             || ' recorro transacciones'
                             || ' reception_t_int_id = ' || r_transactions.reception_t_int_id;
        xx_debug_pk.DEBUG(v_calling_sequence,'1');

		xx_debug_pk.DEBUG('Antes de r_oc r_transactions.po_header_id = '||r_transactions.po_header_id,'1');
		xx_debug_pk.DEBUG('Antes de r_oc l_po_line_id_b = '||l_po_line_id_b,'1');

        FOR r_oc IN c_oc(r_transactions.po_header_id, l_po_line_id_b)
        LOOP
          v_calling_sequence := 'XX_INV_OC_RECEPTIONS_PKG.INSERT_INTERFACE_DATA'
                               || ' Encontro OC'
                               || ' r_oc.line_location_id = ' || r_oc.line_location_id;
          xx_debug_pk.DEBUG(v_calling_sequence,'1');
		  v_calling_sequence := 'XX_INV_OC_RECEPTIONS_PKG.INSERT_INTERFACE_DATA';

  		  l_existe_oc := 'Y';

		  xx_debug_pk.DEBUG('Insert en tabla XX_ENVIO_LOCATION_TEMP','1');
		  l_cant_envio_location_temp := 0;

		  SELECT count(1)
		  INTO l_cant_envio_location_temp
		  FROM xx_envio_location_temp
		  WHERE request_id        = p_request_id
		  AND po_header_id        = r_transactions.po_header_id
		  AND po_line_id          = l_po_line_id_b
		  AND ship_to_location_id = r_oc.ship_to_location_id
		  AND line_location_id    = r_oc.line_location_id
		  ;
		  xx_debug_pk.DEBUG('l_cant_envio_location_temp = '||l_cant_envio_location_temp,'1');

		  IF l_cant_envio_location_temp = 0 THEN
		    INSERT INTO xx_envio_location_temp
		    (vendor_id
            ,po_number
            ,line_num
            ,ship_to_location_id
            ,ship_to_location_code
            ,ship_to_organization_id
            ,line_location_id
            ,location_code
            ,po_line_id
            ,item_id
            ,unit_meas_lookup_code
            ,org_id
            ,segment1
            ,inventory_item_id
            ,quantity
            ,quantity_received
            ,disponible
            ,po_header_id
            ,request_id
            ,last_update_date
            ,last_updated_by
            ,creation_date
            ,created_by
            ,fecha_order
		    )
		    VALUES
		    (r_oc.vendor_id                            --vendor_id
            ,r_oc.po_number                            --po_number
            ,r_oc.line_num                             --line_num
            ,r_oc.ship_to_location_id                  --ship_to_location_id
            ,r_oc.ship_to_location_code                --ship_to_location_code
            ,r_oc.ship_to_organization_id              --ship_to_organization_id
            ,r_oc.line_location_id                     --line_location_id
		    ,r_oc.location_code                        --location_code
		    ,r_oc.po_line_id                           --po_line_id
		    ,r_oc.item_id                              --item_id
		    ,r_oc.unit_meas_lookup_code                --unit_meas_lookup_code
		    ,r_oc.org_id                               --org_id
		    ,r_oc.segment1                             --segment1
		    ,r_oc.inventory_item_id                    --inventory_item_id
		    ,r_oc.quantity                             --quantity
		    ,r_oc.quantity_received                    --quantity_received
            ,r_oc.quantity - r_oc.quantity_received    --disponible
            ,r_transactions.po_header_id			   --po_header_id
            ,p_request_id                              --request_id
            ,SYSDATE                                   --LAST_UPDATE_DATE
	        ,FND_GLOBAL.user_id                        --LAST_UPDATED_BY
	        ,SYSDATE                                   --CREATION_DATE
	        ,FND_GLOBAL.user_id                        --CREATED_BY
            ,r_oc.fecha_order                          --fecha_order
		    );
            xx_debug_pk.debug(' Cant. registros insertados en tabla XX_ENVIO_LOCATION_TEMP = '||sql%rowcount,'1');
          END IF;
        END LOOP; --c_oc

		-- Busco en mi tabla de disponibilidades de envios
		xx_debug_pk.debug(v_calling_sequence||' Busco en mi tabla de disponibilidades de envios.','1');
        FOR r_env_loc IN c_env_loc (r_transactions.po_header_id, l_po_line_id_b, p_request_id)
        LOOP
		  xx_debug_pk.debug(v_calling_sequence||' Encontro en mi tabla de disponibilidades de envios.','1');
          l_child_lot_flag               := NULL;
          l_lot_control_code             := NULL;
          l_parent_child_generation_flag := NULL;

          xx_debug_pk.debug(v_calling_sequence||' Busco info de lote del articulo.','1');

          SELECT msi.child_lot_flag
                ,msi.lot_control_code
                ,msi.parent_child_generation_flag
          INTO l_child_lot_flag
              ,l_lot_control_code
              ,l_parent_child_generation_flag
          FROM mtl_system_items  msi
          WHERE msi.inventory_item_id = r_env_loc.inventory_item_id
          AND   msi.organization_id = r_env_loc.ship_to_organization_id
          ;

		  -- Asigno cantidades
		  xx_debug_pk.debug(v_calling_sequence||' Asigno cantidades.','1');
		  l_cant_asignada   := 0;
	      l_cant_disponible := r_env_loc.disponible;

		  xx_debug_pk.debug(v_calling_sequence||' l_cant_restante_asignar = '||l_cant_restante_asignar,'1');
		  xx_debug_pk.debug(v_calling_sequence||' l_cant_disponible = '||l_cant_disponible,'1');
		  IF l_cant_restante_asignar <= l_cant_disponible THEN
            -- Cantidad restante a asignar es menor al disponible de la location del envio, asigno todo.
			xx_debug_pk.debug(v_calling_sequence||' Cantidad restante a asignar es menor al disponible.','1');
            l_cant_asignada         := l_cant_restante_asignar;
			l_cant_restante_asignar := 0;
			l_cant_disponible       := l_cant_disponible - l_cant_asignada;
          ELSE
		    -- La cantidad a asignar es mayor que el disponible. Asigno solo el disponible y el resto se asignara al location del envio siguiente
			xx_debug_pk.debug(v_calling_sequence||' La cantidad a asignar es mayor que el disponible.','1');
			IF l_cant_disponible = 0 THEN
			  l_cant_asignada         := l_cant_restante_asignar;
			  l_cant_restante_asignar := l_cant_restante_asignar - l_cant_restante_asignar;
			ELSE
  			  l_cant_asignada         := l_cant_disponible;
			  l_cant_restante_asignar := l_cant_restante_asignar - l_cant_disponible;
			  l_cant_disponible       := 0;
			END IF;
		  END IF;

			xx_debug_pk.debug(v_calling_sequence||' Inserto informacion en la tabla XX_PO_OC_RECEP_DISP 1.','1');
			INSERT INTO XX_PO_OC_RECEP_DISP
			(RECEPTION_T_INT_ID
	        ,QUANTITY
	        ,VENDOR_ID
	        ,PO_NUMBER
	        ,LINE_NUMBER
	        ,SHIP_TO_LOCATION_ID
	        ,SHIP_TO_LOCATION_CODE
	        ,SHIP_TO_ORGANIZATION_ID
            ,LINE_LOCATION_ID
	        ,CHILD_LOT_FLAG
	        ,LOT_CONTROL_CODE
	        ,PARENT_CHILD_GENERATION_FLAG
	        ,REQUEST_ID
	        ,LAST_UPDATE_DATE
	        ,LAST_UPDATED_BY
	        ,CREATION_DATE
	        ,CREATED_BY
			)
			VALUES
			(r_transactions.reception_t_int_id          --RECEPTION_T_INT_ID
	        ,l_cant_asignada                            --QUANTITY
	        ,r_env_loc.vendor_id                        --VENDOR_ID
	        ,r_env_loc.po_number                        --PO_NUMBER
	        ,r_env_loc.line_num                         --LINE_NUMBER
	        ,r_env_loc.ship_to_location_id              --SHIP_TO_LOCATION_ID
	        ,r_env_loc.ship_to_location_code            --SHIP_TO_LOCATION_CODE
	        ,r_env_loc.ship_to_organization_id          --SHIP_TO_ORGANIZATION_ID
            ,r_env_loc.line_location_id                 --LINE_LOCATION_ID
	        ,l_child_lot_flag                           --CHILD_LOT_FLAG
	        ,l_lot_control_code                         --LOT_CONTROL_CODE
	        ,l_parent_child_generation_flag             --PARENT_CHILD_GENERATION_FLAG
	        ,p_request_id                               --REQUEST_ID
	        ,SYSDATE                                    --LAST_UPDATE_DATE
	        ,FND_GLOBAL.user_id                         --LAST_UPDATED_BY
	        ,SYSDATE                                    --CREATION_DATE
	        ,FND_GLOBAL.user_id                         --CREATED_BY
			);
            xx_debug_pk.debug(v_calling_sequence||' Cant. registros insertados = '||sql%rowcount,'1');

			xx_debug_pk.debug(v_calling_sequence||' Actualizo disponibilidad en mi tabla xx_envio_location_temp.','1');
			UPDATE xx_envio_location_temp
			SET disponible = disponible - l_cant_asignada
            WHERE request_id = p_request_id
            AND ship_to_location_id = r_env_loc.ship_to_location_id
			AND line_location_id = r_env_loc.line_location_id
            ;
            xx_debug_pk.debug(v_calling_sequence||' Cant. registros actualizados = '||sql%rowcount,'1');

		  IF l_cant_restante_asignar <= 0 THEN
		    -- Ya no tengo mas cantidad a asignar, salgo del loop.
            EXIT;
		  END IF;
        END LOOP; --c_env_loc


          /*
		  SELECT count(1)
          INTO l_oc_cerrada
          FROM po_line_locations_all
          WHERE line_location_id = r_oc.line_location_id
          AND closed_code = 'OPEN'
          ;
          */

      IF l_existe_oc  <> 'Y' THEN
          l_errormsg := 'No se encontro OC para la recepcion';
          RAISE e_cust_exep;
      END IF;

	  --IF l_cant_restante_asignar > 0 THEN
      --    l_errormsg := 'No se pudo asignar toda la cantidad por falta de disponibilidad. Cantidad faltante';
      --    RAISE e_cust_exep;
	  --END IF;
      l_resp_func := update_status(p_reception_t_int_id   => l_reception_t_int_id,
                                   p_error                => l_errormsg,
                                   p_status               => 'VALIDATED',
                                   p_request_id           => p_request_id,
                                   p_mesg_error           => p_mesg_error
                                   );

        EXCEPTION
      WHEN e_cust_exep THEN
        xx_debug_pk.debug(l_errormsg,'1');
        l_resp_func := update_status(p_reception_t_int_id   => l_reception_t_int_id,
                                     p_error                => l_errormsg,
                                     p_status               => 'ERROR',
                                     p_request_id           => p_request_id,
                                     p_mesg_error           => p_mesg_error
                                     );

      WHEN OTHERS THEN
        l_reception_t_int_id := r_transactions.reception_t_int_id;
        IF l_errormsg IS NULL THEN
          l_errormsg := v_calling_sequence||' - '||sqlerrm;
          xx_debug_pk.debug(l_errormsg,'1');
          l_resp_func := update_status(p_reception_t_int_id   => l_reception_t_int_id,
                                       p_error                => l_errormsg,
                                       p_status               => 'ERROR',
                                       p_request_id           => p_request_id,
                                       p_mesg_error           => p_mesg_error
                                       );
        END IF;
      END;

	  COMMIT;
      xx_debug_pk.debug('Hizo COMMIT.','1');
    END LOOP; --c_transactions

    SELECT count(1)
    INTO l_cant_valid
    FROM xx_po_oc_receptions_wms_int
    WHERE request_id = p_request_id
    AND status = 'ERROR'
    ;

    xx_debug_pk.debug('Cantidad con error = '||l_cant_valid,'1');

    IF l_cant_valid > 0 THEN
      xx_debug_pk.debug('Existen recepciones que no han podido ser validadas. Consulte el informe de este concurrente para verificar cada caso.','1');
    ELSE
      --Todas las recepciones se validaron. Se graba en tablas de interfaz standard.
      xx_debug_pk.debug('Todas las recepciones se validaron. Se graba en tablas de interfaz standard.','1');
    END IF;  --l_cant_valid > 0

        FOR r_transactions_valid IN c_transactions_valid
        LOOP
		  BEGIN
              xx_debug_pk.debug(v_calling_sequence||' Verifico que no exista cabecera en tabla rcv_headers_interface.','1');
              savepoint s_trans;
		      BEGIN
                --SELECT 'Y', header_interface_id, group_id
                --INTO l_exist_header, l_header_interface_id, l_group_id
                --FROM rcv_headers_interface
                --WHERE vendor_id = r_transactions_valid.vendor_id
                --AND   asn_type  IS NULL
                --AND   receipt_num = r_transactions_valid.receipt_number
                --;
				l_exist_header := 'N';
                l_header_interface_id := NULL;
                l_group_id            := NULL;

              EXCEPTION
                WHEN NO_DATA_FOUND THEN
                  l_exist_header        := 'N';
                  l_header_interface_id := NULL;
                  l_group_id            := NULL;
              END;

              IF l_exist_header = 'N' THEN
                xx_debug_pk.debug(v_calling_sequence||' Grabacion en tabla rcv_headers_interface.','1');
                l_header_interface_id := rcv_headers_interface_s.NEXTVAL;
                l_group_id            := rcv_interface_groups_s.NEXTVAL;

                INSERT INTO rcv_headers_interface
                (header_interface_id,
                 group_id,
                 processing_status_code,
                 receipt_source_code,
                 transaction_type,
                 vendor_id,
                 expected_receipt_date,
                 validation_flag,
                 --asn_type,
                 auto_transact_code,
                 receipt_num,
                 last_update_date,
                 last_updated_by,
                 last_update_login,
                 creation_date,
                 created_by,
                 shipped_date,
                 ship_to_organization_id,
                 waybill_airbill_num,
                 packing_slip
                --shipment_num
                )
                VALUES(l_header_interface_id,                             --header_interface_id
                       l_group_id,                                        --group_id
                       'PENDING',                                         --processing_status_code
                       'VENDOR',                                          --receipt_source_code
                       'NEW',                                             --transaction_type
                       r_transactions_valid.vendor_id,                    --vendor_id
                       r_transactions_valid.receipt_date,                 --expected_receipt_date
                       'Y',                                               --validation_flag
                       --'ASN',                                           --asn_type
                       'DELIVER',                                         --auto_transact_code
                       NULL,     -- r_transactions_valid.receipt_number,               --receipt_num
                       SYSDATE,                                           --last_update_date,
                       l_insert_user_id,                                  --last_updated_by
                       l_insert_user_id,                                  --last_update_login
                       SYSDATE,                                           --creation_date
                       l_insert_user_id,                                  --created_by
                       r_transactions_valid.receipt_date,                 --shipped_date
                       r_transactions_valid.ship_to_organization_id,      --ship_to_organization_id
                       r_transactions_valid.waybill_airbill,              --waybill_airbill_num
                       r_transactions_valid.remito                        --packing_slip
                       --r_transactions_valid.receipt_number              --shipment_num
                      );

                XX_DEBUG_PK.debug(V_CALLING_SEQUENCE
                               || '. Se insertaron: ' || NVL(sql%ROWCOUNT,0)
                               || ' registros en tabla rcv_headers_interface.'
                               ,'1' );


              END IF;

              xx_debug_pk.debug(v_calling_sequence||' Grabacion en tabla rcv_transactions_interface.','1');
              --inserta en transaccion
              INSERT INTO rcv_transactions_interface
              (interface_transaction_id,
               header_interface_id,
               group_id,
               transaction_type,
               transaction_date,
               processing_status_code,
               processing_mode_code,
               transaction_status_code,
               --po_line_id,
               --item_id,
               quantity,
               unit_of_measure,
               --po_line_location_id,
               auto_transact_code,
               receipt_source_code,
               item_num,
               to_organization_id,
               source_document_code,
               document_num,
               document_line_num,
               validation_flag,
               last_update_date,
               last_updated_by,
               last_update_login,
               creation_date,
               created_by,
               --shipped_date,
               --po_header_id,
               --shipment_num,
               --document_shipment_line_num,
               ship_to_location_id,
               --ship_to_location_code
               deliver_to_location_id,
               deliver_to_location_code,
               subinventory,
			   locator,
               packing_slip,
			   po_line_location_id
               ----locator_id
              )
              VALUES
              (rcv_transactions_interface_s.NEXTVAL,             --interface_transaction_id
               l_header_interface_id,                            --header_interface_id
               l_group_id,                                       --group_id
               'RECEIVE',                                        --transaction_type
               r_transactions_valid.shipped_date,                --transaction_date
               'PENDING',                                        --processing_status_code
               'BATCH',                                          --processing_mode_code
               'PENDING',                                        --transaction_status_code
               --l_po_line_id,                                   --po_line_id
               --l_item_id,                                      --item_id
               r_transactions_valid.quantity,   --r_transactions_valid.shipped_qty,                 --quantity
               r_transactions_valid.unit_meas_lookup_code,       --unit_of_measure
               'DELIVER',                                        --auto_transact_code
               'VENDOR',                                         --receipt_source_code
               r_transactions_valid.item_number,                 --item_num
               r_transactions_valid.ship_to_organization_id,     --to_organization_id  -- En uva parece ser NULL
               'PO',                                             --source_document_code
               r_transactions_valid.po_number,                   --document_num
               r_transactions_valid.line_number,                 --document_line_num
               'Y',                                              --validation_flag
               SYSDATE,                                          --last_update_date
               l_insert_user_id,                                 --last_updated_by
               l_insert_user_id,                                 --last_update_login
               SYSDATE,                                          --creation_date
               l_insert_user_id,                                 --created_by
               --r_transactions.receipt_date,                      --shipped_date
               --r_transactions.po_header_id,                      --po_header_id
               --r_transactions.receipt_number                     --shipment_num
               --'1',                                               --document_shipment_line_num
               --l_line_location_id                                 --ship_to_location_id
               r_transactions_valid.ship_to_location_id,                  --ship_to_location_id
               --r_transactions.location_code                                      --ship_to_location_code
               r_transactions_valid.ship_to_location_id,          --deliver_to_location_id
               r_transactions_valid.ship_to_location_code,         --deliver_to_location_code
               r_transactions_valid.subinventory,                 --subinventory
			   r_transactions_valid.locator,                       --locator
               r_transactions_valid.remito,                        --packing_slip
			   ----r_transactions_valid.cust_field_l3                  --po_line_location_id
			   r_transactions_valid.line_location_id                  --po_line_location_id
               ----1966                                               --locator_id
              );

              XX_DEBUG_PK.debug(V_CALLING_SEQUENCE
                               || '. Se insertaron: ' || NVL(sql%ROWCOUNT,0)
                               || ' registros en tabla rcv_transactions_interface.'
                               ,'1' );


              xx_debug_pk.debug(v_calling_sequence||' Grabacion en tabla mtl_transaction_lots_interface.','1');
              IF r_transactions_valid.lot_control_code = 2 THEN
                IF (r_transactions_valid.child_lot_flag = 'Y' AND r_transactions_valid.parent_child_generation_flag = 'C'  ) THEN
                  xx_debug_pk.debug(v_calling_sequence||' Grabo parent_lot_number.','1');
                  l_parent_lot_number := r_transactions_valid.parent_lot_number;
                ELSE
                  xx_debug_pk.debug(v_calling_sequence||' No grabo parent_lot_number.','1');
                  l_parent_lot_number := NULL;
                END IF;

                xx_debug_pk.debug(v_calling_sequence||' Grabo en tabla mtl_transaction_lots_interface.','1');
                INSERT INTO MTL_TRANSACTION_LOTS_INTERFACE
                ( TRANSACTION_INTERFACE_ID,
                LAST_UPDATE_DATE,
                LAST_UPDATED_BY,
                CREATION_DATE,
                CREATED_BY,
                LAST_UPDATE_LOGIN,
                LOT_NUMBER,
                PARENT_LOT_NUMBER,
                TRANSACTION_QUANTITY,
                PRODUCT_CODE,
                PRODUCT_TRANSACTION_ID
                )
                VALUES
                ( MTL_MATERIAL_TRANSACTIONS_S.NEXTVAL,  --TRANSACTION_INTERFACE_ID
                SYSDATE,                                --LAST_UPDATE_DATE
                FND_GLOBAL.user_id,                     --LAST_UPDATED_BY
                SYSDATE,                                --CREATION_DATE
                FND_GLOBAL.user_id,                     --CREATED_BY
                FND_GLOBAL.user_id,                     --LAST_UPDATE_LOGIN
                r_transactions_valid.receipt_number,    --LOT_NUMBER
                l_parent_lot_number,                    --PARENT_LOT_NUMBER
                r_transactions_valid.quantity,   --r_transactions_valid.shipped_qty,       --TRANSACTION_QUANTITY
                'RCV',                                  --PRODUCT_CODE
                RCV_TRANSACTIONS_INTERFACE_S.CURRVAL    --PRODUCT_TRANSACTION_ID
                );
              END IF;

              XX_DEBUG_PK.debug(V_CALLING_SEQUENCE
                               || '. Se insertaron: ' || NVL(sql%ROWCOUNT,0)
                               || ' registros en tabla mtl_transaction_lots_interface.'
                               ,'1' );

              l_resp_func := update_status(p_reception_t_int_id   => '',
                                           p_error                => NULL,
                                           p_status               => 'PROCESSED',
                                           p_request_id           => p_request_id,
                                           p_mesg_error           => p_mesg_error
                                          );
              XX_DEBUG_PK.debug(V_CALLING_SEQUENCE
                               || '. Se grabo estado a PROCESSED.','1' );
          EXCEPTION
            WHEN OTHERS THEN
              xx_debug_pk.debug(v_calling_sequence||' Error inesperado al grabar info. en las tablas de interfaz standard. '||SQLERRM,'1');
			  l_errormsg := 'Error inesperado al grabar info. en las tablas de interfaz standard. '||SQLERRM;
              rollback to s_trans;

			  l_resp_func := update_status(p_reception_t_int_id   => r_transactions_valid.reception_t_int_id,
                                           p_error                => l_errormsg,
                                           p_status               => 'ERROR',
                                           p_request_id           => p_request_id,
                                           p_mesg_error           => p_mesg_error
                                          );

          END;

        END LOOP; --c_transactions_valid

		xx_debug_pk.debug(v_calling_sequence||' Elimino registros de tabla XX_PO_OC_RECEP_DISP.','1');
		DELETE FROM xx_po_oc_recep_disp
		WHERE request_id = p_request_id
        ;

	    xx_debug_pk.debug(v_calling_sequence||' Elimino registros de tabla XX_ENVIO_LOCATION_TEMP.','1');
        DELETE FROM xx_envio_location_temp
        WHERE request_id = p_request_id
        ;


		/*
        l_resp_func := update_status(p_reception_t_int_id   => '',
                                     p_error                => NULL,
                                     p_status               => 'PROCESSED',
                                     p_request_id           => p_request_id,
                                     p_mesg_error           => p_mesg_error
                                    );
        */


    RETURN TRUE;

    EXCEPTION
        WHEN OTHERS THEN
            xx_debug_pk.debug(v_calling_sequence||' Error general Inesperado. '||sqlerrm,'1');
            p_mesg_error := v_calling_sequence||'.Error inesperado al insertar datos en la tabla ra_interface_lines - '||SQLERRM;
            RETURN FALSE;
END insert_interface_data;


/*=========================================================================+
|                                                                          |
| Public Function                                                          |
|    recep_oc_desde_asn                                                       |
|                                                                          |
| Description                                                              |
|    Proceso para recepcionar OC desde archivo de interfaz de ASN          |
|                                                                          |
+=========================================================================*/
FUNCTION recep_oc_desde_asn(p_procesar_desde_fecha  IN      DATE
                            ,p_procesar_hasta_fecha  IN      DATE
                            ,p_nro_recepcion         IN      VARCHAR2
                            ,p_dir_envio             IN      VARCHAR2
                            ,p_debug_flag            IN      VARCHAR2
                            ,p_request_id            IN      NUMBER
                            ,p_mesg_error            OUT     VARCHAR2
                            ) RETURN BOOLEAN
IS
  -- ---------------------------------------------------------------------------
  -- Declaracion de Variables.
  -- ---------------------------------------------------------------------------
  v_calling_sequence     VARCHAR2(2000);
  v_request_id           NUMBER(15);
  error_irrecup          EXCEPTION;

BEGIN
  -- ---------------------------------------------------------------------------
  -- Inicializo variables Grales de Ejecucion.
  -- ---------------------------------------------------------------------------
  v_calling_sequence := 'XX_WMS_INTERGRATIONS_PK.RECEP_OC_DESDE_ASN';
  v_request_id       := fnd_global.conc_request_id;

  -- ---------------------------------------------------------------------------
  -- Seteo el nivel de debug de acuerdo al parametro.
  -- ---------------------------------------------------------------------------
  IF p_debug_flag = 'Y' THEN
     BEGIN
       xx_debug_pk.force_on
                  (p_output          => 'CONC_LOG'
                  ,p_level           => 1
                  ,p_directory       => NULL
                  ,p_file            => NULL
                  ,p_other_statement => NULL
                  ,p_message_length  => 4000
                  );
     EXCEPTION
       WHEN OTHERS THEN
         RAISE_APPLICATION_ERROR(-20000
                                ,'Error al llamar al procedimiento ' ||
                                 'XX_DEBUG_PK.FORCE_ON. '            ||
                                 SQLERRM
                                );
     END;
  END IF;
  xx_debug_pk.debug(v_calling_sequence,'1');

  -- ---------------------------------------------------------------------------
  -- Despliego Parametros.
  -- ---------------------------------------------------------------------------
  xx_debug_pk.debug(v_calling_sequence||'. Flag de debug: '||p_debug_flag,'1');

  -- ---------------------------------------------------------------------------
  -- Lleno tabla de interfaz standard ra_interface_lines.
  -- ---------------------------------------------------------------------------

  IF NOT insert_interface_data(p_request_id           => p_request_id,
                               p_nro_recepcion        => p_nro_recepcion,
                               p_mesg_error           => p_mesg_error
                              ) THEN
      RAISE error_irrecup;
  END IF;

  RETURN TRUE;
EXCEPTION
  WHEN error_irrecup THEN
      XX_DEBUG_PK.debug(P_MESG_ERROR,1);
      RETURN FALSE;
  when OTHERS then
      P_MESG_ERROR := 'Error inesperado procedimiento: XX_INV_OC_RECEPTIONS_PKG.MAIN_RECEP - '
                   || SUBSTR(SQLERRM, 1, 2000);
      xx_debug_pk.debug(P_MESG_ERROR,1);
      return false;

END recep_oc_desde_asn;


/*=========================================================================+
|                                                                          |
| Public Function                                                          |
|    delete_processed                                                      |
|                                                                          |
| Description                                                              |
|    Elimina registros procesados recepciones OC.                          |
|                                                                          |
| Parameters                                                               |
| P_DEBUG_FLAG          IN     VARCHAR2                                    |
| P_REQUEST_ID          IN     NUMBER                                      |
| P_MESG_ERROR          OUT    varchar2                                    |
+=========================================================================*/
FUNCTION delete_processed( p_debug_flag          IN     VARCHAR2,
                           p_request_id          IN     NUMBER,
                           p_mesg_error          OUT    VARCHAR2
                         ) RETURN BOOLEAN
IS
  -- ---------------------------------------------------------------------------
  -- Declaracion de Variables.
  -- ---------------------------------------------------------------------------
  v_calling_sequence     VARCHAR2(2000);

BEGIN
  -- ---------------------------------------------------------------------------
  -- Seteo el nivel de debug de acuerdo al parametro.
  -- ---------------------------------------------------------------------------

     IF p_debug_flag = 'Y' THEN
       BEGIN
         xx_debug_pk.force_on
                  (p_output          => 'CONC_LOG'
                  ,p_level           => 1
                  ,p_directory       => NULL
                  ,p_file            => NULL
                  ,p_other_statement => NULL
                  ,p_message_length  => 4000
                  );
       EXCEPTION
         WHEN others THEN
           RAISE_APPLICATION_ERROR(-20000
                                ,'Error al llamar al procedimiento ' ||
                                 'XX_DEBUG_PK.FORCE_ON. '            ||
                                 SQLERRM
                                );
       END;
     END IF;

     xx_debug_pk.debug(v_calling_sequence,'1');

    -- ---------------------------------------------------------------------------
    -- Elimino registros de tabla xx_inv_oc_receptions_int
    -- ---------------------------------------------------------------------------
    DELETE FROM xx_po_oc_receptions_wms_int t
    WHERE t.status = 'PROCESSED'
    ;

    RETURN TRUE;
EXCEPTION
  WHEN OTHERS THEN
      P_MESG_ERROR := 'Error inesperado procedimiento: delete_processed - '
                   || SUBSTR(SQLERRM, 1, 2000);
      xx_debug_pk.debug(P_MESG_ERROR,1);
      RETURN FALSE;

END delete_processed;


/*=========================================================================+
|                                                                          |
| Public Function                                                          |
|    parent_lot_number_update                                              |
|                                                                          |
| Description                                                              |
|    Proceso para actualizar los parent_lot_number del maestro de lote     |
|    y transacciones por lote                                              |
|                                                                          |
|                                                                          |
+=========================================================================*/
PROCEDURE parent_lot_number_update(errbuf                  OUT     VARCHAR2
                                  ,retcode                 OUT     NUMBER
                                  ,p_lot_number            IN      VARCHAR2
                                  ,p_organization_code     IN      VARCHAR2
                                  ,p_debug_flag            IN      VARCHAR2
                                   )
IS
  l_etapa                        VARCHAR2(200);
  l_org_habilitada               VARCHAR2(1);
  l_tipo_transac_habilitada      VARCHAR2(1);
  l_order_priority               VARCHAR2(250);
  l_cant_ok                      NUMBER := 0;
  l_cant_bad                     NUMBER := 0;

  CURSOR c_ppal IS
  SELECT mtln.transaction_id
        ,mtln.organization_id
        ,mtln.transaction_date
        ,mtln.lot_number
        ,mtln.inventory_item_id
        ,mtln.transaction_source_id
        ,mtln.product_code
        ,mtln.product_transaction_id
        ,mtln.serial_transaction_id
  FROM mtl_transaction_lot_numbers  mtln
      ,mtl_parameters               mp
  WHERE NVL(mtln.attribute15, 'N') <> 'Y'
  AND   mtln.lot_number = NVL(p_lot_number, mtln.lot_number)
  AND   mtln.organization_id = mp.organization_id
  AND   mp.organization_code = NVL(p_organization_code, mp.organization_code)
  AND   mtln.transaction_date > TO_DATE('01/05/2019', 'DD/MM/YYYY')
  ;

BEGIN
  IF p_debug_flag = 'Y' THEN
    xx_debug_pk.force_on
                    (p_output          => 'CONC_LOG'
                    ,p_level           => 1
                    ,p_directory       => NULL
                    ,p_file            => NULL
                    ,p_other_statement => NULL
                    ,p_message_length  => 4000
                    );
  END IF;

  xx_debug_pk.debug('Comienzo');
  FOR r_ppal IN c_ppal
  LOOP
    BEGIN
      savepoint s_ppal;
      l_order_priority          := NULL;
      l_org_habilitada          := NULL;
      l_tipo_transac_habilitada := NULL;

      -- Validacion de habilitacion de organizacion de inventario
      l_etapa := 'Validacion de habilitacion de organizacion de inventario.';
      xx_debug_pk.debug('Paso 1 orgnization_id = '||r_ppal.organization_id);
      BEGIN
	    SELECT 'Y'
        INTO l_org_habilitada
        FROM fnd_lookup_values_vl      flv
            ,mtl_parameters            mp
        WHERE flv.lookup_type                         = 'XX_WMS_ASN_ORG_ENABLED'
        AND   mp.organization_code                    = flv.lookup_code
        AND   flv.enabled_flag                        = 'Y'
        AND   trunc(nvl(flv.end_date_active,sysdate)) >= trunc(sysdate)
        AND   mp.organization_id                      = r_ppal.organization_id
        ;
      EXCEPTION
	    WHEN NO_DATA_FOUND THEN
		  l_org_habilitada := 'N';
		  xx_debug_pk.debug('Paso 1.1');
      END;

      IF NVL(l_org_habilitada, 'N') = 'Y' THEN
        -- Validacion de habilitacion de tipo de transaccion
        l_etapa := 'Validacion de habilitacion de tipo de transaccion.';
        xx_debug_pk.debug('Paso 2 transaction_id = '||r_ppal.transaction_id);
        BEGIN
          SELECT mtt_dfv.xx_wms_cloud_enabled
          INTO l_tipo_transac_habilitada
          FROM mtl_material_transactions     mmt
              ,mtl_transaction_types         mtt
              ,mtl_transaction_types_dfv     mtt_dfv
          WHERE mmt.transaction_type_id        = mtt.transaction_type_id
          AND   mmt.transaction_id             = r_ppal.transaction_id
          AND   mtt.rowid                      = mtt_dfv.row_id
          ;
		EXCEPTION
		  WHEN NO_DATA_FOUND THEN
		    l_tipo_transac_habilitada := 'N';
			xx_debug_pk.debug('Paso 2.1');
		END;
      END IF;

      IF NVL(l_org_habilitada, 'N') = 'Y' AND NVL(l_tipo_transac_habilitada, 'N') = 'Y' THEN
        --Busqueda del order_priority
        l_etapa := 'Busqueda del order_priority.';
        xx_debug_pk.debug('Paso 3 lot_number = '||r_ppal.lot_number);
        xx_debug_pk.debug('Paso 3 inventory_item_id = '||r_ppal.inventory_item_id);
        xx_debug_pk.debug('Paso 3 transaction_source_id = '||r_ppal.transaction_source_id);

		BEGIN
          SELECT gbh_dfv.lote_principal--gbh.order_priority
            INTO l_order_priority
          FROM mtl_transaction_lot_numbers   mtln
              ,gme_batch_header              gbh
              ,gme_batch_header_dfv          gbh_dfv
          WHERE mtln.transaction_source_id     = gbh.batch_id
          AND   gbh.organization_id            = mtln.organization_id
          AND   mtln.lot_number                = r_ppal.lot_number
          AND   mtln.inventory_item_id         = r_ppal.inventory_item_id
          AND   mtln.transaction_source_id     = r_ppal.transaction_source_id
          AND   gbh.rowid                      = gbh_dfv.row_id
          AND   rownum < 2
          ;
          xx_debug_pk.debug('Paso 3.1 l_order_priority = '||l_order_priority);
        EXCEPTION
		  WHEN NO_DATA_FOUND THEN
		    xx_debug_pk.debug('Paso 3.2');
			l_order_priority := NULL;
		END;

        IF l_order_priority IS NOT NULL THEN
          --Actualizacion del parent_lot_number en tabla mtl_lot_numbers
          l_etapa := 'Actualizacion del parent_lot_number en tabla mtl_lot_numbers.';
          xx_debug_pk.debug('Paso 4');

          UPDATE mtl_lot_numbers
          SET parent_lot_number = l_order_priority
          WHERE inventory_item_id = r_ppal.inventory_item_id
          AND   organization_id   = r_ppal.organization_id
          AND   lot_number        = r_ppal.lot_number
          ;

          --Actualizacion del parent_lot_number en tabla mtl_transaction_lot_numbers
          l_etapa := 'Actualizacion del parent_lot_number en tabla mtl_transaction_lot_numbers.';
          xx_debug_pk.debug('Paso 5');

          UPDATE mtl_transaction_lot_numbers
          SET parent_lot_number = l_order_priority
             ,attribute15       = 'Y'
          WHERE inventory_item_id = r_ppal.inventory_item_id
          AND   organization_id   = r_ppal.organization_id
          AND   lot_number        = r_ppal.lot_number
          ;

          xx_debug_pk.debug('Paso 6');
          l_cant_ok := l_cant_ok + 1;
        END IF;
        COMMIT;
      END IF;
    EXCEPTION
    WHEN OTHERS THEN
      ROLLBACK TO s_ppal;
      l_cant_bad := l_cant_bad + 1;
      xx_debug_pk.debug('Paso 7');
      xx_debug_pk.debug('Error inesperado durante '||l_etapa||' - '||SQLERRM);
    END;
  END LOOP;

  FND_FILE.Put_Line( FND_FILE.OUTPUT, 'INFORME DE TRANSACCIONES ACTUALIZADAS:');
  FND_FILE.Put_Line( FND_FILE.OUTPUT, '------------------------------------------------------------------------------------');
  FND_FILE.Put_Line( FND_FILE.OUTPUT, '');
  FND_FILE.Put_Line( FND_FILE.OUTPUT, 'Cantidad actualizada correctamente: '||l_cant_ok);
  FND_FILE.Put_Line( FND_FILE.OUTPUT, 'Cantidad actualizada con error: '||l_cant_bad);
  FND_FILE.Put_Line( FND_FILE.OUTPUT, '');
  FND_FILE.Put_Line( FND_FILE.OUTPUT, 'De haber errores para mas informacion ejecute el concurrente con el debug flag en Si y consulte el log del mismo.');

  xx_debug_pk.debug('Fin');
EXCEPTION
  WHEN OTHERS THEN
      xx_debug_pk.debug('Paso 8');
      xx_debug_pk.debug('Error inesperado durante '||l_etapa||' - '||SQLERRM);

END parent_lot_number_update;

/*=========================================================================+
|                                                                          |
| Public Procedure                                                         |
|    asn_file_gen_pv                                                       |
|                                                                          |
| Description                                                              |
|    Proceso para cargar generar archivo de interfaz de Pedido de Venta    |
|    hacia WMS                                                             |
|                                                                          |
|                                                                          |
+=========================================================================*/
PROCEDURE asn_file_gen_pv (errbuf                  OUT     VARCHAR2
                          ,retcode                 OUT     NUMBER
                          ,p_source_header_number  IN    VARCHAR2
                          ,p_debug_flag            IN    VARCHAR2
						  )
IS
  -- Variables Locales
  l_company_code              VARCHAR2(50);

  l_xml_header                VARCHAR2(4000);
  l_ListOfOrders              VARCHAR2(4000);
  l_footer                    VARCHAR2(4000);
  l_order_hdr                 VARCHAR2(4000);
  l_order_dtl                 VARCHAR2(4000);

  l_etapa                     VARCHAR2(200);
  l_po_header_id_corriente    NUMBER;
  l_file_opened               VARCHAR2(1);
  l_cont_lin                  NUMBER;
  l_cabecera_grabada          VARCHAR2(1);

  output_file                 utl_file.file_type;
  max_linesize                NUMBER := 32000;
  l_file_name                 VARCHAR2(60);
  l_ord_qty_l                 NUMBER;

  -- Cursor Principal
  CURSOR c_ppal IS
    SELECT
    --CABECERA
           mp_dfv.xx_wms_cloud_facility_code_pv        facility_code_h  --(organizacion de inventario R12)
          ,l_company_code                              company_code_h
          ,wdv.source_header_number                    order_nbr_h
          ,'COMUN'                                     order_type_h
          ,To_Char(wdv.CREATION_DATE,'YYYYMMDD')       ord_date_h
          ,NULL                                        exp_date_h
          ,To_Char(wdv.CREATION_DATE,'YYYYMMDD')       req_ship_date_h
          ,NULL                                        dest_facility_code_h
          ,SUBSTR(hp.party_name, 1, 49)                cust_name_h
          ,substr(hzl.address1||' - '||hzl.city||' - '||hzl.postal_code||' - '||hzl.province||' - '||hzl.country, 1, 69) cust_addr_h
          ,NULL                                        cust_addr2_h
          ,NULL                                        cust_addr3_h
          ,NULL                                        ref_nbr_h
          ,'CREATE'                                    action_code_h
          ,NULL                                        route_nbr_h
		  --,SUBSTR(wdv.source_header_number, length(wdv.source_header_number))  route_nbr_h
          ,NULL                                        cust_city_h
          ,NULL                                        cust_state_h
          ,NULL                                        cust_zip_h
          ,NULL                                        cust_country_h
          ,NULL                                        cust_phone_nbr_h
          ,NULL                                        cust_email_h
          ,NULL                                        cust_contact_h
          --,hca.account_number                          cust_nbr_h
		  ,SUBSTR(wdv.source_header_number, length(wdv.source_header_number))  cust_nbr_h
          ,NULL                                        shipto_facility_code_h
          ,NULL                                        shipto_name_h
          ,NULL                                        shipto_addr_h
          ,NULL                                        shipto_addr2_h
          ,NULL                                        shipto_addr3_h
          ,NULL                                        shipto_city_h
          ,NULL                                        shipto_state_h
          ,NULL                                        shipto_zip_h
          ,NULL                                        shipto_country_h
          ,NULL                                        shipto_phone_nbr_h
          ,NULL                                        shipto_email_h
          ,NULL                                        shipto_contact_h
          ,NULL                                        dest_company_code_h
          ,1                                           priority_h
          ,NULL                                        ship_via_code_h
          ,NULL                                        carrier_account_nbr_h
          ,NULL                                        payment_method_h
          ,NULL                                        host_allocation_nbr_h
          ,NULL                                        customer_po_nbr_h
          ,NULL                                        sales_order_nbr_h
          ,NULL                                        sales_channel_h
          ,NULL                                        dest_dept_nbr_h
          ,NULL                                        start_ship_date_h
          ,NULL                                        stop_ship_date_h
          ,NULL                                        spl_instr_h
          ,NULL                                        vas_group_code_h
          ,NULL                                        currency_code_h
          ,NULL                                        stage_location_barcode_h
          ,wdv.source_header_id                        cust_field_1_h
          ,NULL                                        cust_field_2_h
          ,NULL                                        cust_field_3_h
          ,NULL                                        cust_field_4_h
          ,NULL                                        cust_field_5_h
          ,NULL                                        ob_lpn_type_h
          ,NULL                                        gift_msg_h
          ,NULL                                        sched_ship_date_h
          ,NULL                                        customer_po_type_h
          ,NULL                                        customer_vendor_code_h
          ,NULL                                        cust_date_1_h
          ,NULL                                        cust_date_2_h
          ,NULL                                        cust_date_3_h
          ,NULL                                        cust_date_4_h
          ,NULL                                        cust_date_5_h
          ,NULL                                        cust_number_1_h
          ,NULL                                        cust_number_2_h
          ,NULL                                        cust_number_3_h
          ,NULL                                        cust_number_4_h
          ,NULL                                        cust_number_5_h
          ,NULL                                        cust_decimal_1_h
          ,NULL                                        cust_decimal_2_h
          ,NULL                                        cust_decimal_3_h
          ,NULL                                        cust_decimal_4_h
          ,NULL                                        cust_decimal_5_h
          ,NULL                                        cust_short_text_1_h
          ,NULL                                        cust_short_text_2_h
          ,NULL                                        cust_short_text_3_h
          ,NULL                                        cust_short_text_4_h
          ,NULL                                        cust_short_text_5_h
          ,NULL                                        cust_short_text_6_h
          ,NULL                                        cust_short_text_7_h
          ,NULL                                        cust_short_text_8_h
          ,NULL                                        cust_short_text_9_h
          ,NULL                                        cust_short_text_10_h
          ,NULL                                        cust_short_text_11_h
          ,NULL                                        cust_short_text_12_h
          ,NULL                                        cust_long_text_1_h
          ,NULL                                        cust_long_text_2_h
          ,NULL                                        cust_long_text_3_h
          ,NULL                                        order_nbr_to_replace_h
		  ,wdv.organization_id
          ------------------------------------------------------------------------------------------------------
          --LINEAS
          ,wdv.delivery_detail_id
          ,substr(wdv.source_line_number, 1, DECODE(instr(wdv.source_line_number, '.')-1, -1, length(wdv.source_line_number), instr(wdv.source_line_number, '.')-1)) seq_nbr_l
          ,NULL                                        item_alternate_code_l
          ,msi.segment1                                item_part_a_l
          ,NULL                                        item_part_b_l
          ,NULL                                        item_part_c_l
          ,NULL                                        item_part_d_l
          ,NULL                                        item_part_e_l
          ,NULL                                        item_part_f_l
          ,NULL                                        pre_pack_code_l
          ,NULL                                        pre_pack_ratio_l
          ,NULL                                        pre_pack_ratio_seq_l
          ,NULL                                        pre_pack_total_units_l
          ---------------------------------------------------------------------------------------------------------------------------
          --,DECODE(SUBSTR(msi.segment1, 1, 2), 'PA', wdv.requested_quantity2 ,wdv.requested_quantity) ord_qty_l
		      ,NULL                                        ord_qty_l  -- Se cambio por logica mas adelante, buscar logica_ord_qty_l
		      --,wdv.requested_quantity2
          ,ROUND(wdv.requested_quantity2,2)            requested_quantity2                     -- Leo 07/05/2020
		      ,wdv.requested_quantity
          ,msi.primary_uom_code                        primary_uom_code                        -- Fit0 2024/11/06
          ---------------------------------------------------------------------------------------------------------------------------
		      ,NULL                                        req_cntr_nbr_l
          ,'CREATE'                                    action_code_l
          ,NULL                                        batch_nbr_l
          ,NULL                                        invn_attr_a_l
          ,NULL                                        invn_attr_b_l
          ,NULL                                        invn_attr_c_l
          ,NULL                                        cost_l
          ,NULL                                        sale_price_l
          ,NULL                                        po_nbr_l
          ,NULL                                        shipment_nbr_l
          ,NULL                                        dest_facility_attr_a_l
          ,NULL                                        dest_facility_attr_b_l
          ,NULL                                        dest_facility_attr_c_l
          ,NULL                                        ref_nbr_1_l
          ,NULL                                        host_ob_lpn_nbr_l
          ,NULL                                        spl_instr_l
          ,NULL                                        vas_activity_code_l
          ,NULL                                        cust_field_1_l
          ,NULL                                        cust_field_2_l
          ,NULL                                        cust_field_3_l
          ,NULL                                        cust_field_4_l
          ,NULL                                        cust_field_5_l
          ,NULL                                        voucher_nbr_l
          ,NULL                                        voucher_amount_l
          ,NULL                                        voucher_exp_date_l
          ,NULL                                        req_pallet_nbr_l
          ,NULL                                        lock_code_l
          ,NULL                                        serial_nbr_l
          ,NULL                                        item_barcode_l
          ,NULL                                        uom_l
          ,NULL                                        cust_date_1_l
          ,NULL                                        cust_date_2_l
          ,NULL                                        cust_date_3_l
          ,NULL                                        cust_date_4_l
          ,NULL                                        cust_date_5_l
          ,NULL                                        cust_number_1_l
          ,NULL                                        cust_number_2_l
          ,NULL                                        cust_number_3_l
          ,NULL                                        cust_number_4_l
          ,NULL                                        cust_number_5_l
          ,NULL                                        cust_decimal_1_l
          ,NULL                                        cust_decimal_2_l
          ,NULL                                        cust_decimal_3_l
          ,NULL                                        cust_decimal_4_l
          ,NULL                                        cust_decimal_5_l
          ,NULL                                        cust_short_text_1_l
          ,NULL                                        cust_short_text_2_l
          ,NULL                                        cust_short_text_3_l
          ,NULL                                        cust_short_text_4_l
          ,NULL                                        cust_short_text_5_l
          ,NULL                                        cust_short_text_6_l
          ,NULL                                        cust_short_text_7_l
          ,NULL                                        cust_short_text_8_l
          ,NULL                                        cust_short_text_9_l
          ,NULL                                        cust_short_text_10_l
          ,NULL                                        cust_short_text_11_l
          ,NULL                                        cust_short_text_12_l
          ,NULL                                        cust_long_text_1_l
          ,NULL                                        cust_long_text_2_l
          ,NULL                                        cust_long_text_3_l
          ,NULL                                        invn_attr_d_l
          ,NULL                                        invn_attr_e_l
          ,NULL                                        invn_attr_f_l
          ,NULL                                        invn_attr_g_l
          ,NULL                                        ship_request_line_l
      FROM --wsh_deliverables_v    wdv
	  -- Reemplazo de vista ----------------------------------------------------------
          wsh.wsh_delivery_details   wdv
          ,wsh_delivery_assignments   wda
          ,fnd_lookup_values          flv_source
          ,wms_license_plate_numbers  wlpn
          ,fnd_lookup_values          flv_wms
	  --------------------------------------------------------------------------------
          ,mtl_system_items           msi
          ,mtl_parameters             mp
          ,mtl_parameters_dfv         mp_dfv
		  ,hz_cust_accounts           hca
          ,hz_parties                 hp
          ,hz_locations               hzl
     WHERE wdv.inventory_item_id    = msi.inventory_item_id
	  -- Reemplazo de vista ----------------------------------------------------------
        AND wda.delivery_detail_id = wdv.delivery_detail_id
        AND flv_source.lookup_type = 'SOURCE_SYSTEM'
        AND flv_source.lookup_code = wdv.source_code
        AND nvl(wdv.line_direction, 'O') IN (
            'O',
            'IO'
        )
        AND flv_source.language = userenv('LANG')
        AND flv_source.view_application_id = 665
        AND flv_source.security_group_id = 0
        AND flv_wms.lookup_type (+) = 'WMS_LPN_CONTEXT'
        AND flv_wms.language (+) = userenv('LANG')
        AND wdv.lpn_id = wlpn.lpn_id (+)
        AND flv_wms.lookup_code (+) = TO_CHAR(wlpn.lpn_context)
        AND flv_wms.view_application_id (+) = 700
        AND flv_wms.security_group_id (+) = 0
        AND nvl(wda.type, 'S') IN (
            'S',
            'C'
        )
	  --------------------------------------------------------------------------------
	   AND wdv.organization_id      = msi.organization_id
       AND wdv.organization_id      = mp.organization_id
       AND mp.rowid                 = mp_dfv.row_id
       AND wdv.source_header_number = p_source_header_number
       AND NVL(wdv.container_flag, 'N') = 'N'
       AND wdv.source_code          = 'OE'
       AND released_status         IN ('N',
                                       'R',
                                       'S',
                                       'Y',
                                       'B',
                                       'X'
                                      )
       AND msi.segment1        NOT IN ('FR0698', 'FR0699') -- Excluir 1:PALLET  2:CAJAS DE CARTON VACIAS PARA REPOSICION
       AND wdv.creation_date         > TO_DATE('01/05/2019', 'DD/MM/YYYY')
	   --AND NVL(wdv.attribute15, 'N')  = 'N'
     AND (NVL(wdv.attribute15, 'N')='N'  OR wdv.source_header_number =  5230)
	   AND wdv.customer_id            = hca.cust_account_id
       AND hca.party_id               = hp.party_id
       AND wdv.ship_to_location_id    = hzl.location_id
	   AND mp_dfv.xx_wms_cloud_facility_code_pv IS NOT NULL
--AND msi.segment1 IN  ('PA0408','PA0406','PA0402')
       ;

--and msi.segment1 not  in ('PA0408','PA0406','PA0402')

BEGIN
  savepoint s_ppal;
  IF p_debug_flag = 'Y' THEN
    xx_debug_pk.force_on (p_output          => 'CONC_LOG'
                         ,p_level           => 1
                         ,p_directory       => NULL
                         ,p_file            => NULL
                         ,p_other_statement => NULL
                         ,p_message_length  => 4000
                         );
  END IF;
  xx_debug_pk.debug('Comienzo');

  -- Busco empresa para WMS
  /*
  l_etapa := 'Busqueda de mapeo de Compania.';
  xx_debug_pk.debug('Busqueda de mapeo de Compania.');

  SELECT hou_dfv.xx_wms_company_code
    INTO l_company_code
    FROM hr_organization_units          hou
        ,hr_all_organization_units_dfv  hou_dfv
   WHERE hou.row_id = hou_dfv.row_id
     AND hou.organization_id = fnd_global.org_id;
  */
  --l_xml_header        := '<?xml version="1.0" encoding="utf-8"?><LgfData><Header><DocumentVersion>8.0.0</DocumentVersion><OriginSystem>R12</OriginSystem><ClientEnvCode>R12</ClientEnvCode><ParentCompanyCode>'||l_company_code||'</ParentCompanyCode><Entity>order</Entity><TimeStamp></TimeStamp><MessageId>R12</MessageId></Header><ListOfOrders>';
   l_ListOfOrders      := '<order>';
  l_footer            := '</order></ListOfOrders></LgfData>';
  l_order_hdr         := '';

  xx_debug_pk.debug('Paso 1');
  l_etapa                  := 'Cursor de cabecera.';
  l_po_header_id_corriente := NULL;
  l_file_opened            := 'N';
  l_cont_lin               := 0;
  l_cabecera_grabada       := 'N';

  FOR r_ppal IN c_ppal
  LOOP
    l_cont_lin := l_cont_lin + 1;
    xx_debug_pk.debug('Paso 2.1 l_cont_lin = '||l_cont_lin);
    xx_debug_pk.debug('Paso 2.2 source_header_id = '||r_ppal.cust_field_1_h);
    xx_debug_pk.debug('Paso 2.3 l_po_header_id_corriente = '||l_po_header_id_corriente);

    l_etapa := 'Busqueda de mapeo de Compania.';
    xx_debug_pk.debug('Busqueda de mapeo de Compania.');
	xx_debug_pk.debug('r_ppal.organization_id = '||r_ppal.organization_id);
	l_company_code := NULL;

    SELECT houn_dfv.xx_wms_company_code
	INTO l_company_code
    FROM org_organization_definitions   ood
        ,hr_operating_units             hou
        ,hr_organization_units          houn
        ,hr_all_organization_units_dfv  houn_dfv
    WHERE ood.organization_id  = r_ppal.organization_id
    AND   hou.organization_id  = ood.operating_unit
    AND   houn.organization_id = hou.organization_id
    AND   houn.row_id           = houn_dfv.row_id
    ;
	  xx_debug_pk.debug('l_company_code = '||l_company_code);


    IF ((r_ppal.cust_field_1_h <> NVL(l_po_header_id_corriente,0)) OR (l_cont_lin = 1)) THEN
      xx_debug_pk.debug('Paso 2.4');
      l_po_header_id_corriente := r_ppal.cust_field_1_h;

      IF l_file_opened = 'N' THEN
        xx_debug_pk.debug('Paso 2.5 - Apertura de archivo.');
        l_etapa            := 'Apertura de archivo.';
        l_file_name        := 'PVWMS'||r_ppal.order_nbr_h||to_char(sysdate, 'YYYYMMDDHH24MISS')||'.txt';
        xx_debug_pk.debug('Paso 2.6 l_file_name = '||l_file_name);

        output_file        := utl_file.fopen ('XX_INTEG_CLOUD', l_file_name, 'W', max_linesize);
        l_xml_header        := '<?xml version="1.0" encoding="utf-8"?><LgfData><Header><DocumentVersion>8.0.0</DocumentVersion><OriginSystem>R12</OriginSystem><ClientEnvCode>R12</ClientEnvCode><ParentCompanyCode>'||l_company_code||'</ParentCompanyCode><Entity>order</Entity><TimeStamp></TimeStamp><MessageId>R12</MessageId></Header><ListOfOrders>';
		utl_file.put(output_file, l_xml_header||l_ListOfOrders);
        l_file_opened      := 'Y';
        l_cabecera_grabada := 'N';
      ELSE
        l_etapa := 'Cierre de archivo.';
        xx_debug_pk.debug('Paso 2.7  - Cierre de archivo');
        utl_file.put(output_file, l_footer);
        utl_file.fclose(output_file);

        l_etapa            := 'Apertura de archivo siguiente.';
        l_file_name        := 'PVWMS'||r_ppal.order_nbr_h||to_char(sysdate, 'YYYYMMDDHH24MISS')||'.txt';
        xx_debug_pk.debug('Paso 2.8 Apertura de archivo siguiente  -  l_file_name = '||l_file_name);

        output_file := utl_file.fopen ('XX_INTEG_CLOUD', l_file_name, 'W', max_linesize);
		l_xml_header        := '<?xml version="1.0" encoding="utf-8"?><LgfData><Header><DocumentVersion>8.0.0</DocumentVersion><OriginSystem>R12</OriginSystem><ClientEnvCode>R12</ClientEnvCode><ParentCompanyCode>'||l_company_code||'</ParentCompanyCode><Entity>order</Entity><TimeStamp></TimeStamp><MessageId>R12</MessageId></Header><ListOfOrders>';
        utl_file.put(output_file, l_xml_header||l_ListOfOrders);
        l_file_opened      := 'Y';
        l_cabecera_grabada := 'N';
      END IF; -- l_file_opened = 'N'

    END IF;

    IF l_cabecera_grabada = 'N' THEN
      l_etapa := 'Grabacion de cabecera en archivo.';
      xx_debug_pk.debug('Paso 4');
      l_order_hdr := '<order_hdr>';

      xx_debug_pk.debug('Paso 3 Grabacion de cabecera en archivo - source_header_id = '||r_ppal.cust_field_1_h);

      l_order_hdr := l_order_hdr||'<facility_code>'||NVL(r_ppal.facility_code_h,'')||'</facility_code>';
      l_order_hdr := l_order_hdr||'<company_code>'||NVL(l_company_code,'')||'</company_code>';
      l_order_hdr := l_order_hdr||'<order_nbr>'||NVL(r_ppal.order_nbr_h,'')||'</order_nbr>';
      l_order_hdr := l_order_hdr||'<order_type>'||NVL(r_ppal.order_type_h,'')||'</order_type>';
      l_order_hdr := l_order_hdr||'<ord_date>'||NVL(r_ppal.ord_date_h,'')||'</ord_date>';
      l_order_hdr := l_order_hdr||'<exp_date>'||NVL(r_ppal.exp_date_h,'')||'</exp_date>';
      l_order_hdr := l_order_hdr||'<req_ship_date>'||NVL(r_ppal.req_ship_date_h,'')||'</req_ship_date>';
      l_order_hdr := l_order_hdr||'<dest_facility_code>'||NVL(r_ppal.dest_facility_code_h,'')||'</dest_facility_code>';
      l_order_hdr := l_order_hdr||'<cust_name>'||NVL(r_ppal.cust_name_h,'')||'</cust_name>';
      l_order_hdr := l_order_hdr||'<cust_addr>'||NVL(r_ppal.cust_addr_h,'')||'</cust_addr>';
      l_order_hdr := l_order_hdr||'<cust_addr2>'||NVL(r_ppal.cust_addr2_h,'')||'</cust_addr2>';
      l_order_hdr := l_order_hdr||'<cust_addr3>'||NVL(r_ppal.cust_addr3_h,'')||'</cust_addr3>';
      l_order_hdr := l_order_hdr||'<ref_nbr>'||NVL(r_ppal.ref_nbr_h,'')||'</ref_nbr>';
      l_order_hdr := l_order_hdr||'<action_code>'||NVL(r_ppal.action_code_h,'')||'</action_code>';
      l_order_hdr := l_order_hdr||'<route_nbr>'||NVL(r_ppal.route_nbr_h,'')||'</route_nbr>';
      l_order_hdr := l_order_hdr||'<cust_city>'||NVL(r_ppal.cust_city_h,'')||'</cust_city>';
      l_order_hdr := l_order_hdr||'<cust_state>'||NVL(r_ppal.cust_state_h,'')||'</cust_state>';
      l_order_hdr := l_order_hdr||'<cust_zip>'||NVL(r_ppal.cust_zip_h,'')||'</cust_zip>';
      l_order_hdr := l_order_hdr||'<cust_country>'||NVL(r_ppal.cust_country_h,'')||'</cust_country>';
      l_order_hdr := l_order_hdr||'<cust_phone_nbr>'||NVL(r_ppal.cust_phone_nbr_h,'')||'</cust_phone_nbr>';
      l_order_hdr := l_order_hdr||'<cust_email>'||NVL(r_ppal.cust_email_h,'')||'</cust_email>';
      l_order_hdr := l_order_hdr||'<cust_contact>'||NVL(r_ppal.cust_contact_h,'')||'</cust_contact>';
      l_order_hdr := l_order_hdr||'<cust_nbr>'||NVL(r_ppal.cust_nbr_h,'')||'</cust_nbr>';
      l_order_hdr := l_order_hdr||'<shipto_facility_code>'||NVL(r_ppal.shipto_facility_code_h,'')||'</shipto_facility_code>';
      l_order_hdr := l_order_hdr||'<shipto_name>'||NVL(r_ppal.shipto_name_h,'')||'</shipto_name>';
      l_order_hdr := l_order_hdr||'<shipto_addr>'||NVL(r_ppal.shipto_addr_h,'')||'</shipto_addr>';
      l_order_hdr := l_order_hdr||'<shipto_addr2>'||NVL(r_ppal.shipto_addr2_h,'')||'</shipto_addr2>';
      l_order_hdr := l_order_hdr||'<shipto_addr3>'||NVL(r_ppal.shipto_addr3_h,'')||'</shipto_addr3>';
      l_order_hdr := l_order_hdr||'<shipto_city>'||NVL(r_ppal.shipto_city_h,'')||'</shipto_city>';
      l_order_hdr := l_order_hdr||'<shipto_state>'||NVL(r_ppal.shipto_state_h,'')||'</shipto_state>';
      l_order_hdr := l_order_hdr||'<shipto_zip>'||NVL(r_ppal.shipto_zip_h,'')||'</shipto_zip>';
      l_order_hdr := l_order_hdr||'<shipto_country>'||NVL(r_ppal.shipto_country_h,'')||'</shipto_country>';
      l_order_hdr := l_order_hdr||'<shipto_phone_nbr>'||NVL(r_ppal.shipto_phone_nbr_h,'')||'</shipto_phone_nbr>';
      l_order_hdr := l_order_hdr||'<shipto_email>'||NVL(r_ppal.shipto_email_h,'')||'</shipto_email>';
      l_order_hdr := l_order_hdr||'<shipto_contact>'||NVL(r_ppal.shipto_contact_h,'')||'</shipto_contact>';
      l_order_hdr := l_order_hdr||'<dest_company_code>'||NVL(r_ppal.dest_company_code_h,'')||'</dest_company_code>';
      l_order_hdr := l_order_hdr||'<priority>'||NVL(r_ppal.priority_h,'')||'</priority>';
      l_order_hdr := l_order_hdr||'<ship_via_code>'||NVL(r_ppal.ship_via_code_h,'')||'</ship_via_code>';
      l_order_hdr := l_order_hdr||'<carrier_account_nbr>'||NVL(r_ppal.carrier_account_nbr_h,'')||'</carrier_account_nbr>';
      l_order_hdr := l_order_hdr||'<payment_method>'||NVL(r_ppal.payment_method_h,'')||'</payment_method>';
      l_order_hdr := l_order_hdr||'<host_allocation_nbr>'||NVL(r_ppal.host_allocation_nbr_h,'')||'</host_allocation_nbr>';
      l_order_hdr := l_order_hdr||'<customer_po_nbr>'||NVL(r_ppal.customer_po_nbr_h,'')||'</customer_po_nbr>';
      l_order_hdr := l_order_hdr||'<sales_order_nbr>'||NVL(r_ppal.sales_order_nbr_h,'')||'</sales_order_nbr>';
      l_order_hdr := l_order_hdr||'<sales_channel>'||NVL(r_ppal.sales_channel_h,'')||'</sales_channel>';
      l_order_hdr := l_order_hdr||'<dest_dept_nbr>'||NVL(r_ppal.dest_dept_nbr_h,'')||'</dest_dept_nbr>';
      l_order_hdr := l_order_hdr||'<start_ship_date>'||NVL(r_ppal.start_ship_date_h,'')||'</start_ship_date>';
      l_order_hdr := l_order_hdr||'<stop_ship_date>'||NVL(r_ppal.stop_ship_date_h,'')||'</stop_ship_date>';
      l_order_hdr := l_order_hdr||'<spl_instr>'||NVL(r_ppal.spl_instr_h,'')||'</spl_instr>';
      l_order_hdr := l_order_hdr||'<vas_group_code>'||NVL(r_ppal.vas_group_code_h,'')||'</vas_group_code>';
      l_order_hdr := l_order_hdr||'<currency_code>'||NVL(r_ppal.currency_code_h,'')||'</currency_code>';
      l_order_hdr := l_order_hdr||'<stage_location_barcode>'||NVL(r_ppal.stage_location_barcode_h,'')||'</stage_location_barcode>';
      l_order_hdr := l_order_hdr||'<cust_field_1>'||NVL(r_ppal.cust_field_1_h,'')||'</cust_field_1>';
      l_order_hdr := l_order_hdr||'<cust_field_2>'||NVL(r_ppal.cust_field_2_h,'')||'</cust_field_2>';
      l_order_hdr := l_order_hdr||'<cust_field_3>'||NVL(r_ppal.cust_field_3_h,'')||'</cust_field_3>';
      l_order_hdr := l_order_hdr||'<cust_field_4>'||NVL(r_ppal.cust_field_4_h,'')||'</cust_field_4>';
      l_order_hdr := l_order_hdr||'<cust_field_5>'||NVL(r_ppal.cust_field_5_h,'')||'</cust_field_5>';
      l_order_hdr := l_order_hdr||'<ob_lpn_type>'||NVL(r_ppal.ob_lpn_type_h,'')||'</ob_lpn_type>';
      l_order_hdr := l_order_hdr||'<gift_msg>'||NVL(r_ppal.gift_msg_h,'')||'</gift_msg>';
      l_order_hdr := l_order_hdr||'<sched_ship_date>'||NVL(r_ppal.sched_ship_date_h,'')||'</sched_ship_date>';
      l_order_hdr := l_order_hdr||'<customer_po_type>'||NVL(r_ppal.customer_po_type_h,'')||'</customer_po_type>';
      l_order_hdr := l_order_hdr||'<customer_vendor_code>'||NVL(r_ppal.customer_vendor_code_h,'')||'</customer_vendor_code>';
      l_order_hdr := l_order_hdr||'<cust_date_1>'||NVL(r_ppal.cust_date_1_h,'')||'</cust_date_1>';
      l_order_hdr := l_order_hdr||'<cust_date_2>'||NVL(r_ppal.cust_date_2_h,'')||'</cust_date_2>';
      l_order_hdr := l_order_hdr||'<cust_date_3>'||NVL(r_ppal.cust_date_3_h,'')||'</cust_date_3>';
      l_order_hdr := l_order_hdr||'<cust_date_4>'||NVL(r_ppal.cust_date_4_h,'')||'</cust_date_4>';
      l_order_hdr := l_order_hdr||'<cust_date_5>'||NVL(r_ppal.cust_date_5_h,'')||'</cust_date_5>';
      l_order_hdr := l_order_hdr||'<cust_number_1>'||NVL(r_ppal.cust_number_1_h,'')||'</cust_number_1>';
      l_order_hdr := l_order_hdr||'<cust_number_2>'||NVL(r_ppal.cust_number_2_h,'')||'</cust_number_2>';
      l_order_hdr := l_order_hdr||'<cust_number_3>'||NVL(r_ppal.cust_number_3_h,'')||'</cust_number_3>';
      l_order_hdr := l_order_hdr||'<cust_number_4>'||NVL(r_ppal.cust_number_4_h,'')||'</cust_number_4>';
      l_order_hdr := l_order_hdr||'<cust_number_5>'||NVL(r_ppal.cust_number_5_h,'')||'</cust_number_5>';
      l_order_hdr := l_order_hdr||'<cust_decimal_1>'||NVL(r_ppal.cust_decimal_1_h,'')||'</cust_decimal_1>';
      l_order_hdr := l_order_hdr||'<cust_decimal_2>'||NVL(r_ppal.cust_decimal_2_h,'')||'</cust_decimal_2>';
      l_order_hdr := l_order_hdr||'<cust_decimal_3>'||NVL(r_ppal.cust_decimal_3_h,'')||'</cust_decimal_3>';
      l_order_hdr := l_order_hdr||'<cust_decimal_4>'||NVL(r_ppal.cust_decimal_4_h,'')||'</cust_decimal_4>';
      l_order_hdr := l_order_hdr||'<cust_decimal_5>'||NVL(r_ppal.cust_decimal_5_h,'')||'</cust_decimal_5>';
      l_order_hdr := l_order_hdr||'<cust_short_text_1>'||NVL(r_ppal.cust_short_text_1_h,'')||'</cust_short_text_1>';
      l_order_hdr := l_order_hdr||'<cust_short_text_2>'||NVL(r_ppal.cust_short_text_2_h,'')||'</cust_short_text_2>';
      l_order_hdr := l_order_hdr||'<cust_short_text_3>'||NVL(r_ppal.cust_short_text_3_h,'')||'</cust_short_text_3>';
      l_order_hdr := l_order_hdr||'<cust_short_text_4>'||NVL(r_ppal.cust_short_text_4_h,'')||'</cust_short_text_4>';
      l_order_hdr := l_order_hdr||'<cust_short_text_5>'||NVL(r_ppal.cust_short_text_5_h,'')||'</cust_short_text_5>';
      l_order_hdr := l_order_hdr||'<cust_short_text_6>'||NVL(r_ppal.cust_short_text_6_h,'')||'</cust_short_text_6>';
      l_order_hdr := l_order_hdr||'<cust_short_text_7>'||NVL(r_ppal.cust_short_text_7_h,'')||'</cust_short_text_7>';
      l_order_hdr := l_order_hdr||'<cust_short_text_8>'||NVL(r_ppal.cust_short_text_8_h,'')||'</cust_short_text_8>';
      l_order_hdr := l_order_hdr||'<cust_short_text_9>'||NVL(r_ppal.cust_short_text_9_h,'')||'</cust_short_text_9>';
      l_order_hdr := l_order_hdr||'<cust_short_text_10>'||NVL(r_ppal.cust_short_text_10_h,'')||'</cust_short_text_10>';
      l_order_hdr := l_order_hdr||'<cust_short_text_11>'||NVL(r_ppal.cust_short_text_11_h,'')||'</cust_short_text_11>';
      l_order_hdr := l_order_hdr||'<cust_short_text_12>'||NVL(r_ppal.cust_short_text_12_h,'')||'</cust_short_text_12>';
      l_order_hdr := l_order_hdr||'<cust_long_text_1>'||NVL(r_ppal.cust_long_text_1_h,'')||'</cust_long_text_1>';
      l_order_hdr := l_order_hdr||'<cust_long_text_2>'||NVL(r_ppal.cust_long_text_2_h,'')||'</cust_long_text_2>';
      l_order_hdr := l_order_hdr||'<cust_long_text_3>'||NVL(r_ppal.cust_long_text_3_h,'')||'</cust_long_text_3>';
      l_order_hdr := l_order_hdr||'<order_nbr_to_replace>'||NVL(r_ppal.order_nbr_to_replace_h,'')||'</order_nbr_to_replace>';

	  l_order_hdr := l_order_hdr||'</order_hdr>';
      utl_file.put(output_file, l_order_hdr);
      l_cabecera_grabada := 'Y';
    END IF;  --l_cabecera_grabada = 'N'

	-- logica_ord_qty_l --
	-------------------------------------------------------------------------------------------------------------
	l_ord_qty_l := NULL;
  IF (r_ppal.item_part_a_l = 'PH10523' OR r_ppal.item_part_a_l = 'PH10524' OR r_ppal.item_part_a_l = 'PH10525' OR SUBSTR(r_ppal.item_part_a_l, 1, 2) = 'PA' OR SUBSTR(r_ppal.item_part_a_l, 1, 2) = 'PC') THEN
	  l_ord_qty_l := r_ppal.requested_quantity2;
	ELSE
	  l_ord_qty_l := r_ppal.requested_quantity;
	END IF;
  IF MO_GLOBAL.get_current_org_id = 824 THEN      -- fnd_global.org_id
    IF (r_ppal.primary_uom_code = 'UP' OR r_ppal.primary_uom_code = 'Paq' OR r_ppal.primary_uom_code = 'Bot') THEN
      l_ord_qty_l := r_ppal.requested_quantity2;
    END IF;
  END IF;
	-------------------------------------------------------------------------------------------------------------
    l_order_dtl := '';
    l_etapa := 'Grabacion de lineas en archivo.';
    xx_debug_pk.debug('Paso 4.1 - Grabacion de lineas en archivo.');
    xx_debug_pk.debug('Fit0 - '||'MO_GLOBAL.get_current_org_id: '||MO_GLOBAL.get_current_org_id||'  r_ppal.primary_uom_code: '||r_ppal.primary_uom_code||'  r_ppal.requested_quantity: '||r_ppal.requested_quantity||'  r_ppal.requested_quantity2: '||r_ppal.requested_quantity2 );
    xx_debug_pk.debug('r_ppal.delivery_detail_id: '||r_ppal.delivery_detail_id||'   r_ppal.item_part_a_l: '||r_ppal.item_part_a_l||'  l_ord_qty_l: '||l_ord_qty_l );

    l_order_dtl := '<order_dtl>';

    l_order_dtl := l_order_dtl||'<seq_nbr>'||NVL(r_ppal.seq_nbr_l,'')||'</seq_nbr>';
    l_order_dtl := l_order_dtl||'<item_alternate_code>'||NVL(r_ppal.item_alternate_code_l,'')||'</item_alternate_code>';

    l_order_dtl := l_order_dtl||'<item_part_a>'||NVL(r_ppal.item_part_a_l,'')||'</item_part_a>';
    l_order_dtl := l_order_dtl||'<item_part_b>'||NVL(r_ppal.item_part_b_l,'')||'</item_part_b>';
    l_order_dtl := l_order_dtl||'<item_part_c>'||NVL(r_ppal.item_part_c_l,'')||'</item_part_c>';
    l_order_dtl := l_order_dtl||'<item_part_d>'||NVL(r_ppal.item_part_d_l,'')||'</item_part_d>';
    l_order_dtl := l_order_dtl||'<item_part_e>'||NVL(r_ppal.item_part_e_l,'')||'</item_part_e>';
    l_order_dtl := l_order_dtl||'<item_part_f>'||NVL(r_ppal.item_part_f_l,'')||'</item_part_f>';
    l_order_dtl := l_order_dtl||'<pre_pack_code>'||NVL(r_ppal.pre_pack_code_l,'')||'</pre_pack_code>';
    l_order_dtl := l_order_dtl||'<pre_pack_ratio>'||NVL(r_ppal.pre_pack_ratio_l,'')||'</pre_pack_ratio>';
    l_order_dtl := l_order_dtl||'<pre_pack_ratio_seq>'||NVL(r_ppal.pre_pack_ratio_seq_l,'')||'</pre_pack_ratio_seq>';
    l_order_dtl := l_order_dtl||'<pre_pack_total_units>'||NVL(r_ppal.pre_pack_total_units_l,'')||'</pre_pack_total_units>';
    l_order_dtl := l_order_dtl||'<ord_qty>'||NVL(l_ord_qty_l,'')||'</ord_qty>';
    l_order_dtl := l_order_dtl||'<req_cntr_nbr>'||NVL(r_ppal.req_cntr_nbr_l,'')||'</req_cntr_nbr>';
    l_order_dtl := l_order_dtl||'<action_code>'||NVL(r_ppal.action_code_l,'')||'</action_code>';
    l_order_dtl := l_order_dtl||'<batch_nbr>'||NVL(r_ppal.batch_nbr_l,'')||'</batch_nbr>';
    l_order_dtl := l_order_dtl||'<invn_attr_a>'||NVL(r_ppal.invn_attr_a_l,'')||'</invn_attr_a>';
    l_order_dtl := l_order_dtl||'<invn_attr_b>'||NVL(r_ppal.invn_attr_b_l,'')||'</invn_attr_b>';
    l_order_dtl := l_order_dtl||'<invn_attr_c>'||NVL(r_ppal.invn_attr_c_l,'')||'</invn_attr_c>';
    l_order_dtl := l_order_dtl||'<cost>'||NVL(r_ppal.cost_l,'')||'</cost>';
    l_order_dtl := l_order_dtl||'<sale_price>'||NVL(r_ppal.sale_price_l,'')||'</sale_price>';
    l_order_dtl := l_order_dtl||'<po_nbr>'||NVL(r_ppal.po_nbr_l,'')||'</po_nbr>';
    l_order_dtl := l_order_dtl||'<shipment_nbr>'||NVL(r_ppal.shipment_nbr_l,'')||'</shipment_nbr>';
    l_order_dtl := l_order_dtl||'<dest_facility_attr_a>'||NVL(r_ppal.dest_facility_attr_a_l,'')||'</dest_facility_attr_a>';
    l_order_dtl := l_order_dtl||'<dest_facility_attr_b>'||NVL(r_ppal.dest_facility_attr_b_l,'')||'</dest_facility_attr_b>';
    l_order_dtl := l_order_dtl||'<dest_facility_attr_c>'||NVL(r_ppal.dest_facility_attr_c_l,'')||'</dest_facility_attr_c>';
    l_order_dtl := l_order_dtl||'<ref_nbr_1>'||NVL(r_ppal.ref_nbr_1_l,'')||'</ref_nbr_1>';
    l_order_dtl := l_order_dtl||'<host_ob_lpn_nbr>'||NVL(r_ppal.host_ob_lpn_nbr_l,'')||'</host_ob_lpn_nbr>';
    l_order_dtl := l_order_dtl||'<spl_instr>'||NVL(r_ppal.spl_instr_l,'')||'</spl_instr>';
    l_order_dtl := l_order_dtl||'<vas_activity_code>'||NVL(r_ppal.vas_activity_code_l,'')||'</vas_activity_code>';
    l_order_dtl := l_order_dtl||'<cust_field_1>'||NVL(r_ppal.cust_field_1_l,'')||'</cust_field_1>';
    l_order_dtl := l_order_dtl||'<cust_field_2>'||NVL(r_ppal.cust_field_2_l,'')||'</cust_field_2>';
    l_order_dtl := l_order_dtl||'<cust_field_3>'||NVL(r_ppal.cust_field_3_l,'')||'</cust_field_3>';
    l_order_dtl := l_order_dtl||'<cust_field_4>'||NVL(r_ppal.cust_field_4_l,'')||'</cust_field_4>';
    l_order_dtl := l_order_dtl||'<cust_field_5>'||NVL(r_ppal.cust_field_5_l,'')||'</cust_field_5>';
    l_order_dtl := l_order_dtl||'<voucher_nbr>'||NVL(r_ppal.voucher_nbr_l,'')||'</voucher_nbr>';
    l_order_dtl := l_order_dtl||'<voucher_amount>'||NVL(r_ppal.voucher_amount_l,'')||'</voucher_amount>';
    l_order_dtl := l_order_dtl||'<voucher_exp_date>'||NVL(r_ppal.voucher_exp_date_l,'')||'</voucher_exp_date>';
    l_order_dtl := l_order_dtl||'<req_pallet_nbr>'||NVL(r_ppal.req_pallet_nbr_l,'')||'</req_pallet_nbr>';
    l_order_dtl := l_order_dtl||'<lock_code>'||NVL(r_ppal.lock_code_l,'')||'</lock_code>';
    l_order_dtl := l_order_dtl||'<serial_nbr>'||NVL(r_ppal.serial_nbr_l,'')||'</serial_nbr>';
    l_order_dtl := l_order_dtl||'<item_barcode>'||NVL(r_ppal.item_barcode_l,'')||'</item_barcode>';
    l_order_dtl := l_order_dtl||'<uom>'||NVL(r_ppal.uom_l,'')||'</uom>';
    l_order_dtl := l_order_dtl||'<cust_date_1>'||NVL(r_ppal.cust_date_1_l,'')||'</cust_date_1>';
    l_order_dtl := l_order_dtl||'<cust_date_2>'||NVL(r_ppal.cust_date_2_l,'')||'</cust_date_2>';
    l_order_dtl := l_order_dtl||'<cust_date_3>'||NVL(r_ppal.cust_date_3_l,'')||'</cust_date_3>';
    l_order_dtl := l_order_dtl||'<cust_date_4>'||NVL(r_ppal.cust_date_4_l,'')||'</cust_date_4>';
    l_order_dtl := l_order_dtl||'<cust_date_5>'||NVL(r_ppal.cust_date_5_l,'')||'</cust_date_5>';
    l_order_dtl := l_order_dtl||'<cust_number_1>'||NVL(r_ppal.cust_number_1_l,'')||'</cust_number_1>';
    l_order_dtl := l_order_dtl||'<cust_number_2>'||NVL(r_ppal.cust_number_2_l,'')||'</cust_number_2>';
    l_order_dtl := l_order_dtl||'<cust_number_3>'||NVL(r_ppal.cust_number_3_l,'')||'</cust_number_3>';
    l_order_dtl := l_order_dtl||'<cust_number_4>'||NVL(r_ppal.cust_number_4_l,'')||'</cust_number_4>';
    l_order_dtl := l_order_dtl||'<cust_number_5>'||NVL(r_ppal.cust_number_5_l,'')||'</cust_number_5>';
    l_order_dtl := l_order_dtl||'<cust_decimal_1>'||NVL(r_ppal.cust_decimal_1_l,'')||'</cust_decimal_1>';
    l_order_dtl := l_order_dtl||'<cust_decimal_2>'||NVL(r_ppal.cust_decimal_2_l,'')||'</cust_decimal_2>';
    l_order_dtl := l_order_dtl||'<cust_decimal_3>'||NVL(r_ppal.cust_decimal_3_l,'')||'</cust_decimal_3>';
    l_order_dtl := l_order_dtl||'<cust_decimal_4>'||NVL(r_ppal.cust_decimal_4_l,'')||'</cust_decimal_4>';
    l_order_dtl := l_order_dtl||'<cust_decimal_5>'||NVL(r_ppal.cust_decimal_5_l,'')||'</cust_decimal_5>';
    l_order_dtl := l_order_dtl||'<cust_short_text_1>'||NVL(r_ppal.cust_short_text_1_l,'')||'</cust_short_text_1>';
    l_order_dtl := l_order_dtl||'<cust_short_text_2>'||NVL(r_ppal.cust_short_text_2_l,'')||'</cust_short_text_2>';
    l_order_dtl := l_order_dtl||'<cust_short_text_3>'||NVL(r_ppal.cust_short_text_3_l,'')||'</cust_short_text_3>';
    l_order_dtl := l_order_dtl||'<cust_short_text_4>'||NVL(r_ppal.cust_short_text_4_l,'')||'</cust_short_text_4>';
    l_order_dtl := l_order_dtl||'<cust_short_text_5>'||NVL(r_ppal.cust_short_text_5_l,'')||'</cust_short_text_5>';
    l_order_dtl := l_order_dtl||'<cust_short_text_6>'||NVL(r_ppal.cust_short_text_6_l,'')||'</cust_short_text_6>';
    l_order_dtl := l_order_dtl||'<cust_short_text_7>'||NVL(r_ppal.cust_short_text_7_l,'')||'</cust_short_text_7>';
    l_order_dtl := l_order_dtl||'<cust_short_text_8>'||NVL(r_ppal.cust_short_text_8_l,'')||'</cust_short_text_8>';
    l_order_dtl := l_order_dtl||'<cust_short_text_9>'||NVL(r_ppal.cust_short_text_9_l,'')||'</cust_short_text_9>';
    l_order_dtl := l_order_dtl||'<cust_short_text_10>'||NVL(r_ppal.cust_short_text_10_l,'')||'</cust_short_text_10>';
    l_order_dtl := l_order_dtl||'<cust_short_text_11>'||NVL(r_ppal.cust_short_text_11_l,'')||'</cust_short_text_11>';
    l_order_dtl := l_order_dtl||'<cust_short_text_12>'||NVL(r_ppal.cust_short_text_12_l,'')||'</cust_short_text_12>';
    l_order_dtl := l_order_dtl||'<cust_long_text_1>'||NVL(r_ppal.cust_long_text_1_l,'')||'</cust_long_text_1>';
    l_order_dtl := l_order_dtl||'<cust_long_text_2>'||NVL(r_ppal.cust_long_text_2_l,'')||'</cust_long_text_2>';
    l_order_dtl := l_order_dtl||'<cust_long_text_3>'||NVL(r_ppal.cust_long_text_3_l,'')||'</cust_long_text_3>';
    l_order_dtl := l_order_dtl||'<invn_attr_d>'||NVL(r_ppal.invn_attr_d_l,'')||'</invn_attr_d>';
    l_order_dtl := l_order_dtl||'<invn_attr_e>'||NVL(r_ppal.invn_attr_e_l,'')||'</invn_attr_e>';
    l_order_dtl := l_order_dtl||'<invn_attr_f>'||NVL(r_ppal.invn_attr_f_l,'')||'</invn_attr_f>';
    l_order_dtl := l_order_dtl||'<invn_attr_g>'||NVL(r_ppal.invn_attr_g_l,'')||'</invn_attr_g>';
    l_order_dtl := l_order_dtl||'<ship_request_line>'||NVL(r_ppal.ship_request_line_l,'')||'</ship_request_line>';

    l_order_dtl := l_order_dtl||'</order_dtl>';
    utl_file.put(output_file, l_order_dtl);

    l_etapa := 'Actualizo linea como enviada.';
    xx_debug_pk.debug('Paso 5 - Actualizo linea como enviada.  r_ppal.delivery_detail_id: '||r_ppal.delivery_detail_id);
    UPDATE wsh_delivery_details
       SET attribute15 = 'Y'
     WHERE delivery_detail_id = r_ppal.delivery_detail_id;

    xx_debug_pk.debug('Paso 6');

  END LOOP; --r_ppal

  IF l_file_opened = 'Y' THEN
    l_etapa := 'Cierre de archivo.';
    xx_debug_pk.debug('Cierre de archivo final 99');
    utl_file.put(output_file, l_footer);
    utl_file.fclose(output_file);
  END IF;

  xx_debug_pk.debug('Paso 7');
  COMMIT;
  xx_debug_pk.debug('Fin');

EXCEPTION
  WHEN OTHERS THEN
    ROLLBACK TO s_ppal;
    xx_debug_pk.debug('Error inesperado durante '||l_etapa||' - '||SQLERRM);
END asn_file_gen_pv;



/*=========================================================================+
|                                                                          |
| Public Function                                                          |
|    delete_processed_subinftransf                                         |
|                                                                          |
| Description                                                              |
|    Elimina registros procesados transferencias subinventario.            |
|                                                                          |
| Parameters                                                               |
| P_DEBUG_FLAG          IN     VARCHAR2                                    |
| P_REQUEST_ID          IN     NUMBER                                      |
| P_MESG_ERROR          OUT    varchar2                                    |
+=========================================================================*/
FUNCTION delete_processed_subinftransf( p_debug_flag          IN     VARCHAR2
                                       ,p_request_id          IN     NUMBER
                                       ,p_mesg_error          OUT    VARCHAR2
                                      ) RETURN BOOLEAN
IS
  -- ---------------------------------------------------------------------------
  -- Declaracion de Variables.
  -- ---------------------------------------------------------------------------
  v_calling_sequence     VARCHAR2(200) := 'XX_WMS_INTERGRATIONS_PK.DELETE_PROCESSED_SUBINFTRANSF';

BEGIN
  -- ---------------------------------------------------------------------------
  -- Seteo el nivel de debug de acuerdo al parametro.
  -- ---------------------------------------------------------------------------

     IF p_debug_flag = 'Y' THEN
       BEGIN
         xx_debug_pk.force_on
                  (p_output          => 'CONC_LOG'
                  ,p_level           => 1
                  ,p_directory       => NULL
                  ,p_file            => NULL
                  ,p_other_statement => NULL
                  ,p_message_length  => 4000
                  );
       EXCEPTION
         WHEN others THEN
           RAISE_APPLICATION_ERROR(-20000
                                ,'Error al llamar al procedimiento ' ||
                                 'XX_DEBUG_PK.FORCE_ON. '            ||
                                 SQLERRM
                                );
       END;
     END IF;

     xx_debug_pk.debug(v_calling_sequence||'- Comienzo.','1');

    -- ---------------------------------------------------------------------------
    -- Elimino registros de tabla xx_inv_oc_receptions_int
    -- ---------------------------------------------------------------------------
    DELETE FROM xx_inv_subinv_transfer_wms t
    WHERE t.status = 'PROCESSED'
    ;

    RETURN TRUE;
EXCEPTION
  WHEN OTHERS THEN
      P_MESG_ERROR := 'Error inesperado procedimiento: delete_processed_subinftransf - '
                   || SUBSTR(SQLERRM, 1, 2000);
      xx_debug_pk.debug(P_MESG_ERROR,1);
      RETURN FALSE;

END delete_processed_subinftransf;



/*=========================================================================+
|                                                                          |
| Private Function                                                         |
|    update_status_subinv_transf                                           |
|                                                                          |
| Description                                                              |
|    Funcion privada que actualiza el error en tabla de loader             |
|                                                                          |
| Parameters                                                               |
|    p_subinv_transfer_wms_id  IN      NUMBER   ID de registro             |
|    p_status                  IN      VARCHAR2 estado a grabar            |
|    p_error                   IN      VARCHAR2 Mensaje de error a grabar  |
|    p_request_id              IN      NUMBER   ID de concurrente          |
|    p_mesg_error              OUT     VARCHAR2 Mensaje de error.          |
|                                                                          |
+=========================================================================*/
FUNCTION update_status_subinv_transf(p_subinv_transfer_wms_id   IN      NUMBER,
                                     p_error                    IN      VARCHAR2,
                                     p_status                   IN      VARCHAR2,
                                     p_request_id               IN      NUMBER,
                                     p_mesg_error               OUT     VARCHAR2
                                    ) RETURN VARCHAR2
IS

BEGIN
  xx_debug_pk.debug('update_status_subinv_transf. inicio','1');
  xx_debug_pk.debug('update_status_subinv_transf 2. Cambio estado '||p_status||' - p_subinv_transfer_wms_id = '||p_subinv_transfer_wms_id,'1');
  UPDATE xx_inv_subinv_transfer_wms
  SET status     = p_status,
      errormsg   = p_error,
      request_id = p_request_id
  WHERE subinv_transfer_wms_id = p_subinv_transfer_wms_id
  ;
  xx_debug_pk.debug('update_status_subinv_transf. post update cant. regs. = '||NVL(sql%ROWCOUNT,0),'1');
  xx_debug_pk.debug('update_status_subinv_transf. Fin','1');

  RETURN 'Y';

EXCEPTION
  WHEN OTHERS THEN
    p_mesg_error := 'Error inesperado - '||SQLERRM;
    xx_debug_pk.debug('update_status_subinv_transf. '||p_mesg_error,'1');
    RETURN 'N';
END update_status_subinv_transf;



/*=========================================================================+
|                                                                          |
| Public Function                                                          |
|    busca_locator_id                                                      |
|                                                                          |
| Description                                                              |
|    Proceso para el locator_id a partir de sus segmentos y organizacion   |
|                                                                          |
+=========================================================================*/
FUNCTION busca_locator_id(p_locator_code         IN    VARCHAR2
                         ,p_organization_id      IN    NUMBER
						 ,p_locator_id           OUT   NUMBER
						 ,p_err_msg              OUT   VARCHAR2
                         ) RETURN VARCHAR2
IS
  l_locator_id    NUMBER;

BEGIN
  SELECT inventory_location_id
  INTO l_locator_id
  FROM MTL_ITEM_LOCATIONS
  WHERE segment1||'.'||segment2 = p_locator_code
  AND organization_id = p_organization_id
  ;

  p_locator_id := l_locator_id;
  p_err_msg    := NULL;
  RETURN 'S';
EXCEPTION
  WHEN OTHERS THEN
    p_err_msg    := 'busca_locator_id - Error inesperado - '||SQLERRM;
    p_locator_id := NULL;
    RETURN 'E';
END busca_locator_id;


/*=========================================================================+
|                                                                          |
| Public Function                                                          |
|    subinv_transfer                                                       |
|                                                                          |
| Description                                                              |
|    Proceso para realizar transferencias entre subinventarios desde WMS   |
|                                                                          |
+=========================================================================*/
FUNCTION subinv_transfer(p_debug_flag            IN      VARCHAR2
                        ,p_request_id            IN      NUMBER
                        ,p_mesg_error            OUT     VARCHAR2
                        ) RETURN BOOLEAN
IS
  v_calling_sequence              VARCHAR2(200) := 'XX_WMS_INTERGRATIONS_PK.SUBINV_TRANSFER - ';
  l_etapa                         VARCHAR2(4000);
  l_organization_id               NUMBER;
  l_child_lot_flag                VARCHAR2(10);
  l_lot_control_code              NUMBER;
  l_parent_child_generation_flag  VARCHAR2(10);
  l_subinv_dest_usa_localiz       VARCHAR2(1);
  l_transaction_interface_id      NUMBER;
  l_status_update                 VARCHAR2(1);
  l_error_update                  VARCHAR2(1000);
  l_error_locator                 VARCHAR2(1000);
  l_inventory_item_id             NUMBER;
  l_locator_id_orig               NUMBER;
  l_locator_id_dest               NUMBER;
  l_resp_busqueda_locator         VARCHAR2(1);
  l_parent_lot_number             VARCHAR2(80);
  l_item_lot                      VARCHAR2(80);
  l_return_value                  VARCHAR2(50);
  l_pt_return_status              VARCHAR2 (10);
  l_msg_idx_cnt                   NUMBER;
  l_pt_msg_data                   VARCHAR2 (4000);
  l_trans_count                   NUMBER;
  l_error_general                 VARCHAR2(1000);
  l_primary_uom                   VARCHAR2(50);
  e_gral                          EXCEPTION;
  e_controlado                    EXCEPTION;

  CURSOR c_ppal IS
  SELECT subinv_transfer_wms_id
        ,organiz_inv
        ,subinv_orig
        ,locator_orig
        ,subinv_dest
        ,locator_dest
        ,item_code
        ,item_lot
        ,parent_lot_number
        ,quantity
        ,uom
        ,status
        ,errormsg
        ,request_id
        ,last_update_date
        ,last_updated_by
        ,creation_date
        ,created_by
  FROM xx_inv_subinv_transfer_wms
  WHERE request_id = p_request_id
  AND   status = 'PROCESSING'
  ;

BEGIN

  -- ---------------------------------------------------------------------------
  -- Seteo el nivel de debug de acuerdo al parametro.
  -- ---------------------------------------------------------------------------

     IF p_debug_flag = 'Y' THEN
       BEGIN
         xx_debug_pk.force_on
                  (p_output          => 'CONC_LOG'
                  ,p_level           => 1
                  ,p_directory       => NULL
                  ,p_file            => NULL
                  ,p_other_statement => NULL
                  ,p_message_length  => 4000
                  );
       EXCEPTION
         WHEN others THEN
           RAISE_APPLICATION_ERROR(-20000
                                ,'Error al llamar al procedimiento ' ||
                                 'XX_DEBUG_PK.FORCE_ON. '            ||
                                 SQLERRM
                                );
       END;
     END IF;

    xx_debug_pk.debug(v_calling_sequence||'Comienzo.','1');

	l_etapa := 'Marco registros a procesar.';
	xx_debug_pk.debug(v_calling_sequence||l_etapa,'1');
	UPDATE xx_inv_subinv_transfer_wms
	SET request_id = p_request_id
	   ,status = 'PROCESSING'
	WHERE status IN ('NEW', 'ERROR')
	;

	l_etapa := 'Abro cursor c_ppal.';
	xx_debug_pk.debug(v_calling_sequence||l_etapa,'1');
	FOR r_ppal IN c_ppal
	LOOP
	BEGIN
	  SAVEPOINT s_ppal;
	  -- Inicializo variables
	  l_organization_id              := NULL;
      l_child_lot_flag               := NULL;
      l_lot_control_code             := NULL;
      l_parent_child_generation_flag := NULL;
	  l_subinv_dest_usa_localiz      := NULL;
	  l_inventory_item_id            := NULL;
	  l_locator_id_orig              := NULL;
      l_locator_id_dest              := NULL;
      l_resp_busqueda_locator        := NULL;
	  l_error_update                 := NULL;
	  l_error_locator                := NULL;
	  l_parent_lot_number            := NULL;
	  l_item_lot                     := NULL;
	  l_return_value                 := NULL;
	  p_mesg_error                   := NULL;
	  l_etapa                        := NULL;
	  l_error_general                := NULL;
	  l_primary_uom                  := NULL;

	  BEGIN
	    l_etapa := 'Busco organizacion de inventario.';
	    xx_debug_pk.debug(v_calling_sequence||l_etapa,'1');
        SELECT mp.organization_id
        INTO l_organization_id
        FROM mtl_parameters_dfv mp_dfv
            ,mtl_parameters     mp
        WHERE mp_dfv.xx_wms_cloud_facility_code IS NOT NULL
        AND mp.ROWID = mp_dfv.row_id
        AND mp_dfv.xx_wms_cloud_facility_code = r_ppal.organiz_inv
	    ;
		xx_debug_pk.debug(v_calling_sequence||'Organizacion = '||l_organization_id,'1');
      EXCEPTION
	    WHEN OTHERS THEN
		  l_error_general := SQLERRM;
	      RAISE e_gral;
	  END;

	  l_etapa := 'Verificacion de uso de lote por articulo.';
	  xx_debug_pk.debug(v_calling_sequence||l_etapa,'1');
      BEGIN
	    SELECT msi.child_lot_flag
              ,msi.lot_control_code
              ,msi.parent_child_generation_flag
			  ,msi.inventory_item_id
              ,msi.primary_uom_code
        INTO l_child_lot_flag
            ,l_lot_control_code
            ,l_parent_child_generation_flag
			,l_inventory_item_id
            ,l_primary_uom
        FROM mtl_system_items  msi
        WHERE msi.segment1 = r_ppal.item_code
        AND   msi.organization_id = l_organization_id
        ;
        xx_debug_pk.debug(v_calling_sequence||'l_child_lot_flag = '||l_child_lot_flag,'1');
		xx_debug_pk.debug(v_calling_sequence||'l_lot_control_code = '||l_lot_control_code,'1');
		xx_debug_pk.debug(v_calling_sequence||'l_parent_child_generation_flag = '||l_parent_child_generation_flag,'1');
		xx_debug_pk.debug(v_calling_sequence||'l_inventory_item_id = '||l_inventory_item_id,'1');
	  EXCEPTION
	    WHEN OTHERS THEN
		  l_error_general := SQLERRM;
	      RAISE e_gral;
	  END;


   	  l_etapa := 'Verificacion de localizadores.';
	  xx_debug_pk.debug(v_calling_sequence||l_etapa,'1');
      BEGIN
   	    l_etapa := 'Verificacion si el subinventario destino usa localizador.';
	    xx_debug_pk.debug(v_calling_sequence||l_etapa,'1');
 	    SELECT DECODE(msi.locator_type, 1, 'N', 'Y')
	    INTO l_subinv_dest_usa_localiz
        FROM mtl_secondary_inventories_fk_v  msi
        WHERE secondary_inventory_name = r_ppal.subinv_dest
        AND organization_id = l_organization_id
        ;
        xx_debug_pk.debug(v_calling_sequence||'l_subinv_dest_usa_localiz = '||l_subinv_dest_usa_localiz,'1');

	    IF NVL(l_subinv_dest_usa_localiz, 'N') = 'Y' AND r_ppal.locator_dest IS NULL THEN
		  l_etapa := 'El subinventario controla localizador y no se ha informado el mismo.';
	      RAISE e_controlado;
	    END IF;

        l_etapa := 'Busca locator_id origen.';
        xx_debug_pk.debug(v_calling_sequence||l_etapa,'1');
		IF r_ppal.locator_orig IS NOT NULL THEN
		  l_resp_busqueda_locator := busca_locator_id(p_locator_code      => r_ppal.locator_orig
                                                    ,p_organization_id   => l_organization_id
		  				                            ,p_locator_id        => l_locator_id_orig
		  				                            ,p_err_msg           => l_error_locator
                                                     );
          IF l_resp_busqueda_locator <> 'S' THEN
		    l_etapa := 'Error al buscar locator_id origen - '||l_error_locator;
	        RAISE e_controlado;
		  END IF;
        END IF;

		IF NVL(l_subinv_dest_usa_localiz, 'N') = 'Y' THEN
          l_etapa := 'Busca locator_id destino.';
          xx_debug_pk.debug(v_calling_sequence||l_etapa,'1');
		  l_resp_busqueda_locator := busca_locator_id(p_locator_code      => r_ppal.locator_dest
                                                     ,p_organization_id   => l_organization_id
		  				                             ,p_locator_id        => l_locator_id_dest
		  				                             ,p_err_msg           => l_error_locator
                                                     );
          IF l_resp_busqueda_locator <> 'S' THEN
		    l_etapa := 'Error al buscar locator_id destino - '||l_error_locator;
	        RAISE e_controlado;
		  END IF;
		END IF;
	  EXCEPTION
	    WHEN OTHERS THEN
		  l_error_general := SQLERRM;
	      RAISE e_gral;
	  END;


   	  l_etapa := 'Control de lote.';
	  xx_debug_pk.debug(v_calling_sequence||l_etapa,'1');
      IF l_lot_control_code = 2 THEN
        IF (NVL(l_child_lot_flag, 'N') = 'Y' AND l_parent_child_generation_flag = 'C'  ) THEN
          xx_debug_pk.debug(v_calling_sequence||l_etapa||' - Grabo parent lot number.','1');
		  IF r_ppal.parent_lot_number IS NULL THEN
		    l_etapa := 'El articulo maneja parent_lot_number y no se ha informado el mismo.';
	        RAISE e_controlado;
		  ELSE
            l_parent_lot_number := r_ppal.parent_lot_number;
          END IF;
        ELSE
          xx_debug_pk.debug(v_calling_sequence||l_etapa||' - No grabo parent lot number.','1');
          l_parent_lot_number := NULL;
        END IF;

		IF r_ppal.item_lot IS NULL THEN
		  l_etapa := 'El articulo maneja lote y no se ha informado el mismo.';
	      RAISE e_controlado;
		ELSE
          xx_debug_pk.debug(v_calling_sequence||l_etapa||' - Grabo lote.','1');
		  l_item_lot := r_ppal.item_lot;
		END IF;
	  ELSE
	    l_item_lot := NULL;
	  END IF;

   	  l_etapa := 'Insercion en tablas de interfaz cabecera.';
	  xx_debug_pk.debug(v_calling_sequence||l_etapa,'1');

	  l_transaction_interface_id := mtl_material_transactions_s.NEXTVAL;

      INSERT INTO MTL_TRANSACTIONS_INTERFACE (transaction_interface_id,
                                              transaction_header_id,
                                              inventory_item_id,
                                              source_code,
                                              source_header_id,
                                              source_line_id,
                                              process_flag,
                                              transaction_mode,
                                              transaction_quantity,
                                              organization_id,
                                              subinventory_code,----  subinventario origen
                                              locator_id,
                                              transfer_organization,
                                              transfer_subinventory,----  subinventario destino
                                              transfer_locator,
                                              transaction_type_id,
                                              transaction_date,
                                              transaction_uom,
                                              created_by,
                                              creation_date,
                                              last_updated_by,
                                              last_update_date,
                                              transaction_reference)
                 VALUES (
                           l_transaction_interface_id             --transaction_interface_id
                           ,l_transaction_interface_id            --transaction_header_id
                           ,l_inventory_item_id                   --inventory_item_id
                           ,'WMS_SUBINV_TRANSF'                   --source_code
                           ,l_transaction_interface_id            --source_header_id
                           ,l_transaction_interface_id            --source_line_id
                           ,1                                     --process_flag
                           ,3                                     --transaction_mode  para que lo ejecute el transaction manager polling process (Interface de transacción de proceso)
                           ,r_ppal.quantity                       --transaction_quantity
                           ,l_organization_id                     --organization_id
                           ,r_ppal.subinv_orig                    --subinventory_code Subinventario origen
                           ,l_locator_id_orig                     --locator_id  localizador origen
                           ,l_organization_id                     --transfer_organization
                           ,r_ppal.subinv_dest                    --transfer_subinventory  subinventario destino
                           ,l_locator_id_dest                     --transfer_locator    localizador destino
                           ,2                                     --transaction_type_id  (Subinventory Transfer. Sale de tabla mtl_transaction_types)
                           ,SYSDATE                               --transaction_date
                           ,l_primary_uom                         --transaction_uom
                           ,FND_GLOBAL.user_id                    --created_by
                           ,SYSDATE                               --creation_date
                           ,FND_GLOBAL.user_id                    --last_updated_by
                           ,SYSDATE                               --last_update_date
                           ,'Transferencia por API desde WMS'     --transaction_reference
						   );


      IF l_lot_control_code = 2 THEN
   	    l_etapa := 'Insercion en tablas de interfaz lote.';
	    xx_debug_pk.debug(v_calling_sequence||l_etapa,'1');

        INSERT INTO MTL_TRANSACTION_LOTS_INTERFACE (transaction_interface_id
                                                   ,last_update_date
                                                   ,last_updated_by
                                                   ,creation_date
                                                   ,created_by
                                                   ,lot_number
	   										     ,parent_lot_number
                                                   ,transaction_quantity
                                                   )
        VALUES (l_transaction_interface_id       --transaction_interface_id
               ,SYSDATE                          --last_update_date
               ,FND_GLOBAL.user_id               --last_updated_by
               ,SYSDATE                          --creation_date
               ,FND_GLOBAL.user_id               --created_by
               ,l_item_lot                       --lot_number
	   		 ,l_parent_lot_number              --parent_lot_number
               ,r_ppal.quantity                  --transaction_quantity
               );
      END IF;

      /*
   	  l_etapa := 'Llamo al Inventory Transaction Manager para la transaccion.';
	  xx_debug_pk.debug(v_calling_sequence||l_etapa,'1');

      l_return_value := inv_txn_manager_pub.process_transactions (p_api_version     => 1.0,
                                                                  x_return_status   => l_pt_return_status,
                                                                  x_msg_count       => l_msg_idx_cnt,
                                                                  x_msg_data        => l_pt_msg_data,
                                                                  x_trans_count     => l_trans_count,
                                                                  p_table           => 1,
                                                                  p_header_id       => l_transaction_interface_id
																 );
   	  l_etapa := 'Respuesta de la API - '||l_pt_return_status;
	  xx_debug_pk.debug(v_calling_sequence||l_etapa,'1');

      IF NVL (l_pt_return_status, 'E') = 'E' THEN
   	    l_etapa := 'Busco error en tabla de interfaz mtl_transactions_interface.';
	    xx_debug_pk.debug(v_calling_sequence||l_etapa,'1');
        SELECT error_explanation
        INTO l_etapa
        FROM mtl_transactions_interface
        WHERE transaction_interface_id = l_transaction_interface_id
		;

        xx_debug_pk.debug(v_calling_sequence||l_etapa,'1');
        RAISE e_controlado;

      END IF;
      */
   	  l_etapa := 'Cambio a estado PROCESSED.';
	  xx_debug_pk.debug(v_calling_sequence||l_etapa,'1');
      l_status_update := update_status_subinv_transf(p_subinv_transfer_wms_id   => r_ppal.subinv_transfer_wms_id,
                                                     p_error                    => NULL,
                                                     p_status                   => 'PROCESSED',
                                                     p_request_id               => p_request_id,
                                                     p_mesg_error               => l_error_update
                                                     );
	  COMMIT;

      EXCEPTION
        WHEN e_controlado THEN
	      p_mesg_error := v_calling_sequence||l_etapa;
          xx_debug_pk.debug(p_mesg_error,'1');

          l_status_update := update_status_subinv_transf(p_subinv_transfer_wms_id   => r_ppal.subinv_transfer_wms_id,
                                                         p_error                    => p_mesg_error,
                                                         p_status                   => 'ERROR',
                                                         p_request_id               => p_request_id,
                                                         p_mesg_error               => l_error_update
                                                         );
          COMMIT;
        WHEN e_gral THEN
          ROLLBACK TO s_ppal;
          p_mesg_error := v_calling_sequence||l_etapa||' - '||SUBSTR(l_error_general,1,200);
          xx_debug_pk.debug(p_mesg_error,'1');

          l_status_update := update_status_subinv_transf(p_subinv_transfer_wms_id   => r_ppal.subinv_transfer_wms_id,
                                                         p_error                    => p_mesg_error,
                                                         p_status                   => 'ERROR',
                                                         p_request_id               => p_request_id,
                                                         p_mesg_error               => l_error_update
                                                         );
          COMMIT;
      END;
	END LOOP;

    xx_debug_pk.debug(v_calling_sequence||'Fin.','1');

    RETURN TRUE;
EXCEPTION
  WHEN OTHERS THEN
      ROLLBACK TO s_ppal;
      p_mesg_error := 'Error inesperado procedimiento: subinv_transfer - '|| SUBSTR(SQLERRM, 1, 2000);
      xx_debug_pk.debug(p_mesg_error,1);
      RETURN FALSE;

END subinv_transfer;


END xx_wms_intergrations_pk;
/