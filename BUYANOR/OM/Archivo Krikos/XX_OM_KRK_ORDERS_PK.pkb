CREATE OR REPLACE PACKAGE BODY BOLINF.XX_OM_KRK_ORDERS_PK
AS
/* $Header: XX_OM_KRK_ORDERSB_PK.sql 1.0 2010/09/02 00:00:00 pkm ship     $         */

/*=========================================================================+
|                                                                          |
| Public Function                                                          |
|    Get_Price_List                                                        |
|                                                                          |
| Description                                                              |
|    Busca la lista de precios.                                            |
|                                                                          |
| Parameters                                                               |
|                                                                          |
+=========================================================================*/
Function  Get_Price_List (p_site_use_id IN NUMBER)
RETURN VARCHAR2
IS
  l_list_name   VARCHAR2(150);
BEGIN

        SELECT qlh.name
        INTO l_list_name
        FROM hz_cust_acct_sites          hcas,
             hz_cust_acct_sites_all_dfv  hcas_dfv,
             HZ_CUST_SITE_USES           hccu,
             qp_qualifiers               qpq,
             qp_list_headers_vl          qlh
        WHERE hcas.ROWID                 = hcas_dfv.row_id
        AND hccu.cust_acct_site_id       = hcas.cust_acct_site_id
        AND hccu.site_use_id             = p_site_use_id
        AND qpq.qualifier_attr_value     = hcas_dfv.xx_ar_canal_sucursal
        AND qpq.qualifier_context        = 'XX_CUSTOMER_SITE'
        AND qpq.comparison_operator_code = '='
        AND Nvl(Trunc(qpq.start_date_active), Trunc(SYSDATE)) <= Trunc(SYSDATE)
        AND Nvl(Trunc(qpq.end_date_active), Trunc(SYSDATE)) >= Trunc(SYSDATE)
        AND qpq.list_type_code           = 'PRL'
        AND qpq.active_flag              = 'Y'
        AND qlh.list_header_id           = qpq.list_header_id
        AND Nvl(Trunc(qlh.start_date_active), Trunc(SYSDATE)) <= Trunc(SYSDATE)
        AND Nvl(Trunc(qlh.end_date_active), Trunc(SYSDATE)) >= Trunc(SYSDATE)
        AND qlh.active_flag              = 'Y'
        ;


  RETURN l_list_name;

EXCEPTION
  WHEN OTHERS THEN
    RETURN NULL;

END Get_Price_List;



   /*=========================================================================+
|                                                                          |
| Private Function                                                         |
|    get_line_id                                                           |
|                                                                          |
| Description                                                              |
|                                                                          |
|                                                                          |
| Parameters                                                               |
|    p_order_source_id       IN  NUMBER                                    |
|    p_orig_sys_document_ref IN  VARCHAR2                                  |
|    p_orig_sys_line_ref     IN  VARCHAR2                                  |
|                                                                          |
+=========================================================================*/
   FUNCTION get_line_id (
      p_order_source_id         IN   NUMBER,
      p_orig_sys_document_ref   IN   VARCHAR2,
      p_orig_sys_line_ref       IN   VARCHAR2
   )
      RETURN NUMBER
   IS
      v_line_id   NUMBER (15);
      v_qty       NUMBER;

      CURSOR c_lines
      IS
         SELECT   line_id
             FROM oe_order_lines ool
            WHERE ool.order_source_id = p_order_source_id
              AND ool.orig_sys_document_ref = p_orig_sys_document_ref
              AND ool.orig_sys_line_ref = p_orig_sys_line_ref
              AND ool.booked_flag = 'Y'
              AND ool.cancelled_flag = 'N'
              AND ool.open_flag = 'Y'
              AND ool.shipped_quantity IS NULL
         ORDER BY line_id;
   --ORDER BY line_id desc ;
   BEGIN
      v_qty := NULL;

      FOR r_line IN c_lines
      LOOP
         v_line_id := r_line.line_id;
         EXIT;
      END LOOP;

      RETURN v_line_id;
   EXCEPTION
      WHEN OTHERS
      THEN
         xx_debug_pk.DEBUG (   'ERROR: XX_OM_KRK_PEDIDOS_PK.GET_LINE_ID: '
                            || SQLERRM,
                            '1'
                           );
         RETURN NULL;
   END get_line_id;

/*=========================================================================+
|                                                                          |
| Public Function                                                          |
|    get_tipo_pedido                                                       |
|                                                                          |
| Description                                                              |
|    Obtiene el get_tipo_pedido.                                           |
|                                                                          |
| Parameters                                                               |
|                                                                          |
+=========================================================================*/
   FUNCTION get_tipo_linea
      RETURN VARCHAR2
   IS
-- ---------------------------------------------------------------------------
-- Declaracion de Variables.
-- ---------------------------------------------------------------------------
      g_tipo_linea   VARCHAR2 (50) := fnd_profile.VALUE ('XX_KRK_LINE_TYPE');
   BEGIN
      RETURN g_tipo_linea;
   END get_tipo_linea;

/*=========================================================================+
|                                                                          |
| Private Function                                                         |
|    get_quantity                                                          |
|                                                                          |
| Description                                                              |
|                                                                          |
|                                                                          |
| Parameters                                                               |
|    p_line_id               IN  NUMBER                                    |
|    p_quantity              IN  NUMBER                                    |
|    p_type                  IN  VARCHAR2                                  |
|    p_action                IN  VARCHAR2                                  |
|                                                                          |
+=========================================================================*/
   FUNCTION get_quantity (
      p_line_id    IN   NUMBER,
      p_quantity   IN   NUMBER,
      p_type       IN   VARCHAR2,
      p_action     IN   VARCHAR2
   )
      RETURN NUMBER
   IS
      v_qty   NUMBER;

      CURSOR c_lines
      IS
         SELECT   ordered_quantity, ordered_quantity2
             FROM oe_order_lines ool
            WHERE ool.line_id = p_line_id
         ORDER BY line_id DESC;
   BEGIN
      v_qty := NULL;

      FOR r_line IN c_lines
      LOOP
         IF p_type = 'QTY'
         THEN
            IF p_action = 'B'
            THEN
               v_qty := r_line.ordered_quantity - NVL (p_quantity, 0);
            ELSE
               v_qty := p_quantity;
            END IF;
         ELSE
            IF p_action = 'B'
            THEN
               v_qty := r_line.ordered_quantity2 - NVL (p_quantity, 0);
            ELSE
               v_qty := p_quantity;
            END IF;
         END IF;

         EXIT;
      END LOOP;

      xx_debug_pk.DEBUG (   ' XX_OM_KRK_ORDERS_PK.GET_QUANTITY: '
                         || ' v_qty: '
                         || v_qty
                         || ' p_quantity '
                         || p_quantity
                        );
      RETURN NVL (v_qty, p_quantity);
   EXCEPTION
      WHEN OTHERS
      THEN
         xx_debug_pk.DEBUG (   'ERROR: XX_OM_KRK_ORDERS_PK.GET_QUANTITY: '
                            || SQLERRM,
                            '1'
                           );
         RETURN NVL (p_quantity, 0);
   END get_quantity;

/*=========================================================================+
|                                                                          |
| Private Function                                                         |
|    get_data                                                              |
|                                                                          |
| Description                                                              |
|    Funcion privada que obtiene los datos a procesar.                     |
|                                                                          |
| Parameters                                                               |
|    p_request_id         IN      NUMBER   Id de concurrente.              |
|    p_batch_source       IN      VARCHAR2 nombre de lote de importacion.  |
|    x_mesg_error         OUT     VARCHAR2 Mensaje de error.               |
|                                                                          |
+=========================================================================*/
   FUNCTION get_data (
      p_request_id     IN       NUMBER,
      p_source         IN       VARCHAR2,
      p_order_number   IN       VARCHAR2,
      p_new_only       IN       VARCHAR2,
      x_mesg_error     OUT      VARCHAR2
   )
      RETURN BOOLEAN
   IS
      CURSOR c_orig_sys_doc_refs (p_request_id NUMBER)
      IS
         SELECT orig_sys_document_ref, attribute15
           FROM oe_headers_iface_all
          WHERE request_id = p_request_id;

-- ---------------------------------------------------------------------------
-- Declaracion de Variables.
-- ---------------------------------------------------------------------------
      v_calling_sequence        VARCHAR2 (2000);
      v_org_id                  NUMBER (15);
      v_orig_sys_document_ref   NUMBER (30);
      v_attribute15             VARCHAR2 (240);
   BEGIN
-- ---------------------------------------------------------------------------
-- Inicializo variables Grales de Ejecucion.
-- ---------------------------------------------------------------------------
      v_calling_sequence := 'XX_OM_KRK_ORDERS_PK.GET_DATA - ';
      v_org_id := fnd_profile.VALUE ('ORG_ID');
      xx_debug_pk.DEBUG (v_calling_sequence, '1');
      xx_debug_pk.DEBUG (v_calling_sequence || 'p_new_only ' || p_new_only,
                         '1'
                        );
      xx_debug_pk.DEBUG (v_calling_sequence || 'p_request_id ' || p_request_id,
                         '1'
                        );
      xx_debug_pk.DEBUG (v_calling_sequence || 'p_source ' || p_source, '1');
      xx_debug_pk.DEBUG (   v_calling_sequence
                         || 'p_order_number '
                         || p_order_number,
                         '1'
                        );

-- ---------------------------------------------------------------------------
-- Actualizo los datos de la cabecera en la interfaz
-- ---------------------------------------------------------------------------
      BEGIN
         xx_debug_pk.DEBUG (   v_calling_sequence
                            || 'Actualizando oe_headers_iface_all (1) ',
                            '1'
                           );

         UPDATE oe_headers_iface_all OEHI
            SET OEHI.request_id        = p_request_id,
                OEHI.order_source_id   = get_order_source_id,
                OEHI.last_updated_by   = fnd_global.user_id,
                OEHI.last_update_login = fnd_global.login_id,
                OEHI.last_update_date  = SYSDATE
                --error_flag = NULL
          WHERE OEHI.order_source = p_source
--  AND   request_id              IS NULL  -- Agregado para procesar solo nuevas corridas del concurrente
            AND (   (    p_order_number IS NULL
                     AND NVL (OEHI.ready_flag, 'N') = 'N'
                     AND (   p_new_only = 'Y' AND OEHI.error_flag IS NULL
                          OR p_new_only = 'N'
                         )
                    )
                 OR (    p_order_number IS NOT NULL
                     AND OEHI.order_number = p_order_number
                    )
                )
            AND EXISTS (SELECT 1                                     -- ORACLE - CDI: Se agrega validacion para procesar unicamente los registros de la organizacion correspondiente
                          FROM HR_ALL_ORGANIZATION_UNITS HRO 
                         WHERE HRO.ORGANIZATION_ID = v_org_id 
                           AND HRO.ATTRIBUTE6      = OEHI.ATTRIBUTE10);
      EXCEPTION
         WHEN OTHERS
         THEN
            x_mesg_error :=
                  'Error actualizando '
               || ' registros detalle '
               || 'en la tabla temporal '
               || 'OE_HEADERS_IFACE_ALL. '
               || SQLERRM;
            RETURN (FALSE);
      END;

      xx_debug_pk.DEBUG (   v_calling_sequence
                         || 'Se actualizaron: '
                         || TO_CHAR (SQL%ROWCOUNT)
                         || ' registros detalle en la tabla '
                         || ' temporal OE_HEADERS_IFACE_ALL',
                         '1'
                        );

-- -------------------------------------------------------------------------------------------------------------------------------------------------------
-- Actualizo el orig_sys_document_ref solo cuando se ingresa por primera vez
-- -------------------------------------------------------------------------------------------------------------------------------------------------------
    --IF p_new_only = 'Y' THEN
      BEGIN
        UPDATE oe_headers_iface_all tab
        SET tab.orig_sys_document_ref = tab.attribute9||tab.orig_sys_document_ref
        WHERE tab.request_id = p_request_id
        AND Nvl(error_flag, 'N') = 'N';

        UPDATE oe_headers_iface_all tab
        SET error_flag = NULL
        WHERE tab.request_id = p_request_id
        ;

      EXCEPTION
        WHEN OTHERS THEN
          x_mesg_error :=
                    'Error actualizando '
                 || 'campo orig_sys_document_ref '
                 || 'en las tablas de interfaz de pedidos de cabecera y lineas'
                 || SQLERRM;
          RETURN (FALSE);
      END;

      xx_debug_pk.DEBUG (   g_indent
                         || v_calling_sequence
                         || '. Se actualizaron: '
                         || TO_CHAR (SQL%ROWCOUNT)
                         || ' registros '
                         || 'en la tabla temporal (campo orig_sys_document_ref) ',
                         '1'
                        );
    --END IF;

-- -------------------------------------------------------------------------------------------------------------------------------------------------------
-- Se insertan los item pallets para los pedidos de las organizaciones que asi lo requieran  -- SA2-51 EFRE
-- -------------------------------------------------------------------------------------------------------------------------------------------------------
   BEGIN
      INSERT INTO OE_LINES_IFACE_ALL IFC
                ( IFC.ORIG_SYS_LINE_REF
                , IFC.ORIG_SYS_SHIPMENT_REF
                , IFC.LINE_NUMBER
                , IFC.SHIPMENT_NUMBER
                , IFC.ORDERED_QUANTITY
                , IFC.UNIT_LIST_PRICE
                , IFC.UNIT_SELLING_PRICE
                , IFC.CALCULATE_PRICE_FLAG
                , IFC.ATTRIBUTE1
                , IFC.ATTRIBUTE2
                , IFC.ATTRIBUTE3
                , IFC.ATTRIBUTE4
                , IFC.ATTRIBUTE15
                , IFC.CREATION_DATE
                , IFC.CREATED_BY
                , IFC.LAST_UPDATE_DATE
                , IFC.LAST_UPDATED_BY
                , IFC.LAST_UPDATE_LOGIN
               )
         SELECT IFL1.LINE_NUMBER+1
                , IFL1.ORIG_SYS_SHIPMENT_REF
                , IFL1.LINE_NUMBER+1
                , IFL1.SHIPMENT_NUMBER
                , (SELECT TO_NUMBER(DESCRIPTION) FROM FND_LOOKUP_VALUES WHERE LOOKUP_TYPE LIKE 'XX_ARSA_PALLETS_CFG' AND LANGUAGE = 'ESA' AND LOOKUP_CODE = 'XX_ITEM_QTY')
                , 0
                , 0
                , IFL1.CALCULATE_PRICE_FLAG
                , IFL1.ATTRIBUTE1
                , (SELECT TAG FROM FND_LOOKUP_VALUES WHERE LOOKUP_TYPE LIKE 'XX_ARSA_PALLETS_CFG' AND LANGUAGE = 'ESA' AND LOOKUP_CODE = 'XX_ITEM_PALLET')
                , 1
                , (SELECT TO_NUMBER(DESCRIPTION) FROM FND_LOOKUP_VALUES WHERE LOOKUP_TYPE LIKE 'XX_ARSA_PALLETS_CFG' AND LANGUAGE = 'ESA' AND LOOKUP_CODE = 'XX_ITEM_QTY')
                , IFL1.ATTRIBUTE15
                , SYSDATE
                , FND_GLOBAL.USER_ID
                , SYSDATE
                , FND_GLOBAL.USER_ID
                , FND_GLOBAL.LOGIN_ID
             FROM OE_LINES_IFACE_ALL   IFL1
                , OE_HEADERS_IFACE_ALL IFH1
            WHERE IFH1.ATTRIBUTE15    = IFL1.ATTRIBUTE15
              AND IFH1.CREATION_DATE >= SYSDATE - 1 
              AND NOT EXISTS ( select 1 from OE_LINES_IFACE_ALL a 
                               where  1=1
                               and    a.ORIG_SYS_SHIPMENT_REF = IFL1.ORIG_SYS_SHIPMENT_REF
                               AND    a.ATTRIBUTE2 IN ('77904065280' ))
              AND IFL1.LINE_NUMBER  = (SELECT MAX(IFL2.LINE_NUMBER) 
                                       FROM   OE_LINES_IFACE_ALL IFL2 
                                       WHERE  IFL1.ATTRIBUTE15 = IFL2.ATTRIBUTE15)
              AND EXISTS ( SELECT 1
                            FROM HZ_CUST_ACCT_SITES HCAS
                               , HZ_CUST_SITE_USES  HSU
                               , FND_LOOKUP_VALUES  FNL
                               , OE_ORDER_TYPES_V OET
                           WHERE HCAS.CUST_ACCT_SITE_ID    = HSU.CUST_ACCT_SITE_ID
                             AND HSU.SITE_USE_CODE         = 'SHIP_TO'
                             AND HCAS.STATUS               = 'A'
                             AND HSU.STATUS                = 'A'
                             AND FNL.LOOKUP_TYPE           = 'XX_ARSA_TIPO_PEDIDO_ORIGEN' 
                             AND FNL.LANGUAGE              = 'ESA' 
                             AND HSU.ORG_ID                = 1727 
                             AND FNL.MEANING               = OET.DESCRIPTION
                             AND HSU.ORDER_TYPE_ID         = OET.ORDER_TYPE_ID
                             AND HCAS.ECE_TP_LOCATION_CODE = IFH1.ATTRIBUTE9
                             AND ROWNUM                    = 1)  
               ORDER BY ATTRIBUTE15;

      /*
         SELECT IFL1.LINE_NUMBER+1
                , IFL1.ORIG_SYS_SHIPMENT_REF
                , IFL1.LINE_NUMBER+1
                , IFL1.SHIPMENT_NUMBER
                , (SELECT TO_NUMBER(DESCRIPTION) FROM FND_LOOKUP_VALUES WHERE LOOKUP_TYPE LIKE 'XX_ARSA_PALLETS_CFG' AND LANGUAGE = 'ESA' AND LOOKUP_CODE = 'XX_ITEM_QTY')
                , 0
                , 0
                , IFL1.CALCULATE_PRICE_FLAG
                , IFL1.ATTRIBUTE1
                , (SELECT TAG FROM FND_LOOKUP_VALUES WHERE LOOKUP_TYPE LIKE 'XX_ARSA_PALLETS_CFG' AND LANGUAGE = 'ESA' AND LOOKUP_CODE = 'XX_ITEM_PALLET')
                , 1
                , (SELECT TO_NUMBER(DESCRIPTION) FROM FND_LOOKUP_VALUES WHERE LOOKUP_TYPE LIKE 'XX_ARSA_PALLETS_CFG' AND LANGUAGE = 'ESA' AND LOOKUP_CODE = 'XX_ITEM_QTY')
                , IFL1.ATTRIBUTE15
                , SYSDATE
                , FND_GLOBAL.USER_ID
                , SYSDATE
                , FND_GLOBAL.USER_ID
                , FND_GLOBAL.LOGIN_ID
             FROM OE_LINES_IFACE_ALL   IFL1
                , OE_HEADERS_IFACE_ALL IFH1
            WHERE IFH1.ATTRIBUTE15    = IFL1.ATTRIBUTE15
              AND IFH1.CREATION_DATE >= SYSDATE - 1 
              AND not exists ( select * from OE_LINES_IFACE_ALL a where a.ORIG_SYS_SHIPMENT_REF = IFL1.ORIG_SYS_SHIPMENT_REF and ATTRIBUTE2 in (SELECT TAG FROM FND_LOOKUP_VALUES WHERE LOOKUP_TYPE LIKE 'XX_ARSA_PALLETS_CFG' AND LANGUAGE = 'ESA' AND LOOKUP_CODE = 'XX_ITEM_PALLET') )
              AND IFL1.LINE_NUMBER    = (SELECT MAX(IFL2.LINE_NUMBER) 
                                           FROM OE_LINES_IFACE_ALL IFL2 
                                          WHERE IFL1.ATTRIBUTE15 = IFL2.ATTRIBUTE15)
              AND EXISTS ( SELECT 1
                            FROM HZ_CUST_ACCT_SITES HCAS
                               , HZ_CUST_SITE_USES  HSU
                               , FND_LOOKUP_VALUES  FNL
                               , OE_ORDER_TYPES_V OET
                           WHERE HCAS.CUST_ACCT_SITE_ID    = HSU.CUST_ACCT_SITE_ID
                             AND HSU.SITE_USE_CODE         = 'SHIP_TO'
                             AND HCAS.STATUS               = 'A'
                             AND HSU.STATUS                = 'A'
                             AND FNL.LOOKUP_TYPE           =  'XX_ARSA_TIPO_PEDIDO_ORIGEN' 
                             AND FNL.LANGUAGE              = 'ESA' 
                             AND HSU.ORG_ID                = 1727 
                             AND FNL.MEANING               = OET.DESCRIPTION
                             AND HSU.ORDER_TYPE_ID         = OET.ORDER_TYPE_ID
                             AND HCAS.ECE_TP_LOCATION_CODE = IFH1.ATTRIBUTE9
                             AND ROWNUM                    = 1)
         ORDER BY ATTRIBUTE15;  
    */
   EXCEPTION
      WHEN OTHERS THEN
          x_mesg_error := 'Error insertando '
                       || 'el articulo de pallets '
                       || 'en la tabla de interfaz de pedidos de lineas'
                       || SQLERRM;
          RETURN (FALSE);   

   END;

