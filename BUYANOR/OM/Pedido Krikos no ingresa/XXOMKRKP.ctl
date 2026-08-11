-- +=======================================================================+
-- |    Copyright (c) 2003 Oracle Argentina, Buenos Aires                  |
-- |                         All rights reserved.                          |
-- +=======================================================================+
-- | FILENAME                                                              |
-- |    ACCEDNDL.ctl                                                       |
-- |                                                                       |
-- | DESCRIPTION                                                           |
-- |    Loader control file for Customized Application:                    |
-- |    - XX OM Pedidos de Venta                                           |
-- |                                                                       |
-- | LANGUAGE                                                              |
-- |    SQL*Loader                                                         |
-- |                                                                       |
-- | PRODUCT                                                               |
-- |    Oracle Financials                                                  |
-- |                                                                       |
-- | HISTORY                                                               |
-- |    01-FEB-2010  fbarros      Created                                  |
-- |    11-MAY-2011  dcastronovo  Updated for Vicentin                     |
-- |    08-NOV-2017  eEscobares   SA2-17                                   |
-- |                                                                       |
-- +=======================================================================+
OPTIONS (ERRORS=999)
LOAD DATA
CHARACTERSET    WE8ISO8859P1
APPEND
INTO TABLE oe_headers_iface_all
WHEN ATTRIBUTE1 = 'HEAD'
TRAILING NULLCOLS
(
  ATTRIBUTE1                       POSITION (1:4)       CHAR "DECODE(:ATTRIBUTE1,'HEAD','H','LINE','L')"  -- Decode para compatibilidad con sistema actual.
, ATTRIBUTE15                      "xx_om_hidro_order_s.nextval"  -- Identificador univoco de Orden de Compra.
, ATTRIBUTE12                      POSITION (5:17)      -- EAN del Comprador.
, ATTRIBUTE10                      POSITION (18:30)     -- EAN del Proveedor.
, ATTRIBUTE9                       POSITION (31:43)     -- EAN del Lugar de Entrega.
, ATTRIBUTE5                       POSITION (343:352)   "TRIM(:ATTRIBUTE5)"-- Fecha y hora de envio
, ATTRIBUTE4                       POSITION (258:267)   "TRIM(:ATTRIBUTE4)"-- Fecha de Orden de Compra (Formato:  YYYYMMDD)
, ATTRIBUTE3                       POSITION (268:277)   "TRIM(:ATTRIBUTE3)"  --Campo SCHEDULE_SHIP_DATE
, ATTRIBUTE19                      POSITION (278:286)   "NVL(TRIM(:ATTRIBUTE19), TO_CHAR(SYSDATE,'YYYYMMDDHH24MISS'))" --Campo DUE_DATE EFRE SA2-17
, ATTRIBUTE2                       POSITION (465:476)   "TRIM(:ATTRIBUTE2)"  --Campo FECHA Y TURNO DE ENTREGA
, ORIG_SYS_DOCUMENT_REF            POSITION (48:57)     "TRIM(:ORIG_SYS_DOCUMENT_REF)"
, ORDER_NUMBER                     POSITION (477:488)     "TRIM(:ORDER_NUMBER)"
, CUSTOMER_PO_NUMBER               POSITION (477:492)   "TRIM(:CUSTOMER_PO_NUMBER)"
, BOOKED_FLAG                      CONSTANT 'N'
, LAST_UPDATE_DATE                 SYSDATE
, LAST_UPDATED_BY                  CONSTANT '3'
, CREATION_DATE                    SYSDATE
, CREATED_BY                       CONSTANT '3'
, LAST_UPDATE_LOGIN                CONSTANT '-1'
, ERROR_FLAG                       CONSTANT ''
, READY_FLAG                       CONSTANT 'N'
, ORDER_SOURCE                     CONSTANT 'Supermercados'
)

