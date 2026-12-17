CREATE OR REPLACE PACKAGE BODY BOLINF.xx_po_fletes_pk IS

PROCEDURE update_po_lines(p_po_header_id IN NUMBER, p_contract_id IN NUMBER) IS
BEGIN
  IF p_po_header_id IS NOT NULL THEN
    BEGIN
     UPDATE po_lines_all
     SET    contract_id  = p_contract_id --144490 --51901 p_contract_id
     WHERE  po_header_id = p_po_header_id --144916 --52149 p_po_header_id
	          AND Upper(Nvl(item_description,'x')) LIKE '%FLETE%'
  	        AND contract_id IS NOT NULL;
    EXCEPTION
     WHEN others THEN
        RETURN;
    END;
  END IF;
END; -- update_po_lines

PROCEDURE update_status_remito(p_org IN NUMBER, p_remito IN VARCHAR2, p_user_id IN NUMBER) IS
PRAGMA AUTONOMOUS_TRANSACTION;
BEGIN
    UPDATE XX_INV_REMITOS_IMPRESOS
	  SET status = 'PRINTED'
				,last_update_date  = sysdate
				,last_updated_by   = p_user_id
		WHERE 1 = 1
		--AND doc_sequence_id   = :doc_sequence_id
			AND waybill_airbill   = p_remito
			AND organization_id   = p_org ;

    COMMIT;

    EXCEPTION
     WHEN others THEN
        RETURN;

END; -- update_status_remito

PROCEDURE send_mail_remito(p_org IN NUMBER, p_remito IN VARCHAR2,p_mail_from IN VARCHAR2, p_mail_to IN VARCHAR2) IS

  vrequestid NUMBER(20);
  p_logo_file VARCHAR2(500);
  vreqphase VARCHAR2(50);
  vreqstatus VARCHAR2(50);
  vreqdevphase VARCHAR2(50);
  vreqdevstatus VARCHAR2(50);
  vreqmessage VARCHAR2(50);
  vflag1 BOOLEAN;
  vflag2 BOOLEAN;
  v_compania VARCHAR2(100);

BEGIN

  -- Obtener logo
  BEGIN
   SELECT fnd_profile.value('XX_PO_LOGO_PATH') || XX_Logo_Filename  INTO  p_logo_file
   FROM hr_organization_information hoi, hr_organization_informatio_dfv hoid
   WHERE hoi.ROWID = hoid.row_id
   AND attribute_category = 'Operating Unit Information'
   AND organization_id = fnd_profile.value('ORG_ID');

   EXCEPTION
      WHEN others THEN p_logo_file := NULL;
  END;

  BEGIN
    SELECT  Upper(NAME)
    INTO    v_compania
    FROM    gl_sets_of_books g
    WHERE   g.set_of_books_id=fnd_profile.value('GL_SET_OF_BKS_ID');
  END;

  vflag1 := fnd_request.add_layout('XBOL','XXXMLREM','en','US','PDF');

  IF (vflag1) THEN
    fnd_file.put_line(fnd_file.LOG, 'The layout has been submitted');
  ELSE
    fnd_file.put_line(fnd_file.LOG, 'The layout has not been submitted');
  END IF;

  vrequestid := fnd_request.submit_request('XBOL','XXXMLREM','','',FALSE,p_org,'',p_remito,'','','','','','','','','',p_logo_file,Chr(0));
  COMMIT;

  IF vrequestid = 0 THEN
    fnd_file.put_line(fnd_file.LOG,'Request Not Submitted due to "' || fnd_message.get ||'".');
  ELSE
    fnd_file.put_line(fnd_file.LOG,'The Concurrent Request Id is: ' || vrequestid);
  END IF;

  vflag2 := fnd_concurrent.wait_for_request(request_id => vrequestid,interval => 10,phase => vreqphase,status => vreqstatus,dev_phase => vreqdevphase,dev_status => vreqdevstatus,MESSAGE => vreqmessage);
  COMMIT;

  -- Check for the report completion
  IF (vreqdevphase = 'COMPLETE' AND vreqdevstatus = 'NORMAL') THEN
    BEGIN
    -- Begin to email the report
      bolinf.XX_MAIL_PKG.SET_MAILSERVER ('localhost',25);
      bolinf.XX_MAIL_PKG.ADD_ATTACHMENT( 'DIR_OUT','XXXMLREM_' || vrequestid || '_1.' || 'PDF','application/pdf',p_remito ||'.pdf');
      bolinf.XX_MAIL_PKG.SEND( mailto => p_mail_to
                            , subject => v_compania || '  ' || p_remito
                            , message => 'Se adjunta el comprobante: <b>' || p_remito ||'.pdf</b>'
                            , mailfrom => 'oracle@vicentin.com.ar'
                            , mimetype => 'text/html'
                            , priority => 1 );
    END;
  END IF;
END; -- end send_mail_remito


PROCEDURE send_mail_remito_call(errbuf OUT VARCHAR2,retcode OUT VARCHAR2,p_org IN NUMBER, p_remito IN VARCHAR2,p_mail_from IN VARCHAR2, p_mail_to IN VARCHAR2) IS

BEGIN
   send_mail_remito(p_org, p_remito, p_mail_from, p_mail_to);
END send_mail_remito_call;


PROCEDURE gen_txt_mendocina(errbuf OUT VARCHAR2,retcode OUT VARCHAR2, p_org IN NUMBER, p_remito_desde IN VARCHAR2, p_remito_hasta IN VARCHAR2, p_fecha_desde IN VARCHAR2, p_fecha_hasta IN VARCHAR2, p_reason IN VARCHAR2, p_zona IN NUMBER) IS

    l_request_id          VARCHAR2(10);
  	nFile                 VARCHAR2(100);
    nPath                 VARCHAR2(500);
    nLine                 VARCHAR2(3000);
    v_fecha_desde         DATE;
    v_fecha_hasta         DATE;
    v_tomail              VARCHAR2(100);
    v_mensaje             VARCHAR2(500);
    v_Nro                 NUMBER := 0;
    v_zona                VARCHAR2(10);
    v_zonat               VARCHAR2(10);
    output_file  utl_file.file_type;

CURSOR cfletes(c_org IN NUMBER, c_remito_desde IN VARCHAR2, c_remito_hasta IN VARCHAR2, c_fecha_desde IN DATE , c_fecha_hasta IN DATE, c_reason IN VARCHAR2, p_zona IN NUMBER) IS

  SELECT rownum                                       AS Sec
         --, Decode(mmt.organization_id,1720,99000000 + wdd.source_header_number,lpad(wdd.source_header_number,6))              AS Nro
         , lpad(wdd.source_header_number,6)              AS Nro
         , 'X'                                           AS X
         , '12380'                                       AS C1294
         , To_Char(mmt.transaction_date, 'DDMMYYYY')     AS Fecha
         , party.party_name                              AS Cliente
         , loc.address1                                  AS Dir
         , loc.city                                      AS Ciudad
         , msi.segment1                                  AS Codigo
         , CASE mmt.organization_id
            WHEN 1858 THEN    -- RSO
            Abs(secondary_transaction_quantity)
           ELSE
            Abs(mmt.transaction_quantity)
           END                                           AS Cantidad
         , party.postal_code                             AS CPostal
        --, mmt.waybill_airbill                          AS Remito
         , REPLACE(cth.TRX_NUMBER,'-','')                AS NroFactura
         , srep.name                                     AS Vendedor
  FROM  mtl_material_transactions     mmt,
        mtl_system_items_fvl          msi,
        xx_inv_remitos_impresos       xiri,
        wsh_delivery_details          wdd,
        ra_customer_trx_lines         ctl,
        ra_customer_trx               cth,
        hz_parties                    party,
        hz_cust_accounts              cust,
        hz_cust_acct_sites            cas,
        hz_cust_site_uses             csu,
        hz_party_sites                pas,
        hz_locations                  loc,
        oe_order_headers_all          oeh,
        oe_order_lines_all            oel,
        jtf_rs_defresources_v         drs,
        jtf_rs_salesreps              srep
  WHERE 1=1
        AND mmt.organization_id = c_org
        AND mmt.waybill_airbill BETWEEN NVL( c_remito_desde, mmt.waybill_airbill) AND NVL( c_remito_hasta, mmt.waybill_airbill)
        AND Trunc(mmt.transaction_date) BETWEEN NVL( c_fecha_desde, Trunc(mmt.transaction_date)) AND NVL( c_fecha_hasta, Trunc(mmt.transaction_date))
        AND (( mmt.transfer_transaction_id  IS NOT NULL AND mmt.transaction_quantity < 0 ) OR mmt.transfer_transaction_id  IS NULL )
        AND mmt.inventory_item_id        = msi.inventory_item_id
        AND mmt.organization_id          = msi.organization_id
        AND mmt.waybill_airbill          = xiri.waybill_airbill
        AND xiri.freight_code            LIKE '%'||c_reason||'%'                 --AND xiri.freight_code LIKE ('%MENDOCINA%');
        AND mmt.picking_line_id          = wdd.delivery_detail_id                -- mmt --> wdd
        --AND mmt.source_line_id           = wdd.source_line_id                  -- En teoria no es esta la relacion
        ---
        AND wdd.ship_to_site_use_id      = csu.site_use_id
        AND csu.cust_acct_site_id        = cas.cust_acct_site_id
        AND cas.cust_account_id          = cust.cust_account_id
        AND cust.party_id                = party.party_id
        AND cas.party_site_id            = pas.party_site_id
        AND pas.location_id              = loc.location_id
        ---
        AND wdd.source_line_id           = oel.line_id
        --AND mmt.trx_source_line_id       = ordl.line_id                        -- Lo reemplaze por el de arriba
        AND oel.header_id                = oeh.header_id
        AND To_Char(oel.line_id)         = ctl.interface_line_attribute6(+)
        AND To_Char(oeh.order_number)    = ctl.interface_line_attribute1(+)      -- (IMPORTANTE) Agregando esta condicion se acelera la Query
        AND ctl.customer_trx_id          = cth.customer_trx_id(+)
        --
        AND oeh.salesrep_id              = srep.salesrep_id
        AND oeh.org_id                   = srep.org_id
        AND srep.resource_id             = drs.resource_id
       AND Nvl(drs.attribute8,0) = Nvl(p_zona, Nvl(drs.attribute8,0));