-- ---------------------------------------------------------------------------
-- Actualizo el orig_sys_document_ref de las lineas en la interfaz
-- ---------------------------------------------------------------------------
      BEGIN
         FOR r_orig_sys_doc_refs IN c_orig_sys_doc_refs (p_request_id)
         LOOP
            xx_debug_pk.DEBUG (   v_calling_sequence
                               || 'orig_sys_document_ref '
                               || r_orig_sys_doc_refs.orig_sys_document_ref,
                               '1'
                              );
            xx_debug_pk.DEBUG (   v_calling_sequence
                               || 'attribute15 '
                               || r_orig_sys_doc_refs.attribute15,
                               '1'
                              );
            xx_debug_pk.DEBUG (   v_calling_sequence
                               || 'Actualizando oe_lines_iface_all (1) ',
                               '1'
                              );

            UPDATE oe_lines_iface_all
               SET orig_sys_document_ref = r_orig_sys_doc_refs.orig_sys_document_ref,
                   request_id = p_request_id,
                   last_updated_by = fnd_global.user_id,
                   last_update_login = fnd_global.login_id,
                   last_update_date = SYSDATE
             WHERE attribute15 = r_orig_sys_doc_refs.attribute15;
         END LOOP;
      EXCEPTION
         WHEN OTHERS
         THEN
            x_mesg_error :=
                  'Error actualizando '
               || 'campo orig_sys_document_ref '
               || 'en la tabla temporal '
               || 'OE_LINES_IFACE_ALL. '
               || SQLERRM;
            RETURN (FALSE);
      END;

      xx_debug_pk.DEBUG (   v_calling_sequence
                         || 'Se actualizaron: '
                         || TO_CHAR (SQL%ROWCOUNT)
                         || 'registros detalle en la tabla temporal '
                         || 'OE_LINES_IFACE_ALL',
                         '1'
                        );

-- ---------------------------------------------------------------------------
-- Actualizo los datos de las lineas en la interfaz
-- ---------------------------------------------------------------------------
      BEGIN
         xx_debug_pk.DEBUG (   v_calling_sequence
                            || 'Actualizando oe_lines_iface_all (2) ',
                            '1'
                           );

         UPDATE oe_lines_iface_all
            SET request_id = p_request_id,
                last_updated_by = fnd_global.user_id,
                last_update_login = fnd_global.login_id,
                last_update_date = SYSDATE
          WHERE (order_source_id, orig_sys_document_ref, attribute15) IN (
                    SELECT order_source_id, orig_sys_document_ref,
                           attribute15
                      FROM oe_headers_iface_all
                     WHERE request_id = p_request_id);
      EXCEPTION
         WHEN OTHERS
         THEN
            x_mesg_error :=
                  'Error actualizando '
               || ' registros detalle '
               || 'en la tabla temporal '
               || 'OE_LINES_IFACE_ALL. '
               || SQLERRM;
            RETURN (FALSE);
      END;

      xx_debug_pk.DEBUG (   v_calling_sequence
                         || 'Se actualizaron: '
                         || TO_CHAR (SQL%ROWCOUNT)
                         || ' registros detalle en la tabla '
                         || 'temporal OE_LINES_IFACE_ALL',
                         '1'
                        );
      RETURN (TRUE);
   EXCEPTION
      WHEN OTHERS
      THEN
         x_mesg_error :=
               v_calling_sequence
            || '. Error general '
            || 'obteniendo los datos a procesar. '
            || SQLERRM;
         RETURN (FALSE);
   END get_data;

/*=========================================================================+
|                                                                          |
| Private Function                                                         |
|    update_data                                                           |
|                                                                          |
| Description                                                              |
|    Funcion privada que actualiza los datos.                              |
|                                                                          |
| Parameters                                                               |
|    p_request_id           IN      NUMBER   Id de concurrente.            |
|    p_new_only             IN      VARCHAR2 Procesa solo regs. nuevos     |
|    x_mesg_error           OUT     VARCHAR2 Mensaje de error.             |
|                                                                          |
+=========================================================================*/
   FUNCTION update_data (p_request_id IN NUMBER, p_new_only IN VARCHAR2, x_mesg_error OUT VARCHAR2)
      RETURN BOOLEAN
   IS
-- ---------------------------------------------------------------------------
-- Declaracion de Variables.
-- ---------------------------------------------------------------------------
      v_calling_sequence      VARCHAR2 (2000);
      v_mesg_error            VARCHAR2 (5000);
      l_count_applications    NUMBER;
      v_org_id                NUMBER          := fnd_profile.VALUE ('ORG_ID');
      v_order_source_id       NUMBER;
      v_order_source          VARCHAR2 (20);
      vd_schedule_ship_date   DATE;
      v_inventory_item_id     NUMBER;
      v_inventory_item        VARCHAR2 (240);
      vd_request_date         DATE;
      v_primary_uom           VARCHAR2 (3);

   BEGIN
-- ---------------------------------------------------------------------------
-- Inicializo variables Grales de Ejecucion.
-- ---------------------------------------------------------------------------
      v_calling_sequence := 'XX_OM_KRK_ORDERS_PK.UPDATE_DATA - ';
      xx_debug_pk.DEBUG (g_indent || v_calling_sequence, '1');

-- ---------------------------------------------------------------------------
-- Obtengo Informacion de Order Source necesaria para actualizar Cabecera.
-- ---------------------------------------------------------------------------
      IF xx_om_krk_orders_pk.get_order_source_id IS NOT NULL
      THEN
         v_order_source_id := xx_om_krk_orders_pk.get_order_source_id;
      ELSE
         RETURN (FALSE);
      END IF;

      IF xx_om_krk_orders_pk.get_order_source IS NOT NULL
      THEN
         v_order_source := xx_om_krk_orders_pk.get_order_source;
      ELSE
         RETURN (FALSE);
      END IF;

-- ---------------------------------------------------------------------------
-- Actualizo los datos en la tabla temporal de pedidos cabecera (1).
-- ---------------------------------------------------------------------------
      BEGIN
         UPDATE oe_headers_iface_all tab
            SET tab.order_source_id = v_order_source_id,
                tab.order_source = v_order_source,
                tab.org_id = v_org_id,
                tab.request_date = DECODE(SUBSTR (tab.attribute5, 1, 2), '00', SYSDATE, DECODE(SUBSTR (tab.attribute5, 3, 1), '/', TO_DATE(tab.attribute5, 'DD/MM/YYYY HH24:MI:SS'), TO_DATE (tab.attribute5, 'YYMMDDHH24MISS'))),
                tab.ordered_date = DECODE(SUBSTR (tab.attribute5, 1, 2), '00', SYSDATE, DECODE(SUBSTR (tab.attribute5, 3, 1), '/', TO_DATE(tab.attribute5, 'DD/MM/YYYY HH24:MI:SS'), TO_DATE (tab.attribute5, 'YYMMDDHH24MISS'))),
                tab.ATTRIBUTE19 = TO_CHAR(DECODE(SUBSTR(tab.attribute19, 3, 1), '/', TO_DATE(tab.attribute19, 'DD/MM/YYYY HH24:MI:SS'), DECODE(SUBSTR(tab.attribute19, 5, 1), '/', TO_DATE(tab.attribute19, 'YYYY/MM/DD HH24:MI:SS'), TO_DATE(tab.ATTRIBUTE19, 'YYYYMMDDHH24MISS'))), 'YYYY/MM/DD HH24:MI:SS'), -- SA2-17 EFRE
                (tab.customer_id, 
                 ----tab.order_type_id,
                 tab.customer_name,
                 tab.customer_number,
                 ----tab.salesrep_id,
                 ----tab.payment_term_id,
                 tab.invoice_to_org,
                 tab.ship_from_org_id,
                 tab.ship_from_org,
                 ----tab.transactional_curr_code,
                 ----tab.price_list,
                 tab.invoice_to_org_id,
                 tab.ship_to_org_id,
                 tab.ATTRIBUTE20
                 ) =
                    (SELECT hca.cust_account_id,                --customer_id
                           ----hsu.order_type_id,                   --order_type_id
                           hp.party_name,                       --customer_name
                           hca.account_number,                  --customer_number
                           ----hsu.primary_salesrep_id,             --salesrep_id
                           ----hsu.payment_term_id,                 --payment_term_id
                           hsu.location,                        --invoice_to_org
                           --ott.warehouse_id,                  --ship_from_org_id fgm
                           hsu.warehouse_id,                    --ship_from_org_id
                           HOU.name,                            --ship_from_org
                           ----opl.currency_code,                   --transactional_curr_cod
                           ----opl.NAME,                            --price_list
                           hsu.bill_to_site_use_id,             --invoice_to_org_id
                           hsu.site_use_id,                      --ship_to_org_id
                          to_char(trunc(BOLINF.XX_OM_ARSA_GET_DEL_DAY(hsu.LOCATION, SYSDATE)),'YYYY/MM/DD HH24:MI:SS') -- 11/12/2017 - EFRE
                      FROM hz_cust_acct_sites hcas,
                           hz_cust_site_uses hsu,
                           hz_parties hp,
                           HZ_CUST_ACCOUNTS HCA,
                           --OE_TRANSACTION_TYPES_V OTT,
                           HR_ORGANIZATION_UNITS_V HOU
                           --oe_price_lists_v opl
                      WHERE hp.party_id = hca.party_id
                       AND hcas.cust_account_id = hca.cust_account_id
                       AND HCAS.CUST_ACCT_SITE_ID = HSU.CUST_ACCT_SITE_ID
                       --AND ott.transaction_type_id = hsu.order_type_id
                       AND HOU.ORGANIZATION_ID = HSU.WAREHOUSE_ID
                       --AND hsu.price_list_id = opl.price_list_id
                       AND HSU.SITE_USE_CODE = 'SHIP_TO'
                       AND HCAS.STATUS = 'A'
                       AND HSU.STATUS = 'A'
                       AND HCAS.ECE_TP_LOCATION_CODE = tab.attribute9
                    ),
                last_update_date = SYSDATE,
                last_updated_by = fnd_global.user_id,
                created_by = fnd_global.user_id,
                creation_date = SYSDATE,
                --tab.orig_sys_document_ref = tab.attribute9||tab.orig_sys_document_ref,
                --tab.booked_flag = 'N',
                tab.operation_code = 'CREATE'
          WHERE tab.request_id = p_request_id;

         xx_debug_pk.DEBUG
                       (   v_calling_sequence
                        || 'Se actualizaron: '
                        || TO_CHAR (SQL%ROWCOUNT)
                        || ' registros detalle en la tabla temporal'
                        || ' OE_HEADERS_IFACE_ALL previo a la llamada de la API',
                        '1'
                       );
      EXCEPTION
         WHEN OTHERS
         THEN
            x_mesg_error :=
                  'Error actualizando '
               || 'los datos '
               || 'en la tabla temporal de pedidos cabecera (1) '
               || 'OE_HEADERS_IFACE_ALL. '
               || SQLERRM;
            RETURN (FALSE);
      END;

      xx_debug_pk.DEBUG (   g_indent
                         || v_calling_sequence
                         || '. Se actualizaron: '
                         || TO_CHAR (SQL%ROWCOUNT)
                         || ' registros detalle '
                         || 'en la tabla temporal (1) '
                         || 'OE_HEADERS_IFACE_ALL',
                         '1'
                        );


-- ---------------------------------------------------------------------------------------------------------
-- Actualizo el campo attribute5 de la interface de cabeceras que corresponde al dia y hora de envio (1).
-- ---------------------------------------------------------------------------------------------------------
      BEGIN
         UPDATE oe_headers_iface_all tab
            SET tab.attribute5 = DECODE(SUBSTR (tab.attribute5, 1, 2), '00', TO_CHAR(SYSDATE, 'DD/MM/YYYY HH24:MI:SS'), DECODE(SUBSTR (tab.attribute5, 3, 1), '/', TO_CHAR(TO_DATE(tab.attribute5, 'DD/MM/YYYY HH24:MI:SS'), 'DD/MM/YYYY HH24:MI:SS'), substr(tab.attribute5, 5, 2)||'/'||substr(tab.attribute5, 3, 2)||'/'||'20'||substr(tab.attribute5, 1, 2)||' '||substr(tab.attribute5, 7, 2)||':'||substr(tab.attribute5, 9, 2)))
               ,(tab.order_type_id
                --,tab.salesrep_id
                ,tab.payment_term_id
                ,tab.transactional_curr_code
                ,tab.price_list
                ,tab.price_list_id
                ) = (SELECT NVL(hsu2.ORDER_TYPE_ID, hsu.ORDER_TYPE_ID)      ORDER_TYPE_ID
                          , NVL(hsu2.PAYMENT_TERM_ID, hsu.PAYMENT_TERM_ID)  PAYMENT_TERM_ID -- SA2-407
                          , opl.CURRENCY_CODE
                          , opl.NAME
                          , opl.PRICE_LIST_ID
                       FROM HZ_CUST_SITE_USES hsu
                          , HZ_CUST_SITE_USES hsu2
                          , OE_PRICE_LISTS_V  opl
                          , OE_PRICE_LISTS_V  opl2
                      WHERE hsu.SITE_USE_CODE  = 'BILL_TO'
                        AND hsu2.SITE_USE_CODE = 'SHIP_TO'
                        AND hsu.ORG_ID         = hsu2.ORG_ID
                        AND hsu.PRICE_LIST_ID  = opl.PRICE_LIST_ID(+)
                        AND hsu2.PRICE_LIST_ID = opl2.PRICE_LIST_ID(+)
                        AND hsu.SITE_USE_ID    = tab.invoice_to_org_id
                        AND hsu2.SITE_USE_ID   = tab.ship_to_org_id
                      )
               ,tab.salesrep_id = (SELECT hsu2.primary_salesrep_id
                                   FROM hz_cust_site_uses hsu2
                                   WHERE hsu2.site_use_code = 'SHIP_TO'
                                   AND   hsu2.site_use_id   = tab.ship_to_org_id
                                   AND   hsu2.status = 'A'  -- fgm por error de subquery con mas de una ocurrencia

                                  )
          WHERE request_id = p_request_id
          ;
          ----AND attribute15 = attribute15;
      EXCEPTION
         WHEN OTHERS
         THEN
            x_mesg_error :=
                  'Error actualizando '
               || 'el campo attribute5 '
               || 'en la tabla temporal de pedidos cabecera (1) '
               || 'OE_HEADERS_IFACE_ALL. '
               || SQLERRM;
            RETURN (FALSE);
      END;

      xx_debug_pk.DEBUG (   g_indent
                         || v_calling_sequence
                         || '. Se actualizaron: '
                         || TO_CHAR (SQL%ROWCOUNT)
                         || ' registros del campo attribute5 '
                         || 'en la tabla temporal (1) '
                         || 'OE_HEADERS_IFACE_ALL',
                         '1'
                        );

-- ---------------------------------------------------------------------------------------------------------
-- Actualizo el campo salesrep_id de la interface de cabeceras para BILL_TO si no lo encontro antes para SHIP_TO.
-- ---------------------------------------------------------------------------------------------------------
      BEGIN
        UPDATE oe_headers_iface_all tab
        SET tab.salesrep_id = (SELECT hsu2.primary_salesrep_id
                               FROM hz_cust_site_uses hsu2
                               WHERE hsu2.site_use_code = 'BILL_TO'
                               AND   hsu2.site_use_id   = tab.invoice_to_org_id
                               AND   hsu2.status = 'A'  -- fgm por error de subquery con mas de una ocurrencia
                              )
        WHERE request_id = p_request_id
        AND   tab.salesrep_id IS NULL
        ;

      EXCEPTION
         WHEN OTHERS
         THEN
            x_mesg_error :=
                  'Error actualizando '
               || 'el campo salesrep_id para BILL_TO '
               || 'en la tabla temporal de pedidos cabecera (3) '
               || 'OE_HEADERS_IFACE_ALL. '
               || SQLERRM;
            RETURN (FALSE);
      END;

      xx_debug_pk.DEBUG (   g_indent
                         || v_calling_sequence
                         || '. Se actualizaron: '
                         || TO_CHAR (SQL%ROWCOUNT)
                         || ' registros del campo salesrep_id para BILL_TO '
                         || 'en la tabla temporal (3) '
                         || 'OE_HEADERS_IFACE_ALL',
                         '1'
                        );



-- ---------------------------------------------------------------------------------------------------------
-- Actualizo La lista de precios en cabecera para las que no haya encontrado todavia.
-- ---------------------------------------------------------------------------------------------------------
      BEGIN
         UPDATE oe_headers_iface_all tab
            SET (tab.transactional_curr_code
                ,tab.price_list
                ,tab.price_list_id
                ) = (SELECT opl.currency_code
                           ,opl.name
                           ,opl.price_list_id
                     FROM hz_cust_acct_sites          hcas,
                          hz_cust_acct_sites_all_dfv  hcas_dfv,
                          hz_cust_site_uses           hccu,
                          qp_qualifiers               qpq,
                          qp_list_headers_b           qlh,
                          oe_price_lists_v            opl
                     WHERE hcas.ROWID                 = hcas_dfv.row_id
                     AND hccu.cust_acct_site_id       = hcas.cust_acct_site_id
                     AND hccu.site_use_id             = tab.invoice_to_org_id
                     AND qpq.qualifier_attr_value     = hcas_dfv.xx_ar_canal_sucursal
                     AND qpq.qualifier_context        = 'XX_CUSTOMER_SITE'
                     AND qpq.comparison_operator_code = '='
                     AND Nvl(Trunc(qpq.start_date_active), Trunc(SYSDATE)) <= Trunc(SYSDATE)
                     AND Nvl(Trunc(qpq.end_date_active), Trunc(SYSDATE)) >= Trunc(SYSDATE)
                     AND qpq.list_type_code           = 'PRL'
                     AND qpq.active_flag              = 'Y'
                     AND qlh.list_header_id           = qpq.list_header_id
                     AND Nvl(Trunc(qlh.start_date_active), Trunc(SYSDATE)) <= Trunc(SYSDATE)
                     AND Nvl(Trunc(qlh.end_date_active), Trunc(SYSDATE)) >= Trunc(SYSDATE)
                     AND qlh.active_flag              = 'Y'
                     AND opl.price_list_id            = qpq.list_header_id
                     AND hccu.status = 'A'  -- fgm por error de subquery con mas de una ocurrencia
                    )
          WHERE request_id = p_request_id
          AND tab.price_list_id IS NULL
          ;

      EXCEPTION
         WHEN OTHERS
         THEN
            x_mesg_error :=
                  'Error actualizando '
               || 'Lista de precios '
               || 'en la tabla temporal de pedidos cabecera (1) '
               || 'OE_HEADERS_IFACE_ALL. Verifique parametrizacion de Lista de precios para el cliente. '
               || SQLERRM;
            RETURN (FALSE);
      END;

      xx_debug_pk.DEBUG (   g_indent
                         || v_calling_sequence
                         || '. Se actualizaron: '
                         || TO_CHAR (SQL%ROWCOUNT)
                         || ' registros del campo price_list_id '
                         || 'en la tabla temporal (1) '
                         || 'OE_HEADERS_IFACE_ALL',
                         '1'
                        );


