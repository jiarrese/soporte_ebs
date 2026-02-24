CREATE OR REPLACE PACKAGE BODY BOLINF.xx_ex_fact_lines_pk AS
-- --------------------------------------------------------------------------
-- FUNCTION Create_Fact_Lines
--
-- Recupera los pedidos de acuerdo a los parametros ingresados en la QUERY_FIND
-- de la pantalla de Facturacion e Inserta Registros en la tabla
-- FACTURACION_LINES
-- --------------------------------------------------------------------------
   FUNCTION create_fact_lines (
      p_facturacion_id              IN       NUMBER,
      p_nro_permiso_from            IN       VARCHAR2 DEFAULT NULL,
      p_nro_permiso_to              IN       VARCHAR2 DEFAULT NULL,
      p_permiso_emb_linea_from_id   IN       NUMBER DEFAULT NULL,
      p_permiso_emb_linea_to_id     IN       NUMBER DEFAULT NULL,
      p_order_number_from           IN       VARCHAR2 DEFAULT NULL,
      p_order_number_to             IN       VARCHAR2 DEFAULT NULL,
      p_line_number_from            IN       VARCHAR2 DEFAULT NULL,
      p_line_number_to              IN       VARCHAR2 DEFAULT NULL,
      p_nro_packing_list_from       IN       VARCHAR2 DEFAULT NULL,
      p_nro_packing_list_to         IN       VARCHAR2 DEFAULT NULL,
      p_packing_list_line_from_id   IN       NUMBER DEFAULT NULL,
      p_packing_list_line_to_id     IN       NUMBER DEFAULT NULL,
      p_delivery_name_from          IN       VARCHAR2 DEFAULT NULL,
      p_delivery_name_to            IN       VARCHAR2 DEFAULT NULL,
      p_waybill_number_from         IN       VARCHAR2 DEFAULT NULL,
      p_waybill_number_to           IN       VARCHAR2 DEFAULT NULL,
      p_customer_name_from          IN       VARCHAR2 DEFAULT NULL,
      p_customer_name_to            IN       VARCHAR2 DEFAULT NULL,
      p_customer_number_from        IN       VARCHAR2 DEFAULT NULL,
      p_customer_number_to          IN       VARCHAR2 DEFAULT NULL,
      p_errmsg                      OUT      VARCHAR2
   )
      RETURN BOOLEAN
   IS
      CURSOR cur_order_lines (
         c_modo_facturacion      VARCHAR2,
         c_permiso_embarque_id   NUMBER,
         c_released_status       VARCHAR2
      )
      IS
         SELECT wdd.source_header_id header_id, wdd.source_line_id line_id,
                wdd.delivery_detail_id delivery_detail_id,
                pel.permiso_embarque_id permiso_embarque_id,
                pel.permiso_emb_linea_id permiso_emb_linea_id,
                pll.packing_list_header_id packing_list_header_id,
                pll.packing_list_line_id packing_list_line_id,
                wnd.NAME delivery_name, wnd.waybill waybill_number,
                wdd.inventory_item_id inventory_item_id,
                wdd.src_requested_quantity_uom requested_uom,
                wdd.requested_quantity_uom facturar_uom,
                DECODE (wdd.released_status,
                        'Y', wdd.picked_quantity,
                        'C', wdd.shipped_quantity
                       ) facturar_qty
           FROM wsh_delivery_details wdd,
                wsh_delivery_assignments wda,
                wsh_new_deliveries wnd,
                xx_ex_order_headers exh,
                oe_order_headers oeh,
                oe_order_lines oel,
                xx_ex_transaction_types ett,
                hz_parties cus,
                hz_cust_accounts hca,
                xx_ex_permisos_embarque peh,
                xx_ex_permisos_emb_lineas pel,
                xx_ex_packing_list_headers plh,
                xx_ex_packing_list_lines pll
          WHERE wdd.source_header_id = exh.header_id
            AND oeh.header_id = exh.header_id
            AND oel.line_id = wdd.source_line_id
            AND ett.transaction_type_id = oeh.order_type_id
            AND ett.modo_facturacion_lookup_code = c_modo_facturacion
            AND pel.line_id = wdd.source_line_id
            AND peh.permiso_embarque_id = pel.permiso_embarque_id
            AND pll.delivery_detail_id = wdd.delivery_detail_id
            AND plh.packing_list_header_id = pll.packing_list_header_id
            AND wda.delivery_detail_id(+) = wdd.delivery_detail_id
            AND wnd.delivery_id(+) = wda.delivery_id
            AND peh.estado_solicitud_lookup_code = 'OFICIALIZADO'