BEGIN
  fnd_file.put_line(fnd_file.LOG,'Comenzando Proceso.');
  SELECT EMAIL_ADDRESS INTO v_tomail FROM FND_USER WHERE USER_ID = FND_PROFILE.VALUE('USER_ID'); --FND_GLOBAL.USER_ID;
  SELECT fnd_global.conc_request_id INTO l_request_id FROM dual ;
  SELECT Decode(p_zona,NULL,'TODAS',1,'Zona 1',2,'Zona 2','Zona X') INTO v_zona FROM dual;
  SELECT Decode(p_zona,NULL,'',1,'Z1',2,'Z2','ZX') INTO v_zonat FROM dual;

  CASE p_org
    WHEN 1720 THEN
      nFile := p_reason || '_SBS_' || v_zonat ||'_'|| l_request_id || '.txt';
      v_mensaje := 'Datos ' || p_reason || ' de (SBS: Sottano Vinos Bs.Aires)' ;
      v_Nro := 99000000;
    WHEN 923 THEN
      nFile := p_reason || '_VWB_' || v_zonat ||'_'|| l_request_id || '.txt';
      v_mensaje := 'Datos ' || p_reason || ' de VFWBUE: Vicentin Vinos Buenos Aires';
    WHEN 1858 THEN
      nFile := p_reason || '_RSO_' || v_zonat ||'_'|| l_request_id || '.txt';
      v_mensaje := 'Datos ' || p_reason || ' de RSO: ARSA Sottano';
    ELSE
      nFile := p_reason||'_' || p_org || '_' || v_zonat ||'_'|| l_request_id || '.txt';
      v_mensaje := 'Datos ' || p_reason || ' de ' || p_org;
  END CASE;

  --nFile := 'flete_' || l_request_id || '.txt';
  nPath := 'DIR_FLE' ;
  output_file := utl_file.fopen (nPath, nFile, 'W');

  v_fecha_desde := TO_DATE(p_fecha_desde,'RRRR/MM/DD HH24:MI:SS');
  v_fecha_hasta := TO_DATE(p_fecha_hasta,'RRRR/MM/DD HH24:MI:SS');

  fnd_file.put_line(fnd_file.LOG,'Parametros de Entrada y Otros Datos.'  || Chr(10)
                                  || v_mensaje         || Chr(10)
                                  || 'Remitos Desde: ' || p_remito_desde || Chr(10)
                                  || 'Remitos Hasta: ' || p_remito_hasta || Chr(10)
                                  || 'Fecha Desde:   ' || v_fecha_desde  || Chr(10)
                                  || 'Fecha Hasta:   ' || v_fecha_hasta  || Chr(10)
                                  || 'Transporte:    ' || p_reason       || Chr(10)
                                  || 'Zona Vendedor: ' || v_zona);

  fnd_file.put_line(fnd_file.LOG,RPad('-',130,'-'));

  FOR x IN cfletes(p_org,p_remito_desde,p_remito_hasta,v_fecha_desde,v_fecha_hasta,p_reason,p_zona) LOOP
                nline      := '' || Trim(To_Char(x.Sec,'999999'))                     || Chr(9)
                                 || Trim(SubStr(v_Nro + x.Nro,1,8))                   || Chr(9)
                                 || Trim(SubStr(x.X,1,1))                             || Chr(9)
                                 || Trim(SubStr(x.C1294,1,5))                         || Chr(9)
                                 || Trim(SubStr(x.Fecha,1,8))                         || Chr(9)
                                 || Trim(SubStr(x.Cliente,1,30))                      || Chr(9)
                                 || Trim(SubStr(x.Dir,1,50))                          || Chr(9)
                                 || Trim(SubStr(x.Ciudad,1,50))                       || Chr(9)
                                 || Trim(SubStr(x.Codigo,1,15))                       || Chr(9)
                                 || Trim(To_Char(x.Cantidad,'999999999.99'))          || Chr(9)
                                 || Trim(SubStr(x.CPostal,1,10))                      || Chr(9)
                                 || Trim(SubStr(x.NroFactura,1,15))                   || Chr(9)
                                 || Trim(SubStr(x.Vendedor,1,40)) ;

                fnd_file.put_line(fnd_file.LOG, SubStr(nLine,1,InStr(nLine,Chr(9),1,6)) || Chr(9) || '... ' || SubStr(nLine,InStr(nLine,Chr(9),1,11)+1,55));
                utl_file.put_line (output_file, nLine);

    END LOOP;
    utl_file.fclose(output_file);

    fnd_file.put_line(fnd_file.LOG,RPad('-',130,'-'));
    -- Enviar Email
    fnd_file.put_line(fnd_file.LOG,'Enviando Email............... ');

    bolinf.XX_MAIL_PKG.SET_MAILSERVER ('localhost',25);
    bolinf.XX_MAIL_PKG.ADD_ATTACHMENT( 'DIR_FLE',nfile,'text/plain',nfile);
    --bolinf.XX_MAIL_PKG.ADD_ATTACHMENT( 'DIR_FLE',nfile,'text/plain');
    bolinf.XX_MAIL_PKG.SEND( mailto => v_tomail
                            , subject => v_mensaje
                          --, message => 'Some <b>bold</b> message!'
                            , message => v_mensaje || Chr(10) ||'Remitos Desde: ' || p_remito_desde || Chr(10) ||'Remitos Hasta: ' || p_remito_hasta || Chr(10) ||'Fecha Desde: ' || v_fecha_desde || Chr(10) ||'Fecha Hasta: ' || v_fecha_hasta || Chr(10) ||'Transporte: ' || p_reason || Chr(10) ||'Zona Vendedores: ' || v_zona
                            -- message => 'Se adjunta el comprobante: <b>' || 'ProForma-'||v_ord_number ||'.pdf</b><br>' || 'Tipo de Pedido: <b>'|| v_type || '</b><br>'||'Cliente: <b>'|| v_party_name || '</b>'
                            , mailfrom => 'ORACLE@vicentin.com.ar'
                            , mimetype => 'text/plain'
                            , priority => 1);

    fnd_file.put_line(fnd_file.LOG,'Email enviado..............OK ');
    fnd_file.put_line(fnd_file.LOG,'FIN Proceso.');

  EXCEPTION
      WHEN utl_file.invalid_mode THEN
    RAISE_APPLICATION_ERROR (-20051, 'Invalid Mode Parameter');
  WHEN utl_file.invalid_path THEN
    RAISE_APPLICATION_ERROR (-20052, 'Invalid File Location');
  WHEN utl_file.invalid_filehandle THEN
    RAISE_APPLICATION_ERROR (-20053, 'Invalid Filehandle');
  WHEN utl_file.invalid_operation THEN
    RAISE_APPLICATION_ERROR (-20054, 'Invalid Operation');
  WHEN utl_file.read_error THEN
    RAISE_APPLICATION_ERROR (-20055, 'Read Error');
  WHEN utl_file.internal_error THEN
    RAISE_APPLICATION_ERROR (-20057, 'Internal Error');
  WHEN utl_file.charsetmismatch THEN
    RAISE_APPLICATION_ERROR (-20058, 'Opened With FOPEN_NCHAR But Later I/O Inconsistent');
  WHEN utl_file.file_open THEN
    RAISE_APPLICATION_ERROR (-20059, 'File Already Opened');
  WHEN utl_file.invalid_maxlinesize THEN
    RAISE_APPLICATION_ERROR(-20060,'Line Size Exceeds 32K');
  WHEN utl_file.invalid_filename THEN
    RAISE_APPLICATION_ERROR (-20061, 'Invalid File Name');
  WHEN utl_file.access_denied THEN
    RAISE_APPLICATION_ERROR (-20062, 'File Access Denied By');
  WHEN utl_file.invalid_offset THEN
    RAISE_APPLICATION_ERROR (-20063,'FSEEK Param Less Than 0');
  WHEN others THEN
    RAISE_APPLICATION_ERROR (-20099, 'Unknown UTL_FILE Error');

END;  --gen_txt_mendocina

PROCEDURE gen_txt_vfa(p_org IN NUMBER, p_fecha_desde IN VARCHAR2, p_fecha_hasta IN VARCHAR2) IS

    l_request_id          VARCHAR2(10);
  	nFile                 VARCHAR2(100);
    nPath                 VARCHAR2(500);
    nLine                 VARCHAR2(3000);
    v_fecha_desde         DATE;
    v_fecha_hasta         DATE;
    output_file  utl_file.file_type;

CURSOR c_vfa(c_org IN NUMBER, c_fecha_desde IN DATE , c_fecha_hasta IN DATE) IS
    SELECT  MMT.TRANSACTION_ID        AS TRANSACTION_ID,
            MMT.TRANSACTION_QUANTITY  AS CANTIDAD,
            MMT.TRANSACTION_UOM       AS UOM,
            To_Char(MMT.CREATION_DATE,'DD/MM/YYYY')         AS FECHA,
            MMT.INVENTORY_ITEM_ID     AS ITEM_ID
            ,MSI.SEGMENT1             AS CODIGO
            ,MSI.DESCRIPTION          AS DESCRIP
            ,MSI.attribute5           AS AT5
            ,prha.attribute3          AS PARADOX
            ,PACKING_SLIP             AS REMITO
        --,MMT.TRANSACTION_TYPE_ID          TT_ID, MTT.TRANSACTION_TYPE_NAME
        --,MMT.TRANSACTION_ACTION_ID        TA_ID, FLV.MEANING
        --,MMT.TRANSACTION_SOURCE_TYPE_ID   TST_ID, MST.TRANSACTION_SOURCE_TYPE_NAME
    FROM MTL_MATERIAL_TRANSACTIONS MMT, MTL_TRANSACTION_TYPES MTT,
     (SELECT LOOKUP_CODE, MEANING FROM FND_LOOKUP_VALUES WHERE LOOKUP_TYPE = 'MTL_TRANSACTION_ACTION' AND LANGUAGE = 'ESA') FLV,
         MTL_TXN_SOURCE_TYPES MST,
         MTL_SYSTEM_ITEMS_B MSI
          ,rcv_transactions       rt
          ,RCV_SHIPMENT_HEADERS RSH
        --,po_headers_all         ph
        --,po_lines_all                pll
        --,po_line_locations_all       plla
        ,po_distributions_all        pda
        ,PO_REQUISITION_HEADERS_ALL  PRHA
        ,PO_REQUISITION_LINES_ALL    PRLA
        ,PO_REQ_DISTRIBUTIONS_ALL    PRDA
    WHERE 1=1
    AND MMT.transaction_type_id        = MTT.transaction_type_id
    AND MMT.TRANSACTION_ACTION_ID      = FLV.LOOKUP_CODE
    AND MMT.TRANSACTION_SOURCE_TYPE_ID = MST.TRANSACTION_SOURCE_TYPE_ID
    AND MSI.ORGANIZATION_ID             = MMT.ORGANIZATION_ID
    AND MSI.INVENTORY_ITEM_ID           = MMT.INVENTORY_ITEM_ID
    AND rt.SHIPMENT_HEADER_ID           = RSH.SHIPMENT_HEADER_ID
    AND mmt.rcv_transaction_id = rt.transaction_id(+)
    --AND rt.po_header_id        = ph.po_header_id(+)
    --AND   rt.po_line_id          = pll.po_line_id
    --AND   rt.po_line_location_id = plla.line_location_id
    AND rt.po_distribution_id  = pda.po_distribution_id(+)
    AND PDA.REQ_DISTRIBUTION_ID = PRDA.DISTRIBUTION_ID(+)
    AND PRDA.REQUISITION_LINE_ID =  PRLA.REQUISITION_LINE_ID(+)
    AND PRLA.REQUISITION_HEADER_ID = PRHA.REQUISITION_HEADER_ID(+)
    --AND MMT.TRANSACTION_ACTION_ID NOT IN (24,30)
    AND MMT.TRANSACTION_TYPE_ID IN (18,36,1666,1667) -- PO Receipt, Return to Vendor, VIC - Transf de Insumos a Repuestos, VIC - Transf de Repuestos a Insumos
    AND (MMT.ORGANIZATION_ID = c_org) -- 1122)
    --AND (MMT.transaction_date between to_date('01-03-2015 00:00:00','DD-MM-YYYY HH24:MI:SS') AND to_date('30-03-2015 23:59:59','DD-MM-YYYY HH24:MI:SS'))
    AND (Trunc(mmt.creation_date) BETWEEN c_fecha_desde AND c_fecha_hasta)
    AND (MMT.LOGICAL_TRANSACTION=2 OR MMT.LOGICAL_TRANSACTION IS NULL)
    order by MMT.TRANSACTION_DATE DESC, MMT.TRANSACTION_ID DESC, MMT.SUBINVENTORY_CODE;