-- ---------------------------------------------------------------------------
-- Actualizo los datos en la tabla temporal de lineas de pedidos (1).
-- ---------------------------------------------------------------------------
      BEGIN
         xx_debug_pk.DEBUG (   v_calling_sequence
                            || 'Entrando a update de Lineas de '
                            || 'Pedidos con request_id: '
                            || p_request_id,
                            '1'
                           );

         UPDATE oe_lines_iface_all tab
            SET tab.order_source_id = v_order_source_id,
                tab.orig_sys_shipment_ref = 1,
                tab.org_id = v_org_id,
                tab.shipment_number = 1,

                --tab.line_number = TO_CHAR(tab.line_number||'.1', '999999999999999999999999999999.9'),
                (tab.inventory_item_id, tab.inventory_item,
                 tab.order_quantity_uom, tab.ATTRIBUTE8) =
                   (SELECT miib.inventory_item_id, miib.description,
                           miib.primary_uom_code, miib.SECONDARY_UOM_CODE
                    from mtl_cross_references mcr,
                         mtl_system_items_b miib,
                         oe_lines_iface_all oli
                    WHERE mcr.cross_reference_type = 'GTIN'
                    and mcr.inventory_item_id = miib.inventory_item_id
                    AND oli.request_id = p_request_id
                    and oli.attribute15 = tab.attribute15
                    AND oli.line_number = tab.line_number
                    and ltrim (mcr.cross_reference, '0') = ltrim (oli.attribute2, '0')
                    and ((mcr.org_independent_flag = 'Y'
                          and miib.organization_id = (select hcsu.warehouse_id                --ship_from_org_id
                                                      from hz_cust_acct_sites hcas,
                                                           hz_cust_site_uses hcsu,
                                                           hz_cust_accounts hca
                                                      where hcas.cust_account_id = hca.cust_account_id
                                                      and hcas.cust_acct_site_id = hcsu.cust_acct_site_id
                                                      and hcsu.site_use_code = 'SHIP_TO'
                                                      and hcsu.status = 'A'  -- fgm por error de subquery con mas de una ocurrencia 
                                                      and hcas.ece_tp_location_code = (select decode (tab.attribute1, 'L', ohia.attribute9, tab.attribute13)
                                                                                       from oe_headers_iface_all ohia
                                                                                       where ohia.request_id = tab.request_id
                                                                                       and ohia.attribute15 = tab.attribute15
                                                                                       and rownum = 1
                                                                                      )
                                                     )
                          --and rownum = 1
                         )
                         or (mcr.org_independent_flag = 'N'
                             AND mcr.organization_id = miib.organization_id
                            )
                        )
                   ),
                (tab.line_type_id, tab.line_type) =
                   (SELECT cab.default_outbound_line_type_id, linea.NAME
                      FROM oe_transaction_types_v cab,
                           oe_transaction_types_v linea,
                           OE_HEADERS_IFACE_ALL OHIA
                     WHERE linea.transaction_type_id = cab.default_outbound_line_type_id
                       AND cab.transaction_type_id = ohia.order_type_id
                       AND ohia.request_id = p_request_id
                       AND ohia.attribute15 = tab.attribute15
                       AND ROWNUM = 1),
                /*tab.schedule_ship_date = (SELECT TO_DATE(ohi.attribute3,'YYYYMMDD')
                                          FROM   oe_headers_iface_all ohi
                                          WHERE  ohi.attribute15 = tab.attribute15
                                          AND    ohi.request_id = p_request_id
                                          AND    ROWNUM = 1
                                         ),*/
                tab.request_date =
                   (SELECT ohi.request_date
                    FROM oe_headers_iface_all ohi
                    WHERE tab.attribute15 = ohi.attribute15
                    AND ohi.request_id = p_request_id),
                tab.attribute13 =
                   (SELECT DECODE (tab.attribute1,
                                   'L', ohia.attribute9,
                                   tab.attribute13
                                  )
                      FROM oe_headers_iface_all ohia
                     WHERE ohia.request_id = tab.request_id
                       AND ohia.attribute15 = tab.attribute15
                       AND ROWNUM = 1),
                --tab.ordered_quantity = tab.attribute4 / NVL(tab.attribute3, 0),
                tab.calculate_price_flag = 'N',
                last_update_date = SYSDATE,
                last_updated_by = fnd_global.user_id,
                created_by = fnd_global.user_id,
                creation_date = SYSDATE,
                tab.operation_code = 'CREATE'
          WHERE tab.request_id = p_request_id;
      EXCEPTION
         WHEN OTHERS
         THEN
            x_mesg_error :=
                  'Error actualizando '
               || 'los datos '
               || 'en la tabla temporal de lineas de pedidos (1) '
               || 'OE_LINES_IFACE_ALL. Verifique el EAM del articulo o el Tipo de Pedido en el maestro de clientes - '
               || SQLERRM;
            RETURN (FALSE);
      END;

      xx_debug_pk.DEBUG (   g_indent
                         || v_calling_sequence
                         || '. Se actualizaron: '
                         || TO_CHAR (SQL%ROWCOUNT)
                         || ' registros detalle '
                         || 'en la tabla temporal (1) '
                         || 'OE_LINES_IFACE_ALL',
                         '1'
                        );


-- -------------------------------------------------------------------------------------------------------------------------------------------------------
-- Actualizo los datos en la tabla temporal de lineas de pedidos para ciertos campos necesario para posteriormente bajar los pedidos a tabla din¿ca(1).
-- -------------------------------------------------------------------------------------------------------------------------------------------------------
      BEGIN
         xx_debug_pk.DEBUG (   v_calling_sequence
                            || 'Entrando a update de Lineas de Pedidos '
                            || 'para bajada a tabla con request_id: '
                            || p_request_id,
                            '1'
                           );

         UPDATE oe_lines_iface_all tab
            SET (----tab.salesrep_id
                ----,tab.payment_term_id
                tab.ship_from_org_id
                ,tab.invoice_to_org_id
                ,tab.ship_to_org_id) =
                   /*(SELECT hsu.primary_salesrep_id,              --salesrep_id
                           hsu.payment_term_id,              --payment_term_id
                           --ott.warehouse_id,              --ship_from_org_id fgm
                           hsu.warehouse_id,                --ship_from_org_id
                           hsu.bill_to_site_use_id,        --invoice_to_org_id
                           hsu.site_use_id
                      FROM ar_addresses_v ad,
                           hz_site_uses_v hsu,
                           hz_cust_accounts hca,
                           oe_transaction_types_v ott
                     --hr_organization_units_v hou
                    WHERE  ad.customer_id = hca.cust_account_id
                       AND ad.address_id = hsu.address_id
                       AND ott.transaction_type_id = hsu.order_type_id
                       --AND hou.organization_id = ott.warehouse_id
                       AND hsu.site_use_code = 'SHIP_TO'
                       AND ad.edi_location = tab.attribute13),*/
                   (SELECT ----hcsu.primary_salesrep_id,              --salesrep_id
                           ----hcsu.payment_term_id,              --payment_term_id
                           --ott.warehouse_id,              --ship_from_org_id fgm
                           hcsu.warehouse_id,                --ship_from_org_id
                           hcsu.bill_to_site_use_id,        --invoice_to_org_id
                           hcsu.site_use_id
                      FROM hz_cust_acct_sites hcas,
                           hz_cust_site_uses hcsu,
                           --ar_addresses_v ad,
                           --hz_site_uses_v hsu,
                           hz_cust_accounts hca
                         --  oe_transaction_types_vl ott
                     --hr_organization_units_v hou
                     WHERE hcas.cust_account_id = hca.cust_account_id
                       AND hcas.cust_acct_site_id = hcsu.cust_acct_site_id
                       --AND ott.transaction_type_id = hcsu.order_type_id
                       --AND hou.organization_id = ott.warehouse_id
                       AND hcsu.site_use_code = 'SHIP_TO'
                       AND hcsu.status = 'A'  -- fgm por error de subquery con mas de una ocurrencia
                       AND hcas.ece_tp_location_code = tab.attribute13),
                tab.ordered_quantity = TRUNC(DECODE(NVL(tab.ATTRIBUTE8, 'Un'), 'BJ'
                                                    , DECODE(NVL(tab.attribute3, 0), 0, tab.ordered_quantity, tab.attribute4)
                                                    , 'Cja'
                                                    , DECODE(NVL(tab.attribute3, 0), 0, tab.ordered_quantity, tab.attribute4)
                                                    , DECODE(NVL(tab.attribute3, 0), 0, tab.ordered_quantity, (tab.attribute4 / tab.attribute3))
                                             ))
          WHERE tab.request_id = p_request_id AND tab.attribute1 = 'L';
      EXCEPTION
         WHEN OTHERS
         THEN
            x_mesg_error :=
                  'Error actualizando '
               || 'los datos '
               || 'en la tabla temporal de lineas de pedidos para bajada a tabla '
               || 'OE_LINES_IFACE_ALL. '
               || SQLERRM;
            RETURN (FALSE);
      END;

      xx_debug_pk.DEBUG (   g_indent
                         || v_calling_sequence
                         || '. Se actualizaron: '
                         || TO_CHAR (SQL%ROWCOUNT)
                         || ' registros detalle para bajada a tabla '
                         || 'en la tabla temporal (1) '
                         || 'OE_LINES_IFACE_ALL',
                         '1'
                        );

-- -------------------------------------------------------------------------------------------------------------------------------------------------------
-- Actualizo los datos en la tabla temporal de lineas de pedidos para ciertos campos necesario para posteriormente bajar los pedidos a tabla din¿ca(1).
-- -------------------------------------------------------------------------------------------------------------------------------------------------------
      BEGIN
         xx_debug_pk.DEBUG
                          (   v_calling_sequence
                           || 'Entrando a update de Lineas de Pedidos para '
                           || 'bajada a tabla con request_id: '
                           || p_request_id,
                           '1'
                          );

         UPDATE oe_lines_iface_all tab
            SET (----tab.salesrep_id
                ----,tab.payment_term_id
                tab.ship_from_org_id
                ,tab.invoice_to_org_id
                ,tab.ship_to_org_id) =
                   /*(SELECT hsu.primary_salesrep_id,              --salesrep_id
                                                   hsu.payment_term_id,
                                                             --payment_term_id

                           --ott.warehouse_id,              --ship_from_org_id fgm
                           hsu.warehouse_id,                --ship_from_org_id
                                            hsu.bill_to_site_use_id,
                                                           --invoice_to_org_id
                           hsu.site_use_id
                      FROM ar_addresses_v ad,
                           hz_site_uses_v hsu,
                           hz_cust_accounts hca,
                           oe_transaction_types_v ott
                     --hr_organization_units_v hou
                    WHERE  ad.customer_id = hca.cust_account_id
                       AND ad.address_id = hsu.address_id
                       AND ott.transaction_type_id = hsu.order_type_id
                       --AND hou.organization_id = ott.warehouse_id
                       AND hsu.site_use_code = 'SHIP_TO'
                       AND ad.edi_location = tab.attribute13),*/
                   (SELECT ----hcsu.primary_salesrep_id,              --salesrep_id
                           ----hcsu.payment_term_id,              --payment_term_id
                           --ott.warehouse_id,              --ship_from_org_id fgm
                           hcsu.warehouse_id,                --ship_from_org_id
                           hcsu.bill_to_site_use_id,        --invoice_to_org_id
                           hcsu.site_use_id
                      FROM hz_cust_acct_sites hcas,
                           hz_cust_site_uses hcsu,
                           --ar_addresses_v ad,
                           --hz_site_uses_v hsu,
                           hz_cust_accounts hca
                         --  oe_transaction_types_vl ott
                     --hr_organization_units_v hou
                     WHERE hcas.cust_account_id = hca.cust_account_id
                       AND hcas.cust_acct_site_id = hcsu.cust_acct_site_id
                       --AND ott.transaction_type_id = hcsu.order_type_id
                       --AND hou.organization_id = ott.warehouse_id
                       AND hcsu.site_use_code = 'SHIP_TO'
                       AND hcsu.status = 'A'  -- fgm por error de subquery con mas de una ocurrencia
                       AND hcas.ece_tp_location_code = tab.attribute13),
                tab.attribute3 =
                   NVL ((SELECT oliab.attribute3
                           FROM oe_lines_iface_all oliab
                          WHERE oliab.request_id = tab.request_id
                            AND oliab.attribute15 = tab.attribute15
                            AND oliab.attribute2 =
                                              tab.attribute2
                                                            --EAN del Articulo
                            AND oliab.attribute1 = 'L'),
                        tab.attribute3
                       )
          WHERE tab.request_id = p_request_id AND tab.attribute1 = 'S';
      EXCEPTION
         WHEN OTHERS
         THEN
            x_mesg_error :=
                  'Error actualizando '
               || 'los datos '
               || 'en la tabla temporal de lineas de pedidos para bajada a tabla '
               || 'OE_LINES_IFACE_ALL. '
               || SQLERRM;
            RETURN (FALSE);
      END;

      xx_debug_pk.DEBUG (   g_indent
                         || v_calling_sequence
                         || '. Se actualizaron: '
                         || TO_CHAR (SQL%ROWCOUNT)
                         || ' registros detalle para bajada a tabla '
                         || 'en la tabla temporal (1) '
                         || 'OE_LINES_IFACE_ALL',
                         '1'
                        );

      BEGIN
        UPDATE oe_lines_iface_all tab
        SET (tab.salesrep_id
            ,tab.payment_term_id
            ,tab.price_list_id
            ,tab.price_list
            ) = (SELECT ohia.salesrep_id
                       ,ohia.payment_term_id
                       ,ohia.price_list_id
                       ,ohia.price_list
                 FROM oe_headers_iface_all ohia
                 WHERE ohia.request_id  = tab.request_id
                 AND   ohia.attribute15 = tab.attribute15
                )
        WHERE tab.request_id = p_request_id
        ;

      EXCEPTION
         WHEN OTHERS
         THEN
            x_mesg_error :=
                  'Error actualizando '
               || 'los datos de direccion de facturacion'
               || 'en la tabla temporal de lineas de pedidos para bajada a tabla '
               || 'OE_LINES_IFACE_ALL. '
               || SQLERRM;
            RETURN (FALSE);
      END;

      xx_debug_pk.DEBUG (   g_indent
                         || v_calling_sequence
                         || '. Se actualizaron: '
                         || TO_CHAR (SQL%ROWCOUNT)
                         || ' registros detalle para bajada a tabla '
                         || 'en la tabla temporal (3) '
                         || 'OE_LINES_IFACE_ALL',
                         '1'
                        );

-- ----------------------------------------------------------------------------------------
-- Actualizo el campo promise_date en la tabla temporal de lineas de pedidos (1).
-- ----------------------------------------------------------------------------------------
      BEGIN
         xx_debug_pk.DEBUG
                          (   v_calling_sequence
                           || 'Entrando a update del campo promise_date de '
                           || 'Lineas de Pedidos con request_id: '
                           || p_request_id,
                           '1'
                          );

         UPDATE oe_lines_iface_all olia
            SET promise_date =
                   (SELECT DECODE (ohia.attribute2,
                                   NULL, TO_DATE (ohia.attribute3, 'YYYYMMDD'),
                                   TO_DATE (ohia.attribute2,
                                            'YYYYMMDD HH24:MI'
                                           )
                                  )
                      FROM oe_headers_iface_all ohia
                     WHERE olia.attribute15 = ohia.attribute15
                       AND ohia.request_id = p_request_id)
          WHERE olia.promise_date IS NULL AND olia.request_id = p_request_id;
      EXCEPTION
         WHEN OTHERS
         THEN
            x_mesg_error :=
                  'Error actualizando '
               || 'el campo promise_date'
               || 'en la tabla temporal de lineas de pedidos (1) '
               || 'OE_LINES_IFACE_ALL. '
               || SQLERRM;
            RETURN (FALSE);
      END;

      xx_debug_pk.DEBUG (   g_indent
                         || v_calling_sequence
                         || '. Se actualizaron: '
                         || TO_CHAR (SQL%ROWCOUNT)
                         || ' registros del campo promise_date '
                         || 'en la tabla temporal (1) '
                         || 'OE_LINES_IFACE_ALL',
                         '1'
                        );

-- ----------------------------------------------------------------------------------------
-- Actualizo los datos del Split de lineas en la tabla temporal de lineas de pedidos (1).
-- ----------------------------------------------------------------------------------------
      BEGIN
         xx_debug_pk.DEBUG (   v_calling_sequence
                            || 'Entrando a update de Lineas de Pedidos '
                            || 'de Split con request_id: '
                            || p_request_id,
                            '1'
                           );

         UPDATE oe_lines_iface_all olia
            SET olia.orig_sys_line_ref =
                   NVL ((SELECT oliab.orig_sys_line_ref
                           FROM oe_lines_iface_all oliab
                          WHERE oliab.request_id = olia.request_id
                            AND oliab.attribute15 = olia.attribute15
                            AND oliab.attribute2 =
                                             olia.attribute2
                                                            --EAN del Articulo
                            AND oliab.attribute1 = 'L'),
                        olia.orig_sys_line_ref
                       ),
                olia.orig_sys_shipment_ref =
                   NVL ((SELECT oliab.orig_sys_shipment_ref
                           FROM oe_lines_iface_all oliab
                          WHERE oliab.request_id = olia.request_id
                            AND oliab.attribute15 = olia.attribute15
                            AND oliab.attribute2 =
                                             olia.attribute2
                                                            --EAN del Articulo
                            AND oliab.attribute1 = 'L'),
                        olia.orig_sys_shipment_ref
                       ),
                olia.line_number =
                   (SELECT DECODE (olia.attribute12,
                                   olia.ordered_quantity, oliab.line_number,
                                   TO_CHAR (REPLACE (oliab.line_number,
                                                     '.1',
                                                     '.2'
                                                    ),
                                            '999999999999999999999999999999.9'
                                           )
                                  )
                      FROM oe_lines_iface_all oliab
                     WHERE oliab.request_id = olia.request_id
                       AND oliab.attribute15 = olia.attribute15
                       AND oliab.attribute2 =
                                             olia.attribute2
                                                            --EAN del Articulo
                       AND oliab.attribute1 = 'L'),
                olia.shipment_number =
                   NVL ((SELECT oliab.shipment_number
                           FROM oe_lines_iface_all oliab
                          WHERE oliab.request_id = olia.request_id
                            AND oliab.attribute15 = olia.attribute15
                            AND oliab.attribute2 =
                                             olia.attribute2
                                                            --EAN del Articulo
                            AND oliab.attribute1 = 'L'),
                        olia.shipment_number
                       ),
                olia.calculate_price_flag =
                   NVL ((SELECT oliab.calculate_price_flag
                           FROM oe_lines_iface_all oliab
                          WHERE oliab.request_id = olia.request_id
                            AND oliab.attribute15 = olia.attribute15
                            AND oliab.attribute2 =
                                             olia.attribute2
                                                            --EAN del Articulo
                            AND oliab.attribute1 = 'L'),
                        olia.calculate_price_flag
                       ),
                olia.unit_selling_price =
                   NVL ((SELECT oliab.unit_selling_price
                           FROM oe_lines_iface_all oliab
                          WHERE oliab.request_id = olia.request_id
                            AND oliab.attribute15 = olia.attribute15
                            AND oliab.attribute2 =
                                             olia.attribute2
                                                            --EAN del Articulo
                            AND oliab.attribute1 = 'L'),
                        olia.unit_selling_price
                       ),
                olia.unit_list_price =
                   NVL ((SELECT oliab.unit_list_price
                           FROM oe_lines_iface_all oliab
                          WHERE oliab.request_id = olia.request_id
                            AND oliab.attribute15 = olia.attribute15
                            AND oliab.attribute2 =
                                             olia.attribute2
                                                            --EAN del Articulo
                            AND oliab.attribute1 = 'L'),
                        olia.unit_list_price
                       ),
                olia.inventory_item_id =
                   NVL ((SELECT oliab.inventory_item_id
                           FROM oe_lines_iface_all oliab
                          WHERE oliab.request_id = olia.request_id
                            AND oliab.attribute15 = olia.attribute15
                            AND oliab.attribute2 =
                                             olia.attribute2
                                                            --EAN del Articulo
                            AND oliab.attribute1 = 'L'),
                        olia.inventory_item_id
                       ),
                olia.inventory_item =
                   NVL ((SELECT oliab.inventory_item
                           FROM oe_lines_iface_all oliab
                          WHERE oliab.request_id = olia.request_id
                            AND oliab.attribute15 = olia.attribute15
                            AND oliab.attribute2 =
                                             olia.attribute2
                                                            --EAN del Articulo
                            AND oliab.attribute1 = 'L'),
                        olia.inventory_item
                       ),
                olia.order_quantity_uom =
                   NVL ((SELECT oliab.order_quantity_uom
                           FROM oe_lines_iface_all oliab
                          WHERE oliab.request_id = olia.request_id
                            AND oliab.attribute15 = olia.attribute15
                            AND oliab.attribute2 =
                                             olia.attribute2
                                                            --EAN del Articulo
                            AND oliab.attribute1 = 'L'),
                        olia.order_quantity_uom
                       )
                        /*,olia.ordered_quantity = NVL((SELECT oliab.ordered_quantity / NVL(oliab.attribute3, 0)
                                                   FROM oe_lines_iface_all oliab
                                                  WHERE oliab.request_id = olia.request_id
                                                    AND oliab.attribute15 = olia.attribute15
                                                    AND oliab.attribute2 = olia.attribute2 --EAN del Articulo
                                                    AND oliab.attribute1 = 'L'), olia.ordered_quantity)           */
         ,
                (olia.salesrep_id, olia.payment_term_id,
                 olia.ship_from_org_id, olia.invoice_to_org_id,
                 olia.ship_to_org_id) =
                   (SELECT hsu.primary_salesrep_id,              --salesrep_id
                                                   hsu.payment_term_id,
                                                             --payment_term_id

                           --ott.warehouse_id,              --ship_from_org_id fgm
                           hsu.warehouse_id,                --ship_from_org_id
                                            hsu.bill_to_site_use_id,
                                                           --invoice_to_org_id
                           hsu.site_use_id
                      FROM ar_addresses_v ad,
                           hz_site_uses_v hsu,
                           hz_cust_accounts hca,
                           oe_transaction_types_v ott
                     WHERE ad.customer_id = hca.cust_account_id
                       AND ad.address_id = hsu.address_id
                       AND ott.transaction_type_id = hsu.order_type_id
                       AND hsu.site_use_code = 'SHIP_TO'
                       AND ad.edi_location = olia.attribute13)
          WHERE olia.request_id = p_request_id AND olia.attribute1 = 'S';
      EXCEPTION
         WHEN OTHERS
         THEN
            x_mesg_error :=
                  'Error actualizando '
               || 'los datos de Split '
               || 'en la tabla temporal de lineas de pedidos (1) '
               || 'OE_LINES_IFACE_ALL. '
               || SQLERRM;
            RETURN (FALSE);
      END;

      xx_debug_pk.DEBUG (   g_indent
                         || v_calling_sequence
                         || '. Se actualizaron: '
                         || TO_CHAR (SQL%ROWCOUNT)
                         || ' registros detalle de Split '
                         || 'en la tabla temporal (1) '
                         || 'OE_LINES_IFACE_ALL',
                         '1'
                        );

 -- -------------------------------------------------------------------------------------------------------------------------------------------------------
 -- Actualizo los datos en la tabla temporal de lineas de pedidos para ciertos campos necesario para posteriormente bajar los pedidos a tabla din¿ca(1).
 -- -------------------------------------------------------------------------------------------------------------------------------------------------------