INTO TABLE oe_lines_iface_all
WHEN ATTRIBUTE1 = 'LINE'
TRAILING NULLCOLS
(
  ATTRIBUTE1                    POSITION (1:4)       CHAR "DECODE(:ATTRIBUTE1,'HEAD','H','LINE','L')" -- Decode para compatibilidad con sistema actual.
, ATTRIBUTE15                   "xx_om_hidro_order_s.currval"
, ATTRIBUTE2                    POSITION (11:24)     "TRIM(:ATTRIBUTE2)"  --Hace referencia al cross_reference.
, ATTRIBUTE3                    POSITION (273:279)   "TRIM(:ATTRIBUTE3)"  --Unidades por paquete
, ATTRIBUTE4                    POSITION (262:272)   "TRIM(:ATTRIBUTE4)"  --Cantidad pedida en unidades
, ORIG_SYS_LINE_REF             POSITION (5:10)      "TRIM(:ORIG_SYS_LINE_REF)"
, ORIG_SYS_SHIPMENT_REF         CONSTANT '1'
, LINE_NUMBER                   POSITION (5:10)      "TRIM(:LINE_NUMBER)"
, SHIPMENT_NUMBER               CONSTANT '1'
--, ORDERED_QUANTITY              POSITION (241:247)   "fnd_number.canonical_to_number(:ORDERED_QUANTITY)"
, ORDERED_QUANTITY              POSITION (241:247)  "NVL(NULLIF(fnd_number.canonical_to_number(:ORDERED_QUANTITY),0), fnd_number.canonical_to_number(TRIM(:ATTRIBUTE4)))"  -- Si cantidad=0, toma cantidad pedida ATTRIBUTE4 (262:272)
, CALCULATE_PRICE_FLAG          CONSTANT 'N'
, UNIT_SELLING_PRICE            POSITION (280:294)   "fnd_number.canonical_to_number(:UNIT_SELLING_PRICE)"
, UNIT_LIST_PRICE               POSITION (295:309)  "NVL(NULLIF(fnd_number.canonical_to_number(:UNIT_LIST_PRICE),0), fnd_number.canonical_to_number(:UNIT_SELLING_PRICE))"  -- Si precio bruto=0, toma precio neto (280:294)
--, UNIT_LIST_PRICE               POSITION (295:309)   "fnd_number.canonical_to_number(:UNIT_LIST_PRICE)"
, LAST_UPDATE_DATE              SYSDATE
, LAST_UPDATED_BY               CONSTANT '3'
, CREATION_DATE                 SYSDATE
, CREATED_BY                    CONSTANT '3'
, LAST_UPDATE_LOGIN             CONSTANT '-1'
)

INTO TABLE oe_lines_iface_all
WHEN ATTRIBUTE1 = 'SPLIT'
TRAILING NULLCOLS
(
  ATTRIBUTE1                    POSITION (1:10)       CHAR "DECODE(TRIM(:ATTRIBUTE1),'HEAD','H','LINE','L','SPLIT','S')" -- Decode para compatibilidad con sistema actual.
, ATTRIBUTE15                   "xx_om_hidro_order_s.currval"
, ATTRIBUTE2                    POSITION (11:24)     "TRIM(:ATTRIBUTE2)"  --Hace referencia al cross_reference.
, ATTRIBUTE12                   POSITION (25:35)     "fnd_number.canonical_to_number(:ATTRIBUTE12)"  -- Cantidad Original
, ATTRIBUTE13                   POSITION (36:48)     "TRIM(:ATTRIBUTE13)"  --Hace referencia al nuevo EAN de Lugar de Envio.
, ORDERED_QUANTITY              POSITION (49:59)     "fnd_number.canonical_to_number(:ORDERED_QUANTITY)" -- Nueva Cantidad Ordenada.
, PROMISE_DATE                  POSITION (60:69)     "TRIM(TO_DATE(:PROMISE_DATE, 'YYYYMMDDHH24MI'))" --campo promise_date
, LAST_UPDATE_DATE              SYSDATE
, LAST_UPDATED_BY               CONSTANT '3'
, CREATION_DATE                 SYSDATE
, CREATED_BY                    CONSTANT '3'
, LAST_UPDATE_LOGIN             CONSTANT '-1'
)