BEGIN
  SELECT fnd_global.conc_request_id INTO l_request_id FROM dual ;
	nFile := 'vfa_' || l_request_id || '.txt';
  nPath := 'DIR_VFA' ;
  output_file := utl_file.fopen (nPath, nFile, 'W');

  v_fecha_desde := TO_DATE(p_fecha_desde,'RRRR/MM/DD HH24:MI:SS');
  v_fecha_hasta := TO_DATE(p_fecha_hasta,'RRRR/MM/DD HH24:MI:SS');

  FOR x IN c_vfa(p_org,v_fecha_desde,v_fecha_hasta) LOOP
                nline      := '' || To_Char(x.TRANSACTION_ID,'99999999')        || Chr(9)
                                 || x.CODIGO                                    || Chr(9)
                                 || RPad(x.DESCRIP,50)                          || Chr(9)
                                 || x.AT5                                       || Chr(9)
                                 || To_Char(x.CANTIDAD,'999999999.99')          || Chr(9)
                                 || x.UOM                                       || Chr(9)
                                 || x.FECHA                                     || Chr(9)
                                 || To_Char(x.ITEM_ID,'99999999')               || Chr(9)
                                 || x.PARADOX                                   || Chr(9)
                                 || x.REMITO                                    || Chr(13) ;

                utl_file.put_line (output_file, nLine);
  END LOOP;
  utl_file.fclose(output_file);

END;  --gen_txt_vfa


PROCEDURE gen_txt_vfa_call(errbuf OUT VARCHAR2,retcode OUT VARCHAR2, p_org IN NUMBER, p_fecha_desde IN VARCHAR2, p_fecha_hasta IN VARCHAR2) IS

BEGIN
   gen_txt_vfa(p_org, p_fecha_desde, p_fecha_hasta);
END gen_txt_vfa_call;


PROCEDURE gen_txt_reclamos (p_org IN NUMBER)   --   Eli: 04/09/2015
IS

    nFile                 VARCHAR2(100);
    nFile1                VARCHAR2(100);
    nfile2                VARCHAR2(100);         -- ELi: agregado para archivo de Art.
    nPath                 VARCHAR2(500);
    nLine                 VARCHAR2(3000);
    v_fecha_desde         DATE;
    v_fecha_hasta         DATE;
    output_file utl_File.file_type;
    output_file1  utl_file.file_type;
    output_file2  Utl_File.file_type;

CURSOR creclamos (p_org IN NUMBER) IS                     -- AND organization_id   = p_org  --- agregado por eli
    SELECT
       PLL.PO_NUM	 					        NRO_OC
      , PLL.LINE_NUM						    NRO_LINEA
      , TRANSLATE(msi.segment1, '?????????????', 'aeiouaeiounNAEIOUAEIOU') CODIGO
      , TRANSLATE(SUBSTR(msi.DESCRIPTION, 0, 55), '?????????????', 'aeiouaeiounNAEIOUAEIOU')  DESCRIPCION
      , PLL.UNIT_MEAS_LOOKUP_CODE	  UDM
      , PLL.QUANTITY 	 		   		    CANTIDAD
      , PLL.QUANTITY_RECEIVED				CANTIDAD_RECIBIDA
      , PLL.QUANTITY_CANCELLED			CANTIDAD_CANCELADA
      , TO_CHAR(PLL.PROMISED_DATE,'DD/MM/YYYY')	FECHA_PACTADA
      , POV.SEGMENT1						    CUIT
      , PLL.VENDOR_NAME					    PROVEEDOR
      , PLL.VENDOR_SITE_CODE				SUCURSAL
      , POS.EMAIL_ADDRESS 					EMAIL
      , PRD.REQUISITION_NUM	 			  SC
      , PLL.RELEASE_NUM 					  DSPCHO                -- Eli agreg? el 10122014
      , HRE.EMPLOYEE_ID					    ID_EMPLEADO           -- Eli agreg? el 10122014
      , HRE.FULL_NAME					      COMPRADOR             -- Eli agreg? el 10122014
      , POH.FROZEN_FLAG					    CONGELADO             -- Eli agreg? el 10122014
    --, POH.ATTRIBUTE_CATEGORY			XXIMPO
      , PLL.SHIP_TO_ORGANIZATION 	  ORGANIZACION_ENVIO    -- Eli agreg? el 10122014
    FROM PO_LINE_LOCATIONS_INQ_V PLL
      , MTL_SYSTEM_ITEMS_FVL MSI
      , HR_ORGANIZATION_UNITS HOU
      , PO_VENDORS POV
      , PO_VENDOR_SITES POS
      , PO_DISTRIBUTIONS_ALL POD
      , PO_REQ_DISTRIBUTIONS_INQ_V PRD
      , HR_EMPLOYEES HRE
      , PO_HEADERS_INQ_V			 POH
    WHERE TRUNC(PLL.PROMISED_DATE) BETWEEN NVL(Trunc(To_Date('01/08/2013','DD/MM/YYYY')),Trunc(PLL.PROMISED_DATE)) AND NVL(SYSDATE+10, Trunc(PLL.PROMISED_DATE))
    AND PLL.AUTHORIZATION_STATUS = 'APPROVED'
    AND PLL.CLOSED_CODE = 'OPEN'
    AND PLL.ITEM_ID = MSI.INVENTORY_ITEM_ID
    AND PLL.SHIP_TO_LOCATION_ID = HOU.LOCATION_ID
    AND MSI.ORGANIZATION_ID = HOU.ORGANIZATION_ID
    AND PLL.VENDOR_ID = POV.VENDOR_ID
    AND POV.VENDOR_ID = POS.VENDOR_ID
    AND POS.VENDOR_SITE_ID = PLL.VENDOR_SITE_ID
    AND PLL.PO_LINE_ID = POD.PO_LINE_ID  	              -- AGREGADO
    AND PLL.LINE_LOCATION_ID = POD.LINE_LOCATION_ID
    AND POD.REQ_DISTRIBUTION_ID = PRD.DISTRIBUTION_ID
    AND POD.LINE_LOCATION_ID = PRD.LINE_LOCATION_ID
    --AND PLL.CATEGORY_ID = PRD.CATEGORY_ID
    --AND PLL.ORG_ID = PRD.ORG_ID
    AND POD.CODE_COMBINATION_ID = PRD.CODE_COMBINATION_ID
    --AND PLL.PO_NUM = '72479'
    AND PLL.LINE_LOCATION_ID = PRD.LINE_LOCATION_ID
    AND HRE.EMPLOYEE_ID = PLL.AGENT_ID
    AND POH.PO_HEADER_ID = PLL.PO_HEADER_ID
    AND POH.VENDOR_ID = POV.VENDOR_ID
    AND POH.PO_HEADER_ID = POD.PO_HEADER_ID
    AND PRD.ITEM_ID = MSI.INVENTORY_ITEM_ID
    and (PLL.PO_RELEASE_ID = POH.PO_RELEASE_ID OR PLL.PO_RELEASE_ID IS NULL)  -- AGREGADA POR ELI 161214
    and HRE.EMPLOYEE_ID <> '1102'
    and hre.full_name <> 'Persoglia, Facundo'                          -- Eli: para excluir compras del Facu
    AND pll.org_id = p_org;                                            -- Eli modific? script reclamos el 10122014 por campos nuevos

CURSOR creclamos1 (p_org IN NUMBER) IS
           SELECT POH.SEGMENT1		       OC
                 --, POH.PO_HEADER_ID  POHP
                  , POV.VENDOR_NAME      PROVEEDOR_OC
                  , POV.SEGMENT1 	       CUIT_OC
                  , POS.VENDOR_SITE_CODE SUCURSAL_OC
                  , POS.EMAIL_ADDRESS    EMAIL_OC
                  , HRE.FULL_NAME        COMPRADOR
                  , POH.AGENT_ID 	       ID_COMPRADOR
                --, POH.CREATION_dATE    FECHA_CREACION_OC
                --  ,TO_CHAR(POH.CREATION_dATE,'DD/MM/YYYY') FECHA_CREACION_OC
            FROM PO_HEADERS_ALL POH
                  , PO_VENDORS POV
                  , PO_VENDOR_SITES POS
                  , HR_EMPLOYEES HRE
            WHERE POH.VENDOR_ID = POV.VENDOR_ID
                  AND POV.VENDOR_ID = POS.VENDOR_ID
                  AND POH.AGENT_ID = HRE.EMPLOYEE_ID
                  AND POH.VENDOR_SITE_ID = POS.VENDOR_SITE_ID
                --AND HRE.FULL_NAME = 'Pieropan, Sergio'
                --AND POH.SEGMENT1 = '464'
                  AND TRUNC(POH.CREATION_DATE) BETWEEN Trunc(SYSDATE-1) AND trunc(SYSDATE);
                --  AND (POH.ORG_ID IN '83' OR POH.ORG_ID IN '162' OR POH.ORG_ID IN '222');
                 -- AND POH.ORG_ID = p_org;                        --- 14/08/2015

               -- **** ELI: agregado para info de ABM de art?los, sistema codigo de barras Almacen ***** ---- 20082015
