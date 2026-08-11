CREATE OR REPLACE PACKAGE BODY BOLINF.xx_po_liq_transportistas_pkg IS

g_request_id    NUMBER;
g_user_id       NUMBER;

PROCEDURE insert_header(p_header IN OUT NOCOPY po_headers_interface%rowtype) IS
BEGIN

xx_debug_pk.debug('insert_header',1);
INSERT INTO po_headers_interface VALUES p_header;

EXCEPTION
WHEN OTHERS THEN
  xx_debug_pk.debug('Error insert_header:'||SQLCODE||'-'||SQLERRM,1);
--  APP_EXCEPTION.RAISE_EXCEPTION;
END insert_header;

PROCEDURE insert_line(p_line IN OUT NOCOPY po_lines_interface%rowtype) IS
BEGIN

xx_debug_pk.debug('insert_line',1);
INSERT INTO po_lines_interface VALUES p_line;

EXCEPTION
WHEN OTHERS THEN
  xx_debug_pk.debug('Error insert_line:'||SQLCODE||'-'||SQLERRM,1);
--  APP_EXCEPTION.RAISE_EXCEPTION;
END insert_line;

PROCEDURE insert_line_loc(p_line_loc IN OUT NOCOPY po_line_locations_interface%rowtype) IS
BEGIN

xx_debug_pk.debug('insert_line_loc',1);
INSERT INTO po_line_locations_interface VALUES p_line_loc;

EXCEPTION
WHEN OTHERS THEN
  xx_debug_pk.debug('Error insert_line_loc:'||SQLCODE||'-'||SQLERRM,1);
--  APP_EXCEPTION.RAISE_EXCEPTION;
END insert_line_loc;

PROCEDURE insert_dist(p_dist IN OUT NOCOPY po_distributions_interface%rowtype) IS
BEGIN

xx_debug_pk.debug('insert_dist',1);
INSERT INTO po_distributions_interface VALUES p_dist;

EXCEPTION
WHEN OTHERS THEN
  xx_debug_pk.debug('Error insert_dist:'||SQLCODE||'-'||SQLERRM,1);
--  APP_EXCEPTION.RAISE_EXCEPTION;
END insert_dist;

PROCEDURE insert_recep(p_recep IN OUT NOCOPY rcv_headers_interface%rowtype) IS
BEGIN

xx_debug_pk.debug('insert_recep',1);
INSERT INTO rcv_headers_interface VALUES p_recep;

EXCEPTION
WHEN OTHERS THEN
  xx_debug_pk.debug('Error insert_recep:'||SQLCODE||'-'||SQLERRM,1);
--  APP_EXCEPTION.RAISE_EXCEPTION;
END insert_recep;

PROCEDURE insert_recep_lin(p_recep_lin IN OUT NOCOPY rcv_transactions_interface%rowtype) IS
BEGIN

xx_debug_pk.debug('insert_recep_lin',1);
INSERT INTO rcv_transactions_interface VALUES p_recep_lin;

EXCEPTION
WHEN OTHERS THEN
  xx_debug_pk.debug('Error insert_recep_lin:'||SQLCODE||'-'||SQLERRM,1);
--  APP_EXCEPTION.RAISE_EXCEPTION;
END insert_recep_lin;

FUNCTION get_ccid(p_coa_id          IN     NUMBER
                 ,p_concat_segments IN     VARCHAR2
                 ,p_ccid            OUT    NUMBER
                 ,p_mesg_error      OUT    VARCHAR2
                 ) RETURN BOOLEAN
IS
  v_structure_number VARCHAR2(15);
  v_ccid_action      VARCHAR2(20) := 'CREATE_COMBINATION';
  v_cc_error         VARCHAR2(2000);