/* BEGIN
   xx_debug_pk.debug(v_calling_sequence||'Entrando a update de Lineas de Pedidos para bajada a tabla con request_id: '||p_request_id,'1');


   UPDATE oe_lines_iface_all tab
      SET tab.ordered_quantity = tab.ordered_quantity / NVL(tab.attribute3, 0)
    WHERE tab.request_id = p_request_id
      AND tab.attribute1 = 'S';

    EXCEPTION
      WHEN OTHERS
       THEN
     x_mesg_error :=
            'Error actualizando '
         || 'los datos '
         || 'en la tabla temporal de lineas de pedidos para bajada a tabla ----BRAIAN---- SPLITTTTTTTTTTTTTTT (1) '
         || 'OE_LINES_IFACE_ALL. '
         || SQLERRM;
     RETURN (FALSE);
   END;
      xx_debug_pk.debug(g_indent                                   ||
                 v_calling_sequence                         ||
                 '. Se actualizaron: '                      ||
                 TO_CHAR(SQL%ROWCOUNT)                      ||
                 ' registros detalle para bajada a tabla '                      ||
                 'en la tabla temporal (1) '                ||
                 'OE_LINES_IFACE_ALL'
                 ,'1'
                  );
 */
   -- ----------------------------------------------------------------------------------------
   -- Actualizo el precio unitario en el attribute3.
   -- ----------------------------------------------------------------------------------------
      BEGIN
         xx_debug_pk.DEBUG
                       (   v_calling_sequence
                        || 'Entrando a update de Lineas al campo de '
                        || 'attribute12 y ordered_quantity con request_id: '
                        || p_request_id,
                        '1'
                       );

         UPDATE oe_lines_iface_all olia
            SET olia.attribute12 =
                   NVL
                      ((SELECT TO_NUMBER
                                  (REPLACE
                                      (TO_CHAR
                                              (  oliab.attribute12
                                               / oliab.attribute3,
                                               '99999999999999999999999999.99'
                                              ),
                                       ' ',
                                       ''
                                      )
                                  )
                          FROM oe_lines_iface_all oliab
                         WHERE oliab.request_id = olia.request_id
                           AND oliab.attribute15 = olia.attribute15
                           AND oliab.attribute2 =
                                             olia.attribute2
                                                            --EAN del Articulo
                           AND oliab.attribute1 = 'S'),
                       olia.ordered_quantity
                      ),
                olia.ordered_quantity =
                   NVL
                      ((SELECT TO_NUMBER
                                  (REPLACE
                                      (TO_CHAR
                                              (  oliab.ordered_quantity
                                               / oliab.attribute3,
                                               '99999999999999999999999999.99'
                                              ),
                                       ' ',
                                       ''
                                      )
                                  )
                          FROM oe_lines_iface_all oliab
                         WHERE oliab.request_id = olia.request_id
                           AND oliab.attribute15 = olia.attribute15
                           AND oliab.attribute2 =
                                             olia.attribute2
                                                            --EAN del Articulo
                           AND oliab.attribute1 = 'S'),
                       olia.ordered_quantity
                      )
          WHERE olia.request_id = p_request_id AND olia.attribute1 = 'S';
      EXCEPTION
         WHEN OTHERS
         THEN
            x_mesg_error :=
                  'Error actualizando '
               || 'los campos attribute12 y ordered_quantity '
               || 'en la tabla temporal de lineas de pedidos (1) '
               || 'OE_LINES_IFACE_ALL. '
               || SQLERRM;
            RETURN (FALSE);
      END;

      xx_debug_pk.DEBUG (   g_indent
                         || v_calling_sequence
                         || '. Se actualizaron: '
                         || TO_CHAR (SQL%ROWCOUNT)
                         || ' registros detalle de Split '
                         || 'en la tabla temporal (1) '
                         || 'OE_LINES_IFACE_ALL',
                         '1'
                        );

-- ----------------------------------------------------------------------------------------
-- Actualizo la cantidad pedida en la tabla temporal de lineas de pedidos (1) con el Split.
-- ----------------------------------------------------------------------------------------
      BEGIN
         xx_debug_pk.DEBUG (   v_calling_sequence
                            || 'Entrando a update de Lineas al campo '
                            || 'de cantidad pedida con request_id: '
                            || p_request_id,
                            '1'
                           );

         UPDATE oe_lines_iface_all olia
            SET olia.ordered_quantity =
                   NVL ((SELECT DECODE (oliab.attribute12,
                                        oliab.ordered_quantity, oliab.ordered_quantity,
                                          oliab.attribute12
                                        - oliab.ordered_quantity
                                       )
                           FROM oe_lines_iface_all oliab
                          WHERE oliab.request_id = olia.request_id
                            AND oliab.attribute15 = olia.attribute15
                            AND oliab.attribute2 =
                                             olia.attribute2
                                                            --EAN del Articulo
                            AND oliab.attribute1 = 'S'),
                        olia.ordered_quantity
                       )
          WHERE olia.request_id = p_request_id AND olia.attribute1 = 'L';
      EXCEPTION
         WHEN OTHERS
         THEN
            x_mesg_error :=
                  'Error actualizando '
               || 'el campo ordered_quantity '
               || 'en la tabla temporal de lineas de pedidos (1) '
               || 'OE_LINES_IFACE_ALL. '
               || SQLERRM;
            RETURN (FALSE);
      END;

      xx_debug_pk.DEBUG (   g_indent
                         || v_calling_sequence
                         || '. Se actualizaron: '
                         || TO_CHAR (SQL%ROWCOUNT)
                         || ' registros detalle de Split '
                         || 'en la tabla temporal (1) '
                         || 'OE_LINES_IFACE_ALL',
                         '1'
                        );

-- ----------------------------------------------------------------------------------------
-- Actualizo el precio unitario en el attribute3.
-- ----------------------------------------------------------------------------------------
      BEGIN
         xx_debug_pk.DEBUG (   v_calling_sequence
                            || 'Entrando a update de Lineas al campo '
                            || 'de attribute3 con request_id: '
                            || p_request_id,
                            '1'
                           );

         UPDATE oe_lines_iface_all olia
            SET olia.attribute6 = DECODE(NVL(olia.unit_selling_price,0),
                                  0,
                                  ((olia.attribute4 / olia.ordered_quantity) * olia.unit_list_price),
                                  ((olia.attribute4 / olia.ordered_quantity) * olia.unit_selling_price))
          WHERE olia.request_id = p_request_id;
      EXCEPTION
         WHEN OTHERS
         THEN
            x_mesg_error :=
                  'Error actualizando '
               || 'el campo attribute3 '
               || 'en la tabla temporal de lineas de pedidos (1) '
               || 'OE_LINES_IFACE_ALL. '
               || SQLERRM;
            RETURN (FALSE);
      END;

      xx_debug_pk.DEBUG (   g_indent
                         || v_calling_sequence
                         || '. Se actualizaron: '
                         || TO_CHAR (SQL%ROWCOUNT)
                         || ' registros del campo attribute3 '
                         || 'en la tabla temporal (1) '
                         || 'OE_LINES_IFACE_ALL',
                         '1'
                        );


-- ----------------------------------------------------------------------------------------
-- Actualizo por verificacion de inventory_item_status_code.
-- ----------------------------------------------------------------------------------------
      BEGIN
         xx_debug_pk.DEBUG (   v_calling_sequence
                            || 'Actualizo por verificacion de inventory_item_status_code '
                            || p_request_id,
                            '1'
                           );

         UPDATE oe_lines_iface_all olia
            SET olia.request_id = NULL
          WHERE olia.request_id = p_request_id
          AND EXISTS (SELECT 1
                      FROM mtl_system_items_b msi
                      WHERE msi.inventory_item_id = olia.inventory_item_id
                      AND   msi.organization_id   = olia.ship_from_org_id
                      AND   msi.INVENTORY_ITEM_STATUS_CODE = 'No Pedido'
                     )
          ;
      EXCEPTION
         WHEN OTHERS
         THEN
            x_mesg_error :=
                  'Actualizo por verificacion de inventory_item_status_code '
               || 'en la tabla temporal de lineas de pedidos (1) '
               || 'OE_LINES_IFACE_ALL. '
               || SQLERRM;
            RETURN (FALSE);
      END;


      BEGIN
         UPDATE OE_HEADERS_IFACE_ALL OEH
            SET OEH.BOOKED_FLAG = 'Y'
          WHERE OEH.REQUEST_ID = p_request_id
            AND EXISTS (SELECT 1 
                          FROM OE_TRANSACTION_TYPES SOT
                         WHERE SOT.TRANSACTION_TYPE_ID = OEH.ORDER_TYPE_ID
                           AND SOT.ORG_ID              = OEH.ORG_ID
                           AND SOT.ATTRIBUTE13         = 'Y');

      EXCEPTION
      WHEN OTHERS THEN
         x_mesg_error :=
               'Actualizando el campo BOOKED_FLAG '
            || 'en la tabla temporal de cabecera de pedidos '
            || 'OE_HEADERS_IFACE_ALL. '
            || SQLERRM;
         RETURN (FALSE);      
      END;

      BEGIN
         INSERT INTO OE_ACTIONS_IFACE_ALL 
                   ( ORDER_SOURCE_ID
                   , ORIG_SYS_DOCUMENT_REF
                   , ORG_ID
                   , OPERATION_CODE
                   , SOLD_TO_ORG_ID
                   )
              SELECT OEH.ORDER_SOURCE_ID
                   , OEH.ORIG_SYS_DOCUMENT_REF
                   , OEH.ORG_ID
                   , 'BOOK_ORDER'
                   , OEH.SOLD_TO_ORG_ID  
                FROM OE_HEADERS_IFACE_ALL OEH
               WHERE OEH.BOOKED_FLAG = 'Y'
                 AND OEH.REQUEST_ID  = p_request_id;

      EXCEPTION
      WHEN OTHERS THEN
         x_mesg_error :=
               'Insertando un registro con la accion  BOOK_ORDER '
            || 'en la tabla temporal de acciones de pedidos '
            || 'OE_ACTIONS_IFACE_ALL. '
            || SQLERRM;
         RETURN (FALSE);      
      END;

      BEGIN                                                      -- CDI SA2-188
         INSERT INTO  XX_OM_KRKP_EXCLUSIONS_TMP 
               SELECT ORDER_SOURCE_ID
                    , ORIG_SYS_DOCUMENT_REF
                    , ORIG_SYS_LINE_REF
                    , ORIG_SYS_SHIPMENT_REF
                    , ORG_ID
                    , LINE_NUMBER
                    , SHIPMENT_NUMBER
                    , LINE_TYPE_ID
                    , LINE_TYPE
                    , INVENTORY_ITEM_ID
                    , INVENTORY_ITEM
                    , PROMISE_DATE
                    , ORDERED_QUANTITY
                    , ORDER_QUANTITY_UOM
                    , SHIP_FROM_ORG_ID
                    , SHIP_TO_ORG_ID
                    , INVOICE_TO_ORG_ID
                    , PRICE_LIST_ID
                    , PRICE_LIST
                    , UNIT_LIST_PRICE
                    , UNIT_SELLING_PRICE
                    , CALCULATE_PRICE_FLAG
                    , PAYMENT_TERM_ID
                    , SALESREP_ID
                    , ATTRIBUTE1
                    , ATTRIBUTE2
                    , ATTRIBUTE3
                    , ATTRIBUTE4
                    , ATTRIBUTE6
                    , ATTRIBUTE8
                    , ATTRIBUTE13
                    , ATTRIBUTE15
                    , REQUEST_ID
                    , OPERATION_CODE
                    , REQUEST_DATE
                 FROM OE_LINES_IFACE_ALL OEL
                WHERE OEL.ORG_ID = 1727
                  AND OEL.SHIP_FROM_ORG_ID IN (SELECT HRO.ORGANIZATION_ID 
                                                 FROM HR_ORGANIZATION_INFORMATION HRO 
                                                    , GL_SETS_OF_BOOKS BOK
                                                WHERE HRO.ORG_INFORMATION_CONTEXT = 'Accounting Information' 
                                                  AND HRO.ORG_INFORMATION1        = BOK.SET_OF_BOOKS_ID
                                                  AND BOK.SHORT_NAME LIKE 'ARSA')
                  AND REQUEST_ID = p_request_id 
                  AND EXISTS (SELECT 1 
                                FROM HZ_CUST_SITE_USES HZU
                                   , HZ_CUST_ACCT_SITES HZA
                                   , FND_LOOKUP_VALUES FND
                               WHERE HZU.SITE_USE_ID        = OEL.INVOICE_TO_ORG_ID
                                 AND HZA.CUST_ACCT_SITE_ID  = HZU.CUST_ACCT_SITE_ID
                                 AND FND.LOOKUP_TYPE        = 'XX_OM_KRKP_EXCLUSION'
                                 AND FND.LANGUAGE           = 'ESA'
                                 AND FND.START_DATE_ACTIVE <= SYSDATE
                                 AND (FND.END_DATE_ACTIVE   > SYSDATE 
                                    OR FND.END_DATE_ACTIVE IS NULL)
                                 AND FND.LOOKUP_CODE        = OEL.INVENTORY_ITEM_ID|| '-'|| HZA.CUST_ACCOUNT_ID);


      EXCEPTION
      WHEN OTHERS THEN
         x_mesg_error :=
               'Insertando registros en la tabla backup de exclusiones '
            || 'XX_OM_KRKP_EXCLUSIONS_TMP. '
            || SQLERRM;      

         RETURN(FALSE);
      END;


      BEGIN
         DELETE FROM OE_LINES_IFACE_ALL OEL
               WHERE OEL.ORG_ID = 1727
                 AND OEL.SHIP_FROM_ORG_ID IN (SELECT HRO.ORGANIZATION_ID 
                                                FROM HR_ORGANIZATION_INFORMATION HRO 
                                                   , GL_SETS_OF_BOOKS BOK
                                               WHERE HRO.ORG_INFORMATION_CONTEXT = 'Accounting Information' 
                                                 AND HRO.ORG_INFORMATION1        = BOK.SET_OF_BOOKS_ID
                                                 AND BOK.SHORT_NAME LIKE 'ARSA')
                 AND REQUEST_ID = p_request_id 
                 AND EXISTS (SELECT 1 
                               FROM HZ_CUST_SITE_USES HZU
                                  , HZ_CUST_ACCT_SITES HZA
                                  , FND_LOOKUP_VALUES FND
                              WHERE HZU.SITE_USE_ID        = OEL.INVOICE_TO_ORG_ID
                                AND HZA.CUST_ACCT_SITE_ID  = HZU.CUST_ACCT_SITE_ID
                                AND FND.LOOKUP_TYPE        = 'XX_OM_KRKP_EXCLUSION'
                                AND FND.LANGUAGE           = 'ESA'
                                AND FND.START_DATE_ACTIVE <= SYSDATE
                                AND (FND.END_DATE_ACTIVE   > SYSDATE 
                                   OR FND.END_DATE_ACTIVE IS NULL)
                                AND FND.LOOKUP_CODE        = OEL.INVENTORY_ITEM_ID|| '-'|| HZA.CUST_ACCOUNT_ID);

      EXCEPTION
      WHEN OTHERS THEN
         x_mesg_error :=
               'Eliminando registros en la tabla de lineas de interface '
            || 'por configuracion de exclusiones. '
            || 'OE_LINES_IFACE_ALL. '
            || SQLERRM;      

         RETURN(FALSE);
      END;

      xx_debug_pk.DEBUG (   g_indent
                         || v_calling_sequence
                         || '. Se actualizaron: '
                         || TO_CHAR (SQL%ROWCOUNT)
                         || ' registros del campo request_id '
                         || 'por verificacion de inventory_item_status_code'
                         || 'OE_LINES_IFACE_ALL',
                         '1'
                        );


      RETURN (TRUE);
   EXCEPTION
      WHEN OTHERS
      THEN
         x_mesg_error :=
               v_calling_sequence
            || '. Error general '
            || 'actualizando los datos. '
            || SQLERRM;
         RETURN (FALSE);
   END update_data;

/*=========================================================================+
|                                                                          |
| Private Function                                                         |
|    update_errors                                                         |
|                                                                          |
| Description                                                              |
|    Funcion privada que actualiza los errores.                            |
|                                                                          |
| Parameters                                                               |
|    p_request_id IN      NUMBER   Id de concurrente.                      |
|    x_mesg_error OUT     VARCHAR2 Mensaje de error.                       |
|                                                                          |
+=========================================================================*/
   FUNCTION update_errors (p_request_id IN NUMBER, x_mesg_error OUT VARCHAR2)
      RETURN BOOLEAN
   IS
-- ---------------------------------------------------------------------------
-- Declaracion de Variables.
-- ---------------------------------------------------------------------------
      v_calling_sequence   VARCHAR2 (2000);
      v_dummy_value        VARCHAR2 (1);
      v_stmt               VARCHAR2 (32000);
   BEGIN