CURSOR creclamos2 (p_org IN NUMBER) IS

          /*SELECT DISTINCT segment1 CODIGO, PRIMARY_UNIT_OF_MEASURE UDM, description DESCRIPCION,  --creation_date,last_update_date,
          Decode((Trunc(SYSDATE) - Trunc(creation_date)) ,0,'Insert','Update') ACCION
          FROM MTL_SYSTEM_ITEMS_FVL
          WHERE 1=1
          AND (organization_id  = 103 OR ORGANIZATION_id = 181 OR organization_id = 842)
          AND ((Trunc(creation_date) >= Trunc(SYSDATE)) OR (Trunc(last_update_date) >= Trunc(SYSDATE)));*/

          SELECT  TRANSLATE(MSI.SEGMENT1, '?????????????', 'aeiouaeiounNAEIOUAEIOU') CODIGO
                , MSI.PRIMARY_UNIT_OF_MEASURE                                                  UDM
                , TRANSLATE(ltrim(RTrim(MSI.DESCRIPTION)), '?????????????', 'aeiouaeiounNAEIOUAEIOU')  DESCRIPCION
             --   , Translate((MSI.DESCRIPTION), '?????????????', 'aeiouaeiounNAEIOUAEIOU')  DESCRIPCION
           FROM MTL_SYSTEM_ITEMS_FVL MSI
           WHERE MSI.ORGANIZATION_ID = '103'
           ORDER BY MSI.SEGMENT1 ASC;

                       ---- ********************************-------

BEGIN

	nFile := 'MAT_reclamos_'|| p_org || '.dat';            --- nFile := 'MAT_reclamos.dat'  --> estaba antes de (p_org)
  nPath := 'RIC_ELI' ;
  output_file := utl_file.fopen (nPath, nFile, 'W');

  --v_fecha_desde := TO_DATE(p_fecha_desde,'RRRR/MM/DD HH24:MI:SS');
  --v_fecha_hasta := TO_DATE(p_fecha_hasta,'RRRR/MM/DD HH24:MI:SS');

  FOR x IN creclamos(p_org) LOOP
                nline      := '' || To_Char(x.NRO_OC)                              || Chr(9)
                                 || x.NRO_LINEA                                    || Chr(9)
                                 || x.CODIGO                                       || Chr(9)
                                 || x.DESCRIPCION                                  || Chr(9)
                                 || x.UDM                                          || Chr(9)
                                 || REPLACE(To_Char(x.CANTIDAD),'.',',')           || Chr(9)
                                 || REPLACE(To_Char(x.CANTIDAD_RECIBIDA),'.',',')  || Chr(9)
                                 || REPLACE(To_Char(x.CANTIDAD_CANCELADA),'.',',') || Chr(9)
                                 || x.FECHA_PACTADA                                || Chr(9)
                                 || x.CUIT                                         || Chr(9)
                                 || x.PROVEEDOR                                    || Chr(9)
                                 || To_Char(x.SUCURSAL)                            || Chr(9)
                                 || x.EMAIL                                        || Chr(9)
                                 || To_Char(x.SC)                                  || Chr(9)
                                 || To_Char(x.DSPCHO)                              || Chr(9)       -- agregado Eli 101214
                                 || To_Char(x.ID_EMPLEADO)                         || Chr(9)
                                 || x.COMPRADOR                                    || Chr(9)
                                 || x.CONGELADO                                    || Chr(9)
                                 || x.ORGANIZACION_ENVIO                           ;               -- agregado Eli 101214
                              -- || RPad(x.DSPCHO,13) ;
                utl_file.put_line (output_file, nLine);
    END LOOP;
    utl_file.fclose(output_file);

                    --*** agregar script info OC ***--

  nFile1 := 'OC_reclamos_'|| p_org || '.dat';              --  nFile1 := 'OC_reclamos.dat';  --- 12082015 de .dat a .csv para probar saltos de l?as
  nPath := 'RIC_ELI' ;
  output_file1 := utl_file.fopen (nPath, nFile1, 'W');

  FOR y IN creclamos1(p_org) LOOP
                nline      := '' || To_Char(y.OC)                              || Chr(9)
                                 || y.PROVEEDOR_OC                             || Chr(9)
                                 || To_Char(y.CUIT_OC)                         || Chr(9)
                                 || To_Char(y.SUCURSAL_OC)                     || Chr(9)
                                 || y.EMAIL_OC                                 || Chr(9)
                                 || y.COMPRADOR                                || Chr(9)
                                 || To_Char(y.ID_COMPRADOR)                    ;
                             --  || y.FECHA_CREACION_OC

                utl_file.put_line (output_file1, nLine);
    END LOOP;
    utl_file.fclose(output_file1);

                  /* agregado para archivo de articulos */

    nFile2 := 'ART_reclamos.dat';
  nPath := 'RIC_ELI' ;
  output_file2 := utl_file.fopen (nPath, nFile2, 'W');

  FOR z IN creclamos2(p_org) LOOP
                nline      := ''  || Trim(z.CODIGO)                                  || Chr(9)
                                  || Trim(z.UDM)                                     || Chr(9)
                                  || Trim(z.DESCRIPCION)                             ; --|| Chr(9)
                                  --|| Trim(z.ACCION)                                  ;
                utl_file.put_line (output_file2, nLine);
    END LOOP;
    utl_file.fclose(output_file2);
END;  --gen_txt_reclamos


PROCEDURE gen_txt_reclamos_call(errbuf OUT VARCHAR2,retcode OUT VARCHAR2, p_org IN NUMBER) IS

BEGIN
   gen_txt_reclamos(p_org);
END;  --gen_txt_reclamos_call

PROCEDURE gen_txt_art_reclamos_all IS

    nFile1                 VARCHAR2(100);
    nPath                 VARCHAR2(500);
    nPathT                VARCHAR2(500);
    nLine                 VARCHAR2(3000);
    output_file1 utl_File.file_type;
    output_fileT utl_File.file_type;

CURSOR carticulos IS
    SELECT DISTINCT segment1 CODIGO, PRIMARY_UNIT_OF_MEASURE UDM,description DESCRIPCION, 'Insert' ACCION,
    Decode(organization_id,103,1,181,1,842,1,910,910,1) ORGANIZATION_ID
    FROM MTL_SYSTEM_ITEMS_FVL
    WHERE organization_id  IN (103,181,842,910)
    AND inventory_item_status_code = 'Active'
    ORDER BY 1;

BEGIN

  nFile1 := 'X_ART_all.dat';
  nPath       := 'DIR_REC_RIC'; ----'RIC_ELI' ;
  nPathT      := 'DIR_REC_TPR';
  output_file1:= utl_file.fopen (nPath, nFile1, 'W');
  output_fileT:= Utl_File.fopen (nPathT,nFile1, 'W');


  FOR i IN carticulos LOOP
                nline      := ''  || Trim(i.CODIGO)                                  || Chr(9)
                                  || Trim(i.UDM)                                     || Chr(9)
                                  || Trim(i.DESCRIPCION)                             || Chr(9)
                                  || Trim(i.ACCION)                                  ;

                IF i.organization_id = 910 THEN  -- TPR
                  utl_file.put_line (output_fileT, nLine);
                ELSE
                  Utl_File.put_line (output_file1, nLine);
                END IF;
    END LOOP;
    utl_file.fclose(output_file1);
    Utl_File.fclose(output_fileT);
END;

--------------------------------------------------------------------------------
-- Reclamos FIT0 ---------------------------------------------------------------
--------------------------------------------------------------------------------
PROCEDURE gen_txt_claims_all IS

    nFile                 VARCHAR2(100);
    nFile1                VARCHAR2(100);
    nFileT                VARCHAR2(100);
    nPath                 VARCHAR2(500);
    nPathT                VARCHAR2(500);
    nLine                 VARCHAR2(3000);
    output_file utl_File.file_type;
    output_file1 utl_File.file_type;
    output_fileT utl_File.file_type;

CURSOR cartdia IS
    SELECT  DISTINCT art.segment1             CODIGO,
            art.PRIMARY_UNIT_OF_MEASURE       UDM,
            art.description                   DESCRIPCION,
            Decode((Trunc(art.creation_date) - Trunc(art.last_update_date)) ,0,'Insert','Update') ACCION,
            art.organization_id               ORGANIZATION_ID
    FROM    MTL_SYSTEM_ITEMS_FVL art
    WHERE   art.organization_id IN (103,181,842,910)
            AND ((Trunc(art.creation_date) >= Trunc(SYSDATE -1 )) OR (Trunc(art.last_update_date) >= Trunc(SYSDATE - 1)));

CURSOR choc IS
    /*SELECT  poh.org_id           ORG_ID
            ,POH.SEGMENT1		     OC
            ,POV.VENDOR_NAME      PROVEEDOR_OC
            ,POV.SEGMENT1 	       CUIT_OC
            ,POS.VENDOR_SITE_CODE SUCURSAL_OC
            ,POS.EMAIL_ADDRESS    EMAIL_OC
            ,HRE.FULL_NAME        COMPRADOR
            ,POH.AGENT_ID 	       ID_COMPRADOR
    FROM    PO_HEADERS_ALL POH, PO_VENDORS POV, po_vendor_sites_all POS, HR_EMPLOYEES HRE
    WHERE   POH.VENDOR_ID = POV.VENDOR_ID
            AND POV.VENDOR_ID = POS.VENDOR_ID
            AND POH.AGENT_ID = HRE.EMPLOYEE_ID
            AND POH.VENDOR_SITE_ID = POS.VENDOR_SITE_ID
            --AND TRUNC(POH.CREATION_DATE) BETWEEN Trunc(SYSDATE-1) AND trunc(SYSDATE)
            AND TRUNC(POH.APPROVED_DATE) BETWEEN Trunc(SYSDATE-1) AND trunc(SYSDATE)
            AND poh.AUTHORIZATION_STATUS = 'APPROVED'
            AND poh.org_id IN (83,162,222,896)      -- Saco a los Persoglias
            AND POH.AGENT_ID NOT IN (662,70)
    ORDER BY 2;*/

    SELECT  POH.ORG_ID    -- El unico cada 30
      , POH.SEGMENT1         OC
      , POV.VENDOR_NAME      PROVEEDOR_OC
      , POV.SEGMENT1 	       CUIT_OC
      , POS.VENDOR_SITE_CODE SUCURSAL_OC
      , POS.EMAIL_ADDRESS    EMAIL_OC
      , HRE.FULL_NAME        COMPRADOR
      , POH.AGENT_ID 	       ID_COMPRADOR
      , POH.CREATION_DATE    FECHAC_OC
      , POH.APPROVED_DATE    FECHAA_OC
      , Decode(Nvl(XPS.request_id,0),0,'N','Y') ENVIO
      , XPS.creation_date    FECHA_EN
    FROM po_headers_all poh, po_lines_all pl, po_line_locations_all  pll, PO_VENDORS POV, po_vendor_sites_all POS, HR_EMPLOYEES HRE, fnd_concurrent_requests fcr,
        (SELECT Max(request_id) request_id,po_header_id,org_id,Max(creation_date) creation_date FROM XX_PO_SEND_MAILS_ALL GROUP BY po_header_id,org_id) xps
    WHERE 1=1
      AND POH.VENDOR_ID             = POV.VENDOR_ID
      AND POV.VENDOR_ID             = POS.VENDOR_ID
      AND POH.AGENT_ID              = HRE.EMPLOYEE_ID
      AND POH.VENDOR_SITE_ID        = POS.VENDOR_SITE_ID
	    AND POH.po_header_id          = PL.po_header_id(+)
	    AND PL.po_line_id             = PLL.po_line_id(+)
      AND POH.po_header_id          = XPS.po_header_id(+)
      AND POH.org_id                = XPS.org_id(+)
      AND XPS.request_id            = FCR.request_id(+)
      AND NVL(FCR.status_code, 'C') != 'E'
      AND Trunc(POH.APPROVED_DATE)  = Trunc(SYSDATE-1)
      AND POH.AUTHORIZATION_STATUS  = 'APPROVED'
      AND POH.org_id                IN (83,162,222,896)
      AND PLL.SHIP_TO_ORGANIZATION_ID IN (103,181,842,910)
    GROUP BY POH.ORG_ID, POH.SEGMENT1, POV.VENDOR_NAME, POV.SEGMENT1, POS.VENDOR_SITE_CODE, POS.EMAIL_ADDRESS, HRE.FULL_NAME, POH.AGENT_ID,
         POH.CREATION_DATE, POH.APPROVED_DATE, Decode(Nvl(XPS.request_id,0),0,'N','Y'), XPS.creation_date
    ORDER BY 2;