BEGIN

  IF fnd_flex_keyval.validate_segs(v_ccid_action
                                  ,'SQLGL'
                                  ,'GL#'
                                  ,p_coa_id
                                  ,p_concat_segments
                                  ,'V'
                                  ,SYSDATE
                                  ,'ALL'
                                  ,NULL
                                  ,NULL
                                  ,NULL
                                  ,NULL
                                  ,NULL
                                  ,NULL
                                  ,fnd_global.resp_id
                                  ,fnd_global.resp_appl_id
                                  ,fnd_global.user_id
                                  ,NULL
                                  ,NULL
                                  ,NULL
                                  ) THEN
     -- ------------------------------------------------------------------------
     -- Obtengo el Id de la combinacion.
     -- ------------------------------------------------------------------------
    BEGIN
      p_ccid := fnd_flex_keyval.combination_id;
    EXCEPTION
      WHEN others THEN
        p_mesg_error := 'Cuenta: '                           ||
                        p_concat_segments                    ||
                        '. Error buscando el Id '            ||
                        'de la combinacion contable. '       ||
                        '(FND_FLEX_KEYVAL.COMBINATION_ID). ' ||
                        SQLERRM;
        RETURN (FALSE);
    END;
    IF p_ccid IS NULL OR
       p_ccid = -1    THEN
       p_mesg_error := 'Cuenta: '                     ||
                       p_concat_segments              ||
                       '. No se encontro el Id '      ||
                       'de la combinacion contable.';
       RETURN (FALSE);
    END IF;
  ELSE
    BEGIN
       v_cc_error := 'Segmento: '                           ||
                     TO_CHAR(fnd_flex_keyval.error_segment) ||
                     '. '                                   ||
                     fnd_flex_keyval.error_message;
    EXCEPTION
      WHEN others THEN
        p_mesg_error := 'Cuenta: '                        ||
                        p_concat_segments                 ||
                        '. Error buscando el Error '      ||
                        'de la combinacion contable. '    ||
                        '(FND_FLEX_KEYVAL.ERROR_MESSAGE)' ||
                        '. '                              ||
                        SQLERRM;
        RETURN (FALSE);
    END;
    p_mesg_error := 'Error validando la cuenta: ' ||
                     p_concat_segments            ||
                     '. '                         ||
                     v_cc_error;
    RETURN (FALSE);
  END IF;
  RETURN (TRUE);
END get_ccid;

PROCEDURE proceso_viaje (p_org_id IN NUMBER, p_trip_id IN NUMBER, p_monto IN NUMBER, p_int_header_id IN OUT NUMBER, p_exito IN OUT BOOLEAN)
IS

CURSOR c_entregas IS
SELECT wtv.carrier_id, tra.carrier_name, wtv.trip_id, wtv.name numero_viaje, tra.supplier_id, tra.supplier_site_id
FROM   (SELECT carrier_id,carrier_name,freight_code,supplier_id,supplier_site_id
        FROM apps.wsh_carriers_v
        WHERE nvl(generic_flag,'N') = 'N'
         AND active = 'A') tra,
       wsh_trips_v wtv
WHERE wtv.carrier_id = tra.carrier_id
AND   wtv.trip_id = p_trip_id;

CURSOR c_dist (p_seg_cuenta   VARCHAR2) IS
    SELECT distinct wt.trip_id ,
        wt.name ,
        substr(gcc.concatenated_segments,1,3)||p_seg_cuenta||substr(gcc.concatenated_segments,12) combinacion,
        sum(ool.unit_selling_price * ool.pricing_quantity) OVER (PARTITION BY wt.trip_id, substr(gcc.concatenated_segments,1,3)||p_seg_cuenta||substr(gcc.concatenated_segments,12)) monto_linea,
        sum(ool.ordered_quantity2) OVER (PARTITION BY wt.trip_id, substr(gcc.concatenated_segments,1,3)||p_seg_cuenta||substr(gcc.concatenated_segments,12)) cant_litros,
        sum(ool.unit_selling_price * ool.pricing_quantity) OVER (PARTITION BY wt.trip_id) monto_total,
        sum(ool.ordered_quantity2) OVER (PARTITION BY wt.trip_id) litros_total
   FROM wsh.wsh_trips wt ,
        wsh.wsh_trip_stops wts ,
        wsh.wsh_delivery_legs wdl,
        wsh.wsh_new_deliveries wnd,
        wsh.wsh_delivery_assignments wda,
        wsh.wsh_delivery_details wdd,
        oe_order_lines  ool,
        mtl_system_items msi,
        gl_code_combinations_kfv  gcc
  WHERE wt.trip_id = p_trip_id
    AND wts.stop_id         = wdl.pick_up_stop_id
    AND wts.trip_id         = wt.trip_id
    AND wdd.delivery_detail_id = wda.delivery_detail_id
    AND wdl.delivery_id     = wnd.delivery_id
    AND wda.delivery_id     = wnd.delivery_id
    AND wdd.source_line_id = ool.line_id
    AND wdd.source_header_id = ool.header_id
    AND ool.ordered_item_id = msi.inventory_item_id
    AND msi.inventory_item_id != 4050423 --Artículo Pallet
    AND msi.organization_id = p_org_id
    AND msi.sales_account = gcc.code_combination_id;