-- ---------------------------------------------------------------------------
-- Inicializo variables Grales de Ejecucion.
-- ---------------------------------------------------------------------------
      v_calling_sequence := 'XX_OM_KRK_ORDERS_PK.UPDATE_ERRORS - ';
      v_dummy_value := 'X';
      xx_debug_pk.DEBUG (g_indent || v_calling_sequence, '1');

      BEGIN
         v_stmt :=
               'INSERT INTO OE_PROCESSING_MSGS '
            || '  ( request_id ,entity_code ,entity_ref ,entity_id ,header_id, line_id '
            || '   ,order_source_id ,original_sys_document_ref '
            || '   ,original_sys_document_line_ref ,orig_sys_shipment_ref ,change_sequence '
            || '   ,attribute_code ,creation_date ,created_by ,last_update_date '
            || '   ,last_updated_by ,last_update_login '
            || '   ,program_application_id ,program_id,program_update_date '
            || '   ,process_activity ,notification_flag ,type '
            || '   ,message_source_code ,language '
            || '   ,message_text, transaction_id '
            || '   ) '
            || '   SELECT '
            || '   request_id ,''LINE'' ,NULL ,NULL ,NULL ,NULL '
            || '   ,ORDER_SOURCE_ID ,ORIG_SYS_DOCUMENT_REF '
            || '   ,orig_sys_line_ref, orig_sys_shipment_ref ,change_sequence '
            || '   ,NULL, sysdate, FND_GLOBAL.USER_ID ,sysdate '
            || '   ,FND_GLOBAL.USER_ID ,FND_GLOBAL.CONC_LOGIN_ID '
            -- Se utiliza el Attribute 15 para identificar
            -- un registro de Alta y otro de Baja en el mismo
            -- grupo de procesamiento
            || '   ,660 ,to_number(attribute15) ,NULL '
            || '   ,NULL ,NULL ,''ERROR'' '
            || '   ,''C'' ,USERENV(''LANG'') '
            || '   , ''No se puede derivar la informacion del campo '' '
            || '     || DECODE ( INVENTORY_ITEM_ID '
            || '               , NULL, '', INVENTORY_ITEM_ID'', NULL) '
            || '     || DECODE ( LINE_TYPE_ID '
            || '              , NULL, '', LINE_TYPE_ID'', NULL) '
            || '    || DECODE ( REQUEST_DATE '
            || '              , NULL, '', REQUEST_DATE'', NULL) '
            || '    || DECODE ( OPERATION_CODE '
            || '              , NULL, '', OPERATION_CODE'', NULL) '
            || '    || DECODE ( SHIPMENT_NUMBER '
            || '              , NULL, ''SHIPMENT_NUMBER'', NULL) '
            || '    || DECODE ( SHIP_FROM_ORG_ID '
            || '              , NULL, ''SHIP_FROM_ORG_ID'', NULL) '
            || '   , OE_MSG_ID_S.NEXTVAL '
            || ' FROM OE_LINES_IFACE_ALL h '
            || ' WHERE REQUEST_ID = :P_REQUEST_ID '
            || ' AND (    INVENTORY_ITEM_ID  IS  NULL '
            || '        OR LINE_TYPE_ID      IS  NULL '
            || '        OR REQUEST_DATE      IS  NULL '
            || '        OR OPERATION_CODE    IS  NULL '
            || '        OR SHIPMENT_NUMBER   IS  NULL '
            || '        OR SHIP_FROM_ORG_ID  IS  NULL '                  --fgm
            || '  ) ';

         EXECUTE IMMEDIATE v_stmt
                     USING p_request_id;
      EXCEPTION
         WHEN OTHERS
         THEN
            x_mesg_error :=
                  'Error insertando '
               || 'los errores '
               || 'en la tabla '
               || 'OE_PROCESSING_MSGS. Para Lineas '
               || SQLERRM;
            RETURN (FALSE);
      END;

      xx_debug_pk.DEBUG (   g_indent
                         || v_calling_sequence
                         || '. Se insertaron: '
                         || TO_CHAR (SQL%ROWCOUNT)
                         || ' registros '
                         || 'de los errores '
                         || 'en la tabla '
                         || 'OE_PROCESSING_MSGS. Para Lineas',
                         '1'
                        );

      BEGIN
         v_stmt :=
               ' INSERT INTO OE_PROCESSING_MSGS '
            || ' ( request_id ,entity_code ,entity_ref ,entity_id ,header_id, line_id '
            || ' ,order_source_id ,original_sys_document_ref '
            || ' ,original_sys_document_line_ref ,orig_sys_shipment_ref ,change_sequence '
            || ' ,attribute_code ,creation_date ,created_by ,last_update_date '
            || ' ,last_updated_by ,last_update_login '
            || ' ,program_application_id ,program_id,program_update_date '
            || ' ,process_activity ,notification_flag ,type '
            || ' ,message_source_code ,language '
            || ' ,message_text, transaction_id '
            || ' ) '
            || ' SELECT '
            || ' request_id ,''HEADER'' ,NULL ,NULL ,NULL ,NULL '
            || ' ,order_source_id ,orig_sys_document_ref '
            || ' ,NULL, NULL ,change_sequence '
            || ' ,NULL, sysdate, FND_GLOBAL.USER_ID ,sysdate '
            || ' ,FND_GLOBAL.USER_ID ,FND_GLOBAL.CONC_LOGIN_ID '
            || ' ,660 ,to_number(attribute15) ,NULL '
            || ' ,NULL ,NULL ,''ERROR'' '
            || ' ,''C'' ,USERENV(''LANG'') '
            || ' , SUBSTR(DECODE (SALESREP_ID|| PAYMENT_TERM_ID ||  SHIP_TO_ORG_ID  || INVOICE_TO_ORG_ID || CUSTOMER_ID || ORDER_TYPE_ID || SHIP_FROM_ORG_ID|| ORDER_SOURCE_ID '
            || '             , NULL , ''NO SE PUEDE DERIVAR LA INFORMACION DEL CAMPO'') '
            || ' || DECODE (SALESREP_ID|| PAYMENT_TERM_ID ||  SHIP_TO_ORG_ID  || INVOICE_TO_ORG_ID || CUSTOMER_ID || ORDER_TYPE_ID || SHIP_FROM_ORG_ID '
            || '           , NULL , ''NO SE ENCUENTRA GLN CONFIGURADO PARA ESA SUCURSAL'') '
            || ' || DECODE ( header_ID '
            || '         , NULL, DECODE ( operation_code '
            || ' , ''UPDATE'', '
            || ' '' No se puede realizar una Baja'
            || ' o Actualizacion sin haber '
            || ' procesado el pedido original'' '
            || ' ,  NULL) '
            || '         , NULL), 1, 1900) '
            || ' , OE_MSG_ID_S.NEXTVAL '
            || '   FROM OE_HEADERS_IFACE_ALL h '
            || ' WHERE request_id = :p_request_id '
            || ' AND ( '
            || '     SALESREP_ID       IS NULL '
            || '  OR PAYMENT_TERM_ID   IS  NULL '
            || '  OR SHIP_TO_ORG_ID    IS NULL '
            || '  OR INVOICE_TO_ORG_ID IS NULL '
            || '  OR CUSTOMER_ID       IS NULL '
            || '  OR ORDER_TYPE_ID     IS NULL '
            || '  OR SHIP_FROM_ORG_ID  IS NULL '
            || '  OR (header_ID  IS NULL and operation_code =  ''UPDATE'' ) '
            || ' ) ';

         EXECUTE IMMEDIATE v_stmt
                     USING p_request_id;
      EXCEPTION
         WHEN OTHERS
         THEN
            x_mesg_error :=
                  'Error insertando '
               || 'los errores '
               || 'en la tabla '
               || 'OE_PROCESSING_MSGS. Para Encabezados '
               || SQLERRM;
            RETURN (FALSE);
      END;

      xx_debug_pk.DEBUG (   g_indent
                         || v_calling_sequence
                         || '. Se insertaron: '
                         || TO_CHAR (SQL%ROWCOUNT)
                         || ' registros '
                         || 'de los errores '
                         || 'en la tabla '
                         || 'OE_PROCESSING_MSGS. Para Encabezados',
                         '1'
                        );

      BEGIN
         v_stmt :=
               ' INSERT INTO OE_PROCESSING_MSGS_TL ( '
            || '   Transaction_id '
            || '  ,language '
            || '  ,source_lang '
            || '  ,message_text '
            || '  ,created_by '
            || '  ,creation_date '
            || '  ,last_updated_by '
            || '  ,last_update_date '
            || '  ,last_update_login '
            || ' ) SELECT   pm.transaction_id '
            || '   , l.language_code '
            || '   , l.language_code '
            || '   , SUBSTR(pm.message_text, 1, 1900) '
            || '   , FND_GLOBAL.USER_ID '
            || '   , sysdate '
            || '   , FND_GLOBAL.USER_ID '
            || '   , SYSDATE '
            || '   , decode(pm.message_source_code, '
            || '            ''C'',FND_GLOBAL.CONC_LOGIN_ID, '
            || '           FND_GLOBAL.LOGIN_ID) '
            || '  FROM FND_LANGUAGES      l '
            || '  , OE_PROCESSING_MSGS pm '
            || '   WHERE l.installed_flag IN (''I'',''B'') '
            || ' AND   pm.request_id = :p_request_id ';

         EXECUTE IMMEDIATE v_stmt
                     USING p_request_id;
      EXCEPTION
         WHEN OTHERS
         THEN
            x_mesg_error :=
                  'Error insertando '
               || 'los errores '
               || 'en la tabla '
               || 'OE_PROCESSING_MSGS_TL.'
               || SQLERRM;
            RETURN (FALSE);
      END;

      xx_debug_pk.DEBUG (   g_indent
                         || v_calling_sequence
                         || '. Se insertaron: '
                         || TO_CHAR (SQL%ROWCOUNT)
                         || ' registros '
                         || 'de los errores '
                         || 'en la tabla '
                         || 'OE_PROCESSING_MSGS_TL',
                         '1'
                        );

-- ---------------------------------------------------------------------------
-- Actualizo los errores en la tabla temporal de interface.
-- ---------------------------------------------------------------------------
      BEGIN
         v_stmt :=
               ' update OE_HEADERS_IFACE_ALL XOTI '
            || ' set ERROR_FLAG = ''Y'' '
            || ' ,last_update_date  = SYSDATE '
            || ' ,last_updated_by   = fnd_global.user_id '
            || ' ,last_update_login = fnd_global.login_id '
            || ' where XOTI.REQUEST_ID   = :P_REQUEST_ID '
            || ' and exists (select 1 '
            || '      from   OE_PROCESSING_MSGS PM '
            || '      where  PM.ORDER_SOURCE_ID =  XOTI.ORDER_SOURCE_ID '
            || '        and  PM.original_sys_document_ref = XOTI.ORIG_SYS_DOCUMENT_REF '
            || '        AND  pm.entity_code = ''HEADER'' '
            || '        AND  pm.REQUEST_ID  = XOTI.REQUEST_ID '
            || '        AND  pm.program_id  = to_number(XOTI.attribute15) '
            || '      ) ';

         EXECUTE IMMEDIATE v_stmt
                     USING p_request_id;
      EXCEPTION
         WHEN OTHERS
         THEN
            x_mesg_error :=
                  'Error actualizando '
               || 'los errores '
               || 'en la tabla temporal de interface '
               || 'OE_HEADERS_IFACE_ALL. '
               || SQLERRM;
            RETURN (FALSE);
      END;

      xx_debug_pk.DEBUG (   g_indent
                         || v_calling_sequence
                         || '. Se actualizaron: '
                         || TO_CHAR (SQL%ROWCOUNT)
                         || ' registros '
                         || 'de los errores '
                         || 'en la tabla temporal de interface '
                         || 'OE_HEADERS_IFACE_ALL',
                         '1'
                        );
      xx_debug_pk.DEBUG (g_indent || v_calling_sequence
                         || '. Actualizo lineas ',
                         '1'
                        );

-- ---------------------------------------------------------------------------
-- Actualizo los errores en la tabla temporal de interface.
-- ---------------------------------------------------------------------------
      BEGIN
         v_stmt :=
               ' UPDATE OE_LINES_IFACE_ALL XOTI '
            || ' set ERROR_FLAG = ''Y'' '
            || ' ,last_update_date  = SYSDATE '
            || ' ,last_updated_by   = fnd_global.user_id '
            || ' ,last_update_login = fnd_global.login_id '
            || ' WHERE XOTI.REQUEST_ID   = :P_REQUEST_ID '
            || ' and exists (select 1 '
            || '      from   OE_PROCESSING_MSGS PM '
            || '      where  PM.ORDER_SOURCE_ID =  XOTI.ORDER_SOURCE_ID '
            || '        and  PM.ORIGINAL_SYS_DOCUMENT_REF      = XOTI.ORIG_SYS_DOCUMENT_REF '
            || '        and  PM.ORIGINAL_SYS_DOCUMENT_LINE_REF = XOTI.ORIG_SYS_LINE_REF '
            || '        AND  pm.entity_code = ''LINE'' '
            || '        AND  pm.REQUEST_ID  = XOTI.REQUEST_ID '
            || '        AND  pm.program_id  = to_number(XOTI.attribute15) '
            || '      )';

         EXECUTE IMMEDIATE v_stmt
                     USING p_request_id;
      EXCEPTION
         WHEN OTHERS
         THEN
            x_mesg_error :=
                  'Error actualizando '
               || 'los errores '
               || 'en la tabla temporal de interface '
               || 'OE_LINES_IFACE_ALL. '
               || SQLERRM;
            RETURN (FALSE);
      END;

      xx_debug_pk.DEBUG (   g_indent
                         || v_calling_sequence
                         || '. Se actualizaron: '
                         || TO_CHAR (SQL%ROWCOUNT)
                         || ' registros '
                         || 'de los errores '
                         || 'en la tabla temporal de interface '
                         || 'OE_LINES_IFACE_ALL',
                         '1'
                        );
      RETURN (TRUE);
   EXCEPTION
      WHEN OTHERS
      THEN
         x_mesg_error :=
               v_calling_sequence
            || '. Error general '
            || 'actualizando los errores. '
            || SQLERRM;
         RETURN (FALSE);
   END update_errors;

/*=========================================================================+
|                                                                          |
| Private Function                                                         |
|    update_processed                                                      |
|                                                                          |
| Description                                                              |
|    Funcion privada que actualiza los procesados en la interface.         |
|                                                                          |
| Parameters                                                               |
|    p_request_id  IN      NUMBER   Id de concurrente.                     |
|    p_mesg_error  OUT     VARCHAR2 Mensaje de error.                      |
|                                                                          |
+=========================================================================*/
   FUNCTION delete_processed (p_request_id IN NUMBER, p_mesg_error OUT VARCHAR2)
      RETURN BOOLEAN
   IS
-- ---------------------------------------------------------------------------
-- Declaracion de Variables.
-- ---------------------------------------------------------------------------
      v_calling_sequence   VARCHAR2 (2000);
   BEGIN
-- ---------------------------------------------------------------------------
-- Inicializo variables Grales de Ejecucion.
-- ---------------------------------------------------------------------------
      v_calling_sequence := 'XX_OM_KRK_ORDERS_PK.DELETE_PROCESSED';
      xx_debug_pk.DEBUG (g_indent || v_calling_sequence, '1');

-- ---------------------------------------------------------------------------
-- Elimino de tabla de linea.
-- ---------------------------------------------------------------------------
      BEGIN
         DELETE      oe_lines_iface_all oli
               WHERE oli.request_id = p_request_id
                 AND EXISTS (
                        SELECT 1
                          FROM oe_headers_iface_all ohi
                         WHERE ohi.request_id = p_request_id
                           AND ohi.order_source_id = oli.order_source_id
                           AND ohi.orig_sys_document_ref =
                                                     oli.orig_sys_document_ref
                           AND ohi.attribute15 = oli.attribute15
                           AND ohi.error_flag = 'N');

         --DELETE FROM oe_lines_iface_all oli
         --WHERE oli.request_id IS NULL       * Se comenta para que no borre registros de otras organizaciones que no se procesaron *
         --;

      EXCEPTION
         WHEN OTHERS
         THEN
            p_mesg_error :=
                  'Error eliminando el estado '
               || 'de los datos a Procesado '
               || 'en la tabla de Interface de interface '
               || '(OE_LINES_IFACE_ALL)'
               || SQLERRM;
            RETURN (FALSE);
      END;

      xx_debug_pk.DEBUG
                     (   g_indent
                      || v_calling_sequence
                      || '. Se eliminaron: '
                      || NVL (SQL%ROWCOUNT, 0)
                      || ' registros con el estado de los datos a Procesado '
                      || 'en la tabla de Interface de interface '
                      || '(OE_LINES_IFACE_ALL)',
                      '1'
                     );



-- ---------------------------------------------------------------------------
-- Elimino de tabla de cabecera.
-- ---------------------------------------------------------------------------
      BEGIN
         DELETE      oe_headers_iface_all ohi
               WHERE ohi.request_id = p_request_id AND ohi.error_flag = 'N';
      EXCEPTION
         WHEN OTHERS
         THEN
            p_mesg_error :=
                  'Error eliminando el estado '
               || 'de los datos a Procesado '
               || 'en la tabla de Interface de interface '
               || '(OE_HEADERS_IFACE_ALL)'
               || SQLERRM;
            RETURN (FALSE);
      END;

      xx_debug_pk.DEBUG
                     (   g_indent
                      || v_calling_sequence
                      || '. Se eliminaron: '
                      || NVL (SQL%ROWCOUNT, 0)
                      || ' registros con el estado de los datos a Procesado '
                      || 'en la tabla de Interface de interface '
                      || '(OE_HEADERS_IFACE_ALL)',
                      '1'
                     );
      RETURN (TRUE);
   EXCEPTION
      WHEN OTHERS
      THEN
         p_mesg_error :=
               v_calling_sequence
            || '. Error general '
            || 'eliminando los procesados en la interface. '
            || SQLERRM;
         RETURN (FALSE);
   END delete_processed;

/*=========================================================================+
|                                                                          |
| Private Function                                                         |
|    insert_error                                                          |
|                                                                          |
| Description                                                              |
|    Funcion privada que actualiza los errores.                            |
|                                                                          |
| Parameters                                                               |
|    p_request_id IN      NUMBER   Id de concurrente.                      |
|    x_mesg_error OUT     VARCHAR2 Mensaje de error.                       |
|                                                                          |
+=========================================================================*/
   FUNCTION insert_error (
      p_request_id              IN       NUMBER,
      p_order_source_id         IN       NUMBER,
      p_orig_sys_document_ref   IN       VARCHAR2,
      p_attribute15             IN       VARCHAR2,
      p_message                 IN       VARCHAR2,
      x_mesg_error              OUT      VARCHAR2
   )
      RETURN BOOLEAN
   IS
-- ---------------------------------------------------------------------------
-- Declaracion de Variables.
-- ---------------------------------------------------------------------------
      v_calling_sequence   VARCHAR2 (2000);
      v_dummy_value        VARCHAR2 (1);
      v_stmt               VARCHAR2 (32000);
   BEGIN
-- ---------------------------------------------------------------------------
-- Inicializo variables Grales de Ejecucion.
-- ---------------------------------------------------------------------------
      v_calling_sequence := 'XX_OM_KRK_ORDERS_PK.INSERT_ERROR - ';
      v_dummy_value := 'X';
      xx_debug_pk.DEBUG (g_indent || v_calling_sequence, '1');

      BEGIN
         v_stmt :=
               ' INSERT INTO OE_PROCESSING_MSGS '
            || ' ( request_id ,entity_code ,entity_ref ,entity_id ,header_id, line_id '
            || ' ,order_source_id ,original_sys_document_ref '
            || ' ,original_sys_document_line_ref ,orig_sys_shipment_ref ,change_sequence '
            || ' ,attribute_code ,creation_date ,created_by ,last_update_date '
            || ' ,last_updated_by ,last_update_login '
            || ' ,program_application_id ,program_id,program_update_date '
            || ' ,process_activity ,notification_flag ,type '
            || ' ,message_source_code ,language '
            || ' ,message_text, transaction_id '
            || ' ) '
            || ' select '
            || '  :P_REQUEST_ID ,''HEADER'' ,null ,null ,null ,null '
            || ' ,:p_order_source_id ,:p_orig_sys_document_ref '
            || ' ,NULL, NULL ,NULL '
            || ' ,NULL, sysdate, FND_GLOBAL.USER_ID ,sysdate '
            || ' ,FND_GLOBAL.USER_ID ,FND_GLOBAL.CONC_LOGIN_ID '
            || ' ,660 ,:P_ATTRIBUTE15 ,NULL '
            || ' ,NULL ,NULL ,''ERROR'' '
            || ' ,''C'' ,USERENV(''LANG'') '
            || ' , SUBSTR(:p_message,1, 1900) '
            || ' , OE_MSG_ID_S.NEXTVAL '
            || ' FROM dual';

         EXECUTE IMMEDIATE v_stmt
                     USING p_request_id,
                           p_order_source_id,
                           p_orig_sys_document_ref,
                           p_attribute15,
                           p_message;
      EXCEPTION
         WHEN OTHERS
         THEN
            x_mesg_error :=
                  'Error insertando '
               || 'los errores '
               || 'en la tabla '
               || 'OE_PROCESSING_MSGS. Para Encabezados '
               || SQLERRM;
            xx_debug_pk.DEBUG (g_indent || v_calling_sequence || x_mesg_error,
                               '1'
                              );
            RETURN (FALSE);
      END;

      xx_debug_pk.DEBUG (   g_indent
                         || v_calling_sequence
                         || '. Se insertaron: '
                         || TO_CHAR (SQL%ROWCOUNT)
                         || ' registros '
                         || 'de los errores '
                         || 'en la tabla '
                         || 'OE_PROCESSING_MSGS. Para Encabezados',
                         '1'
                        );

      BEGIN
         v_stmt :=
               ' INSERT INTO OE_PROCESSING_MSGS_TL ( '
            || '    Transaction_id '
            || '   ,language '
            || '   ,source_lang '
            || '   ,message_text '
            || '   ,created_by '
            || '   ,creation_date '
            || '   ,last_updated_by '
            || '   ,last_update_date '
            || '   ,last_update_login '
            || ' ) SELECT   pm.transaction_id '
            || '    , l.language_code '
            || '    , l.language_code '
            || '    , SUBSTR(pm.message_text,1, 1900) '
            || '    , FND_GLOBAL.USER_ID '
            || '    , sysdate '
            || '    , FND_GLOBAL.USER_ID '
            || '    , SYSDATE '
            || '    , decode(pm.message_source_code, '
            || '             ''C'',FND_GLOBAL.CONC_LOGIN_ID, '
            || '            FND_GLOBAL.LOGIN_ID) '
            || ' FROM FND_LANGUAGES      l '
            || '    , OE_PROCESSING_MSGS pm '
            || ' WHERE l.installed_flag IN (''I'',''B'') '
            || ' AND   pm.request_id = :p_request_id '
            || ' AND   pm.order_source_id = :P_ORDER_SOURCE_ID '
            || ' AND   pm.original_sys_document_ref = :P_ORIG_SYS_DOCUMENT_REF '
            || ' AND    not exists ( '
            || ' select 1  '
            || ' from OE_PROCESSING_MSGS_TL pm2 '
            || ' where  pm2.transaction_id = pm.transaction_id '
            || ' )  ';
         xx_debug_pk.DEBUG (g_indent || v_calling_sequence || v_stmt, '1');

         EXECUTE IMMEDIATE v_stmt
                     USING p_request_id,
                           p_order_source_id,
                           p_orig_sys_document_ref;
      EXCEPTION
         WHEN OTHERS
         THEN
            x_mesg_error :=
                  'Error insertando '
               || 'los errores '
               || 'en la tabla '
               || 'OE_PROCESSING_MSGS_TL.'
               || SQLERRM;
            xx_debug_pk.DEBUG (g_indent || v_calling_sequence || x_mesg_error,
                               '1'
                              );
            RETURN (FALSE);
      END;

      xx_debug_pk.DEBUG (   g_indent
                         || v_calling_sequence
                         || '. Se insertaron: '
                         || TO_CHAR (SQL%ROWCOUNT)
                         || ' registros '
                         || 'de los errores '
                         || 'en la tabla '
                         || 'OE_PROCESSING_MSGS_TL',
                         '1'
                        );