CURSOR csc IS
    SELECT PRL.ORG_ID, PRL.DESTINATION_ORGANIZATION_ID  Dest_Org_Id,
        PRH.SEGMENT1 SC_Nro, PRL.LINE_NUM SC_Lin, PRH.ATTRIBUTE1 SC_Tipo,
        PRL.ITEM_ID Item_Id, MSI.SEGMENT1 Item_Cod, PRL.ITEM_DESCRIPTION Item_Desc,
        PRL.QUANTITY Item_Cant, PRL.UNIT_MEAS_LOOKUP_CODE Item_UOM,
        PRL.URGENT_FLAG Urgente, PRL.CREATION_DATE Fecha_Cre, PRL.NEED_BY_DATE Fecha_Nec,
        PPP.FULL_NAME Preparador, PPS.FULL_NAME Solicitante, PPC.FULL_NAME Comprador
    FROM  PO_REQUISITION_HEADERS_ALL PRH, PO_REQUISITION_LINES_ALL PRL,
      MTL_SYSTEM_ITEMS MSI, PER_PEOPLE_F PPP, PER_PEOPLE_F PPS, PER_PEOPLE_F PPC
    WHERE 1=1
    AND PRH.REQUISITION_HEADER_ID = PRL.REQUISITION_HEADER_ID
    AND PRL.ITEM_ID               = MSI.INVENTORY_ITEM_ID(+)
    AND MSI.ORGANIZATION_ID       = 101
    AND PRH.PREPARER_ID           = PPP.person_id
    AND PRL.TO_PERSON_ID          = PPS.person_id
    AND PRL.SUGGESTED_BUYER_ID    = PPC.person_id(+)
    --AND Trunc(prl.creation_date) BETWEEN Trunc(SYSDATE-1) AND trunc(SYSDATE)
    AND Trunc(prh.approved_date) BETWEEN Trunc(SYSDATE-1) AND trunc(SYSDATE)
    AND (prh.AUTHORIZATION_STATUS ='APPROVED')
    AND (Nvl(PRL.cancel_flag,'N') <> 'Y')
    AND DESTINATION_ORGANIZATION_ID IN (103,181,842,910)
    ORDER BY 1,2;


