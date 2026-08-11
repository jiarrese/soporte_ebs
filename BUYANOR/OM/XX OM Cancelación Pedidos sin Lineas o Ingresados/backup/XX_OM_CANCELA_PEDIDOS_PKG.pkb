CREATE OR REPLACE PACKAGE BODY BOLINF.xx_om_cancela_pedidos_pkg
AS
    -- +=====================================================================+
    -- |    Copyright (c) 2005 Oracle Argentina, Buenos Aires                |
    -- |                         All rights reserved.                        |
    -- +=====================================================================+
    -- |FILENAME                                                             |
    -- |    XX_OM_CANCELA_PEDIDOS_PKG.pls                                    |
    -- |DESCRIPTION                                                          |
    -- |    Script de creacion para el package specification                 |
    -- |    XX_OM_CANCELA_PEDIDOS_PKG                                        |
    -- | SOURCE CONTROL                                                      |
    -- |    Version: $Revision: 1.0 $                                        |
    -- |    Fecha  : $Date: 2021/09/20 12:58:35 $                            |
    -- |HISTORY                                                              |
    -- |             Author  Description                                     |
    -- |-------------------  ------------------------------------------------|
    -- |  Jose I. Arrese  Created                                            |
    -- |  Fit0            Modificado para BUY                                |
    -- +=====================================================================+

  PROCEDURE MAIN (ERRBUF              IN OUT NOCOPY VARCHAR2,
                  RETCODE             IN OUT NOCOPY VARCHAR2,
                  P_ORGANIZATION_ID   IN            NUMBER,
                  P_DATE_FROM         IN            VARCHAR2,
                  P_DATE_TO           IN            VARCHAR2,
                  --P_DATES             IN            NUMBER
                  P_PREVIEW           IN            VARCHAR2)
  IS

    CURSOR C_PEDIDOS IS
      /*SELECT *
      FROM OE_ORDER_HEADERS HEA
      WHERE Trunc(ORDERED_DATE) BETWEEN Nvl( Trunc( To_Date( P_DATE_FROM, 'yyyy/mm/dd hh24:mi:ss')), Trunc(ORDERED_DATE))
                                    AND Nvl( Trunc( To_Date(   P_DATE_TO, 'yyyy/mm/dd hh24:mi:ss')), Trunc(ORDERED_DATE))
        AND SHIP_FROM_ORG_ID =  Nvl(P_ORGANIZATION_ID, SHIP_FROM_ORG_ID)
        AND NOT EXISTS (SELECT 1
                        FROM OE_ORDER_LINES LIN
                        WHERE LIN.HEADER_ID = HEA.HEADER_ID)
        AND NVL (HEA.CANCELLED_FLAG, 'N') = 'N'
        AND FLOW_STATUS_CODE = 'ENTERED'
        AND ORG_ID = MO_GLOBAL.get_current_org_id()
      UNION ALL
      SELECT *
      FROM OE_ORDER_HEADERS HEA
      WHERE Trunc(ORDERED_DATE) <= Trunc(SYSDATE) - P_DATES
        AND SHIP_FROM_ORG_ID = Nvl(P_ORGANIZATION_ID, SHIP_FROM_ORG_ID)
        AND EXISTS (SELECT 1
                    FROM OE_ORDER_LINES LIN
                    WHERE LIN.HEADER_ID = HEA.HEADER_ID)
        AND Nvl(HEA.CANCELLED_FLAG, 'N') = 'N'
        AND FLOW_STATUS_CODE = 'ENTERED'
        AND ORG_ID = MO_GLOBAL.get_current_org_id();*/

      SELECT 'Sin Lineas' Tipo, header_id, org_id, order_number, ship_from_org_id, ORDERED_DATE, creation_date, cancelled_flag, flow_status_code, booked_date
      FROM OE_ORDER_HEADERS HEA
      WHERE Trunc(ORDERED_DATE) BETWEEN Trunc(To_Date(p_date_From,'YYYY/MM/DD HH24:MI:SS'))
                                    AND Trunc(To_date(p_date_to  ,'YYYY/MM/DD HH24:MI:SS'))
      AND SHIP_FROM_ORG_ID =  Nvl(P_ORGANIZATION_ID, SHIP_FROM_ORG_ID)
      AND NOT EXISTS (SELECT 1 FROM OE_ORDER_LINES LIN WHERE LIN.HEADER_ID = HEA.HEADER_ID)
      AND Nvl (HEA.CANCELLED_FLAG, 'N') = 'N'
      AND FLOW_STATUS_CODE              = 'ENTERED'
      AND ORG_ID = MO_GLOBAL.get_current_org_id()
      UNION ALL
      SELECT 'Ingresadas' Tipo, header_id, org_id, order_number, ship_from_org_id, ORDERED_DATE, creation_date, cancelled_flag, flow_status_code, booked_date
      FROM OE_ORDER_HEADERS HEA
      WHERE Trunc(ORDERED_DATE) BETWEEN Trunc(To_Date(p_date_from,'YYYY/MM/DD HH24:MI:SS'))
                                    AND Trunc(To_Date(p_date_to  ,'YYYY/MM/DD HH24:MI:SS'))
      --AND Trunc(ORDERED_DATE) <= Trunc(SYSDATE) - 60
      AND SHIP_FROM_ORG_ID = Nvl(P_ORGANIZATION_ID, SHIP_FROM_ORG_ID)
      AND EXISTS (SELECT 1 FROM OE_ORDER_LINES LIN WHERE LIN.HEADER_ID = HEA.HEADER_ID AND lin.flow_status_code IN ('ENTERED', 'AWAITING_SHIPPING'))
      AND Nvl(HEA.CANCELLED_FLAG, 'N')  = 'N'
      AND FLOW_STATUS_CODE              IN ('ENTERED','BOOKED')
      --AND order_number IN (75398,75399)
      AND ORG_ID = MO_GLOBAL.get_current_org_id();


    P_API_VERSION_NUMBER       NUMBER := 1.0;
    P_INIT_MSG_LIST            VARCHAR2 (10) := FND_API.G_FALSE;
    P_RETURN_VALUES            VARCHAR2 (10) := FND_API.G_FALSE;
    P_ACTION_COMMIT            VARCHAR2 (10) := FND_API.G_FALSE;
    X_RETURN_STATUS            VARCHAR2 (1);
    X_MSG_COUNT                NUMBER;
    X_MSG_DATA                 VARCHAR2 (100);

    L_HEADER_REC               OE_ORDER_PUB.HEADER_REC_TYPE;
    L_HEADER_ADJ_TBL           OE_ORDER_PUB.HEADER_ADJ_TBL_TYPE;
    L_HEADER_SCR_TBL           OE_ORDER_PUB.HEADER_SCREDIT_TBL_TYPE;
    L_ACTION_REQUEST_TBL       OE_ORDER_PUB.REQUEST_TBL_TYPE;

    L_LINE_TBL                 OE_ORDER_PUB.LINE_TBL_TYPE;
    L_LINE_ADJ_TBL             OE_ORDER_PUB.LINE_ADJ_TBL_TYPE;
    L_LINE_SCREDIT_TBL         OE_ORDER_PUB.LINE_SCREDIT_TBL_TYPE;

    L_RETURN_STATUS            VARCHAR2 (1000);
    L_MSG_COUNT                NUMBER;
    L_MSG_DATA                 VARCHAR2 (1000);

    P_ACTION_REQUEST_TBL       OE_ORDER_PUB.REQUEST_TBL_TYPE := OE_ORDER_PUB.G_MISS_REQUEST_TBL;

    -- out variables need to be defined seperately in R12 as per doc bug 7337251
    O_HEADER_REC               OE_ORDER_PUB.HEADER_REC_TYPE;
    O_LINE_TBL                 OE_ORDER_PUB.LINE_TBL_TYPE;
    O_ACTION_REQUEST_TBL       OE_ORDER_PUB.REQUEST_TBL_TYPE;
    O_HEADER_ADJ_TBL           OE_ORDER_PUB.HEADER_ADJ_TBL_TYPE;
    O_LINE_ADJ_TBL             OE_ORDER_PUB.LINE_ADJ_TBL_TYPE;
    O_HEADER_SCR_TBL           OE_ORDER_PUB.HEADER_SCREDIT_TBL_TYPE;
    O_LINE_SCREDIT_TBL         OE_ORDER_PUB.LINE_SCREDIT_TBL_TYPE;

    O_HEADER_VAL_REC           OE_ORDER_PUB.HEADER_VAL_REC_TYPE;
    O_HEADER_ADJ_VAL_TBL       OE_ORDER_PUB.HEADER_ADJ_VAL_TBL_TYPE;
    O_HEADER_PRICE_ATT_TBL     OE_ORDER_PUB.HEADER_PRICE_ATT_TBL_TYPE;
    O_HEADER_ADJ_ATT_TBL       OE_ORDER_PUB.HEADER_ADJ_ATT_TBL_TYPE;
    O_HEADER_ADJ_ASSOC_TBL     OE_ORDER_PUB.HEADER_ADJ_ASSOC_TBL_TYPE;
    O_HEADER_SCREDIT_TBL       OE_ORDER_PUB.HEADER_SCREDIT_TBL_TYPE;
    O_HEADER_SCREDIT_VAL_TBL   OE_ORDER_PUB.HEADER_SCREDIT_VAL_TBL_TYPE;
    O_LINE_VAL_TBL             OE_ORDER_PUB.LINE_VAL_TBL_TYPE;
    O_LINE_ADJ_VAL_TBL         OE_ORDER_PUB.LINE_ADJ_VAL_TBL_TYPE;
    O_LINE_PRICE_ATT_TBL       OE_ORDER_PUB.LINE_PRICE_ATT_TBL_TYPE;
    O_LINE_ADJ_ATT_TBL         OE_ORDER_PUB.LINE_ADJ_ATT_TBL_TYPE;
    O_LINE_ADJ_ASSOC_TBL       OE_ORDER_PUB.LINE_ADJ_ASSOC_TBL_TYPE;
    O_LINE_SCREDIT_VAL_TBL     OE_ORDER_PUB.LINE_SCREDIT_VAL_TBL_TYPE;
    O_LOT_SERIAL_TBL           OE_ORDER_PUB.LOT_SERIAL_TBL_TYPE;
    O_LOT_SERIAL_VAL_TBL       OE_ORDER_PUB.LOT_SERIAL_VAL_TBL_TYPE;

    X_DEBUG_FILE               VARCHAR2 (100);
    L_MSG_INDEX_OUT            NUMBER (10);
    v_Index                    NUMBER := 0;

  BEGIN
    --FND_GLOBAL.APPS_INITIALIZE (1727, 21623, 660);       -- Saco seteo incluso estaba mal porque dice 1727 que es la ORG_ID y no el USER_ID
    OE_MSG_PUB.INITIALIZE;
    OE_DEBUG_PUB.INITIALIZE;
    FND_FILE.PUT_LINE(FND_FILE.OUTPUT, ' +--------------------------------------------------------------------------+');
    FND_FILE.PUT_LINE(FND_FILE.OUTPUT, ' |                      PROCESO DE CANCELACION DE PEDIDOS                   |');
    FND_FILE.PUT_LINE(FND_FILE.OUTPUT, ' +--------------------------------------------------------------------------+');
    FND_FILE.PUT_LINE(FND_FILE.OUTPUT, '+============================================+');
    FND_FILE.PUT_LINE(FND_FILE.OUTPUT, '[ p_DateFrom       ]: '||p_Date_From);
    FND_FILE.PUT_LINE(FND_FILE.OUTPUT, '[ p_DateTo         ]: '||p_Date_To);
    FND_FILE.PUT_LINE(FND_FILE.OUTPUT, '[ p_OrganizationId ]: '||p_Organization_Id);
    FND_FILE.PUT_LINE(FND_FILE.OUTPUT, '[ p_Preview        ]: '||p_Preview);
    FND_FILE.PUT_LINE(FND_FILE.OUTPUT, '+============================================+');

    FOR R_PEDIDOS IN C_PEDIDOS LOOP

      v_Index := v_Index + 1;
      FND_FILE.PUT_LINE (FND_FILE.OUTPUT, LPad(v_Index,4,' ') || ') Pedido : ' || LPad(R_PEDIDOS.ORDER_NUMBER,6,' ') ||' - '||R_PEDIDOS.Tipo ||' - '||R_PEDIDOS.ORDERED_DATE ||' - '||RPad(R_PEDIDOS.flow_status_code,10,' ') ||' - '||R_PEDIDOS.ship_from_org_id);
      
      L_HEADER_REC                  := OE_ORDER_PUB.G_MISS_HEADER_REC;
      L_HEADER_REC.HEADER_ID        := R_PEDIDOS.HEADER_ID;
      L_HEADER_REC.CANCELLED_FLAG   := 'Y';
      L_HEADER_REC.CHANGE_REASON    := 'SYSTEM';
      L_HEADER_REC.CHANGE_COMMENTS  := 'No ruteado';
      L_HEADER_REC.OPERATION        := OE_GLOBALS.G_OPR_UPDATE;

      -- Call To Process Order API
      IF p_preview = 'N' THEN
        FND_FILE.PUT_LINE (FND_FILE.OUTPUT, '  Process Order Sucess');
       /* OE_ORDER_PUB.PROCESS_ORDER (
                P_API_VERSION_NUMBER       => 1.0,
                P_INIT_MSG_LIST            => FND_API.G_FALSE,
                P_RETURN_VALUES            => FND_API.G_FALSE,
                P_ACTION_COMMIT            => FND_API.G_FALSE,
                X_RETURN_STATUS            => L_RETURN_STATUS,
                X_MSG_COUNT                => L_MSG_COUNT,
                X_MSG_DATA                 => L_MSG_DATA,
                P_HEADER_REC               => L_HEADER_REC,
                P_LINE_TBL                 => L_LINE_TBL,
                P_ACTION_REQUEST_TBL       => L_ACTION_REQUEST_TBL,
                X_HEADER_REC               => O_HEADER_REC,
                X_HEADER_VAL_REC           => O_HEADER_VAL_REC,
                X_HEADER_ADJ_TBL           => O_HEADER_ADJ_TBL,
                X_HEADER_ADJ_VAL_TBL       => O_HEADER_ADJ_VAL_TBL,
                X_HEADER_PRICE_ATT_TBL     => O_HEADER_PRICE_ATT_TBL,
                X_HEADER_ADJ_ATT_TBL       => O_HEADER_ADJ_ATT_TBL,
                X_HEADER_ADJ_ASSOC_TBL     => O_HEADER_ADJ_ASSOC_TBL,
                X_HEADER_SCREDIT_TBL       => O_HEADER_SCREDIT_TBL,
                X_HEADER_SCREDIT_VAL_TBL   => O_HEADER_SCREDIT_VAL_TBL,
                X_LINE_TBL                 => O_LINE_TBL,
                X_LINE_VAL_TBL             => O_LINE_VAL_TBL,
                X_LINE_ADJ_TBL             => O_LINE_ADJ_TBL,
                X_LINE_ADJ_VAL_TBL         => O_LINE_ADJ_VAL_TBL,
                X_LINE_PRICE_ATT_TBL       => O_LINE_PRICE_ATT_TBL,
                X_LINE_ADJ_ATT_TBL         => O_LINE_ADJ_ATT_TBL,
                X_LINE_ADJ_ASSOC_TBL       => O_LINE_ADJ_ASSOC_TBL,
                X_LINE_SCREDIT_TBL         => O_LINE_SCREDIT_TBL,
                X_LINE_SCREDIT_VAL_TBL     => O_LINE_SCREDIT_VAL_TBL,
                X_LOT_SERIAL_TBL           => O_LOT_SERIAL_TBL,
                X_LOT_SERIAL_VAL_TBL       => O_LOT_SERIAL_VAL_TBL,
                X_ACTION_REQUEST_TBL       => O_ACTION_REQUEST_TBL);*/

      --FND_FILE.PUT_LINE ( FND_FILE.OUTPUT, 'OM Debug file: ' || OE_DEBUG_PUB.G_DIR || '/' || OE_DEBUG_PUB.G_FILE);

      /*FOR I IN 1 .. L_MSG_COUNT LOOP
        OE_MSG_PUB.GET (P_MSG_INDEX     => I,
                        P_ENCODED       => FND_API.G_FALSE,
                        P_DATA          => L_MSG_DATA,
                        P_MSG_INDEX_OUT => L_MSG_INDEX_OUT);

        FND_FILE.PUT_LINE (FND_FILE.OUTPUT, 'Message is: ' || L_MSG_DATA);
        FND_FILE.PUT_LINE (FND_FILE.OUTPUT, 'Message index is: ' || L_MSG_INDEX_OUT);
      END LOOP;

      -- Check the return status
      IF L_RETURN_STATUS = FND_API.G_RET_STS_SUCCESS THEN
         FND_FILE.PUT_LINE (FND_FILE.OUTPUT, '  Process Order Sucess');
      ELSE
         FND_FILE.PUT_LINE (FND_FILE.OUTPUT, '  Failed');
      END IF;

      -- debug output
      --FND_FILE.PUT_LINE (FND_FILE.OUTPUT, 'Debug Output');

      --FOR I IN 1 .. OE_DEBUG_PUB.G_DEBUG_COUNT LOOP
        --FND_FILE.PUT_LINE (FND_FILE.OUTPUT, OE_DEBUG_PUB.G_DEBUG_TBL (I));
      --END LOOP;

      COMMIT;*/
      ELSE 
        FND_FILE.PUT_LINE (FND_FILE.OUTPUT, 'NO se han aplicado los Cambios (Solo Preview)');
      END IF;  

    END LOOP;                                                  --C_PEDIDOS

  EXCEPTION
        WHEN OTHERS THEN
          RETCODE := 2;

  END MAIN;

END XX_OM_CANCELA_PEDIDOS_PKG;
/