/*
TYPE combinacion_rec IS RECORD
        (  ccid       NUMBER,
           monto      NUMBER
        );

TYPE combinacion_tbl IS TABLE OF combinacion_rec INDEX BY VARCHAR2(1000);

v_combinaciones   combinacion_tbl;
*/
v_msg               VARCHAR2(4000);
v_litros_total      NUMBER := 0;
r_header            po_headers_interface%rowtype;
r_line              po_lines_interface%rowtype;
r_line_loc          po_line_locations_interface%rowtype;
r_dist              po_distributions_interface%rowtype;
i                   NUMBER;
v_ccid              NUMBER;
v_cuenta            gl_code_combinations.segment2%TYPE;
v_agent_id          NUMBER;
v_item_id           NUMBER;
v_func_curr         gl_ledgers.currency_code%TYPE;
v_coa_id            gl_ledgers.chart_of_accounts_id%TYPE;
v_ship_to_id        ap_supplier_sites.ship_to_location_id%TYPE;
v_bill_to_id        ap_supplier_sites.bill_to_location_id%TYPE;
v_ship_to_org_id    NUMBER;
v_seg2              gl_code_combinations.segment2%TYPE;
v_org_id            wsh_new_deliveries.organization_id%TYPE;
v_loc_id            wsh_new_deliveries.initial_pickup_location_id%TYPE;