--            AND cus.party_id = oeh.sold_to_org_id
            AND hca.party_id = cus.party_id
            AND hca.CUST_ACCOUNT_ID = oeh.sold_to_org_id
            -- Permiso de Embarque de la Cabecera
            AND peh.permiso_embarque_id =
                          NVL (c_permiso_embarque_id, peh.permiso_embarque_id)
            -- Rango de Pedido
            AND wdd.source_header_number BETWEEN NVL (p_order_number_from,
                                                      wdd.source_header_number
                                                     )
                                             AND NVL (p_order_number_to,
                                                      wdd.source_header_number
                                                     )
            AND wdd.source_line_number BETWEEN NVL (p_line_number_from,
                                                    wdd.source_line_number
                                                   )
                                           AND NVL (p_line_number_to,
                                                    wdd.source_line_number
                                                   )
            -- Rango de Packing List
            AND plh.nro_packing_list BETWEEN NVL (p_nro_packing_list_from,
                                                  plh.nro_packing_list
                                                 )
                                         AND NVL (p_nro_packing_list_to,
                                                  plh.nro_packing_list
                                                 )
            AND pll.packing_list_line_id
                   BETWEEN NVL (p_packing_list_line_from_id,
                                pll.packing_list_line_id
                               )
                       AND NVL (p_packing_list_line_to_id,
                                pll.packing_list_line_id
                               )
            -- Rango de Permisos de Embarque
            AND NVL (peh.nro_permiso, peh.nro_permiso_provisorio)
                   BETWEEN NVL (p_nro_permiso_from,
                                NVL (peh.nro_permiso,
                                     peh.nro_permiso_provisorio
                                    )
                               )
                       AND NVL (p_nro_permiso_to,
                                NVL (peh.nro_permiso,
                                     peh.nro_permiso_provisorio
                                    )
                               )
            AND pel.permiso_emb_linea_id
                   BETWEEN NVL (p_permiso_emb_linea_from_id,
                                pel.permiso_emb_linea_id
                               )
                       AND NVL (p_permiso_emb_linea_to_id,
                                pel.permiso_emb_linea_id
                               )
            -- Rango de Clientes
            AND cus.party_name BETWEEN NVL (p_customer_name_from,
                                            cus.party_name
                                           )
                                   AND NVL (p_customer_name_to,
                                            cus.party_name)