-- ---------------------------------------------------------------------------
-- Actualizo los errores en la tabla temporal de interface.
-- ---------------------------------------------------------------------------
      BEGIN
         v_stmt :=
               ' update OE_HEADERS_IFACE_ALL XOTI '
            || ' set ERROR_FLAG = ''Y'' '
            || '  , last_update_date  = SYSDATE '
            || '  , last_updated_by   = fnd_global.user_id '
            || '  , last_update_login = fnd_global.login_id '
            || ' where XOTI.REQUEST_ID   = :P_REQUEST_ID '
            || ' and exists (select 1 '
            || '      from   OE_PROCESSING_MSGS PM '
            || '      where  PM.ORDER_SOURCE_ID =  XOTI.ORDER_SOURCE_ID '
            || '        and  PM.ORIGINAL_SYS_DOCUMENT_REF = XOTI.ORIG_SYS_DOCUMENT_REF '
            -- No importa si el error se produjo a nivel cabecera o linea
            --       ||  '        AND  pm.entity_code = ''HEADER'' '
            || '        AND  pm.request_id  = XOTI.REQUEST_ID '
            || '        AND  pm.program_id  = to_number(XOTI.attribute15) '
            || '      ) ';

         EXECUTE IMMEDIATE v_stmt
                     USING p_request_id;
      EXCEPTION
         WHEN OTHERS
         THEN
            x_mesg_error :=
                  'Error actualizando '
               || 'los errores '
               || 'en la tabla temporal de interface '
               || 'OE_HEADERS_IFACE_ALL. '
               || SQLERRM;
            xx_debug_pk.DEBUG (g_indent || v_calling_sequence || x_mesg_error,
                               '1'
                              );
            RETURN (FALSE);
      END;

      xx_debug_pk.DEBUG (   g_indent
                         || v_calling_sequence
                         || '. Se actualizaron: '
                         || TO_CHAR (SQL%ROWCOUNT)
                         || ' registros '
                         || 'de los errores '
                         || 'en la tabla temporal de interface '
                         || 'OE_HEADERS_IFACE_ALL',
                         '1'
                        );
      RETURN (TRUE);
   EXCEPTION
      WHEN OTHERS
      THEN
         v_calling_sequence := 'XX_OM_KRK_ORDERS_PK.INSERT_ERROR - ';
         xx_debug_pk.DEBUG (g_indent || v_calling_sequence, '1');
         x_mesg_error :=
               v_calling_sequence
            || '. Error general '
            || 'actualizando los errores. '
            || SQLERRM;
         RETURN (FALSE);
   END insert_error;

/*=========================================================================+
|                                                                          |
| Private PROCEDURE                                                        |
|    apply_hold                                                            |
|                                                                          |
| Description                                                              |
|    Funcion privada que procesa los datos.                                |
|                                                                          |
| Parameters                                                               |
|                                                                          |
+=========================================================================*/
   PROCEDURE apply_hold (
      p_header_id    IN       VARCHAR2,
      x_mesg_error   OUT      VARCHAR2,
      x_errores      OUT      NUMBER
   )
   IS
      v_calling_sequence    VARCHAR2 (2000);
      v_mesg_error          VARCHAR2 (2000);
      v_errores             NUMBER                      := 0;
      v_cantidad_errores    NUMBER;
      l_order_tbl           oe_holds_pvt.order_tbl_type;
      l_return_status       VARCHAR2 (5);
      l_msg_count           NUMBER;
      l_msg_data            VARCHAR2 (5000);
      v_order_number        NUMBER;
      v_precios_distintos   NUMBER;
      v_hold_liberado       VARCHAR2 (1);
      v_hold_id             NUMBER
                                  := fnd_profile.VALUE ('XX_KRK_HOLD_PRECIO');
                                                                        --fgm
      v_hold_tolerance       NUMBER
           := TO_NUMBER (NVL (fnd_profile.VALUE ('XX_OM_DIF_APLIC_HOLD'), 0.05));
      v_hold_porc_tolerance  NUMBER
           := TO_NUMBER (NVL (fnd_profile.VALUE ('XX_OM_PORC_APLIC_HOLD'), 0));

   BEGIN
-- ---------------------------------------------------------------------------
-- Inicializo variables Grales de Ejecucion.
-- ---------------------------------------------------------------------------
      v_calling_sequence := 'XX_OM_KRK_ORDERS_PK.APPLY_HOLD - ';

-- ---------------------------------------------------------------------------------------------------
-- Comienzo las validaciones para chequear si esta retenida la cabecera del pedido entrante.
-- ---------------------------------------------------------------------------------------------------
      BEGIN
         BEGIN
            SELECT ooh.header_id
              INTO v_precios_distintos
              FROM oe_order_headers ooh, oe_order_lines ool
             WHERE ooh.header_id = ool.header_id
               --fgm
               --AND ool.unit_selling_price <> NVL(ool.attribute3, ool.unit_selling_price)
               AND (ABS (  ool.unit_selling_price
                        - NVL (TO_NUMBER (ool.attribute3),
                               ool.unit_selling_price
                              )
                       ) > v_hold_tolerance
                    OR ((ABS(ool.unit_selling_price - NVL (TO_NUMBER (ool.attribute3), ool.unit_selling_price)))/ool.unit_selling_price) * 100 > v_hold_porc_tolerance
                    )
               AND ooh.header_id = p_header_id
               AND ROWNUM = 1;
         EXCEPTION
            WHEN NO_DATA_FOUND
            THEN
               NULL;
         END;


         IF v_precios_distintos IS NOT NULL
         THEN
            BEGIN
               SELECT a.released_flag
                 INTO v_hold_liberado
                 FROM (SELECT   hold_entity_id, released_flag, creation_date
                           FROM oe_hold_sources
                          WHERE hold_entity_id = p_header_id
                       ORDER BY creation_date DESC) a
                WHERE ROWNUM = 1;
            EXCEPTION
               WHEN NO_DATA_FOUND
               THEN
                  v_hold_liberado := NULL;
            END;

            IF v_hold_liberado = 'Y' OR v_hold_liberado IS NULL
            THEN
               l_order_tbl (1).header_id := p_header_id;
               oe_holds_pub.apply_holds
                  (p_api_version           => 1.0
                                    /* this parameter is of no significance */
                                                 ,
                   p_init_msg_list         => fnd_api.g_false,
                   p_commit                => fnd_api.g_false,
                   p_validation_level      => fnd_api.g_valid_level_full
                                    /* this parameter is of no significance */
                                                                        ,
                   p_order_tbl             => l_order_tbl,
                   p_hold_id               => v_hold_id,
                   p_hold_until_date       => NULL               --SYSDATE + 1
                                                  ,
                   p_hold_comment          => NULL
            --'Hold API test on ' || to_char(SYSDATE,'DD-MON-YYYY HH24:MI:SS')
                                                  ,
                   x_return_status         => l_return_status,
                   x_msg_count             => l_msg_count,
                   x_msg_data              => l_msg_data
                  );

               IF l_return_status <> fnd_api.g_ret_sts_success
               THEN
                  v_errores := v_errores + 1;
                  x_errores := v_errores;
               END IF;
            ELSE
               x_errores := 0;
            END IF;
         ELSE
            x_errores := 0;
         END IF;
      EXCEPTION
         WHEN OTHERS
         THEN
            x_errores := v_errores + 1;
            x_mesg_error :=
                  'Error '
               || 'aplicando la retencion '
               || 'al header_id: '
               || p_header_id
               || ' correspondiente al numero de orden '
               || v_order_number
               || '. '
               || SQLERRM;
            xx_debug_pk.DEBUG (g_indent || v_calling_sequence || x_mesg_error,
                               '1'
                              );
      END;
   EXCEPTION
      WHEN OTHERS
      THEN
         x_errores := v_errores + 1;
         x_mesg_error :=
               v_calling_sequence
            || 'Error inesperado  - '
            || SUBSTR (SQLERRM, 1, 2000);
         xx_debug_pk.DEBUG (x_mesg_error, 1);
   END apply_hold;

/*=========================================================================+
|                                                                          |
| Private PROCEDURE                                                        |
|    found_orig_sys_document_ref                                           |
|                                                                          |
| Description                                                              |
|    procedimiento privado que encuentra el orig_sys_document_ref repetido.|
|                                                                          |
| Parameters                                                               |
|                                                                          |
+=========================================================================*/
   FUNCTION found_orig_sys_document_ref (
      p_request_id   IN       VARCHAR2,
      x_mesg_error   OUT      VARCHAR2
   )
      RETURN BOOLEAN
   IS
      CURSOR c_headers
      IS
         SELECT        *
                  FROM oe_headers_iface_all
                 WHERE request_id = p_request_id AND error_flag IS NULL
              ORDER BY orig_sys_document_ref, creation_date
         FOR UPDATE OF error_flag;

      v_calling_sequence   VARCHAR2 (2000);
      v_mesg_error         VARCHAR2 (5000);
      v_existe             NUMBER;
      v_stmt               VARCHAR2 (32000);
      v_dummy_value        VARCHAR2 (1);
   BEGIN
-- ---------------------------------------------------------------------------
-- Inicializo variables Grales de Ejecucion.
-- ---------------------------------------------------------------------------
      v_calling_sequence :=
                         'XX_OM_KRK_ORDERS_PK.FOUND_ORIG_SYS_DOCUMENT_REF - ';
      v_dummy_value := 'X';
-- ---------------------------------------------------------------------------
-- Seteo el nivel de debug de acuerdo al parametro.
-- ---------------------------------------------------------------------------
      xx_debug_pk.DEBUG ('Comienza found_orig_sys_document_ref', '1');

      FOR r_header IN c_headers
      LOOP
         xx_debug_pk.DEBUG
                         ('FETCHEO EL CURSOR DE found_orig_sys_document_ref',
                          '1'
                         );

         BEGIN
            v_existe := NULL;

            SELECT 1
            INTO v_existe
            FROM oe_order_headers ooh
                 ,oe_headers_iface_all ohia
            WHERE ooh.cust_po_number = ohia.customer_po_number
            AND   ooh.ship_to_org_id = ohia.ship_to_org_id
            AND ohia.orig_sys_document_ref = r_header.orig_sys_document_ref
            AND ROWNUM = 1;

            v_calling_sequence :=
                   'Orig_sys_document_ref: ' || r_header.orig_sys_document_ref;
         EXCEPTION
            WHEN NO_DATA_FOUND
            THEN
               v_existe := NULL;
         END;

         v_calling_sequence := 'v_existe: ' || v_existe;

         IF v_existe IS NOT NULL
         THEN
            IF NOT insert_error
                     (p_request_id                 => p_request_id,
                      p_order_source_id            => r_header.order_source_id,
                      p_orig_sys_document_ref      => r_header.orig_sys_document_ref,
                      p_attribute15                => r_header.attribute15,
                      p_message                    =>    'El numero del campo OC NUMBER ya esta en uso: '
                                                      || r_header.orig_sys_document_ref,
                      x_mesg_error                 => v_mesg_error
                     )
            THEN
               RETURN (FALSE);
            END IF;
         END IF;
      END LOOP;

      RETURN (TRUE);
   EXCEPTION
      WHEN OTHERS
      THEN
         x_mesg_error :=
               v_calling_sequence
            || 'Error inesperado  - '
            || SUBSTR (SQLERRM, 1, 2000);
         xx_debug_pk.DEBUG (x_mesg_error, 1);
         RETURN (FALSE);
   END found_orig_sys_document_ref;

/*=========================================================================+
|                                                                          |
| Private Function                                                         |
|    process_data                                                          |
|                                                                          |
| Description                                                              |
|    Funcion privada que procesa los datos.                                |
|                                                                          |
| Parameters                                                               |
|    p_request_id            IN      NUMBER   Id de concurrente.           |
|    x_mesg_error            OUT     VARCHAR2 Mensaje de error.            |
|                                                                          |
+=========================================================================*/
   FUNCTION process_data (p_request_id IN NUMBER, x_mesg_error OUT VARCHAR2)
      RETURN BOOLEAN
   IS
      CURSOR c_headers
      IS
         SELECT        *
                  FROM oe_headers_iface_all
                 WHERE request_id = p_request_id AND error_flag IS NULL
              ORDER BY orig_sys_document_ref, creation_date
         FOR UPDATE OF error_flag;

      CURSOR c_lines (p_doc_reference IN VARCHAR2, p_attribute15 IN VARCHAR2)
      IS
         SELECT   *
             FROM (SELECT a.*
                     FROM oe_lines_iface_all a
                    WHERE a.request_id = p_request_id
                      AND a.orig_sys_document_ref = p_doc_reference
                      AND a.attribute15 = p_attribute15
                      AND a.attribute1 = 'L'
                      AND NOT EXISTS (
                             SELECT 1
                               FROM oe_lines_iface_all b
                              WHERE b.request_id = a.request_id
                                AND b.attribute15 = a.attribute15
                                AND b.attribute2 =
                                                a.attribute2
                                                            --EAN del Articulo
                                AND b.attribute1 = 'S'
                                AND b.attribute12 = b.ordered_quantity)
                   UNION
                   SELECT a.*
                     FROM oe_lines_iface_all a
                    WHERE a.request_id = p_request_id
                      AND a.orig_sys_document_ref = p_doc_reference
                      AND a.attribute15 = p_attribute15
                      AND a.attribute1 = 'S') ut
         ORDER BY ut.orig_sys_document_ref, ut.orig_sys_line_ref
--      for update of ERROR_FLAG
      ;

-- ---------------------------------------------------------------------------
-- Declaracion de Variables.
-- ---------------------------------------------------------------------------
      v_calling_sequence             VARCHAR2 (2000);
      v_total_registros              NUMBER (15)                          := 0;
      v_total_error                  NUMBER (15)                          := 0;
      v_attribute3                   NUMBER;
-----------------------------------------
-----------------------------------------
      v_mesg_error                   VARCHAR2 (5000);
      v_errores                      NUMBER;
      l_api_version_number           NUMBER                               := 1;
      l_return_status                VARCHAR2 (2000);
      l_msg_count                    NUMBER;
      l_msg_data                     VARCHAR2 (2000);
      l_msg_index                    NUMBER;
      l_data                         VARCHAR2 (32000);
      l_mesg_error                   VARCHAR2 (32000);
      l_idx                          NUMBER (5);
      e_next_record                  EXCEPTION;
      l_header_rec                   oe_order_pub.header_rec_type;
      l_line_tbl                     oe_order_pub.line_tbl_type;
      l_line_adj_tbl                 oe_order_pub.line_adj_tbl_type;
      l_action_request_tbl           oe_order_pub.request_tbl_type;
      l_header_rec_out               oe_order_pub.header_rec_type;
      l_header_val_rec_out           oe_order_pub.header_val_rec_type;
      l_header_adj_tbl_out           oe_order_pub.header_adj_tbl_type;
      l_header_adj_val_tbl_out       oe_order_pub.header_adj_val_tbl_type;
      l_header_price_att_tbl_out     oe_order_pub.header_price_att_tbl_type;
      l_header_adj_att_tbl_out       oe_order_pub.header_adj_att_tbl_type;
      l_header_adj_assoc_tbl_out     oe_order_pub.header_adj_assoc_tbl_type;
      l_header_scredit_tbl_out       oe_order_pub.header_scredit_tbl_type;
      l_header_scredit_val_tbl_out   oe_order_pub.header_scredit_val_tbl_type;
      l_header_payment_tbl_out       oe_order_pub.header_payment_tbl_type;
      l_header_payment_val_tbl_out   oe_order_pub.header_payment_val_tbl_type;
      l_line_tbl_out                 oe_order_pub.line_tbl_type;
      l_line_val_tbl_out             oe_order_pub.line_val_tbl_type;
      l_line_adj_tbl_out             oe_order_pub.line_adj_tbl_type;
      l_line_adj_val_tbl_out         oe_order_pub.line_adj_val_tbl_type;
      l_line_price_att_tbl_out       oe_order_pub.line_price_att_tbl_type;
      l_line_adj_att_tbl_out         oe_order_pub.line_adj_att_tbl_type;
      l_line_adj_assoc_tbl_out       oe_order_pub.line_adj_assoc_tbl_type;
      l_line_scredit_tbl_out         oe_order_pub.line_scredit_tbl_type;
      l_line_scredit_val_tbl_out     oe_order_pub.line_scredit_val_tbl_type;
      l_line_payment_tbl_out         oe_order_pub.line_payment_tbl_type;
      l_line_payment_val_tbl_out     oe_order_pub.line_payment_val_tbl_type;
      l_lot_serial_tbl_out           oe_order_pub.lot_serial_tbl_type;
      l_lot_serial_val_tbl_out       oe_order_pub.lot_serial_val_tbl_type;
      l_action_request_tbl_out       oe_order_pub.request_tbl_type;
      l_header_rec_old               oe_order_pub.header_rec_type;
      l_header_val_rec_old           oe_order_pub.header_val_rec_type;
      l_header_adj_tbl_old           oe_order_pub.header_adj_tbl_type;
      l_header_adj_val_tbl_old       oe_order_pub.header_adj_val_tbl_type;
      l_header_price_att_tbl_old     oe_order_pub.header_price_att_tbl_type;
      l_header_adj_att_tbl_old       oe_order_pub.header_adj_att_tbl_type;
      l_header_adj_assoc_tbl_old     oe_order_pub.header_adj_assoc_tbl_type;
      l_header_scredit_tbl_old       oe_order_pub.header_scredit_tbl_type;
      l_header_scredit_val_tbl_old   oe_order_pub.header_scredit_val_tbl_type;
      l_header_payment_tbl_old       oe_order_pub.header_payment_tbl_type;
      l_header_payment_val_tbl_old   oe_order_pub.header_payment_val_tbl_type;
      l_line_tbl_old                 oe_order_pub.line_tbl_type;
      l_line_val_tbl_old             oe_order_pub.line_val_tbl_type;
      l_line_adj_tbl_old             oe_order_pub.line_adj_tbl_type;
      l_line_adj_val_tbl_old         oe_order_pub.line_adj_val_tbl_type;
      l_line_price_att_tbl_old       oe_order_pub.line_price_att_tbl_type;
      l_line_adj_att_tbl_old         oe_order_pub.line_adj_att_tbl_type;
      l_line_adj_assoc_tbl_old       oe_order_pub.line_adj_assoc_tbl_type;
      l_line_scredit_tbl_old         oe_order_pub.line_scredit_tbl_type;
      l_line_scredit_val_tbl_old     oe_order_pub.line_scredit_val_tbl_type;
      l_line_payment_tbl_old         oe_order_pub.line_payment_tbl_type;
      l_line_payment_val_tbl_old     oe_order_pub.line_payment_val_tbl_type;
      l_lot_serial_tbl_old           oe_order_pub.lot_serial_tbl_type;
      l_lot_serial_val_tbl_old       oe_order_pub.lot_serial_val_tbl_type;
      v_aux                          NUMBER;
   BEGIN