BEGIN

  -- Obtiene segmento cuenta para combinacion
  --v_cuenta := fnd_profile.value('XX_PO_CTA_FLETE_FRACC');

  -- Obtiene comprador
  v_agent_id := fnd_profile.value('XX_PO_AGENT_FLETE_FRACC');
  xx_debug_pk.debug('v_agent_id:'||v_agent_id,1);

  IF v_agent_id IS NULL THEN
     v_msg := 'No se pudo obtener el Comprador por defecto del perfil asociado';
     fnd_file.put(fnd_file.output,v_msg);
     fnd_file.new_line(fnd_file.output,1);
  END IF;

  -- Obtiene articulo flete
  v_item_id := fnd_profile.value('XX_PO_ITEM_FLETE_FRACC');
  xx_debug_pk.debug('v_item_id:'||v_item_id,1);

  IF v_agent_id IS NULL THEN
     v_msg := 'No se pudo obtener el Articulo Flete para la OC del perfil asociado';
     fnd_file.put(fnd_file.output,v_msg);
     fnd_file.new_line(fnd_file.output,1);
  END IF;

  -- Obtiene moneda funcional
  BEGIN
   SELECT currency_code, chart_of_accounts_id
    INTO  v_func_curr, v_coa_id
    FROM  gl_ledgers gled, financials_system_parameters fsp
    WHERE gled.ledger_id = fsp.set_of_books_id;
  EXCEPTION
  WHEN OTHERS THEN
     v_msg := 'Error al obtener moneda funcional';
     xx_debug_pk.debug('Error al obtener moneda funcional : '||sqlcode,1);
     fnd_file.put(fnd_file.output,v_msg);
     fnd_file.new_line(fnd_file.output,1);
  END;

  -- Obtiene organizacion y direccion
  BEGIN
  SELECT wnd.organization_id, wnd.initial_pickup_location_id
  INTO   v_org_id, v_loc_id
   FROM wsh.wsh_trips wt ,
        wsh.wsh_trip_stops wts ,
        wsh.wsh_delivery_legs wdl,
        wsh.wsh_new_deliveries wnd
  WHERE wt.trip_id = p_trip_id
    AND wts.stop_id         = wdl.pick_up_stop_id
    AND wts.trip_id         = wt.trip_id
    AND wdl.delivery_id     = wnd.delivery_id
    AND rownum = 1;
  EXCEPTION
  WHEN OTHERS THEN
     v_msg := 'Error al obtener org y direccion de envio';
     xx_debug_pk.debug('Error al obtener org y direccion de envio : '||sqlcode,1);
     fnd_file.put(fnd_file.output,v_msg);
     fnd_file.new_line(fnd_file.output,1);
  END;

  -- Obtiene segmento2 para distribuciones
  BEGIN
    SELECT gcc.segment2
    INTO   v_seg2
    FROM   mtl_system_items msi, gl_code_combinations gcc
    WHERE  msi.inventory_item_id = v_item_id
    AND    msi.organization_id = p_org_id
    AND    msi.sales_account = gcc.code_combination_id;
  EXCEPTION
  WHEN OTHERS THEN
     v_msg := 'Error al obtener segmento cuenta de la cuenta ventas';
     xx_debug_pk.debug('Error al obtener segmento cuenta de la cuenta ventas : '||sqlcode,1);
     fnd_file.put(fnd_file.output,v_msg);
     fnd_file.new_line(fnd_file.output,1);
  END;


  xx_debug_pk.debug('Inicio cursor c_entregas',1);
  FOR c_ent IN c_entregas LOOP

        xx_debug_pk.debug('Viaje : '||c_ent.numero_viaje,1);

        SELECT po_headers_interface_s.nextval
          INTO r_header.interface_header_id
          FROM dual;
        xx_debug_pk.debug('interface_header_id : '||r_header.interface_header_id,1);


        r_header.batch_id := p_trip_id;
        r_header.approval_status := 'INCOMPLETE';
        r_header.process_code := 'PENDING';
        r_header.action := 'ORIGINAL';
        r_header.document_type_code := 'STANDARD';
        r_header.group_code := 'DEFAULT';
        r_header.document_num := NULL;
        r_header.currency_code := v_func_curr;
        r_header.vendor_id := c_ent.supplier_id;
        r_header.vendor_site_id := c_ent.supplier_site_id;
        r_header.agent_id := v_agent_id; -- obtener comprador por defecto
        r_header.org_id := fnd_profile.value('ORG_ID');
        r_header.creation_date := sysdate;
        r_header.created_by := g_user_id;
        r_header.last_update_date := sysdate;
        r_header.last_updated_by := g_user_id;
        --r_header.attribute1 := p_trip_id;
        r_header.comments := 'FRACCIONADOS - Segun viaje : '||c_ent.numero_viaje;

          -- Obtiene domicilios de transportista
          /*
         BEGIN
            SELECT  ship_to_location_id, bill_to_location_id
             INTO   v_ship_to_location_id, v_bill_to_location_id
             FROM   ap_supplier_sites
             WHERE  vendor_id = c_ent.supplier_id
             AND    vendor_site_id = c_ent.supplier_site_id;

             IF v_ship_to_location_id IS NULL OR v_bill_to_location_id IS NULL THEN
                v_msg := 'No se encontro direccion de envio y facturacion del transportista.';
                xx_debug_pk.debug('No se encontro direccion de envio y facturacion del transportista: '||sqlcode,1);
                fnd_file.put(fnd_file.output,v_msg);
                fnd_file.new_line(fnd_file.output,1);
             END IF;
           EXCEPTION
           WHEN OTHERS THEN
              v_msg := 'Error al obtener direccion de envio y facturacion del transportista.';
              xx_debug_pk.debug('Error al obtener direccion de envio y facturacion del transportista: '||sqlcode,1);
              fnd_file.put(fnd_file.output,v_msg);
              fnd_file.new_line(fnd_file.output,1);
           END;
        */
        insert_header(r_header);


  END LOOP;
  xx_debug_pk.debug('Fin cursor c_entregas',1);

  SELECT po_lines_interface_s.nextval
  INTO   r_line.interface_line_id
  FROM   dual;

  SELECT po_line_locations_interface_s.nextval
  INTO   r_line_loc.interface_line_location_id
  FROM   dual;

  xx_debug_pk.debug('Inicio cursor c_lineas',1);
  FOR c_lin IN c_dist(v_seg2) LOOP

      --IF c_lin.monto_linea != 0 THEN --Comentado porque consignacion no tiene precio.
        xx_debug_pk.debug('combinacion : '||c_lin.combinacion,1);
        i := i + 1;

        SELECT po_distributions_interface_s.nextval
        INTO   r_dist.interface_distribution_id
        FROM   dual;

        xx_debug_pk.debug('Valida cuenta contable.',1);

        IF NOT get_ccid(v_coa_id, c_lin.combinacion, v_ccid, v_msg) THEN
              v_msg := 'Error al validar la cuenta contable de distribucion.';
              xx_debug_pk.debug('Error al validar la cuenta contable de distribucion: '||sqlcode,1);
              fnd_file.put(fnd_file.output,v_msg);
              fnd_file.new_line(fnd_file.output,1);
        END IF;

        r_dist.interface_header_id := r_header.interface_header_id;
        r_dist.interface_line_id := r_line.interface_line_id;
        r_dist.interface_line_location_id := r_line_loc.interface_line_location_id;
        r_dist.distribution_num := i;
        r_dist.charge_account_id := v_ccid;
        r_dist.quantity_ordered := round(c_lin.cant_litros,2); --round(c_lin.cant_litros * p_monto / c_lin.litros_total,2);
        r_dist.creation_date := sysdate;
        r_dist.created_by := g_user_id;
        r_dist.last_update_date := sysdate;
        r_dist.last_updated_by := g_user_id;
        --v_monto := v_monto + round(c_lin.cant_litros * p_monto / c_lin.litros_total,2);
        v_litros_total := c_lin.litros_total;

        insert_dist(r_dist);

        xx_debug_pk.debug('r_dist.charge_account_id: '||r_dist.charge_account_id,1);
        xx_debug_pk.debug('r_dist.quantity_ordered: '||r_dist.quantity_ordered,1);

      --END IF;

      --v_litros_total := c_lin.litros_total;

  END LOOP;
  xx_debug_pk.debug('Fin cursor c_dist',1);


  r_line_loc.interface_header_id := r_header.interface_header_id;
  r_line_loc.interface_line_id := r_line.interface_line_id;
  r_line_loc.ship_to_organization_id := v_org_id;
  v_ship_to_org_id :=  r_line.ship_to_organization_id;
  r_line_loc.ship_to_location_id := v_loc_id;
  r_line_loc.action := 'ADD';
  r_line_loc.quantity := v_litros_total;
  r_line_loc.amount := p_monto; --round(c_lin.cant_litros * p_monto / c_lin.litros_total,2);
  r_line_loc.creation_date := sysdate;
  r_line_loc.created_by := g_user_id;
  r_line_loc.last_update_date := sysdate;
  r_line_loc.last_updated_by := g_user_id;

  insert_line_loc(r_line_loc);

  xx_debug_pk.debug('p_monto: '||p_monto,1);
  xx_debug_pk.debug('v_litros_total: '||v_litros_total,1);


  r_line.interface_header_id := r_header.interface_header_id;
  r_line.line_num := 1;
  r_line.shipment_num := 1;
  r_line.item_id := v_item_id;
  r_line.uom_code := 'Un';
  r_line.line_loc_populated_flag := 'Y';
  r_line.quantity := v_litros_total;
  r_line.ship_to_organization_id := v_ship_to_org_id;
  r_line.ship_to_location_id := v_ship_to_id;
  r_line.unit_price := round( p_monto / v_litros_total ,6);
  r_line.creation_date := sysdate;
  r_line.created_by := g_user_id;
  r_line.last_update_date := sysdate;
  r_line.last_updated_by := g_user_id;

  insert_line(r_line);

  xx_debug_pk.debug('r_line.unit_price: '||r_line.unit_price,1);
  xx_debug_pk.debug('v_litros_total: '||v_litros_total,1);

  IF v_msg is NULL THEN
     COMMIT;
     p_int_header_id := r_header.interface_header_id;
     p_exito := TRUE;
  ELSE
     ROLLBACK;
     p_int_header_id := NULL;
     p_exito := FALSE;
  END IF;