CURSOR coc IS
    SELECT  pll.org_id                              Org_id,
        POH.SEGMENT1                            Nro_OC,
        (SELECT LISTAGG(pod.req_num || ':' || pod.req_line_num || ':' || hrs.full_name || ':' || hrp.full_name, '; ')
          WITHIN GROUP (ORDER BY pod.req_num , pod.req_line_num) Nro_Sol
         FROM PO_DISTRIBUTIONS_INQ_V pod, PO_REQ_DISTRIBUTIONS_INQ_V por, HR_EMPLOYEES hrs, HR_EMPLOYEES hrp
         WHERE pod.LINE_LOCATION_ID      = pll.line_location_id
           AND pod.REQ_DISTRIBUTION_ID   = por.DISTRIBUTION_ID(+)
           AND por.TO_PERSON_ID          = hrs.employee_id
           AND por.PREPARER_ID           = hrp.employee_id
           AND pod.req_num IS NOT NULL) Solicitud,
        NVL(PLL.FIRM_STATUS_LOOKUP_CODE,'N')    Confirmado,
        POL.NOTE_TO_VENDOR                      Nota_Prov,
        POH.NOTE_TO_RECEIVER                    Nota_Recep,
        POH.RATE                                Tipo_Cambio,
        TO_NUMBER (NULL)                        Despacho,
        POL.LINE_NUM                            Linea,
        PLL.SHIPMENT_NUM                        Envio,
        --POL.ITEM_ID                             Articulo_id,
        MSI.segment1                            Articulo,
        DECODE (POL.ITEM_ID, NULL, POL.ITEM_DESCRIPTION, DECODE (MSI.ALLOW_ITEM_DESC_UPDATE_FLAG,'Y', POL.ITEM_DESCRIPTION, MSIT.DESCRIPTION)) Articulo_Desc,
        PLL.QUANTITY                            Cantidad,
        POL.UNIT_MEAS_LOOKUP_CODE               UDM,
        pll.price_override                      Precio_Unitario,
        pll.amount_billed                       Importe_Envio,
        POH.CURRENCY_CODE                       Divisa,
        pll.creation_date                       Fecha_Creacion,
        pll.need_by_date                        Fecha_Necesidad,
        pll.promised_date                       Fecha_Pactada,
        HRL.LOCATION_CODE                       Dir_Envio,
        POV.NUM_1099 || POV.GLOBAL_ATTRIBUTE12  CUIT,
        POV.VENDOR_NAME                         Proveedor,
        POVS.VENDOR_SITE_CODE                   Suc_Proveedor,
        POVS.EMAIL_ADDRESS                      Email,
        (PLL.QUANTITY -
         DECODE (POL.ORDER_TYPE_LOOKUP_CODE,'RATE', TO_NUMBER (NULL),'FIXED PRICE', TO_NUMBER (NULL),PLL.QUANTITY_RECEIVED) -
         DECODE (POL.ORDER_TYPE_LOOKUP_CODE,'RATE', TO_NUMBER (NULL),'FIXED PRICE', TO_NUMBER (NULL),PLL.QUANTITY_CANCELLED))    AS Cantidad_Pendiente,
        DECODE (POL.ORDER_TYPE_LOOKUP_CODE,'RATE', TO_NUMBER (NULL),'FIXED PRICE', TO_NUMBER (NULL),PLL.QUANTITY_RECEIVED)       AS Cantidad_Recibida,
        DECODE (POL.ORDER_TYPE_LOOKUP_CODE,'RATE', TO_NUMBER (NULL),'FIXED PRICE', TO_NUMBER (NULL),PLL.QUANTITY_ACCEPTED)       AS Cantidad_Aceptada,
        DECODE (POL.ORDER_TYPE_LOOKUP_CODE,'RATE', TO_NUMBER (NULL),'FIXED PRICE', TO_NUMBER (NULL),PLL.QUANTITY_BILLED)         AS Cantidad_Facturada,
        DECODE (POL.ORDER_TYPE_LOOKUP_CODE,'RATE', TO_NUMBER (NULL),'FIXED PRICE', TO_NUMBER (NULL),PLL.QUANTITY_CANCELLED)      AS Cantidad_Cancelada,
        pll.closed_reason                       Motivo_Cierre,
        POH.AGENT_ID                            Comprador_id,
        HRE.full_name                           Comprador,
        pll.ship_to_organization_id             Org_Envio_id,
        HOUT.NAME                               Org_Envio,
        PDTL.TYPE_NAME                          Tipo,
        --POL.category_id                         Categoria_id,
        CAT.segment1                            Categoria1,
        CASE poh.ATTRIBUTE_CATEGORY
          WHEN 'XXIMPO' THEN poh.ATTRIBUTE9
          ELSE NULL
        END                                     Impo
     FROM HR_LOCATIONS_ALL_TL HRL,
          HR_ALL_ORGANIZATION_UNITS_TL HOUT,
          RCV_ROUTING_HEADERS RRH,
          po_vendors POV,
          po_vendor_sites_all POVS,
          po_vendor_contacts POVC,
          HR_LOCATIONS_ALL_TL HRL2,
          PO_DOCUMENT_TYPES_ALL_B PDT,
          PO_DOCUMENT_TYPES_ALL_TL PDTL,
          PO_UN_NUMBERS_TL POUNT,
          PO_HAZARD_CLASSES_TL POHCT,
          AP_TERMS APT,
          PO_LINE_TYPES_B PLTB,
          PO_LINE_TYPES_TL PLTT,
          PO_LINE_LOCATIONS_ALL PLL2,
          PO_HEADERS_ALL POH2,
          PO_HEADERS_ALL POH,
          PO_LINES_ALL POL,
          PO_LINE_LOCATIONS_all PLL,
          FND_TERRITORIES_TL FT,
          PO_DOC_STYLE_HEADERS PDSH,
          MTL_SYSTEM_ITEMS MSI,
          MTL_SYSTEM_ITEMS_TL MSIT,
          HR_EMPLOYEES HRE,
          MTL_CATEGORIES CAT
    WHERE     POL.PO_LINE_ID = PLL.PO_LINE_ID
          AND POH.PO_HEADER_ID = PLL.PO_HEADER_ID
          AND NVL (POH.GLOBAL_AGREEMENT_FLAG, 'N') = 'N'
          AND PLL.PO_RELEASE_ID IS NULL
          AND PLL2.LINE_LOCATION_ID(+) = PLL.SOURCE_SHIPMENT_ID
          AND RRH.ROUTING_HEADER_ID(+) = PLL.RECEIVING_ROUTING_ID
          AND HRL.LOCATION_ID(+) = PLL.SHIP_TO_LOCATION_ID
          AND HRL.LANGUAGE(+) = USERENV ('LANG')
          AND POV.VENDOR_ID(+) = POH.VENDOR_ID
          AND POVS.VENDOR_SITE_ID(+) = POH.VENDOR_SITE_ID
          AND POVC.VENDOR_CONTACT_ID(+) = POH.VENDOR_CONTACT_ID
          AND HRL2.LOCATION_ID(+) = POH.BILL_TO_LOCATION_ID
          AND HRL2.LANGUAGE(+) = USERENV ('LANG')
          AND PDT.DOCUMENT_TYPE_CODE IN ('PO', 'PA')
          AND PDT.DOCUMENT_SUBTYPE = POH.TYPE_LOOKUP_CODE
          AND PDTL.DOCUMENT_TYPE_CODE = PDT.DOCUMENT_TYPE_CODE
          AND PDTL.DOCUMENT_SUBTYPE = PDT.DOCUMENT_SUBTYPE
          AND PDTL.LANGUAGE = USERENV ('LANG')
          AND PDT.ORG_ID(+) = PLL.ORG_ID
          AND PDTL.ORG_ID(+) = PLL.ORG_ID
          AND APT.TERM_ID(+) = POH.TERMS_ID
          AND PLTB.LINE_TYPE_ID(+) = POL.LINE_TYPE_ID
          AND PLTB.LINE_TYPE_ID = PLTT.LINE_TYPE_ID(+)
          AND PLTT.LANGUAGE(+) = USERENV ('LANG')
          AND POH2.PO_HEADER_ID(+) = POL.FROM_HEADER_ID
          AND POUNT.UN_NUMBER_ID(+) = POL.UN_NUMBER_ID
          AND POUNT.LANGUAGE(+) = USERENV ('LANG')
          AND POHCT.HAZARD_CLASS_ID(+) = POL.HAZARD_CLASS_ID
          AND POHCT.LANGUAGE(+) = USERENV ('LANG')
          AND PLL.COUNTRY_OF_ORIGIN_CODE = FT.TERRITORY_CODE(+)
          AND DECODE (FT.TERRITORY_CODE, NULL, '1', FT.LANGUAGE) = DECODE (FT.TERRITORY_CODE, NULL, '1', USERENV ('LANG'))
          AND HOUT.ORGANIZATION_ID(+) = PLL.SHIP_TO_ORGANIZATION_ID
          AND HOUT.LANGUAGE(+) = USERENV ('LANG')
          AND POH.STYLE_ID = PDSH.STYLE_ID
          AND NVL (PDSH.PROGRESS_PAYMENT_FLAG, 'N') = 'N'
          AND (POH.VENDOR_CONTACT_ID IS NULL OR POH.VENDOR_SITE_ID = POVC.VENDOR_SITE_ID)
          AND POL.ITEM_ID = MSI.INVENTORY_ITEM_ID(+)
          AND MSI.INVENTORY_ITEM_ID = MSIT.INVENTORY_ITEM_ID(+)
          AND MSI.ORGANIZATION_ID = MSIT.ORGANIZATION_ID(+)
          AND MSI.ORGANIZATION_ID(+) = 101 --PO_LINES_SV4.get_inventory_orgid (POL.ORG_ID)
          AND MSIT.LANGUAGE(+) = USERENV ('LANG')
          AND POH.AGENT_ID = HRE.employee_id(+)
          AND POL.CATEGORY_ID = CAT.category_id(+)
          AND ((pll.ship_to_organization_id = 103) OR (pll.ship_to_organization_id =181) OR (pll.ship_to_organization_id =842) OR (pll.ship_to_organization_id =910))
          AND Nvl(pll.PROMISED_DATE, Trunc(SYSDATE)) BETWEEN To_Date('01/08/2013','DD/MM/YYYY') AND (SYSDATE+10)
          AND pll.creation_date >= To_Date('01/01/2016','DD/MM/YYYY')
          AND pll.promised_date IS NOT NULL
          AND poh.AUTHORIZATION_STATUS = 'APPROVED' AND pll.CLOSED_CODE IN ('OPEN','CLOSED FOR INVOICE')
    UNION ALL
      SELECT  pll.org_id                              Org_id,
        POH.SEGMENT1                            Nro_OC,
        (SELECT LISTAGG(pod.req_num || ':' || pod.req_line_num || ':' || hrs.full_name || ':' || hrp.full_name, '; ')
          WITHIN GROUP (ORDER BY pod.req_num , pod.req_line_num) Nro_Sol
         FROM PO_DISTRIBUTIONS_INQ_V pod, PO_REQ_DISTRIBUTIONS_INQ_V por, HR_EMPLOYEES hrs, HR_EMPLOYEES hrp
         WHERE pod.LINE_LOCATION_ID      = pll.line_location_id
           AND pod.REQ_DISTRIBUTION_ID   = por.DISTRIBUTION_ID(+)
           AND por.TO_PERSON_ID          = hrs.employee_id
           AND por.PREPARER_ID           = hrp.employee_id
           AND pod.req_num IS NOT NULL) Solicitud,
        NVL(PLL.FIRM_STATUS_LOOKUP_CODE,'N')    Confirmado,
        POL.NOTE_TO_VENDOR                      Nota_Prov,
        POH.NOTE_TO_RECEIVER                    Nota_Recep,
        POH.RATE                                Tipo_Cambio,
        POR.RELEASE_NUM                         Despacho,
        POL.LINE_NUM                            Linea,
        PLL.SHIPMENT_NUM                        Envio,
        --POL.ITEM_ID                             Articulo_id,
        MSI.segment1                            Articulo,
        DECODE (POL.ITEM_ID, NULL, POL.ITEM_DESCRIPTION, DECODE (MSI.ALLOW_ITEM_DESC_UPDATE_FLAG,'Y', POL.ITEM_DESCRIPTION, MSIT.DESCRIPTION)) Articulo_Desc,
        PLL.QUANTITY                            Cantidad,
        POL.UNIT_MEAS_LOOKUP_CODE               UDM,
        pll.price_override                      Precio_Unitario,
        pll.amount_billed                       Importe_Envio,
        POH.CURRENCY_CODE                       Divisa,
        pll.creation_date                       Fecha_Creacion,
        pll.need_by_date                        Fecha_Necesidad,
        pll.promised_date                       Fecha_Pactada,
        HRL.LOCATION_CODE                       Dir_Envio,
        POV.NUM_1099 || POV.GLOBAL_ATTRIBUTE12  CUIT,
        POV.VENDOR_NAME                         Proveedor,
        POVS.VENDOR_SITE_CODE                   Suc_Proveedor,
        POVS.EMAIL_ADDRESS                      Email,
        (PLL.QUANTITY -
         DECODE (POL.ORDER_TYPE_LOOKUP_CODE,'RATE', TO_NUMBER (NULL),'FIXED PRICE', TO_NUMBER (NULL),PLL.QUANTITY_RECEIVED) -
         DECODE (POL.ORDER_TYPE_LOOKUP_CODE,'RATE', TO_NUMBER (NULL),'FIXED PRICE', TO_NUMBER (NULL),PLL.QUANTITY_CANCELLED))    AS Cantidad_Pendiente,
        DECODE (POL.ORDER_TYPE_LOOKUP_CODE,'RATE', TO_NUMBER (NULL),'FIXED PRICE', TO_NUMBER (NULL),PLL.QUANTITY_RECEIVED)       AS Cantidad_Recibida,
        DECODE (POL.ORDER_TYPE_LOOKUP_CODE,'RATE', TO_NUMBER (NULL),'FIXED PRICE', TO_NUMBER (NULL),PLL.QUANTITY_ACCEPTED)       AS Cantidad_Aceptada,
        DECODE (POL.ORDER_TYPE_LOOKUP_CODE,'RATE', TO_NUMBER (NULL),'FIXED PRICE', TO_NUMBER (NULL),PLL.QUANTITY_BILLED)         AS Cantidad_Facturada,
        DECODE (POL.ORDER_TYPE_LOOKUP_CODE,'RATE', TO_NUMBER (NULL),'FIXED PRICE', TO_NUMBER (NULL),PLL.QUANTITY_CANCELLED)      AS Cantidad_Cancelada,
        pll.closed_reason                       Motivo_Cierre,
        POH.AGENT_ID                            Comprador_id,
        HRE.full_name                           Comprador,
        pll.ship_to_organization_id             Org_Envio_id,
        HOUT.NAME                               Org_Envio,
        PDTL.TYPE_NAME                          Tipo,
        --POL.category_id                         Categoria_id,
        CAT.segment1                            Categoria1,
        CASE poh.ATTRIBUTE_CATEGORY
          WHEN 'XXIMPO' THEN poh.ATTRIBUTE9
          ELSE NULL
        END                                     Impo
     FROM HR_LOCATIONS_ALL_TL HRL,
          HR_ALL_ORGANIZATION_UNITS_TL HOUT,
          RCV_ROUTING_HEADERS RRH,
          po_vendors POV,
          po_vendor_sites_all POVS,
          po_vendor_contacts POVC,
          HR_LOCATIONS_ALL_TL HRL2,
          PO_DOCUMENT_TYPES_ALL_B PDT,
          PO_DOCUMENT_TYPES_ALL_TL PDTL,
          PO_UN_NUMBERS_TL POUNT,
          PO_HAZARD_CLASSES_TL POHCT,
          AP_TERMS APT,
          PO_LINE_TYPES_B PLTB,
          PO_LINE_TYPES_TL PLTT,
          PO_LINE_LOCATIONS_ALL PLL2,
          PO_HEADERS_ALL POH2,
          PO_RELEASES_ALL POR,
          PO_HEADERS_ALL POH,
          PO_LINES_ALL POL,
          PO_LINE_LOCATIONS_all PLL,
          FND_TERRITORIES_TL FT,
          PO_DOC_STYLE_HEADERS PDSH,
          MTL_SYSTEM_ITEMS MSI,
          MTL_SYSTEM_ITEMS_TL MSIT,
          HR_EMPLOYEES HRE,
          MTL_CATEGORIES CAT
    WHERE     POL.PO_LINE_ID = PLL.PO_LINE_ID
          AND POH.PO_HEADER_ID = PLL.PO_HEADER_ID
          AND NVL (POH.GLOBAL_AGREEMENT_FLAG, 'N') = 'N'
          AND PLL.PO_RELEASE_ID IS NOT NULL
          AND POR.PO_RELEASE_ID(+) = PLL.PO_RELEASE_ID
          AND PLL2.LINE_LOCATION_ID(+) = PLL.SOURCE_SHIPMENT_ID
          AND RRH.ROUTING_HEADER_ID(+) = PLL.RECEIVING_ROUTING_ID
          AND HRL.LOCATION_ID(+) = PLL.SHIP_TO_LOCATION_ID
          AND HRL.LANGUAGE(+) = USERENV ('LANG')
          AND POV.VENDOR_ID(+) = POH.VENDOR_ID
          AND POVS.VENDOR_SITE_ID(+) = POH.VENDOR_SITE_ID
          AND POVC.VENDOR_CONTACT_ID(+) = POH.VENDOR_CONTACT_ID
          AND HRL2.LOCATION_ID(+) = POH.BILL_TO_LOCATION_ID
          AND HRL2.LANGUAGE(+) = USERENV ('LANG')
          AND PDT.DOCUMENT_TYPE_CODE = 'RELEASE'
          AND PDT.DOCUMENT_SUBTYPE = POR.RELEASE_TYPE
          AND PDTL.DOCUMENT_TYPE_CODE = PDT.DOCUMENT_TYPE_CODE
          AND PDTL.DOCUMENT_SUBTYPE = PDT.DOCUMENT_SUBTYPE
          AND PDTL.LANGUAGE = USERENV ('LANG')
          AND PDT.ORG_ID(+) = PLL.ORG_ID
          AND PDTL.ORG_ID(+) = PLL.ORG_ID
          AND APT.TERM_ID(+) = POH.TERMS_ID
          AND PLTB.LINE_TYPE_ID(+) = POL.LINE_TYPE_ID
          AND PLTB.LINE_TYPE_ID = PLTT.LINE_TYPE_ID(+)
          AND PLTT.LANGUAGE(+) = USERENV ('LANG')
          AND POH2.PO_HEADER_ID(+) = POL.FROM_HEADER_ID
          AND POUNT.UN_NUMBER_ID(+) = POL.UN_NUMBER_ID
          AND POUNT.LANGUAGE(+) = USERENV ('LANG')
          AND POHCT.HAZARD_CLASS_ID(+) = POL.HAZARD_CLASS_ID
          AND POHCT.LANGUAGE(+) = USERENV ('LANG')
          AND PLL.COUNTRY_OF_ORIGIN_CODE = FT.TERRITORY_CODE(+)
          AND DECODE (FT.TERRITORY_CODE, NULL, '1', FT.LANGUAGE) =  DECODE (FT.TERRITORY_CODE, NULL, '1', USERENV ('LANG'))
          AND HOUT.ORGANIZATION_ID(+) = PLL.SHIP_TO_ORGANIZATION_ID
          AND HOUT.LANGUAGE(+) = USERENV ('LANG')
          AND POH.STYLE_ID = PDSH.STYLE_ID
          AND NVL (PDSH.PROGRESS_PAYMENT_FLAG, 'N') = 'N'
          AND (POH.VENDOR_CONTACT_ID IS NULL OR POH.VENDOR_SITE_ID = POVC.VENDOR_SITE_ID)
          AND POL.ITEM_ID = MSI.INVENTORY_ITEM_ID(+)
          AND MSI.INVENTORY_ITEM_ID = MSIT.INVENTORY_ITEM_ID(+)
          AND MSI.ORGANIZATION_ID = MSIT.ORGANIZATION_ID(+)
          AND MSI.ORGANIZATION_ID(+) = 101 --PO_LINES_SV4.get_inventory_orgid (POL.ORG_ID)
          AND MSIT.LANGUAGE(+) = USERENV ('LANG')
          AND POH.AGENT_ID = HRE.employee_id(+)
          AND POL.CATEGORY_ID = CAT.category_id(+)
          AND ((pll.ship_to_organization_id = 103) OR (pll.ship_to_organization_id =181) OR (pll.ship_to_organization_id =842) OR (pll.ship_to_organization_id =910))
          AND Nvl(pll.PROMISED_DATE, Trunc(SYSDATE)) BETWEEN To_Date('01/08/2013','DD/MM/YYYY') AND (SYSDATE+10)
          AND pll.creation_date >= To_Date('01/01/2016','DD/MM/YYYY')
          AND pll.promised_date IS NOT NULL
          AND por.AUTHORIZATION_STATUS = 'APPROVED' AND pll.CLOSED_CODE IN ('OPEN','CLOSED FOR INVOICE');