--            AND cus.party_number BETWEEN NVL (p_customer_number_from,
            AND hca.account_number BETWEEN NVL (p_customer_number_from,
                                              --cus.party_number
                                              hca.account_number
                                             )
                                     AND NVL (p_customer_number_to,
                                              --cus.party_number
                                              hca.account_number
                                             )
            -- No Facturado
            AND NVL (pll.facturado_flag, 'N') != 'Y'
            -- Status de la linea
            AND (   c_modo_facturacion = 'PRE_FAC'
                 OR (    c_modo_facturacion = 'POST_FAC'
                     AND NVL (oel.shipped_quantity, 0) != 0
                     AND NVL (oel.flow_status_code, 'X') =
                                                 'XX_EX_ESPERANDO_FACTURACION'
                    )
                )
            -- Estado de Entrega
            AND NVL (wdd.released_status, 'X') = c_released_status
            AND NOT EXISTS (
                   SELECT 'Delivery Detail Incluido'
                     FROM xx_ex_facturacion_lineas lin
                    WHERE lin.facturacion_id = p_facturacion_id
                      AND lin.delivery_detail_id = wdd.delivery_detail_id
                      AND ROWNUM < 2);

      v_modo_facturacion      xx_ex_facturacion.modo_facturacion_lookup_code%TYPE;
      v_permiso_embarque_id   NUMBER;
      v_released_status       VARCHAR2 (30);
      v_facturar_qty          NUMBER;
      v_linea_ok              BOOLEAN;
   BEGIN
      xx_debug_pk.DEBUG ('++Create_Fact_Lines');

      BEGIN
         SELECT efh.modo_facturacion_lookup_code, efh.permiso_embarque_id,
                DECODE (efh.modo_facturacion_lookup_code,
                        'PRE_FAC', 'Y',
                        'POST_FAC', 'C',
                        'NULL'
                       )
           INTO v_modo_facturacion, v_permiso_embarque_id,
                v_released_status
           FROM xx_ex_facturacion efh
          WHERE efh.facturacion_id = p_facturacion_id;
      EXCEPTION
         WHEN NO_DATA_FOUND
         THEN
            p_errmsg := 'No existen datos en tabla de facturacion.';
            xx_ex_error_pk.ADD (p_errmsg);
            RETURN xx_ex_gral_pk.g_salida_error;
      END;

      FOR v_order_line IN cur_order_lines (v_modo_facturacion,
                                           v_permiso_embarque_id,
                                           v_released_status
                                          )
      LOOP
         v_linea_ok := TRUE;

         -- Valido los Nros de Remito
         IF (v_modo_facturacion = 'PRE_FAC')
         THEN
            -- Delivery_Name
            IF (    (    p_delivery_name_from IS NOT NULL
                     AND v_order_line.delivery_name IS NOT NULL
                    )
                AND (p_delivery_name_from > v_order_line.delivery_name)
               )
            THEN
               v_linea_ok := FALSE;
            END IF;

            IF (    (    p_delivery_name_to IS NOT NULL
                     AND v_order_line.delivery_name IS NOT NULL
                    )
                AND (p_delivery_name_to < v_order_line.delivery_name)
               )
            THEN
               v_linea_ok := FALSE;
            END IF;

            -- Waybill_Number
            IF (    (    p_waybill_number_from IS NOT NULL
                     AND v_order_line.waybill_number IS NOT NULL
                    )
                AND (p_waybill_number_from > v_order_line.waybill_number)
               )
            THEN
               v_linea_ok := FALSE;
            END IF;

            IF (    (    p_waybill_number_to IS NOT NULL
                     AND v_order_line.waybill_number IS NOT NULL
                    )
                AND (p_waybill_number_to < v_order_line.waybill_number)
               )
            THEN
               v_linea_ok := FALSE;
            END IF;
         END IF;

         IF (v_linea_ok)
         THEN
            -- Realizo la conversion a la unidad de medida del pedido.
            v_facturar_qty :=
               inv_convert.inv_um_convert (v_order_line.inventory_item_id,
                                           TO_NUMBER (NULL),
                                           v_order_line.facturar_qty,
                                           v_order_line.facturar_uom,
                                           v_order_line.requested_uom,
                                           NULL,
                                           NULL
                                          );

            IF (v_facturar_qty IS NULL)
            THEN
               p_errmsg :=
                     'No es posible la conversion entre la unidad de medida'
                  || v_order_line.facturar_uom
                  || ' y la unidad de medida '
                  || v_order_line.requested_uom;
               xx_ex_error_pk.ADD (p_errmsg);
               v_linea_ok := FALSE;
            END IF;
         END IF;

         IF (v_linea_ok)
         THEN
            INSERT INTO xx_ex_facturacion_lineas
                        (facturacion_id, facturacion_linea_id,
                         permiso_emb_linea_id, line_id, packing_list_line_id,
                         delivery_detail_id, cantidad_facturada,
                         last_update_date, last_updated_by, creation_date,
                         created_by)
               SELECT p_facturacion_id, xx_ex_facturacion_lineas_s.NEXTVAL,
                      v_order_line.permiso_emb_linea_id,
                      v_order_line.line_id,
                      v_order_line.packing_list_line_id,
                      v_order_line.delivery_detail_id, v_facturar_qty,
                      SYSDATE, fnd_profile.VALUE ('USER_ID'), SYSDATE,
                      fnd_profile.VALUE ('USER_ID')
                 FROM DUAL;
         END IF;
      END LOOP;

      xx_debug_pk.DEBUG ('--Create_Fact_Lines');
      RETURN xx_ex_gral_pk.g_salida_ok;
   EXCEPTION
      WHEN OTHERS
      THEN
         p_errmsg := 'Create_Fact_Lines.Error:' || SQLERRM;
         xx_ex_error_pk.ADD (p_errmsg);
         RETURN xx_ex_gral_pk.g_salida_error;
   END create_fact_lines;

-- --------------------------------------------------------------------------
-- FUNCTION Check_Fact_Lines
--
-- Verifica que los Registros de la tabla XX_EX_FACTURACION_LINES puedan ser
-- facturados. El control se realiza previo a la facturacion.
-- --------------------------------------------------------------------------
   FUNCTION check_fact_lines (
      p_facturacion_id     IN       NUMBER,
      p_modo_facturacion   IN       VARCHAR2,
      p_errmsg             OUT      VARCHAR2
   )
      RETURN BOOLEAN
   IS
      CURSOR cur_fact_lines
      IS
         SELECT ett.modo_facturacion_lookup_code modo_facturacion,
                wdd.source_header_number order_number,
                wdd.source_line_number line_number,
                efl.facturacion_linea_id facturacion_linea_id,
                plh.nro_packing_list nro_packing_list,
                NVL (peh.nro_permiso,
                     peh.nro_permiso_provisorio
                    ) nro_permiso_emb,
                wdd.delivery_detail_id delivery_detail_id,
                peh.estado_solicitud_lookup_code estado_solicitud,
                NVL (pll.facturado_flag, 'N') facturado_flag,
                NVL (wdd.released_status, 'X') released_status,
                NVL (oel.shipped_quantity, 0) shipped_quantity,
                NVL (oel.flow_status_code, 'X') flow_status_code,
                efh.modo_facturacion_lookup_code exp_modo_fact
           FROM xx_ex_facturacion efh,
                xx_ex_facturacion_lineas efl,
                wsh_delivery_details wdd,
                xx_ex_permisos_embarque peh,
                xx_ex_permisos_emb_lineas pel,
                xx_ex_packing_list_headers plh,
                xx_ex_packing_list_lines pll,
                xx_ex_transaction_types ett,
                oe_order_lines oel
          WHERE efh.facturacion_id = p_facturacion_id
            AND efl.facturacion_id = efh.facturacion_id
            AND wdd.delivery_detail_id = efl.delivery_detail_id
            AND oel.line_id = efl.line_id
            AND pel.permiso_emb_linea_id = efl.permiso_emb_linea_id
            AND peh.permiso_embarque_id = pel.permiso_embarque_id
            AND pll.packing_list_line_id(+) = efl.packing_list_line_id
            AND plh.packing_list_header_id(+) = pll.packing_list_header_id
            AND ett.transaction_type_id = wdd.source_header_type_id
            AND (   (NVL (pll.facturado_flag, 'N') != 'N')
                 OR (peh.estado_solicitud_lookup_code != 'OFICIALIZADO')
                 OR (ett.modo_facturacion_lookup_code !=
                                              efh.modo_facturacion_lookup_code
                    )
                 OR (    ett.modo_facturacion_lookup_code = 'POST_FAC'
                     AND wdd.released_status != 'C'
                    )
                 OR (    ett.modo_facturacion_lookup_code = 'POST_FAC'
                     AND NVL (oel.shipped_quantity, 0) = 0
                    )
                 OR (    ett.modo_facturacion_lookup_code = 'POST_FAC'
                     AND NVL (oel.flow_status_code, 'X') !=
                                                 'XX_EX_ESPERANDO_FACTURACION'
                    )
                 OR (1 = 2)
                )
            AND p_modo_facturacion <> 'PRE_FAC'
         UNION
         SELECT ett.modo_facturacion_lookup_code modo_facturacion,
                wdd.source_header_number order_number,
                wdd.source_line_number line_number,
                efl.facturacion_linea_id facturacion_linea_id,
                NULL nro_packing_list,
                NVL (peh.nro_permiso,
                     peh.nro_permiso_provisorio
                    ) nro_permiso_emb,
                wdd.delivery_detail_id delivery_detail_id,
                peh.estado_solicitud_lookup_code estado_solicitud,
                'N' facturado_flag,
                NVL (wdd.released_status, 'X') released_status,
                NVL (oel.shipped_quantity, 0) shipped_quantity,
                NVL (oel.flow_status_code, 'X') flow_status_code,
                efh.modo_facturacion_lookup_code exp_modo_fact
           FROM xx_ex_facturacion efh,
                xx_ex_facturacion_lineas efl,
                wsh_delivery_details wdd,
                xx_ex_permisos_embarque peh,
                xx_ex_permisos_emb_lineas pel,
                xx_ex_transaction_types ett,
                oe_order_lines oel
          WHERE efh.facturacion_id = p_facturacion_id
            AND efl.facturacion_id = efh.facturacion_id
            AND wdd.delivery_detail_id = efl.delivery_detail_id
            AND oel.line_id = efl.line_id
            AND pel.permiso_emb_linea_id = efl.permiso_emb_linea_id
            AND peh.permiso_embarque_id = pel.permiso_embarque_id
            AND ett.transaction_type_id = wdd.source_header_type_id
            AND (   (peh.estado_solicitud_lookup_code != 'OFICIALIZADO')
                 OR (ett.modo_facturacion_lookup_code !=
                                              efh.modo_facturacion_lookup_code
                    )
                 OR (    ett.modo_facturacion_lookup_code = 'PRE_FAC'
                     AND wdd.released_status != 'Y'
                    )
                )
            AND NOT EXISTS (
                   SELECT 1
                     FROM ra_customer_trx_lines rctl
                    WHERE rctl.interface_line_attribute6 = oel.line_id
                      AND rctl.interface_line_context = 'ORDER ENTRY')
            AND p_modo_facturacion = 'PRE_FAC';

      v_mensaje       VARCHAR2 (2000) := NULL;
      v_lineas_ok     BOOLEAN         := TRUE;
      v_delivery_ok   BOOLEAN;
   BEGIN
      xx_debug_pk.DEBUG ('++Check_Fact_Lines');

      FOR v_line IN cur_fact_lines
      LOOP
         v_delivery_ok := TRUE;

         -- Pedido ya facturado
         IF (v_line.facturado_flag != 'N')
         THEN
            v_mensaje :=
                  'Packing List Nro:'
               || v_line.nro_packing_list
               || ' en estado Facturado';
            xx_ex_error_pk.ADD (v_mensaje);
            v_delivery_ok := FALSE;
         END IF;

         -- Solicitud OFICIALIZADA
         IF (v_line.estado_solicitud != 'OFICIALIZADO')
         THEN
            v_mensaje :=
                  'Permiso Embarque Nro:'
               || v_line.nro_permiso_emb
               || ' en estado incorrecto';
            xx_ex_error_pk.ADD (v_mensaje);
            v_delivery_ok := FALSE;
         END IF;

         -- Estado de la entrega en Y para el modo Pre-Facturacion
         IF (    v_line.modo_facturacion = 'PRE_FAC'
             AND v_line.released_status != 'Y'
            )
         THEN
            v_mensaje :=
                  'Entrega Nro:'
               || v_line.delivery_detail_id
               || ' en estado incorrecto';
            xx_ex_error_pk.ADD (v_mensaje);
            v_delivery_ok := FALSE;
         END IF;

         -- Estado de la entrega en C para el modo Post-Facturacion
         IF (    v_line.modo_facturacion = 'POST_FAC'
             AND v_line.released_status != 'C'
            )
         THEN
            v_mensaje :=
                  'Entrega Nro:'
               || v_line.delivery_detail_id
               || ' en estado incorrecto. No confirmado';
            xx_ex_error_pk.ADD (v_mensaje);
            v_delivery_ok := FALSE;
         END IF;

         -- Cantidad confirmada para la modalidad Post
         IF (    v_line.modo_facturacion = 'POST_FAC'
             AND v_line.shipped_quantity = 0
            )
         THEN
            v_mensaje :=
                  'Entrega Nro:'
               || v_line.delivery_detail_id
               || ' en estado incorrecto. No confirmado';
            xx_ex_error_pk.ADD (v_mensaje);
            v_delivery_ok := FALSE;
         END IF;

         -- Estado de Workflow para el modo Post
         IF (    v_line.modo_facturacion = 'POST_FAC'
             AND v_line.flow_status_code != 'XX_EX_ESPERANDO_FACTURACION'
            )
         THEN
            v_mensaje :=
                  'Entrega Nro:'
               || v_line.delivery_detail_id
               || ' en estado incorrecto (Workflow).';
            xx_ex_error_pk.ADD (v_mensaje);
            v_delivery_ok := FALSE;
         END IF;

         -- Configuracion del tipo de pedido
         IF (v_line.modo_facturacion != v_line.exp_modo_fact)
         THEN
            v_mensaje :=
                  'Entrega Nro:'
               || v_line.delivery_detail_id
               || ' Pedido con modo de facturacion incorrecto';
            xx_ex_error_pk.ADD (v_mensaje);
            v_delivery_ok := FALSE;
         END IF;

         -- Error de Configuracion
         IF (v_delivery_ok)
         THEN
            v_mensaje :=
                  'Pedido Nro:'
               || v_line.order_number
               || ' Linea Nro:'
               || v_line.line_number
               || ' no puede ser incluido. Verifique los estados de la linea';
            xx_ex_error_pk.ADD (v_mensaje);
         END IF;

         v_lineas_ok := FALSE;
      END LOOP;

      xx_debug_pk.DEBUG ('--Check_Fact_Lines');
      p_errmsg := v_mensaje;
      RETURN v_lineas_ok;
   EXCEPTION
      WHEN OTHERS
      THEN
         p_errmsg := 'Check_Fact_Lines.Error:' || SQLERRM;
         xx_ex_error_pk.ADD (p_errmsg);
         RETURN xx_ex_gral_pk.g_salida_error;
   END check_fact_lines;
END xx_ex_fact_lines_pk;
/