EXCEPTION
WHEN OTHERS THEN
    p_int_header_id := NULL;
    p_exito := FALSE;
    xx_debug_pk.debug('Error BCH: '||SQLERRM,1);
END proceso_viaje;  -- proceso_viaje

PROCEDURE main_po(errbuf OUT VARCHAR2,retcode OUT VARCHAR2, p_org_id IN NUMBER, p_trip_id IN NUMBER, p_monto IN NUMBER) IS
v_ok             BOOLEAN;
v_req_id         NUMBER;
v_out            BOOLEAN;
v_req_ok         BOOLEAN;
v_group_id       NUMBER;
v_batch_id       po_headers_interface.batch_id%type;
v_po_header_id   po_headers_interface.po_header_id%type;
v_finished       boolean;
v_phase          varchar2 (100);
v_status         varchar2 (100);
v_dev_phase      varchar2 (100);
v_dev_status     varchar2 (100);
v_message        varchar2 (100);
BEGIN

  xx_debug_pk.force_on(p_output          => 'CONC_LOG'
                      ,p_level           => 1
                      ,p_directory       => NULL
                      ,p_file            => NULL
                      ,p_other_statement => NULL
                      ,p_message_length  => 4000
                      );
  xx_debug_pk.debug('Inicio proceso de generacion de liquidacion',1);
  xx_debug_pk.debug('*******************************************',1);
  xx_debug_pk.debug('Org id : '||p_org_id,1);
  xx_debug_pk.debug('Trip_id : '||p_trip_id,1);
  xx_debug_pk.debug('Monto : '||p_monto,1);

  g_request_id := fnd_global.conc_request_id;
  g_user_id := fnd_profile.value('USER_ID');

  proceso_viaje(p_org_id, p_trip_id, p_monto, v_group_id, v_ok);

  IF v_ok THEN
      xx_debug_pk.debug('Dispara importacion de OC',1);
      xx_debug_pk.debug('*************************',1);
      fnd_file.put(fnd_file.output,'Dispara importacion de OC');
      fnd_file.new_line(fnd_file.output,1);
      fnd_file.put(fnd_file.output,'*************************');
      fnd_file.new_line(fnd_file.output,1);

          v_req_id := fnd_request.submit_request (
                                            application          =>'PO',
                                            program              =>'POXPOPDOI',
                                            description             =>'',
                                            start_time              =>'',
                                            sub_request             =>FALSE,
                                            argument1            =>'',
                                            argument2            =>'STANDARD',
                                            argument3            =>'',
                                            argument4            =>'N',
                                            argument5            =>'',
                                            argument6            =>'INCOMPLETE',
                                            argument7            =>'',
                                            argument8            =>p_trip_id,
                                            argument9            =>fnd_profile.value('ORG_ID'),
                                            argument10           =>'',
                                            argument11           =>'',
                                            argument12           =>'',
                                            argument13           =>'',
                                            argument14           =>'',
                                            argument15           =>'N',
                                            argument16           =>5000,
                                            argument17           =>'N',
                                            argument18           =>CHR(0)
                                          );

        COMMIT;
        IF NVL(v_req_id, 0) > 0 THEN
          fnd_file.put(fnd_file.output,'Se ejecuto la generacion de liquidacion para el viaje '|| p_trip_id||'. Request_id = '||v_req_id);
          fnd_file.new_line(fnd_file.output,1);

          v_finished := fnd_concurrent.wait_for_request (   request_id => v_req_id
                                                           ,interval   => 5
                                                           ,max_wait   => 0
                                                           ,phase      => v_phase
                                                           ,status     => v_status
                                                           ,dev_phase  => v_dev_phase
                                                           ,dev_status => v_dev_status
                                                           ,message    => v_message );
       END IF;

        BEGIN

        SELECT batch_id, po_header_id
        INTO   v_batch_id, v_po_header_id
        FROM   po_headers_interface
        WHERE  interface_header_id = v_group_id;

        IF v_po_header_id is NULL THEN
          fnd_file.put(fnd_file.output,'Error en la importacion de la orden de compra.');
          fnd_file.new_line(fnd_file.output,1);
        ELSE
          UPDATE wsh_trips
          SET    attribute8 = v_po_header_id
          WHERE  trip_id = v_batch_id;
        END IF;
        EXCEPTION
        WHEN OTHERS THEN
             fnd_file.put(fnd_file.output,'Error en la consulta de importacion de la orden de compra.');
             fnd_file.new_line(fnd_file.output,1);
        END;


  END IF;

  IF NOT v_ok OR NOT v_req_ok THEN
     -- Cambio estado de solicitud
     v_out:= Fnd_Concurrent.Set_Completion_Status( 'ERROR', 'Error en la importacion de la orden de compra.');
  ELSE
     --actualiza flex de viaje con el header_id
     NULL;
  END IF;

