BEGIN
    dbms_session.set_nls ('NLS_TERRITORY', '"ARGENTINA"');
    dbms_session.set_nls ('NLS_LANGUAGE', '"LATIN AMERICAN SPANISH"');
    mo_global.set_policy_context ('S', 83);
    fnd_global.apps_initialize(6545,56339,7004);  -- AR   
END;




/* Formatted on 25/8/2026 08:36:26 (QP5 v5.318) */
SELECT VENDOR_NAME,
       TRANSACTION_NUMBER,
       TRANSACTION_AMOUNT,
       CHECK_ID,
       VENDOR_ID,
       INVOICE_ID,
       TRANSACTION_CATEGORY_AR,
       TRANSACTION_CATEGORY_CO,
       TRANSACTION_DATE,
       EXCHANGE_RATE,
       INV_DESCRIPTION,
       INVOICE_PAYMENT_ID,
       LOTE_PAGO
  FROM XX_AP_DETALLE_FACTURAS_V
 WHERE (CHECK_ID = 1461414)
 
 
 select *
 from XX_AR_CUIT_TMP
 
 
 XX_AP_CTACTE_PK.Grabar_Tabla_Temp
 
 
 select X.*, X.ROWID
 from ar_batches_all X
 where batch_id = 1461356
 
 204168