-- ---------------------------------------------------------------------------
-- Inicializo variables Grales de Ejecucion.
-- ---------------------------------------------------------------------------
      v_calling_sequence := 'XX_OM_KRK_ORDERS_PK.PROCESS_DATA - ';
      xx_debug_pk.DEBUG (g_indent || v_calling_sequence, '1');
-- ---------------------------------------------------------------------------
-- Inserto el tipo de retencion en las interface.
-- ---------------------------------------------------------------------------
      v_total_registros := 0;

      IF NOT found_orig_sys_document_ref (p_request_id      => p_request_id,
                                          x_mesg_error      => v_mesg_error
                                         )
      THEN
         RETURN (FALSE);
      END IF;

      xx_debug_pk.DEBUG (   g_indent
                         || v_calling_sequence
                         || 'Cantidad de registros'
                         || v_aux,
                         '1'
                        );
      xx_debug_pk.DEBUG (   g_indent
                         || v_calling_sequence
                         || 'Comienzo a recorrer los registros de la interfaz',
                         '1'
                        );

      FOR r_header IN c_headers
      LOOP
         BEGIN
            --xx_debug_pk.debug('COMIENZO CABEZERA'
              --                ,  '1'
                --              );
            SAVEPOINT s_registro;
            xx_debug_pk.DEBUG (   g_indent
                               || v_calling_sequence
                               || 'Cantidad de registros de cabecera'
                               || c_headers%ROWCOUNT,
                               '1'
                              );
            v_total_error := 0;
            xx_debug_pk.DEBUG (   g_indent
                               || v_calling_sequence
                               || 'Incializo el registro de cabecera',
                               '1'
                              );
            xx_debug_pk.DEBUG (   g_indent
                               || v_calling_sequence
                               || 'Numero Contrato: '
                               || r_header.orig_sys_document_ref
                              );
            xx_debug_pk.DEBUG (   g_indent
                               || v_calling_sequence
                               || 'OPERATION: '
                               || r_header.operation_code
                              );
            oe_msg_pub.initialize;
            l_line_tbl := oe_order_pub.g_miss_line_tbl;
                                             -- inicializo la tabla en memoria

            IF (r_header.operation_code = 'UPDATE')
            THEN
               xx_debug_pk.DEBUG
                                (   g_indent
                                 || v_calling_sequence
                                 || 'Busco la orden actual para actualizar: '
                                 || r_header.header_id
                                );

               oe_order_pub.get_order
                    (p_api_version_number          => 1.0,
                     p_init_msg_list               => fnd_api.g_true,
                     p_return_values               => fnd_api.g_false,
                     x_return_status               => l_return_status,
                     x_msg_count                   => l_msg_count,
                     x_msg_data                    => l_msg_data,
                     p_header_id                   => r_header.header_id,
                     p_header                      => fnd_api.g_miss_char,
                     x_header_rec                  => l_header_rec_old,
                     x_header_val_rec              => l_header_val_rec_old,
                     x_header_adj_tbl              => l_header_adj_tbl_old,
                     x_header_adj_val_tbl          => l_header_adj_val_tbl_old,
                     x_header_price_att_tbl        => l_header_price_att_tbl_old,
                     x_header_adj_att_tbl          => l_header_adj_att_tbl_old,
                     x_header_adj_assoc_tbl        => l_header_adj_assoc_tbl_old,
                     x_header_scredit_tbl          => l_header_scredit_tbl_old,
                     x_header_scredit_val_tbl      => l_header_scredit_val_tbl_old,
                     x_header_payment_tbl          => l_header_payment_tbl_old,
                     x_header_payment_val_tbl      => l_header_payment_val_tbl_old,
                     x_line_tbl                    => l_line_tbl_old,
                     x_line_val_tbl                => l_line_val_tbl_old,
                     x_line_adj_tbl                => l_line_adj_tbl_old,
                     x_line_adj_val_tbl            => l_line_adj_val_tbl_old,
                     x_line_price_att_tbl          => l_line_price_att_tbl_old,
                     x_line_adj_att_tbl            => l_line_adj_att_tbl_old,
                     x_line_adj_assoc_tbl          => l_line_adj_assoc_tbl_old,
                     x_line_scredit_tbl            => l_line_scredit_tbl_old,
                     x_line_scredit_val_tbl        => l_line_scredit_val_tbl_old,
                     x_line_payment_tbl            => l_line_payment_tbl_old,
                     x_line_payment_val_tbl        => l_line_payment_val_tbl_old,
                     x_lot_serial_tbl              => l_lot_serial_tbl_old,
                     x_lot_serial_val_tbl          => l_lot_serial_val_tbl_old
                    );

               IF (l_return_status != fnd_api.g_ret_sts_success)
               THEN
                  l_mesg_error := NULL;

                  FOR i IN 1 .. l_msg_count
                  LOOP
                     oe_msg_pub.get (p_msg_index          => i,
                                     p_encoded            => fnd_api.g_false,
                                     p_data               => l_data,
                                     p_msg_index_out      => l_msg_index
                                    );
                     xx_debug_pk.DEBUG (   g_indent
                                        || v_calling_sequence
                                        || 'Message is: '
                                        || SUBSTR (l_data, 1, 1900)
                                       );
                     xx_debug_pk.DEBUG (   g_indent
                                        || v_calling_sequence
                                        || 'Message index is: '
                                        || l_msg_index
                                       );
                     l_mesg_error := l_mesg_error || SUBSTR (l_data, 1, 1900);
                  END LOOP;

                  RAISE e_next_record;
               END IF;
            END IF;

-- ---------------------------------------------------------------------
-- Blanqueo el Registro de encabezado
-- ---------------------------------------------------------------------
            IF (r_header.operation_code = 'UPDATE')
            THEN
               l_header_rec := l_header_rec_old;
            ELSE
               l_header_rec := oe_order_pub.g_miss_header_rec;
               l_header_rec.orig_sys_document_ref :=
                                               r_header.orig_sys_document_ref;
               l_header_rec.org_id := r_header.org_id;
               --l_header_rec.order_number            := r_header.order_number;
               --l_header_rec.cust_po_number := r_header.order_number;
               l_header_rec.cust_po_number := r_header.customer_po_number;
               l_header_rec.operation := r_header.operation_code;
               l_header_rec.order_type_id := r_header.order_type_id;
               l_header_rec.sold_to_org_id := r_header.customer_id;
               l_header_rec.price_list_id  := r_header.price_list_id;
               l_header_rec.transactional_curr_code :=
                                             r_header.transactional_curr_code;

               IF r_header.header_id IS NOT NULL
               THEN
                  l_header_rec.header_id := r_header.header_id;
               END IF;

               l_header_rec.salesrep_id := r_header.salesrep_id;
               l_header_rec.payment_term_id := r_header.payment_term_id;
               l_header_rec.ship_to_org_id := r_header.ship_to_org_id;
               l_header_rec.invoice_to_org_id := r_header.invoice_to_org_id;
               l_header_rec.ship_from_org_id := r_header.ship_from_org_id;
               l_header_rec.order_source_id := r_header.order_source_id;
               l_header_rec.booked_flag := r_header.booked_flag;
               --IF TRUNC(TO_DATE(l_header_rec.attribute5, 'DD/MM/YYYY HH24:MI:SS')) <> TRUNC(TO_DATE(r_header.attribute2, 'YYYYMMDD HH24MISS')) THEN
               IF substr(r_header.ATTRIBUTE2, 3, 2)||substr(r_header.ATTRIBUTE2, 5, 2)||substr(r_header.ATTRIBUTE2, 7, 2) <> SubStr(r_header.attribute5, 9,2)||SubStr(r_header.attribute5, 4,2)||SubStr(r_header.attribute5, 1,2) THEN
                 SELECT
                 substr(r_header.ATTRIBUTE2, 1, 4)||'/'||substr(r_header.ATTRIBUTE2, 5, 2)||'/'||substr(r_header.ATTRIBUTE2, 7, 2)||' '||Decode(substr(r_header.ATTRIBUTE2, 9, 2), NULL, '00', substr(r_header.ATTRIBUTE2, 9, 2))||':'||Decode(substr(r_header.ATTRIBUTE2, 11, 2), NULL, '00', substr(r_header.ATTRIBUTE2, 11, 2))||':00'
                 INTO l_header_rec.attribute10
                 FROM dual;

               ELSE
                 l_header_rec.attribute10 := NULL;
               END IF;
               l_header_rec.ordered_date := r_header.ordered_date;
               l_header_rec.ATTRIBUTE19 := r_header.ATTRIBUTE19;
               l_header_rec.ATTRIBUTE20 := r_header.ATTRIBUTE20; -- 11/12/2017 - EFRE
               -- 07/10/2026 - Observaciones del archivo (pos. 287-342) -> SHIPPING_INSTRUCTIONS.
               -- Solo se informa si viene dato, para no alterar el default de los pedidos sin observaciones.
               IF r_header.shipping_instructions IS NOT NULL
               THEN
                  l_header_rec.shipping_instructions := r_header.shipping_instructions;
               END IF;


               BEGIN
                  SELECT hcasa.attribute14
                    INTO l_header_rec.attribute7
                    FROM hz_cust_site_uses_all hcsua,
                         hz_cust_acct_sites_all hcasa
                   WHERE hcsua.cust_acct_site_id = hcasa.cust_acct_site_id(+)
                     AND hcsua.site_use_id = r_header.invoice_to_org_id;
               EXCEPTION
                  WHEN NO_DATA_FOUND
                  THEN
                     NULL;
               END;
            END IF;

            xx_debug_pk.DEBUG (   g_indent
                               || v_calling_sequence
                               || 'header_id: '
                               || l_header_rec.header_id
                               || 'cust_po_number : '
                               || l_header_rec.cust_po_number
                               || 'orig_sys_document_ref: '
                               || l_header_rec.orig_sys_document_ref
                               || 'operation: '
                               || l_header_rec.operation
                              );
            l_action_request_tbl(1)              := oe_order_pub.g_miss_request_rec;
            --l_action_request_tbl(1).request_type := oe_globals.g_book_order;
            --l_action_request_tbl(1).entity_code  := oe_globals.g_entity_header;
            l_idx := 0;
            xx_debug_pk.DEBUG
                             (   g_indent
                              || v_calling_sequence
                              || '. Comienzo a recorrer los registros de lineas',
                              '1'
                             );

            FOR r_line IN c_lines (r_header.orig_sys_document_ref,
                                   r_header.attribute15
                                  )
            LOOP
               xx_debug_pk.DEBUG (   g_indent
                                  || v_calling_sequence
                                  || 'Line OPERATION: '
                                  || r_line.operation_code
                                 );
               xx_debug_pk.DEBUG (   g_indent
                                  || v_calling_sequence
                                  || 'Line OPERATION: '
                                  || r_line.operation_code
                                 );
               xx_debug_pk.DEBUG (   g_indent
                                  || v_calling_sequence
                                  || ' INVENTORY_ITEM_ID: '
                                  || r_line.inventory_item_id
                                 );
               xx_debug_pk.DEBUG (   g_indent
                                  || v_calling_sequence
                                  || ' SHIP_FROM_ORG_ID: '
                                  || r_header.ship_from_org_id
                                 );
               xx_debug_pk.DEBUG (   g_indent
                                  || v_calling_sequence
                                  || ' ORDER_QUANTITY_UOM: '
                                  || r_line.order_quantity_uom
                                 );
               xx_debug_pk.DEBUG (   g_indent
                                  || v_calling_sequence
                                  || ' ORDERED_QUANTITY: '
                                  || r_line.ordered_quantity
                                 );
               l_idx := l_idx + 1;
               l_line_tbl (l_idx) := oe_order_pub.g_miss_line_rec;

               IF r_line.line_id IS NOT NULL
               THEN
-- --------------------------------------------------------------
-- Obtener el registro actual
-- --------------------------------------------------------------
                  l_line_tbl (l_idx).line_id := r_line.line_id;

                  FOR i IN l_line_tbl_old.FIRST .. l_line_tbl_old.LAST
                  LOOP
                     -- Busco la linea que corresponde y reseteo todos los datos
                     IF (r_line.line_id = l_line_tbl_old (i).line_id)
                     THEN
                        xx_debug_pk.DEBUG (   g_indent
                                           || v_calling_sequence
                                           || 'Line Num is: '
                                           || l_line_tbl_old (i).line_number
                                           || 'Line Id is: '
                                           || l_line_tbl_old (i).line_id
                                           || 'Index is: '
                                           || i
                                          );
                        l_line_tbl (l_idx) := l_line_tbl_old (i);
                        EXIT;
                     END IF;
                  END LOOP;
               ELSE
                  l_line_tbl (l_idx).org_id := r_line.org_id;
                  l_line_tbl (l_idx).orig_sys_document_ref :=
                                                 r_line.orig_sys_document_ref;
                  l_line_tbl (l_idx).orig_sys_line_ref :=
                                                     r_line.orig_sys_line_ref;
                  l_line_tbl (l_idx).orig_sys_shipment_ref :=
                                                 r_line.orig_sys_shipment_ref;
                  l_line_tbl (l_idx).line_number := r_line.line_number;
                  l_line_tbl (l_idx).shipment_number :=
                                                       r_line.shipment_number;
                  l_line_tbl (l_idx).inventory_item_id :=
                                                     r_line.inventory_item_id;
                  l_line_tbl (l_idx).ship_from_org_id :=
                                                    r_header.ship_from_org_id;
                  l_line_tbl (l_idx).line_type_id := r_line.line_type_id;
                  l_line_tbl (l_idx).tax_code :=
                                             xx_om_hidro_trx_pkg.g_vat_tax_fc;
                  l_line_tbl (l_idx).order_source_id :=
                                                       r_line.order_source_id;
                  -- El atributo 11 es la Planta.
                  l_line_tbl (l_idx).attribute11 := r_line.attribute11;
               END IF;

               v_attribute3 :=
                  TO_NUMBER (TO_CHAR (r_line.attribute6, '999999999999.99999'));

               l_line_tbl (l_idx).operation := r_line.operation_code;
               l_line_tbl (l_idx).ordered_quantity := r_line.ordered_quantity;
               l_line_tbl (l_idx).order_quantity_uom :=
                                                     r_line.order_quantity_uom;
               --l_line_tbl(l_idx).request_date          := r_line.request_date;
               l_line_tbl (l_idx).attribute4 := r_header.attribute5;
               l_line_tbl (l_idx).schedule_ship_date := NULL;
                                                        --r_line.request_date;
               l_line_tbl (l_idx).promise_date := r_line.promise_date;

               l_line_tbl (l_idx).calculate_price_flag := 'Y';
                                                --r_line.calculate_price_flag;
               l_line_tbl (l_idx).unit_list_price := r_line.unit_list_price;
               l_line_tbl (l_idx).price_list_id  := r_line.price_list_id;
               l_line_tbl (l_idx).unit_selling_price := NULL;
                                                  --r_line.unit_selling_price;
               l_line_tbl (l_idx).attribute3 := v_attribute3;
                              --r_line.attribute6;--r_line.unit_selling_price;
               l_line_tbl (l_idx).change_reason := r_line.change_reason;
               l_line_tbl (l_idx).change_comments := r_line.change_comments;
               l_line_tbl (l_idx).salesrep_id := r_line.salesrep_id;
               l_line_tbl (l_idx).payment_term_id := r_line.payment_term_id;
               l_line_tbl (l_idx).ship_from_org_id := r_line.ship_from_org_id;
               l_line_tbl (l_idx).invoice_to_org_id := r_line.invoice_to_org_id;
               l_line_tbl (l_idx).ship_to_org_id := r_line.ship_to_org_id;
               xx_debug_pk.DEBUG (   g_indent
                                  || v_calling_sequence
                                  || 'header_id: '
                                  || l_line_tbl (l_idx).header_id
                                 );
               xx_debug_pk.DEBUG (   g_indent
                                  || v_calling_sequence
                                  || 'line_id: '
                                  || l_line_tbl (l_idx).line_id
                                 );
               xx_debug_pk.DEBUG (   g_indent
                                  || v_calling_sequence
                                  || 'orig_sys_document_ref: '
                                  || l_header_rec.orig_sys_document_ref
                                 );
               xx_debug_pk.DEBUG (   g_indent
                                  || v_calling_sequence
                                  || 'operation: '
                                  || l_line_tbl (l_idx).operation
                                 );
               xx_debug_pk.DEBUG (   g_indent
                                  || v_calling_sequence
                                  || 'line_number'
                                  || l_line_tbl (l_idx).line_number
                                 );
               xx_debug_pk.DEBUG (   g_indent
                                  || v_calling_sequence
                                  || 'change_reason'
                                  || l_line_tbl (l_idx).change_reason
                                 );
               xx_debug_pk.DEBUG (   g_indent
                                  || v_calling_sequence
                                  || 'change_comments'
                                  || l_line_tbl (l_idx).change_comments
                                 );
            END LOOP;

-------------------------------------------------------------------------------------------
-- API OE_Order_PUB.Process_Order que crea la cabecera y las lineas de la orden de venta --
-------------------------------------------------------------------------------------------
            xx_debug_pk.DEBUG (   g_indent
                               || v_calling_sequence
                               || '. Llamo a la API oe_order_pub.process_order',
                               '1'
                              );

            xx_debug_pk.DEBUG('Paso booked 1 = '||l_header_rec.booked_flag);

            oe_order_pub.process_order
                    (p_api_version_number          => l_api_version_number,
                     p_header_rec                  => l_header_rec,
                     p_line_tbl                    => l_line_tbl,
                     p_line_adj_tbl                => l_line_adj_tbl,
                     p_action_request_tbl          => l_action_request_tbl,
                     x_header_rec                  => l_header_rec_out,
                     x_header_val_rec              => l_header_val_rec_out,
                     x_header_adj_tbl              => l_header_adj_tbl_out,
                     x_header_adj_val_tbl          => l_header_adj_val_tbl_out,
                     x_header_price_att_tbl        => l_header_price_att_tbl_out,
                     x_header_adj_att_tbl          => l_header_adj_att_tbl_out,
                     x_header_adj_assoc_tbl        => l_header_adj_assoc_tbl_out,
                     x_header_scredit_tbl          => l_header_scredit_tbl_out,
                     x_header_scredit_val_tbl      => l_header_scredit_val_tbl_out,
                     x_line_tbl                    => l_line_tbl_out,
                     x_line_val_tbl                => l_line_val_tbl_out,
                     x_line_adj_tbl                => l_line_adj_tbl_out,
                     x_line_adj_val_tbl            => l_line_adj_val_tbl_out,
                     x_line_price_att_tbl          => l_line_price_att_tbl_out,
                     x_line_adj_att_tbl            => l_line_adj_att_tbl_out,
                     x_line_adj_assoc_tbl          => l_line_adj_assoc_tbl_out,
                     x_line_scredit_tbl            => l_line_scredit_tbl_out,
                     x_line_scredit_val_tbl        => l_line_scredit_val_tbl_out,
                     x_lot_serial_tbl              => l_lot_serial_tbl_out,
                     x_lot_serial_val_tbl          => l_lot_serial_val_tbl_out,
                     x_action_request_tbl          => l_action_request_tbl_out,
                     x_return_status               => l_return_status,
                     x_msg_count                   => l_msg_count,
                     x_msg_data                    => l_msg_data
                    );
            xx_debug_pk.DEBUG (   g_indent
                               || v_calling_sequence
                               || 'Process order ret status is: '
                               || l_return_status
                              );
            xx_debug_pk.DEBUG (   g_indent
                               || v_calling_sequence
                               || 'Process order msg data is: '
                               || REPLACE (REPLACE (l_msg_data, CHR (10), ' '),
                                           CHR (0),
                                           ' '
                                          )
                              );
            l_data := NULL;

            IF (l_return_status = fnd_api.g_ret_sts_success)
            THEN
               l_data := 'Procesada con Exito';
               xx_debug_pk.DEBUG (g_indent || v_calling_sequence || 'SUCCESS');
               xx_debug_pk.DEBUG (   g_indent
                                  || v_calling_sequence
                                  || 'Numero Contrato: '
                                  || r_header.orig_sys_document_ref
                                 );
               xx_debug_pk.DEBUG (   g_indent
                                  || v_calling_sequence
                                  || 'Cust PO Number: '
                                  || TO_CHAR (l_header_rec_out.cust_po_number)
                                 );
               xx_debug_pk.DEBUG (   g_indent
                                  || v_calling_sequence
                                  || 'Return status is: '
                                  || l_header_rec_out.return_status
                                 );
               xx_debug_pk.DEBUG (   g_indent
                                  || v_calling_sequence
                                  || 'Header id is: '
                                  || l_header_rec_out.header_id
                                 );
               xx_debug_pk.DEBUG (   g_indent
                                  || v_calling_sequence
                                  || ' order source_id: '
                                  || l_header_rec_out.order_source_id
                                 );

               UPDATE oe_headers_iface_all
                  SET error_flag = 'N',
                      header_id = l_header_rec_out.header_id
                WHERE CURRENT OF c_headers;
            ELSE
               xx_debug_pk.DEBUG (g_indent || v_calling_sequence || 'FAILURE');
               l_mesg_error := NULL;

               FOR i IN 1 .. l_msg_count
               LOOP
                  oe_msg_pub.get (p_msg_index          => i,
                                  p_encoded            => fnd_api.g_false,
                                  p_data               => l_data,
                                  p_msg_index_out      => l_msg_index
                                 );
                  xx_debug_pk.DEBUG (   g_indent
                                     || v_calling_sequence
                                     || 'Message is: '
                                     || SUBSTR (l_data, 1, 1900)
                                    );
                  xx_debug_pk.DEBUG (   g_indent
                                     || v_calling_sequence
                                     || 'Message index is: '
                                     || l_msg_index
                                    );
                  l_mesg_error := l_mesg_error || SUBSTR (l_data, 1, 1900);
               END LOOP;

               RAISE e_next_record;
            END IF;