END main_po;

PROCEDURE main_rec(errbuf OUT VARCHAR2, retcode OUT VARCHAR2) IS

CURSOR c_ordenes IS
SELECT wtd.xx_oc_liquidacion, ph.po_header_id , ph.vendor_id , ph.segment1 , ph.org_id ,
       ph.agent_id ,
       (SELECT pll.ship_to_organization_id
          FROM po_line_locations_all pll
         WHERE pll.po_header_id = ph.po_header_id
           AND ROWNUM = 1) ship_to_org_id
FROM   wsh_trips_v wtv, wsh_trips_dfv wtd, po_headers  ph
WHERE  wtv.row_id = wtd.rowid
AND    wtd.xx_oc_liquidacion is NOT NULL
AND    ph.po_header_id = wtd.xx_oc_liquidacion
AND    NOT EXISTS (SELECT 1 FROM rcv_shipment_headers rsh, rcv_shipment_lines rsl
                    WHERE rsh.shipment_header_id = rsl.shipment_header_id
                    AND   rsl.po_header_id = ph.po_header_id);

CURSOR c_lineas(p_po_id NUMBER) IS
SELECT pl.item_id , pl.po_line_id , pl.line_num , pll.quantity , pl.unit_meas_lookup_code ,
       mp.organization_code , pll.line_location_id , pll.closed_code , pll.quantity_received ,
       pll.cancel_flag, pll.shipment_num
FROM  po_lines pl ,
      po_line_locations_all pll ,
      mtl_parameters mp
WHERE pl.po_header_id = p_po_id
AND   pl.po_line_id = pll.po_line_id
AND   pll.ship_to_organization_id = mp.organization_id;

-- Distribuciones del envio: una transaccion de recepcion por cada distribucion
CURSOR c_dist_rec(p_line_location_id NUMBER) IS
SELECT pd.po_distribution_id ,
       pd.quantity_ordered ,
       NVL(pd.destination_type_code,'EXPENSE')                 destination_type_code ,
       NVL(pd.deliver_to_location_id, pll.ship_to_location_id) deliver_to_location_id ,
       pd.deliver_to_person_id
FROM   po_distributions_all  pd ,
       po_line_locations_all pll
WHERE  pd.line_location_id  = p_line_location_id
AND    pll.line_location_id = pd.line_location_id;