BEGIN

  nFile   := 'X_MAT_all.dat';
  nPath   := 'DIR_REC_RIC';      --'RIC_ELI' ;
  nPathT  := 'DIR_REC_TPR';
  output_file := Utl_File.fopen (nPath, nFile, 'W');
  output_fileT:= Utl_File.fopen (nPathT,nFile, 'W');

  FOR i IN coc LOOP
                nline      := ''  || To_Char(i.Org_id)                             || Chr(9)
                                  || Trim(i.Nro_OC)                                || Chr(9)
                                  || Trim(i.Solicitud)                             || Chr(9)
                                  || Trim(i.Confirmado)                            || Chr(9)
                                  || Trim(i.Nota_Prov)                             || Chr(9)
                                  || Trim(i.Nota_Recep)                            || Chr(9)
                                  || Trim(i.Tipo_Cambio)                           || Chr(9)
                                  || Trim(i.Despacho)                              || Chr(9)
                                  || Trim(i.Linea)                                 || Chr(9)
                                  || Trim(i.Envio)                                 || Chr(9)
                                  --|| Trim(i.Articulo_id)                           || Chr(9)
                                  || Trim(i.Articulo)                              || Chr(9)
                                  || Trim(i.Articulo_Desc)                         || Chr(9)
                                  || Trim(i.Cantidad)                              || Chr(9)
                                  || Trim(i.UDM)                                   || Chr(9)
                                  || Trim(i.Precio_Unitario)                       || Chr(9)
                                  || Trim(i.Importe_Envio)                         || Chr(9)
                                  || Trim(i.Divisa)                                || Chr(9)
                                  || To_Char(i.Fecha_Creacion,'DD/MM/YYYY')        || Chr(9)
                                  || To_Char(i.Fecha_Necesidad,'DD/MM/YYYY')       || Chr(9)
                                  || Nvl(To_Char(i.Fecha_Pactada,'DD/MM/YYYY'),'SinFecha')         || Chr(9)
                                  || Trim(i.Dir_Envio)                             || Chr(9)
                                  || Trim(i.CUIT)                                  || Chr(9)
                                  || Trim(i.Proveedor)                             || Chr(9)
                                  || Trim(i.Suc_Proveedor)                         || Chr(9)
                                  || Trim(i.Email)                                 || Chr(9)
                                  || Trim(i.Cantidad_Pendiente)                    || Chr(9)
                                  || Trim(i.Cantidad_Recibida)                     || Chr(9)
                                  || Trim(i.Cantidad_Aceptada)                     || Chr(9)
                                  || Trim(i.Cantidad_Facturada)                    || Chr(9)
                                  || Trim(i.Cantidad_Cancelada)                    || Chr(9)
                                  || Trim(i.Motivo_Cierre)                         || Chr(9)
                                  || Trim(i.Comprador_id)                          || Chr(9)
                                  || Trim(i.Comprador)                             || Chr(9)
                                  || Trim(i.Org_Envio_id)                          || Chr(9)
                                  || Trim(i.Org_Envio)                             || Chr(9)
                                  || Trim(i.Tipo)                                  || Chr(9)
                              --    || Trim(i.Categoria_id)                          || Chr(9)
                                  || Trim(i.Categoria1)                            || Chr(9)
                                  || Trim(i.Impo)    ;

                IF i.Org_Envio_id = 910 THEN  -- TPR
                  utl_file.put_line (output_fileT, nLine);
                ELSE
                  Utl_File.put_line (output_file, nLine);
                END IF;
    END LOOP;
    utl_file.fclose(output_file);
    Utl_File.fclose(output_fileT);

    ----------------------------------------------------------------------------

    nFile1      := 'X_ART_diario.dat';
    nPath       := 'DIR_REC_RIC'; ----'RIC_ELI' ;
    nPathT      := 'DIR_REC_TPR';
    output_file1:= utl_file.fopen (nPath, nFile1, 'W');
    output_fileT:= Utl_File.fopen (nPathT,nFile1, 'W');

    FOR i IN cartdia LOOP
                nline      := ''  || Trim(i.CODIGO)                                  || Chr(9)
                                  || Trim(i.UDM)                                     || Chr(9)
                                  || Trim(i.DESCRIPCION)                             || Chr(9)
                                  || Trim(i.ACCION)                                  ;

                IF i.organization_id = 910 THEN  -- TPR
                  utl_file.put_line (output_fileT, nLine);
                ELSE
                  Utl_File.put_line (output_file1, nLine);
                END IF;
    END LOOP;
    utl_file.fclose(output_file1);
    Utl_File.fclose(output_fileT);

    ----------------------------------------------------------------------------

    nFile       := 'X_OC_all.dat';
    nPath       := 'DIR_REC_RIC'; ---'RIC_ELI' ;
    nPathT      := 'DIR_REC_TPR';
    output_file := utl_file.fopen (nPath, nFile, 'W');
    output_fileT:= Utl_File.fopen (nPathT,nFile, 'W');

    FOR y IN choc LOOP
                nline      := '' || To_Char(y.ORG_ID)                          || Chr(9)
                                 || To_Char(y.OC)                              || Chr(9)
                                 || y.PROVEEDOR_OC                             || Chr(9)
                                 || To_Char(y.CUIT_OC)                         || Chr(9)
                                 || To_Char(y.SUCURSAL_OC)                     || Chr(9)
                                 || y.EMAIL_OC                                 || Chr(9)
                                 || y.COMPRADOR                                || Chr(9)
                                 || To_Char(y.ID_COMPRADOR)                    || Chr(9)
                                 || To_Char(y.FECHAC_OC,'DD/MM/YYYY')          || Chr(9)
                                 || To_Char(y.FECHAA_OC,'DD/MM/YYYY')          || Chr(9)
                                 || y.ENVIO                                    || Chr(9)
                                 || To_Char(y.FECHA_EN,'DD/MM/YYYY');

                IF y.org_id = 896 THEN  -- TPR
                  Utl_File.put_line (output_fileT, nLine);
                ELSE
                  Utl_File.put_line (output_file, nLine);
                END IF;
    END LOOP;
    utl_file.fclose(output_file);
    Utl_File.fclose(output_fileT);

    ----------------------------------------------------------------------------

    nFile1      := 'X_SC_all.dat';
    nPath       := 'DIR_REC_RIC'; ----'RIC_ELI' ;
    nPathT      := 'DIR_REC_TPR';
    output_file1:= utl_file.fopen (nPath, nFile1, 'W');
    output_fileT:= Utl_File.fopen (nPathT,nFile1, 'W');

    FOR i IN csc LOOP
                nline      := ''  || To_Char(i.ORG_ID)                         || Chr(9)
                                  || To_Char(i.Dest_Org_Id)                    || Chr(9)
                                  || i.SC_Nro                                  || Chr(9)
                                  || To_Char(i.SC_Lin)                         || Chr(9)
                                  || i.SC_Tipo                                 || Chr(9)
                                  || i.Item_Cod                                || Chr(9)
                                  || Trim(i.Item_Desc)                         || Chr(9)
                                  || To_Char(i.Item_Cant)                      || Chr(9)
                                  || i.Item_UOM                                || Chr(9)
                                  || i.Urgente                                 || Chr(9)
                                  || To_Char(i.Fecha_Cre,'DD/MM/YYYY')         || Chr(9)
                                  || To_Char(i.Fecha_Nec,'DD/MM/YYYY')         || Chr(9)
                                  || i.Preparador                              || Chr(9)
                                  || i.Solicitante                             || Chr(9)
                                  || i.Comprador                               ;

                IF i.org_id = 896 THEN  -- TPR
                  utl_file.put_line (output_fileT, nLine);
                ELSE
                  Utl_File.put_line (output_file1, nLine);
                END IF;
    END LOOP;
    utl_file.fclose(output_file1);
    Utl_File.fclose(output_fileT);