-- -----------------------------------------------------------------------
-- Sumo Registro Procesado
-- -----------------------------------------------------------------------
            v_total_registros := v_total_registros + 1;
         EXCEPTION
            WHEN e_next_record
            THEN
               v_total_error := v_total_error + 1;
               xx_debug_pk.DEBUG (   g_indent
                                  || v_calling_sequence
                                  || ' Texto Error: '
                                  || l_mesg_error
                                  || '. Fallo en proceso principal'
                                 );
               ROLLBACK TO SAVEPOINT s_registro;

               IF NOT insert_error
                        (p_request_id                 => p_request_id,
                         p_order_source_id            => r_header.order_source_id,
                         p_orig_sys_document_ref      => r_header.orig_sys_document_ref,
                         p_attribute15                => r_header.attribute15,
                         p_message                    => l_mesg_error,
                         x_mesg_error                 => x_mesg_error
                        )
               THEN
                  RETURN (FALSE);
               END IF;

               xx_debug_pk.DEBUG (   g_indent
                                  || v_calling_sequence
                                  || 'continuo con la proxima linea'
                                 );
            WHEN OTHERS
            THEN
               xx_debug_pk.DEBUG (   g_indent
                                  || v_calling_sequence
                                  || 'Codigo Error: '
                                  || SQLCODE
                                  || ', Texto Error: '
                                  || SQLERRM
                                  || '. Fallo en proceso principal'
                                 );
               ROLLBACK TO SAVEPOINT s_registro;
               l_mesg_error := 'Error: ' || SQLERRM;

               IF NOT insert_error
                        (p_request_id                 => p_request_id,
                         p_order_source_id            => r_header.order_source_id,
                         p_orig_sys_document_ref      => r_header.orig_sys_document_ref,
                         p_attribute15                => r_header.attribute15,
                         p_message                    => l_mesg_error,
                         x_mesg_error                 => x_mesg_error
                        )
               THEN
                  RETURN (FALSE);
               END IF;

               xx_debug_pk.DEBUG (   g_indent
                                  || v_calling_sequence
                                  || 'continuo con la proxima linea'
                                 );
         END;
        
        -- moficado por SA2-382 -- 12112019-----------------------------------------
        IF NVL(FND_PROFILE.VALUE('ORG_ID'),1727) != 1727 THEN
         apply_hold
            (p_header_id       => l_header_rec_out.header_id
                            --LLAMO AL PROCEDIMIENTO PARA APLICAR LA RETENCION
                                                            ,
             x_mesg_error      => v_mesg_error,
             x_errores         => v_errores
            );
        END IF;
        --------------------------------------------------------------------------
      END LOOP;

      xx_debug_pk.DEBUG (   g_indent
                         || v_calling_sequence
                         || 'Debug = '
                         || oe_debug_pub.g_debug
                        );
      xx_debug_pk.DEBUG (   g_indent
                         || v_calling_sequence
                         || 'Debug Level = '
                         || TO_CHAR (oe_debug_pub.g_debug_level)
                        );
      xx_debug_pk.DEBUG (   g_indent
                         || v_calling_sequence
                         || 'Debug File = '
                         || oe_debug_pub.g_dir
                         || '/'
                         || oe_debug_pub.g_file
                        );
      xx_debug_pk.DEBUG
                       (   g_indent
                        || v_calling_sequence
                        || '****************************************************'
                       );
      xx_debug_pk.DEBUG (   g_indent
                         || v_calling_sequence
                         || '. Se insertaron: '
                         || v_total_registros
                         || ' registros '
                         || 'de venta en '
                         || 'OE_ORDER_HEADERS',
                         '1'
                        );
      xx_debug_pk.DEBUG (   g_indent
                         || v_calling_sequence
                         || '. Se actualizaron: '
                         || v_total_error
                         || ' registros '
                         || 'con error en la tabla de '
                         || 'interfaz de cobranzsa '
                         || 'oe_iface_headers_all',
                         '1'
                        );
      RETURN (TRUE);
   EXCEPTION
      WHEN OTHERS
      THEN
         x_mesg_error :=
               v_calling_sequence
            || '. Error general '
            || 'procesando los datos. '
            || SQLERRM;
         RETURN (FALSE);
   END process_data;

/*=========================================================================+
|                                                                          |
| Private Function                                                         |
|    process                                                               |
|                                                                          |
| Description                                                              |
|    Funcion privada que procesa los datos.                                |
|                                                                          |
| Parameters                                                               |
|                                                                          |
+=========================================================================*/
   FUNCTION process (
      p_batch_source   IN       VARCHAR2,
      p_order_number   IN       VARCHAR2,
      p_new_only       IN       VARCHAR2,
      p_draft_flag     IN       VARCHAR2 DEFAULT 'N',
      P_DEBUG_FLAG     IN       VARCHAR2 DEFAULT 'N',
      p_debug_mode     IN       VARCHAR2 DEFAULT 'DBMS',
      x_mesg_error     OUT      VARCHAR2
   )
      RETURN BOOLEAN
   IS
      v_calling_sequence   VARCHAR2 (2000);
      v_request_id         NUMBER (15);
      v_mesg_error         VARCHAR2 (5000);
   BEGIN
-- ---------------------------------------------------------------------------
-- Inicializo variables Grales de Ejecucion.
-- ---------------------------------------------------------------------------
      v_calling_sequence := 'XX_OM_KRK_ORDERS_PK.PROCESS - ';
      v_request_id := fnd_global.conc_request_id;

-- ---------------------------------------------------------------------------
-- Seteo el nivel de debug de acuerdo al parametro.
-- ---------------------------------------------------------------------------
      IF p_debug_flag = 'Y'
      THEN
         BEGIN
            xx_debug_pk.force_on (p_output               => p_debug_mode,
                                  p_level                => 1,
                                  p_directory            => NULL,
                                  p_file                 => NULL,
                                  p_other_statement      => NULL,
                                  p_message_length       => 4000
                                 );
         EXCEPTION
            WHEN OTHERS
            THEN
               raise_application_error
                                      (-20000,
                                          'Error al llamar al procedimiento '
                                       || 'XX_DEBUG_PK.FORCE_ON. '
                                       || SQLERRM
                                      );
         END;
      END IF;

      xx_debug_pk.DEBUG (v_calling_sequence, '1');
-- ---------------------------------------------------------------------------
-- Despliego Parametros.
-- ---------------------------------------------------------------------------
      xx_debug_pk.DEBUG (   v_calling_sequence
                         || '. p_batch_source: '
                         || p_batch_source,
                         '1'
                        );
      xx_debug_pk.DEBUG (   v_calling_sequence
                         || '. p_order_number: '
                         || p_order_number,
                         '1'
                        );
      xx_debug_pk.DEBUG (v_calling_sequence || '. p_new_only: ' || p_new_only,
                         '1'
                        );
      xx_debug_pk.DEBUG (   v_calling_sequence
                         || '. p_draft_flag: '
                         || p_draft_flag,
                         '1'
                        );
      xx_debug_pk.DEBUG (   v_calling_sequence
                         || '. p_debug_flag: '
                         || p_debug_flag,
                         '1'
                        );
      xx_debug_pk.DEBUG (   v_calling_sequence
                         || '. p_debug_mode: '
                         || p_debug_mode,
                         '1'
                        );

-- ---------------------------------------------------------------------------
-- Obtengo los datos a procesar.
-- ---------------------------------------------------------------------------
      IF v_mesg_error IS NULL
      THEN
         BEGIN
            IF NOT get_data (p_request_id        => v_request_id,
                             p_source            => p_batch_source,
                             p_order_number      => p_order_number,
                             p_new_only          => p_new_only,
                             x_mesg_error        => v_mesg_error
                            )
            THEN
               NULL;
            END IF;
         EXCEPTION
            WHEN OTHERS
            THEN
               v_mesg_error :=
                    'Error llamando a la funcion ' || 'get_data. ' || SQLERRM;
         END;
      END IF;

-- ---------------------------------------------------------------------------
-- Actualizo los datos en la tabla temporal.
-- ---------------------------------------------------------------------------
      IF v_mesg_error IS NULL
      THEN
         BEGIN
            IF NOT update_data (p_request_id      => v_request_id,
                                p_new_only        => p_new_only,
                                x_mesg_error      => v_mesg_error
                               )
            THEN
               NULL;
            END IF;
         EXCEPTION
            WHEN OTHERS
            THEN
               v_mesg_error :=
                  'Error llamando a la funcion ' || 'UPDATE_DATA. '
                  || SQLERRM;
         END;
      END IF;

-- ---------------------------------------------------------------------------
-- Actualizo los errores en la tabla temporal.
-- ---------------------------------------------------------------------------
      IF v_mesg_error IS NULL
      THEN
         BEGIN
            IF NOT update_errors (p_request_id      => v_request_id,
                                  x_mesg_error      => v_mesg_error
                                 )
            THEN
               NULL;
            END IF;
         EXCEPTION
            WHEN OTHERS
            THEN
               v_mesg_error :=
                     'Error llamando a la funcion '
                  || 'UPDATE_ERRORS. '
                  || SQLERRM;
         END;
      END IF;

-- ---------------------------------------------------------------------------
-- Proceso los datos de la tabla temporal.
-- ---------------------------------------------------------------------------
      IF v_mesg_error IS NULL
      THEN
         BEGIN
            IF NOT process_data (p_request_id      => v_request_id,
                                 x_mesg_error      => v_mesg_error
                                )
            THEN
               NULL;
            END IF;
         EXCEPTION
            WHEN OTHERS
            THEN
               v_mesg_error :=
                  'Error llamando a la funcion ' || 'PROCESS_DATA. '
                  || SQLERRM;
         END;
      END IF;

      IF (p_debug_flag = 'Y')
      THEN
         oe_debug_pub.debug_off;
      END IF;

-- ---------------------------------------------------------------------------
-- Verifico si se produjo un error.
-- ---------------------------------------------------------------------------
      IF v_mesg_error IS NOT NULL AND v_mesg_error != 'NO_DATA_FOUND'
      THEN
         xx_debug_pk.DEBUG (   v_calling_sequence
                            || '. Se produjo un error: '
                            || v_mesg_error,
                            '1'
                           );
         fnd_file.new_line (fnd_file.LOG, 1);
         x_mesg_error := v_mesg_error;
         RETURN (FALSE);
      END IF;

      xx_debug_pk.DEBUG (v_calling_sequence || '. Fin del proceso', '1');
      RETURN TRUE;
   EXCEPTION
      WHEN OTHERS
      THEN
         x_mesg_error :=
               v_calling_sequence
            || 'Error inesperado  - '
            || SUBSTR (SQLERRM, 1, 2000);
         xx_debug_pk.DEBUG (x_mesg_error, 1);
         RETURN FALSE;
   END process;

/*=========================================================================+
|                                                                          |
| Procedure                                                                |
|    mail_error_loader                                                     |
|                                                                          |
| Description                                                              |
|    Procedimiento que llama alerta en caso que falle el loader.           |
|                                                                          |
| Parameters                                                               |
|                            errbuf       OUT NOCOPY  VARCHAR2             |
|                            retcode      OUT NOCOPY  VARCHAR2             |
|                            p_debug_flag IN VARCHAR2                      |
|                            p_debug_mode IN VARCHAR2                      |
|                                                                          |
+=========================================================================*/
   PROCEDURE mail_error_loader (
      errbuf         OUT NOCOPY      VARCHAR2,
      retcode        OUT NOCOPY      VARCHAR2,
      p_debug_flag   IN              VARCHAR2,
      p_debug_mode   IN              VARCHAR2
   )
   IS
      v_calling_sequence   VARCHAR2 (100)
                                := 'XX_OM_KRK_ORDERS_PK.MAIL_ERROR_LOADER - ';
      l_request_id         NUMBER;
      l_application_id     NUMBER;
      l_alert_id           NUMBER;
   BEGIN
      IF p_debug_flag = 'Y'
      THEN
         BEGIN
            xx_debug_pk.force_on (p_output               => p_debug_mode,
                                  p_level                => 1,
                                  p_directory            => NULL,
                                  p_file                 => NULL,
                                  p_other_statement      => NULL,
                                  p_message_length       => 4000
                                 );
         EXCEPTION
            WHEN OTHERS
            THEN
               raise_application_error
                                      (-20000,
                                          'Error al llamar al procedimiento '
                                       || 'XX_DEBUG_PK.FORCE_ON. '
                                       || SQLERRM
                                      );
         END;
      END IF;

      xx_debug_pk.DEBUG (v_calling_sequence, '1');
-- -----------------------------------------------------------------------------------------------------
-- Busco ID de alerta y aplicacion.
-- -----------------------------------------------------------------------------------------------------
      xx_debug_pk.DEBUG (   v_calling_sequence
                         || 'Busco ID de alerta y aplicacion.',
                         '1'
                        );

      SELECT application_id, alert_id
        INTO l_application_id, l_alert_id
        FROM alr_alerts
       WHERE alert_name = 'XX OM Mail Fallo Loader KRK';

-- -----------------------------------------------------------------------------------------------------
-- Ejecucion de alerta.
-- -----------------------------------------------------------------------------------------------------
      xx_debug_pk.DEBUG (v_calling_sequence || 'Ejecucion de alerta.', '1');
      l_request_id :=
         fnd_request.submit_request ('ALR',
                                     'ALECDC',
                                     'XX OM Mail Fallo Loader KRK',
                                     TO_CHAR (SYSDATE, 'DD/MM/YYYY'),
                                     FALSE,
                                     TO_CHAR (l_application_id),
                                     TO_CHAR (l_alert_id),
                                     'P',
                                     CHR (0),
                                     '',
                                     '',
                                     '',
                                     '',
                                     '',
                                     '',
                                     '',
                                     '',
                                     '',
                                     '',
                                     '',
                                     '',
                                     '',
                                     '',
                                     '',
                                     '',
                                     '',
                                     '',
                                     '',
                                     '',
                                     '',
                                     '',
                                     '',
                                     '',
                                     '',
                                     '',
                                     '',
                                     '',
                                     '',
                                     '',
                                     '',
                                     '',
                                     '',
                                     '',
                                     '',
                                     '',
                                     '',
                                     '',
                                     '',
                                     '',
                                     '',
                                     '',
                                     '',
                                     '',
                                     '',
                                     '',
                                     '',
                                     '',
                                     '',
                                     '',
                                     '',
                                     '',
                                     '',
                                     '',
                                     '',
                                     '',
                                     '',
                                     '',
                                     '',
                                     '',
                                     '',
                                     '',
                                     '',
                                     '',
                                     '',
                                     '',
                                     '',
                                     '',
                                     '',
                                     '',
                                     '',
                                     '',
                                     '',
                                     '',
                                     '',
                                     '',
                                     '',
                                     '',
                                     '',
                                     '',
                                     '',
                                     '',
                                     '',
                                     '',
                                     '',
                                     '',
                                     '',
                                     '',
                                     '',
                                     '',
                                     '',
                                     '',
                                     '',
                                     '',
                                     '',
                                     ''
                                    );
      COMMIT;
      xx_debug_pk.DEBUG (   v_calling_sequence
                         || 'l_request_id= '
                         || TO_CHAR (l_request_id),
                         '1'
                        );
   EXCEPTION
      WHEN OTHERS
      THEN
         raise_application_error (-20000,
                                     v_calling_sequence
                                  || 'Error inesperado'
                                  || TO_CHAR (SQLCODE)
                                  || ': '
                                  || SQLERRM
                                 );
   END mail_error_loader;

/*=========================================================================+
|                                                                          |
| Public Function                                                          |
|    get_order_source_id                                                   |
|                                                                          |
| Description                                                              |
|    Obtiene el order_source_id en base al name.                           |
|                                                                          |
| Parameters                                                               |
|                                                                          |
+=========================================================================*/
   FUNCTION get_order_source_id
      RETURN NUMBER
   IS
      l_order_source_id    NUMBER           := NULL;
      v_order_source       VARCHAR2 (20);
      v_mesg_error         VARCHAR2 (5000);
      v_calling_sequence   VARCHAR2 (100)
                              := 'XX_OM_KRK_ORDERS_PK.GET_ORDER_SOURCE_ID - ';
   BEGIN
      SELECT order_source_id
        INTO l_order_source_id
        FROM oe_order_sources
       WHERE NAME = fnd_profile.VALUE ('XX_KRK_ORDER_SOURCE');

      xx_debug_pk.DEBUG
                     (   v_calling_sequence
                      || 'v_order_source_id en funcion get_order_source_id: '
                      || l_order_source_id,
                      '1'
                     );
      RETURN l_order_source_id;
   EXCEPTION
      WHEN OTHERS
      THEN
         v_mesg_error :=
               v_calling_sequence
            || 'Se ha producido un error al intentar obtener Order Source ID - '
            || SUBSTR (SQLERRM, 1, 2000);
         xx_debug_pk.DEBUG (v_mesg_error, 1);
         RETURN NULL;
   END get_order_source_id;

/*=========================================================================+
|                                                                          |
| Public Function                                                          |
|    get_order_source                                                      |
|                                                                          |
| Description                                                              |
|    Obtiene el order_source en base al name.                              |
|                                                                          |
| Parameters                                                               |
|                                                                          |
+=========================================================================*/
   FUNCTION get_order_source
      RETURN VARCHAR2
   IS
      v_order_source       VARCHAR2 (50)    := NULL;
      v_mesg_error         VARCHAR2 (5000);
      v_calling_sequence   VARCHAR2 (100)
                                 := 'XX_OM_KRK_ORDERS_PK.GET_ORDER_SOURCE - ';
   BEGIN
      xx_debug_pk.DEBUG (   v_calling_sequence
                         || 'v_order_source en funcion get_order_source: '
                         || v_order_source,
                         '1'
                        );
      v_order_source := fnd_profile.VALUE ('XX_KRK_ORDER_SOURCE');
      RETURN v_order_source;
   EXCEPTION
      WHEN OTHERS
      THEN
         v_mesg_error :=
               v_calling_sequence
            || 'Se ha producido un error al intentar obtener Order Source - '
            || SUBSTR (SQLERRM, 1, 2000);
         xx_debug_pk.DEBUG (v_mesg_error, 1);
         RETURN NULL;
   END GET_ORDER_SOURCE;
END XX_OM_KRK_ORDERS_PK;
/