r_recep_header        rcv_headers_interface%rowtype;
r_recep_line          rcv_transactions_interface%rowtype;
v_req_id              NUMBER;
v_headers_interface   NUMBER;
v_group_interface     NUMBER;
v_tran_inter_id       NUMBER;
v_logon_id            NUMBER;
BEGIN

  xx_debug_pk.force_on(p_output          => 'CONC_LOG'
                      ,p_level           => 1
                      ,p_directory       => NULL
                      ,p_file            => NULL
                      ,p_other_statement => NULL
                      ,p_message_length  => 4000
                      );
  xx_debug_pk.debug('Inicio proceso de recepcion de liquidacion',1);
  xx_debug_pk.debug('*******************************************',1);

  g_request_id := fnd_global.conc_request_id;
  g_user_id := fnd_profile.value('USER_ID');

  --proceso_viaje(p_trip_id, p_monto);

  xx_debug_pk.debug('Dispara recepcion de OC',1);
  xx_debug_pk.debug('***********************',1);

  -- Obtiene valores por default de perfiles
  v_logon_id := fnd_global.login_id;
  xx_debug_pk.debug('v_logon_id:'||v_logon_id,'1');

  -- Un unico group_id para toda la corrida (procesa todas las OC en un solo batch)
  SELECT rcv_headers_interface_s.nextval
  INTO   v_group_interface
  FROM   dual;


  FOR c_ord IN c_ordenes LOOP

        xx_debug_pk.debug('Nro de OC : '||c_ord.segment1,1);

        SELECT rcv_headers_interface_s.nextval
        INTO   v_headers_interface
        FROM   dual;

        r_recep_header.header_interface_id := v_headers_interface;
        r_recep_header.group_id := v_group_interface;
        r_recep_header.processing_status_code := 'PENDING';
        r_recep_header.receipt_source_code := 'VENDOR';
        r_recep_header.transaction_type := 'NEW';
        r_recep_header.last_update_date := sysdate;
        r_recep_header.last_updated_by := g_user_id;
        r_recep_header.last_update_login := v_logon_id;
        r_recep_header.vendor_id := c_ord.vendor_id;
        r_recep_header.ship_to_organization_id := c_ord.ship_to_org_id;
        r_recep_header.expected_receipt_date := sysdate;
        r_recep_header.validation_flag := 'Y';

        insert_recep(r_recep_header);

        FOR c_lin IN c_lineas(c_ord.po_header_id) LOOP

            FOR c_dis IN c_dist_rec(c_lin.line_location_id) LOOP

            SELECT rcv_transactions_interface_s.nextval
            INTO   v_tran_inter_id
            FROM   dual;

            r_recep_line.interface_transaction_id := v_tran_inter_id;
            r_recep_line.group_id := v_group_interface;
            r_recep_line.last_update_date := sysdate;
            r_recep_line.last_updated_by := g_user_id;
            r_recep_line.creation_date := sysdate;
            r_recep_line.created_by := g_user_id;
            r_recep_line.last_update_login := v_logon_id;
            r_recep_line.transaction_type := 'RECEIVE';
            r_recep_line.transaction_date := sysdate;
            r_recep_line.processing_status_code := 'PENDING';
            r_recep_line.processing_mode_code := 'BATCH';
            r_recep_line.transaction_status_code := 'PENDING';
            r_recep_line.po_header_id := c_ord.po_header_id;
            r_recep_line.po_line_id := c_lin.po_line_id;
            r_recep_line.item_id := c_lin.item_id;
            r_recep_line.quantity := c_dis.quantity_ordered;
            r_recep_line.unit_of_measure := c_lin.unit_meas_lookup_code;
            r_recep_line.po_line_location_id := c_lin.line_location_id;
            r_recep_line.po_distribution_id := c_dis.po_distribution_id;
            r_recep_line.auto_transact_code := 'DELIVER';
            r_recep_line.destination_type_code := c_dis.destination_type_code;
            r_recep_line.deliver_to_location_id := c_dis.deliver_to_location_id;
            r_recep_line.deliver_to_person_id := NVL(c_dis.deliver_to_person_id, c_ord.agent_id);
            r_recep_line.receipt_source_code := 'VENDOR';
            r_recep_line.to_organization_code := c_lin.organization_code;
            r_recep_line.source_document_code := 'PO';
            r_recep_line.header_interface_id := v_headers_interface;
            r_recep_line.validation_flag := 'Y';

            insert_recep_lin(r_recep_line);

            END LOOP;

        END LOOP;

  END LOOP;

  COMMIT;

  -- Dispara solicitud
    v_req_id :=
        fnd_request.submit_request('PO',
                                   'RVCTP',
                                   null,
                                   null,
                                   false,
                                   'BATCH',
                                   v_group_interface,
                                   chr(0));
          COMMIT;

      IF (v_req_id <= 0 or v_req_id is null) then
          xx_debug_pk.debug(' Error al disparar solicitud de importacion '||v_req_id,1);
      ELSE
          xx_debug_pk.debug(' Solicitud de importacion nro. '||v_req_id,1);
      END IF;

/*
      v_wait := fnd_concurrent.wait_for_request (v_req_id,
                                                  15,
                                                   0,
                                                 phase,
                                                 status ,
                                                 dev_phase,
                                                 dev_status,
                                                 v_message);

*/
EXCEPTION
WHEN OTHERS THEN
    xx_debug_pk.debug('Error en procedimiento principal:'||SQLCODE||'-'||SQLERRM,'1' );
    retcode  := 2 ;
END main_rec;


PROCEDURE check_balanza(errbuf OUT VARCHAR2, retcode OUT VARCHAR2) IS