END; --gen_txt_claims_all

PROCEDURE gen_txt_claims_all_call(errbuf OUT VARCHAR2,retcode OUT VARCHAR2) IS
BEGIN
   gen_txt_claims_all;
END;  --gen_txt_reclamos_call

--------------------------------------------------------------------------------
-- Reclamos FIT0 PDFs ----------------------------------------------------------
--------------------------------------------------------------------------------
PROCEDURE gen_pdf_claims IS

    vreqphase     VARCHAR2(50);
    vreqstatus    VARCHAR2(50);
    vreqdevphase  VARCHAR2(50);
    vreqdevstatus VARCHAR2(50);
    vreqmessage   VARCHAR2(50);
    nDirO         VARCHAR2(500);
    nDirD         VARCHAR2(500);
    p_logo_file   VARCHAR2(500);
    vrequestid    NUMBER(20);
    vflag1        BOOLEAN;
    vflag2        BOOLEAN;

CURSOR cpoh IS

    SELECT poh.ORG_ID, poh.PO_HEADER_ID, poh.SEGMENT1 NUM_OC, TYPE_LOOKUP_CODE TIPO, Nvl(fcr.REQUEST_ID,'0') PDF, Decode(Nvl(xps.request_id,0),0,'N','Y') ENVIO
    FROM po_headers_all poh, po_lines_all pl, po_line_locations_all  pll, fnd_concurrent_requests fcr,
         (SELECT Max(request_id) request_id,po_header_id,org_id,Max(creation_date) creation_date FROM XX_PO_SEND_MAILS_ALL GROUP BY po_header_id,org_id) xps
    WHERE 1=1
	    AND poh.po_header_id = pl.po_header_id(+)
	    AND pl.po_line_id = pll.po_line_id(+)
      AND poh.po_header_id   = xps.po_header_id(+)
      AND poh.org_id         = xps.org_id(+)
      AND xps.request_id = fcr.request_id(+)
      AND NVL(fcr.status_code, 'C') != 'E'
      AND Trunc(POH.APPROVED_DATE) = Trunc(SYSDATE)
      AND poh.AUTHORIZATION_STATUS = 'APPROVED'
      AND poh.org_id IN (83,162,222,896)
      AND pll.SHIP_TO_ORGANIZATION_ID IN (103,181,842,910)
    GROUP BY poh.ORG_ID, poh.PO_HEADER_ID, poh.SEGMENT1,TYPE_LOOKUP_CODE, Nvl(fcr.REQUEST_ID,'0'),Decode(Nvl(xps.request_id,0),0,'N','Y');

BEGIN

  nDirO := 'DIR_OUT';
  nDirD := 'DIR_REC_RIC';

  xx_msg_pk.set_output_mode (p_mode => 'CONC_OUT');
  xx_debug_pk.force_on (p_output => 'CONC_LOG', p_level => 1, p_directory => NULL, p_file => NULL, p_other_statement => NULL, p_message_length    => 4000);

  xx_debug_pk.debug ('Inicio de la copia de los PDFs', 1);

  FOR r IN cpoh LOOP

      -- Obtener logo --
      BEGIN
        SELECT fnd_profile.value('XX_PO_LOGO_PATH') || XX_Logo_Filename  INTO  p_logo_file
        FROM hr_organization_information hoi, hr_organization_informatio_dfv hoid
        WHERE hoi.ROWID = hoid.row_id
        AND attribute_category = 'Operating Unit Information'
        AND organization_id = r.org_id ;

      EXCEPTION
        WHEN others THEN p_logo_file := NULL;
      END;

      -- Determinar Directorio de Destino --
      IF r.org_id = 896 THEN  -- TPR
          nDirD := 'DIR_REC_TPR';
      ELSE
          nDirD := 'DIR_REC_RIC';
      END IF;

      -- Copiar Directamente desde el OUT --
      IF r.PDF <> 0 THEN
          Utl_File.Fcopy (src_location => nDirO
                          ,src_filename => 'o' || r.PDF || '.out'
                          ,dest_location => nDirD
                          ,dest_filename => r.num_oc || '.pdf');
          xx_debug_pk.debug ('Copio directamente --> OC: ' || r.num_oc || ' - ORG_ID: ' || r.org_id || ' - Tipo: ' || r.tipo, 1);
      ELSE
      -- No Existe el Concurrente ----------------------------------------------
      -- Lanzar Concurrente ----------------------------------------------------
      IF r.TIPO = 'STANDARD' AND r.ENVIO = 'Y' THEN
        vrequestid := fnd_request.submit_request('XBOL','XXPOCSTD','','',FALSE,r.org_id,r.num_oc,r.num_oc,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'N',NULL,p_logo_file,Chr(0));
      ELSIF r.TIPO = 'BLANKET' AND r.ENVIO = 'Y' THEN
        vrequestid := fnd_request.submit_request('XBOL','XXPOCSAB','','',FALSE,r.org_id,r.num_oc,r.num_oc,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,NULL,'N',NULL,p_logo_file,Chr(0));
      END IF;
      COMMIT;

      IF vrequestid = 0 THEN
        fnd_file.put_line(fnd_file.LOG,'Request Not Submitted due to "' || fnd_message.get ||'".');
      ELSE
        --fnd_file.put_line(fnd_file.LOG,'El Concurrente Id es: ' || vrequestid);
        xx_debug_pk.debug ('El Concurrente Id es: ' || To_Char(vrequestid), 1);
      END IF;

      vflag2 := fnd_concurrent.wait_for_request(request_id => vrequestid,interval => 10,phase => vreqphase,status => vreqstatus,dev_phase => vreqdevphase,dev_status => vreqdevstatus,MESSAGE => vreqmessage);
      COMMIT;

      -- Check for the report completion ---------------------------------------
      IF (vreqdevphase = 'COMPLETE' AND vreqdevstatus = 'NORMAL') THEN
        BEGIN
      -- Copio Archivo PDF al Outgoing -----------------------------------------
          Utl_File.Fcopy (src_location => nDirO
                          ,src_filename => 'o' || vrequestid || '.out'
                          ,dest_location => nDirD
                          ,dest_filename => r.num_oc || '.pdf');
          xx_debug_pk.debug ('Genero PDF y Copio --> OC: ' || r.num_oc || ' - ORG_ID: ' || r.org_id || ' - Tipo: ' || r.tipo, 1);
        END;
      END IF;
      xx_debug_pk.debug ('Genero PDF y Copio --> OC: ' || r.num_oc || ' - ORG_ID: ' || r.org_id || ' - Tipo: ' || r.tipo, 1);
      END IF;
  END LOOP;
END; --gen_pdf_claims

PROCEDURE gen_pdf_claims_call(errbuf OUT VARCHAR2,retcode OUT VARCHAR2) IS
BEGIN
   gen_pdf_claims;
END;  --gen_pdf_reclamos_call


FUNCTION habilitar_descarga_reparto (p_viaje in number) RETURN VARCHAR2
IS
  v_ret VARCHAR2(2);

  CURSOR cClientesViaje(c_viaje IN NUMBER) IS
    SELECT DISTINCT NVL(hzp.orig_system_reference,'X') AS cli
		FROM 	wsh_trip_deliverables_v d,
       		hz_cust_site_uses_all hcsu,
       		hz_cust_acct_sites_all hcas,
  				hz_cust_accounts hca,
  				hz_parties hzp
		WHERE 1=1
	        AND d.trip_id = c_viaje
	        AND d.ship_to_site_use_id = hcsu.site_use_id
	        AND hcsu.cust_acct_site_id = hcas.cust_acct_site_id
	        AND hcas.cust_account_id = hca.cust_account_id
	        AND hca.party_id = hzp.party_id;
BEGIN
  v_ret:='N';
  FOR x IN cClientesViaje(p_viaje) LOOP
    IF x.cli='30715260898' THEN
      v_ret:='Y';
    END IF;
  END LOOP;
  RETURN(v_ret);
END habilitar_descarga_reparto;

FUNCTION usa_tarifario (p_viaje in number) RETURN VARCHAR2
  -- S: carga KM      /   precio tarifado
  -- N: NO carga KM   /   precio libre
  -- X: carga KM      /   precio libre
IS
  v_ret VARCHAR2(2);
  CURSOR cOrigenesViaje(c_viaje IN NUMBER) IS
    SELECT DISTINCT SubStr(Nvl(u.name,'X'),1,3) org_origen
                    ,Trunc(wtv.creation_date) fecha_viaje
    FROM  wsh_trip_deliverables_v d,
          wsh_trips_v wtv,
          hr_organization_units u
    WHERE 1=1
          AND d.trip_id = c_viaje
          AND d.trip_id = wtv.trip_id
          AND d.organization_id=u.organization_id;
BEGIN
  -- 26/08/2019 INICIO - VRF COMIENZA A LIQUIDAR CON TARIFARIO
--  v_ret:='S';    03/09/2019 cambio nuevamente el criterio para VRF
  /*
  v_ret:='N';
  FOR x IN cOrigenesViaje(p_viaje) LOOP
    IF x.org_origen<>'VRF' THEN
      v_ret:='S';
    END IF;
  END LOOP;   */
  -- 26/08/2019 FIN - VRF COMIENZA A LIQUIDAR CON TARIFARIO

--03/09/2019 cambio nuevamente el criterio para VRF
  v_ret:='N';
  FOR x IN cOrigenesViaje(p_viaje) LOOP
    IF x.org_origen<>'VRF' THEN
      v_ret:='S';
    ELSE
      v_ret:='N';
    END IF;
  END LOOP;
  RETURN(v_ret);

END usa_tarifario;


END;  --xx_po_fletes_pk
/