CURSOR c_viajes IS
SELECT *
FROM   xx_om_balanza_camiones
WHERE  status in ('NEW','ERROR')
FOR UPDATE OF status, last_updated_by, last_update_date, request_id
;
v_trip_id    NUMBER;
v_estado     VARCHAR2(10);
BEGIN

  xx_debug_pk.force_on(p_output          => 'CONC_LOG'
                      ,p_level           => 1
                      ,p_directory       => NULL
                      ,p_file            => NULL
                      ,p_other_statement => NULL
                      ,p_message_length  => 4000
                      );
  xx_debug_pk.debug('Inicio proceso de chequeo de interfase de balanza',1);
  xx_debug_pk.debug('*************************************************',1);

  g_request_id := fnd_global.conc_request_id;
  g_user_id := fnd_profile.value('USER_ID');

  FOR r_viaje IN c_viajes LOOP

       BEGIN

        xx_debug_pk.debug('Nro de Viaje : '||r_viaje.nro_viaje,1);

        -- Busca viaje valido
        SELECT trip_id
        INTO   v_trip_id
        FROM   wsh.wsh_trips wt
       WHERE   wt.name = r_viaje.nro_viaje;
        xx_debug_pk.debug('Trip id : '||v_trip_id,1);

        v_estado := 'PROCESADO';

       EXCEPTION
       WHEN NO_DATA_FOUND THEN
            v_estado := 'ERROR';
            v_trip_id := NULL;
            xx_debug_pk.debug('Error en actualizacion de estado:'||SQLCODE||'-'||SQLERRM,'1' );
       WHEN TOO_MANY_ROWS THEN
            v_estado := 'ERROR';
            v_trip_id := NULL;
            xx_debug_pk.debug('Error en actualizacion de estado:'||SQLCODE||'-'||SQLERRM,'1' );
       WHEN OTHERS THEN
            v_estado := 'ERROR';
            v_trip_id := NULL;
            xx_debug_pk.debug('Error en actualizacion de estado:'||SQLCODE||'-'||SQLERRM,'1' );
       END;

       UPDATE xx_om_balanza_camiones
       SET    last_updated_by = g_user_id,
              last_update_date = SYSDATE,
              request_id = g_request_id,
              trip_id = v_trip_id,
              status = v_estado
       WHERE CURRENT OF c_viajes;

  END LOOP;

  COMMIT;

EXCEPTION
WHEN OTHERS THEN
    xx_debug_pk.debug('Error en procedimiento principal:'||SQLCODE||'-'||SQLERRM,'1' );
    retcode  := 2 ;
END check_balanza;


FUNCTION get_importe_liquidacion(p_po_header_id IN NUMBER) RETURN NUMBER
IS
  p_importe NUMBER;
BEGIN
  p_importe:=0;
  BEGIN
      SELECT Sum(Nvl(amount,0))
      INTO  p_importe
      FROM  po_lines_inq_v
      WHERE po_header_id=p_po_header_id;
  EXCEPTION
    WHEN OTHERS THEN
      p_importe := 0;
  END;
  RETURN(p_importe);
END;



FUNCTION get_kilos_viaje(p_trip_id IN NUMBER) RETURN NUMBER
IS
  p_kilos NUMBER;
BEGIN
  p_kilos:=0;
  BEGIN
      SELECT Sum(Nvl(wdd.shipped_quantity2,0))
      INTO  p_kilos
      FROM  wsh.wsh_trip_stops wts,
            wsh.wsh_delivery_legs wdl,
            wsh.wsh_new_deliveries wnd,
            wsh_delivery_assignments wda,
            wsh_delivery_details wdd
      WHERE 1=1
            AND wts.trip_id=p_trip_id --3233661
            AND wdl.pick_up_stop_id = wts.stop_id
            AND wdl.delivery_id = wnd.delivery_id
            AND wnd.delivery_id = wda.delivery_id
            AND wda.delivery_detail_id = wdd.delivery_detail_id;
  EXCEPTION
    WHEN OTHERS THEN
      p_kilos := 0;
  END;
  RETURN(p_kilos);
END;


FUNCTION get_factura_prov_flete(p_po_header_id IN NUMBER) RETURN VARCHAR2
IS
  aux_factura VARCHAR2(1000);
BEGIN
  BEGIN
    SELECT  Min(ai.invoice_num) fact
    INTO    aux_factura
    FROM    ap_invoices ai,
            ap_invoice_distributions aid,
            po_distributions pod
    WHERE   ai.invoice_id = aid.invoice_id
            AND pod.po_distribution_id=aid.po_distribution_id
            AND pod.po_header_id=p_po_header_id;
  EXCEPTION
    WHEN OTHERS THEN
      aux_factura := ' ';
  END;
  RETURN(aux_factura);
END;

END;
/