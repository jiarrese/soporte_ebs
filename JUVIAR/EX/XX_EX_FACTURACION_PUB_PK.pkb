CREATE OR REPLACE PACKAGE BODY BOLINF.xx_ex_facturacion_pub_pk AS

/* $Header: XX_EX_FACTURACION_PUB_PK $ */

-- Private
C_USER_ID       NUMBER;
C_DATE          DATE;

--> Acvera - 22-JUL-2005 - Issue 74.
C_AVISO7  CONSTANT VARCHAR2(10) := 'AVISO7';
--> Acvera - 22-JUL-2005 - Fin Modificacion.

C_API_VERSION          CONSTANT NUMBER       := 1.0;
C_API_NAME             CONSTANT VARCHAR2(20) := 'Maintain_Transaction';


PROCEDURE initialize
IS
BEGIN --{

    C_USER_ID := Fnd_Global.user_id;
    C_DATE := TRUNC(SYSDATE);

END; --}

----------------------------------------------------------------------------
-- getTrx
--    Pasa los registros de las tablas de AR a las tablas en memoria
--    pasadas por parametro.
--    Sirve para hacer un update de la TRX
--
--  CUIDADO: no lee las lineas FREIGHT
----------------------------------------------------------------------------
function getTrx(p_customer_trx_id       in  number,
                p_header_rec            out ra_customer_trx%rowtype,
                p_errmsg                out varchar2)
         RETURN BOOLEAN
IS

begin --{ getTrx

    xx_debug_pk.debug('getTrx +', 20);

    -- Store Message ON
    xx_ex_error_pk.error_On;

    --Fetch customer_trx rec
    begin --{
    select
        INTERFACE_HEADER_ATTRIBUTE7,
        INTERFACE_HEADER_ATTRIBUTE8,
        INTERFACE_HEADER_CONTEXT,
        DEFAULT_USSGL_TRX_CODE_CONTEXT,
        INTERFACE_HEADER_ATTRIBUTE10,
        INTERFACE_HEADER_ATTRIBUTE11,
        INTERFACE_HEADER_ATTRIBUTE12,
        INTERFACE_HEADER_ATTRIBUTE13,
        INTERFACE_HEADER_ATTRIBUTE14,
        INTERFACE_HEADER_ATTRIBUTE15,
        INTERFACE_HEADER_ATTRIBUTE9,
        DEFAULT_USSGL_TRANSACTION_CODE,
        RECURRED_FROM_TRX_NUMBER,
        STATUS_TRX,
        DOC_SEQUENCE_ID,
        DOC_SEQUENCE_VALUE,
        PAYING_CUSTOMER_ID,
        PAYING_SITE_USE_ID,
        RELATED_BATCH_SOURCE_ID,
        DEFAULT_TAX_EXEMPT_FLAG,
        CREATED_FROM,
        ORG_ID,
        REQUEST_ID,
        PROGRAM_APPLICATION_ID,
        PROGRAM_ID,
        PROGRAM_UPDATE_DATE,
        FINANCE_CHARGES,
        COMPLETE_FLAG,
        POSTING_CONTROL_ID,
        BILL_TO_ADDRESS_ID,
        RA_POST_LOOP_NUMBER,
        SHIP_TO_ADDRESS_ID,
        CREDIT_METHOD_FOR_RULES,
        CREDIT_METHOD_FOR_INSTALLMENTS,
        RECEIPT_METHOD_ID,
        ATTRIBUTE11,
        ATTRIBUTE12,
        ATTRIBUTE13,
        ATTRIBUTE14,
        ATTRIBUTE15,
        RELATED_CUSTOMER_TRX_ID,
        INVOICING_RULE_ID,
        SHIP_VIA,
        SHIP_DATE_ACTUAL,
        WAYBILL_NUMBER,
        FOB_POINT,
        CUSTOMER_BANK_ACCOUNT_ID,
        INTERFACE_HEADER_ATTRIBUTE1,
        INTERFACE_HEADER_ATTRIBUTE2,
        INTERFACE_HEADER_ATTRIBUTE3,
        INTERFACE_HEADER_ATTRIBUTE4,
        INTERFACE_HEADER_ATTRIBUTE5,
        INTERFACE_HEADER_ATTRIBUTE6,
        PRINTING_OPTION,
        PRINTING_COUNT,
        PRINTING_PENDING,
        PURCHASE_ORDER,
        PURCHASE_ORDER_REVISION,
        PURCHASE_ORDER_DATE,
        CUSTOMER_REFERENCE,
        CUSTOMER_REFERENCE_DATE,
        COMMENTS,
        INTERNAL_NOTES,
        EXCHANGE_RATE_TYPE,
        EXCHANGE_DATE,
        EXCHANGE_RATE,
        TERRITORY_ID,
        INVOICE_CURRENCY_CODE,
        INITIAL_CUSTOMER_TRX_ID,
        AGREEMENT_ID,
        END_DATE_COMMITMENT,
        START_DATE_COMMITMENT,
        LAST_PRINTED_SEQUENCE_NUM,
        ATTRIBUTE_CATEGORY,
        ATTRIBUTE1,
        ATTRIBUTE2,
        ATTRIBUTE3,
        ATTRIBUTE4,
        ATTRIBUTE5,
        ATTRIBUTE6,
        ATTRIBUTE7,
        ATTRIBUTE8,
        ATTRIBUTE9,
        ATTRIBUTE10,
        ORIG_SYSTEM_BATCH_NAME,
        POST_REQUEST_ID,
        CUSTOMER_TRX_ID,
        LAST_UPDATE_DATE,
        LAST_UPDATED_BY,
        CREATION_DATE,
        CREATED_BY,
        LAST_UPDATE_LOGIN,
        TRX_NUMBER,
        CUST_TRX_TYPE_ID,
        TRX_DATE,
        SET_OF_BOOKS_ID,
        BILL_TO_CONTACT_ID,
        BATCH_ID,
        BATCH_SOURCE_ID,
        REASON_CODE,
        SOLD_TO_CUSTOMER_ID,
        SOLD_TO_CONTACT_ID,
        SOLD_TO_SITE_USE_ID,
        BILL_TO_CUSTOMER_ID,
        BILL_TO_SITE_USE_ID,
        SHIP_TO_CUSTOMER_ID,
        SHIP_TO_CONTACT_ID,
        SHIP_TO_SITE_USE_ID,
        SHIPMENT_ID,
        REMIT_TO_ADDRESS_ID,
        TERM_ID,
        TERM_DUE_DATE,
        PREVIOUS_CUSTOMER_TRX_ID,
        PRIMARY_SALESREP_ID,
        PRINTING_ORIGINAL_DATE,
        PRINTING_LAST_PRINTED,
        GLOBAL_ATTRIBUTE1,
        GLOBAL_ATTRIBUTE2,
        GLOBAL_ATTRIBUTE3,
        GLOBAL_ATTRIBUTE4,
        GLOBAL_ATTRIBUTE5,
        GLOBAL_ATTRIBUTE6,
        GLOBAL_ATTRIBUTE7,
        GLOBAL_ATTRIBUTE8,
        GLOBAL_ATTRIBUTE9,
        GLOBAL_ATTRIBUTE10,
        GLOBAL_ATTRIBUTE11,
        GLOBAL_ATTRIBUTE12,
        GLOBAL_ATTRIBUTE13,
        GLOBAL_ATTRIBUTE14,
        GLOBAL_ATTRIBUTE15,
        GLOBAL_ATTRIBUTE16,
        GLOBAL_ATTRIBUTE17,
        GLOBAL_ATTRIBUTE18,
        GLOBAL_ATTRIBUTE19,
        GLOBAL_ATTRIBUTE20,
        GLOBAL_ATTRIBUTE_CATEGORY,
        WH_UPDATE_DATE,
        EDI_PROCESSED_FLAG,
        EDI_PROCESSED_STATUS,
        GLOBAL_ATTRIBUTE21,
        GLOBAL_ATTRIBUTE22,
        GLOBAL_ATTRIBUTE23,
        GLOBAL_ATTRIBUTE24,
        GLOBAL_ATTRIBUTE25,
        GLOBAL_ATTRIBUTE26,
        GLOBAL_ATTRIBUTE27,
        GLOBAL_ATTRIBUTE28,
        GLOBAL_ATTRIBUTE29,
        GLOBAL_ATTRIBUTE30,
        PAYMENT_SERVER_ORDER_NUM,
        APPROVAL_CODE,
        ADDRESS_VERIFICATION_CODE,
        OLD_TRX_NUMBER,
        BR_AMOUNT,
        BR_UNPAID_FLAG,
        BR_ON_HOLD_FLAG,
        DRAWEE_ID,
        DRAWEE_CONTACT_ID,
        DRAWEE_SITE_USE_ID,
        DRAWEE_BANK_ACCOUNT_ID,
        REMITTANCE_BANK_ACCOUNT_ID,
        OVERRIDE_REMIT_ACCOUNT_FLAG,
        SPECIAL_INSTRUCTIONS,
        REMITTANCE_BATCH_ID,
        PREPAYMENT_FLAG
    into
        p_header_rec.INTERFACE_HEADER_ATTRIBUTE7,
        p_header_rec.INTERFACE_HEADER_ATTRIBUTE8,
        p_header_rec.INTERFACE_HEADER_CONTEXT,
        p_header_rec.DEFAULT_USSGL_TRX_CODE_CONTEXT,
        p_header_rec.INTERFACE_HEADER_ATTRIBUTE10,
        p_header_rec.INTERFACE_HEADER_ATTRIBUTE11,
        p_header_rec.INTERFACE_HEADER_ATTRIBUTE12,
        p_header_rec.INTERFACE_HEADER_ATTRIBUTE13,
        p_header_rec.INTERFACE_HEADER_ATTRIBUTE14,
        p_header_rec.INTERFACE_HEADER_ATTRIBUTE15,
        p_header_rec.INTERFACE_HEADER_ATTRIBUTE9,
        p_header_rec.DEFAULT_USSGL_TRANSACTION_CODE,
        p_header_rec.RECURRED_FROM_TRX_NUMBER,
        p_header_rec.STATUS_TRX,
        p_header_rec.DOC_SEQUENCE_ID,
        p_header_rec.DOC_SEQUENCE_VALUE,
        p_header_rec.PAYING_CUSTOMER_ID,
        p_header_rec.PAYING_SITE_USE_ID,
        p_header_rec.RELATED_BATCH_SOURCE_ID,
        p_header_rec.DEFAULT_TAX_EXEMPT_FLAG,
        p_header_rec.CREATED_FROM,
        p_header_rec.ORG_ID,
        p_header_rec.REQUEST_ID,
        p_header_rec.PROGRAM_APPLICATION_ID,
        p_header_rec.PROGRAM_ID,
        p_header_rec.PROGRAM_UPDATE_DATE,
        p_header_rec.FINANCE_CHARGES,
        p_header_rec.COMPLETE_FLAG,
        p_header_rec.POSTING_CONTROL_ID,
        p_header_rec.BILL_TO_ADDRESS_ID,
        p_header_rec.RA_POST_LOOP_NUMBER,
        p_header_rec.SHIP_TO_ADDRESS_ID,
        p_header_rec.CREDIT_METHOD_FOR_RULES,
        p_header_rec.CREDIT_METHOD_FOR_INSTALLMENTS,
        p_header_rec.RECEIPT_METHOD_ID,
        p_header_rec.ATTRIBUTE11,
        p_header_rec.ATTRIBUTE12,
        p_header_rec.ATTRIBUTE13,
        p_header_rec.ATTRIBUTE14,
        p_header_rec.ATTRIBUTE15,
        p_header_rec.RELATED_CUSTOMER_TRX_ID,
        p_header_rec.INVOICING_RULE_ID,
        p_header_rec.SHIP_VIA,
        p_header_rec.SHIP_DATE_ACTUAL,
        p_header_rec.WAYBILL_NUMBER,
        p_header_rec.FOB_POINT,
        p_header_rec.CUSTOMER_BANK_ACCOUNT_ID,
        p_header_rec.INTERFACE_HEADER_ATTRIBUTE1,
        p_header_rec.INTERFACE_HEADER_ATTRIBUTE2,
        p_header_rec.INTERFACE_HEADER_ATTRIBUTE3,
        p_header_rec.INTERFACE_HEADER_ATTRIBUTE4,
        p_header_rec.INTERFACE_HEADER_ATTRIBUTE5,
        p_header_rec.INTERFACE_HEADER_ATTRIBUTE6,
        p_header_rec.PRINTING_OPTION,
        p_header_rec.PRINTING_COUNT,
        p_header_rec.PRINTING_PENDING,
        p_header_rec.PURCHASE_ORDER,
        p_header_rec.PURCHASE_ORDER_REVISION,
        p_header_rec.PURCHASE_ORDER_DATE,
        p_header_rec.CUSTOMER_REFERENCE,
        p_header_rec.CUSTOMER_REFERENCE_DATE,
        p_header_rec.COMMENTS,
        p_header_rec.INTERNAL_NOTES,
        p_header_rec.EXCHANGE_RATE_TYPE,
        p_header_rec.EXCHANGE_DATE,
        p_header_rec.EXCHANGE_RATE,
        p_header_rec.TERRITORY_ID,
        p_header_rec.INVOICE_CURRENCY_CODE,
        p_header_rec.INITIAL_CUSTOMER_TRX_ID,
        p_header_rec.AGREEMENT_ID,
        p_header_rec.END_DATE_COMMITMENT,
        p_header_rec.START_DATE_COMMITMENT,
        p_header_rec.LAST_PRINTED_SEQUENCE_NUM,
        p_header_rec.ATTRIBUTE_CATEGORY,
        p_header_rec.ATTRIBUTE1,
        p_header_rec.ATTRIBUTE2,
        p_header_rec.ATTRIBUTE3,
        p_header_rec.ATTRIBUTE4,
        p_header_rec.ATTRIBUTE5,
        p_header_rec.ATTRIBUTE6,
        p_header_rec.ATTRIBUTE7,
        p_header_rec.ATTRIBUTE8,
        p_header_rec.ATTRIBUTE9,
        p_header_rec.ATTRIBUTE10,
        p_header_rec.ORIG_SYSTEM_BATCH_NAME,
        p_header_rec.POST_REQUEST_ID,
        p_header_rec.CUSTOMER_TRX_ID,
        p_header_rec.LAST_UPDATE_DATE,
        p_header_rec.LAST_UPDATED_BY,
        p_header_rec.CREATION_DATE,
        p_header_rec.CREATED_BY,
        p_header_rec.LAST_UPDATE_LOGIN,
        p_header_rec.TRX_NUMBER,
        p_header_rec.CUST_TRX_TYPE_ID,
        p_header_rec.TRX_DATE,
        p_header_rec.SET_OF_BOOKS_ID,
        p_header_rec.BILL_TO_CONTACT_ID,
        p_header_rec.BATCH_ID,
        p_header_rec.BATCH_SOURCE_ID,
        p_header_rec.REASON_CODE,
        p_header_rec.SOLD_TO_CUSTOMER_ID,
        p_header_rec.SOLD_TO_CONTACT_ID,
        p_header_rec.SOLD_TO_SITE_USE_ID,
        p_header_rec.BILL_TO_CUSTOMER_ID,
        p_header_rec.BILL_TO_SITE_USE_ID,
        p_header_rec.SHIP_TO_CUSTOMER_ID,
        p_header_rec.SHIP_TO_CONTACT_ID,
        p_header_rec.SHIP_TO_SITE_USE_ID,
        p_header_rec.SHIPMENT_ID,
        p_header_rec.REMIT_TO_ADDRESS_ID,
        p_header_rec.TERM_ID,
        p_header_rec.TERM_DUE_DATE,
        p_header_rec.PREVIOUS_CUSTOMER_TRX_ID,
        p_header_rec.PRIMARY_SALESREP_ID,
        p_header_rec.PRINTING_ORIGINAL_DATE,
        p_header_rec.PRINTING_LAST_PRINTED,
        p_header_rec.GLOBAL_ATTRIBUTE1,
        p_header_rec.GLOBAL_ATTRIBUTE2,
        p_header_rec.GLOBAL_ATTRIBUTE3,
        p_header_rec.GLOBAL_ATTRIBUTE4,
        p_header_rec.GLOBAL_ATTRIBUTE5,
        p_header_rec.GLOBAL_ATTRIBUTE6,
        p_header_rec.GLOBAL_ATTRIBUTE7,
        p_header_rec.GLOBAL_ATTRIBUTE8,
        p_header_rec.GLOBAL_ATTRIBUTE9,
        p_header_rec.GLOBAL_ATTRIBUTE10,
        p_header_rec.GLOBAL_ATTRIBUTE11,
        p_header_rec.GLOBAL_ATTRIBUTE12,
        p_header_rec.GLOBAL_ATTRIBUTE13,
        p_header_rec.GLOBAL_ATTRIBUTE14,
        p_header_rec.GLOBAL_ATTRIBUTE15,
        p_header_rec.GLOBAL_ATTRIBUTE16,
        p_header_rec.GLOBAL_ATTRIBUTE17,
        p_header_rec.GLOBAL_ATTRIBUTE18,
        p_header_rec.GLOBAL_ATTRIBUTE19,
        p_header_rec.GLOBAL_ATTRIBUTE20,
        p_header_rec.GLOBAL_ATTRIBUTE_CATEGORY,
        p_header_rec.WH_UPDATE_DATE,
        p_header_rec.EDI_PROCESSED_FLAG,
        p_header_rec.EDI_PROCESSED_STATUS,
        p_header_rec.GLOBAL_ATTRIBUTE21,
        p_header_rec.GLOBAL_ATTRIBUTE22,
        p_header_rec.GLOBAL_ATTRIBUTE23,
        p_header_rec.GLOBAL_ATTRIBUTE24,
        p_header_rec.GLOBAL_ATTRIBUTE25,
        p_header_rec.GLOBAL_ATTRIBUTE26,
        p_header_rec.GLOBAL_ATTRIBUTE27,
        p_header_rec.GLOBAL_ATTRIBUTE28,
        p_header_rec.GLOBAL_ATTRIBUTE29,
        p_header_rec.GLOBAL_ATTRIBUTE30,
        p_header_rec.PAYMENT_SERVER_ORDER_NUM,
        p_header_rec.APPROVAL_CODE,
        p_header_rec.ADDRESS_VERIFICATION_CODE,
        p_header_rec.OLD_TRX_NUMBER,
        p_header_rec.BR_AMOUNT,
        p_header_rec.BR_UNPAID_FLAG,
        p_header_rec.BR_ON_HOLD_FLAG,
        p_header_rec.DRAWEE_ID,
        p_header_rec.DRAWEE_CONTACT_ID,
        p_header_rec.DRAWEE_SITE_USE_ID,
        p_header_rec.DRAWEE_BANK_ACCOUNT_ID,
        p_header_rec.REMITTANCE_BANK_ACCOUNT_ID,
        p_header_rec.OVERRIDE_REMIT_ACCOUNT_FLAG,
        p_header_rec.SPECIAL_INSTRUCTIONS,
        p_header_rec.REMITTANCE_BATCH_ID,
        p_header_rec.PREPAYMENT_FLAG
    from    ra_customer_trx
    where    customer_trx_id = p_customer_trx_id;

    exception
        when NO_DATA_FOUND then
           xx_ex_error_pk.Add('Error no se encontro la transaccion.'
                             ||' (customer_trx_id='
                             ||p_customer_trx_id
                             ||') ');
        when OTHERS then
          xx_ex_error_pk.add('getTrx customer_tr_id: ' ||
                      to_char(p_customer_trx_id) ||
                      ' .' || sqlerrm);
          p_errmsg := 'getTrx customer_tr_id: ' ||
                      to_char(p_customer_trx_id) ||
                      ' .' || sqlerrm;
          return FALSE;
    end; --}


    xx_debug_pk.debug('getTrx -', 20);
    return TRUE;

EXCEPTION

    WHEN OTHERS THEN
         xx_ex_error_pk.Add('Error en la funcion getTrx: '||sqlerrm);
         p_errmsg := 'Error en la funcion getTrx: '||sqlerrm;
         return FALSE;
end getTrx; --}

--------------------------------------------------------------------------
-- updateTrx
--
-- Antes de invocar esta funcion hay que cargar en las estructuras
-- con getTrx
--
--------------------------------------------------------------------------
function updateTrx
       ( p_customer_trx_id       in  number
       , p_header_rec            in out ra_customer_trx%rowtype
       , p_date                  in date
       , p_errmsg                out varchar2
       ) RETURN BOOLEAN
IS


    v_return_status         varchar2(50);
    v_errors                arp_trx_validate.Message_Tbl_Type;
    v_msg_data              varchar2(32767);
    v_msg_count             number;

    l_amount               ra_cust_trx_line_gl_dist.amount%type;
    l_class                ra_cust_trx_types.type%type;
    l_open_rec_flag        ra_cust_trx_types.accounting_affect_flag%type;
    l_term_in_use_flag     ra_terms.in_use%TYPE;
    l_update_header_status VARCHAR2(10);
    l_complete_flag        ra_customer_trx.complete_flag%TYPE;

    -- Declare record type variables.
    SUBTYPE v_commitment_rec_type    IS arp_process_commitment.commitment_rec_type;

    v_commitment_rec        v_commitment_rec_type;
    v_batch_rec             ra_batches%rowtype;

    l_vc varchar2(30);

    l_status  varchar2(80);

begin --{

    xx_debug_pk.debug('updateTrx +', 20);

    -- Store Message ON
    xx_ex_error_pk.error_On;

    -- API execution
    /*------------------------------------------+
    |  R12. Se cambia la llamada al Package ar_transaction_pub.
    |  Se llama directamente a arp_process_header.update_header.
    |  HTesta.
    +-------------------------------------------*/
    BEGIN
       SELECT type
            , accounting_affect_flag
         INTO l_class
            , l_open_rec_flag
         FROM ra_cust_trx_types
        WHERE CUST_TRX_TYPE_ID = p_header_rec.cust_trx_type_id;
    EXCEPTION
       WHEN OTHERS THEN
         l_class := null;
         l_open_rec_flag := null;
    END;
    BEGIN
       SELECT in_use
         INTO l_term_in_use_flag
         FROM ra_terms
        WHERE term_id = p_header_rec.term_id;
    EXCEPTION
       WHEN OTHERS THEN
         l_term_in_use_flag := null;
    END;

    arp_process_header_updte_cover.update_header_cover(
                      'ARXTWMAI',
                      1,
                      l_amount,
                      l_class,
                      p_date,
                      l_term_in_use_flag,
                      l_open_rec_flag,
                      'Y',                          -- recalc_tax_flag
                      'N',                          -- rerun_autoacc_flag
                      NULL,
                      p_customer_trx_id,
                      p_header_rec.trx_number,
                      NULL,                     -- posting_control_id
                      NULL,                     -- ra_post_loop_number
                      p_header_rec.complete_flag,
                      p_header_rec.initial_customer_trx_id,
                      null, -->p_header_rec.ctl_commit_cust_trx_line_id,
                      p_header_rec.previous_customer_trx_id,
                      p_header_rec.related_customer_trx_id,
                      p_header_rec.recurred_from_trx_number,
                      p_header_rec.cust_trx_type_id,
                      p_header_rec.batch_id,
                      p_header_rec.batch_source_id,
                      p_header_rec.agreement_id,
                      p_header_rec.trx_date,
                      p_header_rec.bill_to_customer_id,
                      p_header_rec.bill_to_contact_id,
                      p_header_rec.bill_to_site_use_id,
                      p_header_rec.ship_to_customer_id,
                      p_header_rec.ship_to_contact_id,
                      p_header_rec.ship_to_site_use_id,
                      p_header_rec.sold_to_customer_id,
                      p_header_rec.sold_to_site_use_id,
                      p_header_rec.sold_to_contact_id,
                      p_header_rec.customer_reference,
                      p_header_rec.customer_reference_date,
                      p_header_rec.credit_method_for_installments,
                      p_header_rec.credit_method_for_rules,
                      p_header_rec.start_date_commitment,
                      p_header_rec.end_date_commitment,
                      p_header_rec.exchange_date,
                      p_header_rec.exchange_rate,
                      p_header_rec.exchange_rate_type,
                      p_header_rec.customer_bank_account_id,
                      p_header_rec.finance_charges,
                      p_header_rec.fob_point,
                      p_header_rec.comments,
                      p_header_rec.internal_notes,
                      p_header_rec.invoice_currency_code,
                      p_header_rec.invoicing_rule_id,
                      p_header_rec.last_printed_sequence_num,
                      NULL,                       -- orig_system_batch_name
                      p_header_rec.primary_salesrep_id,
                      p_header_rec.printing_count,
                      p_header_rec.printing_last_printed,
                      p_header_rec.printing_option,
                      p_header_rec.printing_original_date,
                      p_header_rec.printing_pending,
                      p_header_rec.purchase_order,
                      p_header_rec.purchase_order_date,
                      p_header_rec.purchase_order_revision,
                      p_header_rec.receipt_method_id,
                      p_header_rec.remit_to_address_id,
                      NULL,                              -- shipment_id
                      p_header_rec.ship_date_actual,
                      p_header_rec.ship_via,
                      p_header_rec.term_due_date,
                      p_header_rec.term_id,
                      p_header_rec.territory_id,
                      p_header_rec.waybill_number,
                      p_header_rec.status_trx,
                      p_header_rec.reason_code,
                      p_header_rec.doc_sequence_id,
                      p_header_rec.doc_sequence_value,
                      p_header_rec.paying_customer_id,
                      p_header_rec.paying_site_use_id,
                      p_header_rec.related_batch_source_id,
                      p_header_rec.default_tax_exempt_flag,
                      p_header_rec.created_from,
                      null, -->TO_NUMBER(p_header_rec.ps_dispute_amount')),
                      null, -->p_header_rec.ps_dispute_date,
                      NULL,
                      p_header_rec.default_ussgl_transaction_code,
                      p_header_rec.old_trx_number,
                      p_header_rec.interface_header_context,
                      p_header_rec.interface_header_attribute1,
                      p_header_rec.interface_header_attribute2,
                      p_header_rec.interface_header_attribute3,
                      p_header_rec.interface_header_attribute4,
                      p_header_rec.interface_header_attribute5,
                      p_header_rec.interface_header_attribute6,
                      p_header_rec.interface_header_attribute7,
                      p_header_rec.interface_header_attribute8,
                      p_header_rec.interface_header_attribute9,
                      p_header_rec.interface_header_attribute10,
                      p_header_rec.interface_header_attribute11,
                      p_header_rec.interface_header_attribute12,
                      p_header_rec.interface_header_attribute13,
                      p_header_rec.interface_header_attribute14,
                      p_header_rec.interface_header_attribute15,
                      p_header_rec.attribute_category,
                      p_header_rec.attribute1,
                      p_header_rec.attribute2,
                      p_header_rec.attribute3,
                      p_header_rec.attribute4,
                      p_header_rec.attribute5,
                      p_header_rec.attribute6,
                      p_header_rec.attribute7,
                      p_header_rec.attribute8,
                      p_header_rec.attribute9,
                      p_header_rec.attribute10,
                      p_header_rec.attribute11,
                      p_header_rec.attribute12,
                      p_header_rec.attribute13,
                      p_header_rec.attribute14,
                      p_header_rec.attribute15,
                      null, -->p_header_rec.ctl_commit_cust_trx_line_id,
                      null, -->p_header_rec.ctl_commitment_inv_item_id,
                      null, -->p_header_rec.ctl_commitment_memo_line_id,
                      null, -->p_header_rec.ctl_commitment_text,
                      null, -->p_header_rec.ctl_commitment_amount,
                      p_header_rec.interface_header_attribute1,
                      p_header_rec.interface_header_attribute2,
                      p_header_rec.interface_header_attribute3,
                      p_header_rec.interface_header_attribute4,
                      p_header_rec.interface_header_attribute5,
                      p_header_rec.interface_header_attribute6,
                      p_header_rec.interface_header_attribute7,
                      p_header_rec.interface_header_attribute8,
                      p_header_rec.interface_header_attribute9,
                      p_header_rec.interface_header_attribute10,
                      p_header_rec.interface_header_attribute11,
                      p_header_rec.interface_header_attribute12,
                      p_header_rec.interface_header_attribute13,
                      p_header_rec.interface_header_attribute14,
                      p_header_rec.interface_header_attribute15,
                      p_header_rec.interface_header_context,
                      p_header_rec.attribute_category,
                      p_header_rec.attribute1,
                      p_header_rec.attribute2,
                      p_header_rec.attribute3,
                      p_header_rec.attribute4,
                      p_header_rec.attribute5,
                      p_header_rec.attribute6,
                      p_header_rec.attribute7,
                      p_header_rec.attribute8,
                      p_header_rec.attribute9,
                      p_header_rec.attribute10,
                      p_header_rec.attribute11,
                      p_header_rec.attribute12,
                      p_header_rec.attribute13,
                      p_header_rec.attribute14,
                      p_header_rec.attribute15,
                      null, --> p_header_rec.ctl_default_ussgl_trx_code,
                      l_status,
                      p_header_rec.legal_entity_id);

          xx_debug_pk.debug('l_status = ' || l_status );

          arp_process_header.post_commit( 'ARXTWMAI',
                                           70.1,
                                           p_customer_trx_id,
                                           p_header_rec.previous_customer_trx_id,
                                           p_header_rec.complete_flag,
                                           l_open_rec_flag,
                                           l_open_rec_flag,
                                           'P' , --> art_context.pg_creation_sign,
                                           'N' , --> art_context.pg_allow_overapp_flag,
                                           'Y' , --> art_context.pg_natural_app_only_flag,
                                           NULL
                                         );

         IF ( l_status = 'AR_TAX_EXCEPTION' ) THEN
              xx_ex_error_pk.Add('Error al llamar arp_process_header_updte_cover.update_header_cover, Sqlerrm: '||SqlErrm);
              xx_debug_pk.debug('Error al llamar arp_process_header_updte_cover.update_header_cover, Sqlerrm: '||SqlErrm);
              return FALSE;
         END IF;

     /*-------------------------------------------+
     |  if the trx is incomplete then             |
     +-------------------------------------------*/
     if p_header_rec.complete_flag = 'N' then --{
        -- Uncomplete trx
        begin --{
            update ra_customer_trx
            set    complete_flag = 'N'
            where  customer_trx_id = p_customer_trx_id;

            /*-----------------------+
             |  Do postcommit logic  |
             +-----------------------*/
            arp_process_header_post_commit.post_commit(
                                        'ARTPTRXB',
                                        C_API_VERSION,
                                        p_customer_trx_id,
                                        null, --previous_customer_trx_id,
                                        'N',  --complete_flag
                                        'Y',  --open_receivable_flag
                                        NULL,
                                        'P',
                                        'N',
                                        'Y',
                                        NULL,
                                        'PL/SQL');

            exception
            when OTHERS then
                 xx_ex_error_pk.Add(
                 'updateTrx: Error revirtiendo finalizacion de: '||sqlerrm);
                 p_errmsg :=
                 'updateTrx: Error revirtiendo finalizacion de : '||sqlerrm;
                return FALSE;
        end; --}
    end if; --}

    xx_debug_pk.debug('updateTrx -', 20);
    return TRUE;

EXCEPTION

    WHEN OTHERS THEN
         xx_ex_error_pk.Add('Error invocando API update_trx: '||sqlerrm);
         p_errmsg := 'Error invocando API update_trx: '||sqlerrm;
         return FALSE;
end updateTrx; --}

-------------------------------------------------------------------------
-- incompleteTrx
--               Descompleta la trx para setearle el warehouse_id correcto
-------------------------------------------------------------------------
function incompleteTrx( p_customer_trx_id in  number,
                        p_errmsg          out varchar2)
         RETURN BOOLEAN
IS

v_header_rec            ra_customer_trx%rowtype;

begin --{

    -- Store Message ON
    xx_ex_error_pk.error_On;
    xx_debug_pk.debug('incompleteTrx +', 20);

    -- Se recupera la transaccion
    if (not getTrx(p_customer_trx_id,
                        v_header_rec,
                        p_errmsg)) then --{
            p_errmsg := 'No se pudo recuperar la Transaccion.';
            xx_ex_error_pk.Add('No se pudo recuperar la Transaccion.');
            return FALSE;
    end if; --}


    -- Se actualiza la transaccion para descompletarla
    v_header_rec.complete_flag := 'N';

    if (not updateTrx ( p_customer_trx_id,
                        v_header_rec,
                        v_header_rec.trx_date,
                        p_errmsg)) then --{
            p_errmsg := 'No se pudo descompletar la transaccion';
            xx_ex_error_pk.Add('No se pudo descompletar la transaccion');
            return FALSE;
    end if; --}


    -- Se Completa el warehouse_id por un Bug en la
    -- API standard.  Se saca el dato del interface_line_attribute10
    -- si el contexto es ORDER ENTRY
    update ra_customer_trx_lines
       set warehouse_id = interface_line_attribute10
    where   customer_trx_id = p_customer_trx_id
      and   interface_line_context = 'ORDER ENTRY';

    xx_debug_pk.debug('incompleteTrx -', 20);

    return TRUE;
EXCEPTION

    WHEN OTHERS THEN
         xx_ex_error_pk.Add('Error invocando incompleteTrx: '||sqlerrm);
         p_errmsg := 'Error invocando incompleteTrx: '||sqlerrm;
         return FALSE;

end incompleteTrx; --}

----------------------------------------------------------------------------
-- completeTrx
--    Completa una transaccion. Primero verifica que la numeracion sea
--    correcta.
----------------------------------------------------------------------------
function completeTrx(   p_customer_trx_id in  number,
                        p_errmsg          out varchar2)
         RETURN BOOLEAN
IS

v_header_rec            ra_customer_trx%rowtype;

begin --{

    -- Store Message ON
    xx_ex_error_pk.error_On;
    xx_debug_pk.debug('completeTrx +', 20);

    -- Se recupera la transaccion
    if (not getTrx(p_customer_trx_id
                   , v_header_rec
                   , p_errmsg))
    then --{
        p_errmsg := 'No se pudo recuperar la Transaccion.';
        xx_ex_error_pk.Add('No se pudo recuperar la Transaccion.');
        return FALSE;
    end if; --}


    -- Se actualiza la transaccion para descompletarla
    v_header_rec.complete_flag := 'Y';

    if (not updateTrx (p_customer_trx_id
                       , v_header_rec
                       , v_header_rec.trx_date
                       , p_errmsg))
    then --{
            p_errmsg := 'No se pudo completar la transaccion';
            xx_ex_error_pk.Add('No se pudo completar la transaccion');
            return FALSE;
    end if; --}

    xx_debug_pk.debug('completeTrx -', 20);

    return TRUE;
EXCEPTION

    WHEN OTHERS THEN
         xx_ex_error_pk.Add('Error invocando completeTrx: '||sqlerrm);
         p_errmsg := 'Error invocando completeTrx: '||sqlerrm;
         return FALSE;

end completeTrx; --}

-------------------------------------------------------------------------
-- insExpCustomerTrx
--                Inserta una linea en la tabla de xx_ex_customer_trx_all.
-------------------------------------------------------------------------
FUNCTION insExpCustomerTrx (
                    p_customer_trx_id               IN NUMBER,
                    p_permiso_embarque_id           IN NUMBER,
                    p_condicion_pago_lookup_code    IN VARCHAR2,
                    p_condicion_pago_trx_id         IN VARCHAR2,
                    p_fecha_base_cv_lookup_code     IN VARCHAR2,
                    p_precio_revisable_flag         IN VARCHAR2,
                    p_errmsg                        OUT    VARCHAR2)
RETURN BOOLEAN
IS

  v_seq   NUMBER;
  l_org_id   NUMBER;
BEGIN


        xx_debug_pk.debug('insExpCustomerTrx +');
        xx_debug_pk.debug('PARAMETERS IN:');
        -- R12 Inicio
        BEGIN
          SELECT org_id
            INTO l_org_id
            FROM ra_customer_trx
           WHERE customer_trx_id = p_customer_trx_id;
        END;
        -- R12 Fin

        xx_debug_pk.debug('p_customer_trx_id:'||p_customer_trx_id);
        xx_debug_pk.debug('p_permiso_embarque_id:'
                                              || p_permiso_embarque_id);
        xx_debug_pk.debug('p_condicion_pago_lookup_code:'
                                              || p_condicion_pago_lookup_code);
        xx_debug_pk.debug('p_condicion_pago_trx_id:'
                                              || p_condicion_pago_trx_id);
        xx_debug_pk.debug('p_fecha_base_cv_lookup_code:'
                                              || p_fecha_base_cv_lookup_code);
        xx_debug_pk.debug('p_precio_revisable_flag:'
                                              || p_precio_revisable_flag);

        INSERT INTO xx_ex_customer_trx_all
                  ( org_id,
                    customer_trx_id,
                    permiso_embarque_id,
                    condicion_pago_lookup_code,
                    condicion_pago_trx_id,
                    fecha_base_cv_lookup_code,
                    precio_revisable_flag,
                    last_update_date,
                    last_updated_by,
                    creation_date,
                    created_by)
            VALUES( l_org_id,
                    p_customer_trx_id,
                    p_permiso_embarque_id,
                    p_condicion_pago_lookup_code,
                    p_condicion_pago_trx_id,
                    p_fecha_base_cv_lookup_code,
                    p_precio_revisable_flag,
                    SYSDATE,
                    C_USER_ID,
                    SYSDATE,
                    C_USER_ID
                    );

        xx_debug_pk.debug(  'Se inserto un registro XX_EX_CUSTOMER_TRX_ALL.'
                            ||'customer_trx_id:'||p_customer_trx_id);

        xx_debug_pk.debug('insExpCustomerTrx -');

        RETURN TRUE;
EXCEPTION
    WHEN OTHERS THEN
        p_errmsg          := 'insExpCustomerTrx -' || SQLERRM;
        xx_ex_error_pk.ADD('Error general al insertar en XX_EX_CUSTOMER_TRX_ALL.'
                    ||'. '||SQLERRM);
        p_errmsg := 'Error general al insertar en XX_EX_CUSTOMER_TRX_ALL.'
                    ||'. '||SQLERRM;

        RETURN FALSE;
END insExpCustomerTrx;

-------------------------------------------------------------
-- getFobMemoLineID
-- Busca en la tabla de detalles de conceptos si existe un
-- memo_line_id definido por Articulo, si no existe busca
-- si existe un memo_line_id definido por categoria.
-- Para buscar la categoria del articulo se fija el
-- category_set_id definido en la tabla de parametros del
-- sistema (xx_Ex_system_parameters_all).
-- Si no existe devuelve memo_line_id en NULO.
-------------------------------------------------------------
FUNCTION getMemoLineDesc (  p_memo_line_id      IN NUMBER,
                            p_memo_description  OUT VARCHAR2,
                                                p_errmsg        OUT     VARCHAR2) RETURN BOOLEAN
IS

v_item_category_id  NUMBER;

BEGIN --{
    xx_debug_pk.debug('getMemoLineDesc +');

    SELECT  description
    INTO    p_memo_description
    FROM    ar_memo_lines
    WHERE   memo_line_id = p_memo_line_id;


    xx_debug_pk.debug('getMemoLineDesc -');
    RETURN TRUE;

EXCEPTION
    WHEN OTHERS THEN
        p_errmsg := 'Error general en la funcion getMemoLineDesc:'
                        || SQLERRM;
        xx_ex_error_pk.ADD(p_errmsg);
        RETURN FALSE;
END getMemoLineDesc; --}



-------------------------------------------------------------
-- getFobMemoLineID
-- Busca en la tabla de detalles de conceptos si existe un
-- memo_line_id definido por Articulo, si no existe busca
-- si existe un memo_line_id definido por categoria.
-- Para buscar la categoria del articulo se fija el
-- category_set_id definido en la tabla de parametros del
-- sistema (xx_ex_system_parameters_all).
-- Si no existe devuelve memo_line_id en NULO.
-------------------------------------------------------------
FUNCTION getFobMemoLineID ( p_concepto_id       IN NUMBER,
                            p_inventory_item_id IN NUMBER,
                            p_organization_id   IN NUMBER,
                            p_memo_line_id      OUT NUMBER,
                                                p_errmsg        OUT     VARCHAR2) RETURN BOOLEAN
IS

v_item_category_id  NUMBER;

BEGIN --{
    xx_debug_pk.debug('getFobMemoLineID +');
    xx_debug_pk.debug('PARAMETERS IN:');
    xx_debug_pk.debug('Concepto_id:'||p_concepto_id);
    xx_debug_pk.debug('Inventory_item_id:'||p_inventory_item_id);
    xx_debug_pk.debug('Organization_id:'||p_organization_id);

    BEGIN --{
        -- Se busca el memo_line_id por articulo
        SELECT  memo_line_id
        INTO    p_memo_line_id
        FROM    xx_ex_concepto_detalles_all
        WHERE   concepto_id = p_concepto_id
        AND     tipo_detalle_cpto_lookup_code = 'ARTICULO'
        AND     inventory_item_id = p_inventory_item_id;

        xx_debug_pk.debug(  'Se detecto por ARTICULO - memo_line_id'
                            ||p_memo_line_id);
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
                -- Si no se encontro por articulo se busca por categoria
                BEGIN
                    -- Se busca la categoria del articulo
                    SELECT  mic.category_id
                    INTO    v_item_category_id
                    FROM    xx_ex_system_parameters sys,
                            mtl_item_categories mic
                    WHERE   sys.category_set_id     = mic.category_set_id
                    AND     mic.inventory_item_id   = p_inventory_item_id
                    AND     mic.organization_id     = p_organization_id;

                    xx_debug_pk.debug(  'Para el inventory_item_id:'
                                        ||p_inventory_item_id||' '
                                        ||'Organization_id:'||p_organization_id
                                        ||' '||'Se detecto el Category_id:'
                                        ||v_item_category_id);
                EXCEPTION
                    WHEN NO_DATA_FOUND THEN
                            p_errmsg := 'Error no se encontro la categoria '
                            ||'para el articulo. Revisar los parametros del '
                            ||'sistema, verificar que este seteado el Juego '
                            ||'de categorias.';
                            xx_debug_pk.debug(p_errmsg);
                            xx_debug_pk.debug(  'Para el inventory_item_id:'
                                        ||p_inventory_item_id||' '
                                        ||'Organization_id:'
                                        ||p_organization_id);
                            xx_debug_pk.debug('getFobMemoLineID -');
                            RETURN TRUE;

                END;

                -- Se busca el memo_line_id por Categoria
                BEGIN
                    SELECT  memo_line_id
                    INTO    p_memo_line_id
                    FROM    xx_ex_concepto_detalles_all
                    WHERE   concepto_id = p_concepto_id
                    AND     tipo_detalle_cpto_lookup_code = 'CATEG_ARTICULO'
                    AND     category_id = v_item_category_id;

                    xx_debug_pk.debug(  'Se detecto por CATEG_ARTICULO - '
                                        ||'memo_line_id'||p_memo_line_id);
                EXCEPTION
                    WHEN NO_DATA_FOUND THEN
                    -- No se realiza nada
                    xx_debug_pk.debug(  'No Se detecto memo_line_id por '
                                      ||' ARTICULO o CATEG_ARTICULO');
                END;

    END; --}
    xx_debug_pk.debug('getFobMemoLineID -');
    RETURN TRUE;

EXCEPTION
    WHEN OTHERS THEN
        p_errmsg := 'Error general en la funcion getFobMemoLineID:'
                        || SQLERRM;
        xx_ex_error_pk.ADD(p_errmsg);
        RETURN FALSE;
END getFobMemoLineID; --}

-------------------------------------------------------------
-- getVatTaxId
-- Recupera el vat_tax_id teniendo en cuenta un tax_code
-------------------------------------------------------------
FUNCTION getVatTaxId (p_tax_code        IN      VARCHAR2,
                                        p_tax_id        OUT     NUMBER,
                                        p_errmsg        OUT     VARCHAR2) RETURN BOOLEAN
IS
BEGIN --{
    xx_debug_pk.debug('getVatTaxId +');

    -- Seleccion del Id de Tax
    SELECT  vat_tax_id
    INTO    p_tax_id
    FROM    ar_vat_tax
    WHERE   tax_code = p_tax_code
    AND     start_date <= SYSDATE
    AND     end_date >= NVL (end_date, SYSDATE);

    xx_debug_pk.debug('getVatTaxId -');
    RETURN TRUE;

EXCEPTION
    WHEN NO_DATA_FOUND THEN
        p_errmsg := 'Get_Tax_Id.Nose encontro el id para el codigo'||
                        ' de tax: '|| p_tax_code;
        xx_ex_error_pk.ADD('Get_Tax_Id.Nose encontro el id para el codigo'||
                              ' de tax: '|| p_tax_code);
        RETURN FALSE;

    WHEN TOO_MANY_ROWS THEN
        p_errmsg := 'Get_Tax_Id.Registro duplicado para el codigo'||
                        ' de tax: '|| p_tax_code;
        xx_ex_error_pk.ADD('Get_Tax_Id.Registro duplicado para el codigo'||
                              ' de tax: '|| p_tax_code);

        RETURN FALSE;

END; --}
-------------------------------------------------------------
-- Esta funcion obtiene los flexfields globales correspondientes
-- a un item de inventarios
-------------------------------------------------------------
FUNCTION getItemGlobals (
                p_organization_id                       IN      NUMBER,
                p_inventory_item_id                     IN      NUMBER,
                p_cust_trx_type_id                      IN      NUMBER,
                p_global_attribute_category OUT VARCHAR2,
                p_global_attribute2             OUT VARCHAR2,
                p_global_attribute3             OUT VARCHAR2,
                p_vat_tax_code                          OUT VARCHAR2,
                p_errmsg                                OUT VARCHAR2) RETURN BOOLEAN
IS
  l_country                   HR_ORGANIZATION_UNITS_V.country%type;
  l_org_id                    NUMBER;
BEGIN --{

    xx_debug_pk.debug('getItemGlobals +');
    -- R12
    l_org_id := mo_global.get_current_org_id;
    --

    select country
      into l_country
      from HR_ORGANIZATION_UNITS_V
     where organization_id = l_org_id;


    -- FGBM 20080306
    -- Instalacion en Colombia
    IF l_country = 'AR' THEN

        SELECT  global_attribute1, -- Clasificacion Fiscal del Item
                        global_attribute2  -- Transaction Type del Item
        INTO    p_global_attribute2,
                        p_global_attribute3
        FROM    mtl_system_items
        WHERE   organization_id         = p_organization_id
        AND             inventory_item_Id       = p_inventory_item_id;
    END IF;

        SELECT global_attribute4
        INTO p_vat_tax_code
        FROM ra_cust_trx_types
        WHERE cust_trx_type_id = p_cust_trx_type_id;

        IF (p_vat_tax_code IS NULL) THEN
                p_errmsg := 'El tipo de transaccion Id: ' || p_cust_trx_type_id ||
                        'no tiene configurado el codigo de impuesto' ;
                xx_ex_error_pk.ADD('El tipo de transaccion Id: ' || p_cust_trx_type_id ||
                        'no tiene configurado el codigo de impuesto');
                        RETURN FALSE;
        END IF;

        p_global_attribute_category := 'JL.'||l_country||'.ARXTWMAI.LINES';

    xx_debug_pk.debug('getItemGlobals -');
    RETURN TRUE;

EXCEPTION
WHEN NO_DATA_FOUND THEN
        p_errmsg := 'No se encontraron los flexfields globales para el item('||
                p_inventory_item_id || ') organizacion(' || p_organization_id ||')';
        xx_ex_error_pk.ADD('No se encontraron los flexfields globales para el item('||
                p_inventory_item_id || ') organizacion(' || p_organization_id ||')');
        RETURN FALSE;

WHEN OTHERS THEN
        p_errmsg := 'Error funcion:getItemGlobals - '||SQLERRM;
    xx_ex_error_pk.ADD('Error funcion:getItemGlobals - '||SQLERRM);
        RETURN TRUE;
END; --}


-------------------------------------------------------------
-- Esta funcion obtiene los flexfields globales correspondientes
-- a un item de memo line.
-------------------------------------------------------------
FUNCTION getItemGlobals (
        p_memo_line_id              IN  NUMBER,
        p_cust_trx_type_id          IN  NUMBER,
        p_global_attribute_category OUT VARCHAR2,
        p_global_attribute2         OUT VARCHAR2,
        p_global_attribute3         OUT VARCHAR2,
        p_vat_tax_code              OUT VARCHAR2,
        p_errmsg                    OUT VARCHAR2) RETURN BOOLEAN
IS
  l_country                   HR_ORGANIZATION_UNITS_V.country%type;
  l_org_id                    NUMBER;

BEGIN --{

    xx_debug_pk.debug('getItemGlobals +');
    -- R12
    l_org_id := mo_global.get_current_org_id;
    --

    select country
      into l_country
      from HR_ORGANIZATION_UNITS_V
     where organization_id = l_org_id;

    -- Instalacion en Colombia
    IF l_country = 'AR' THEN

      SELECT  global_attribute1, -- Clasificacion Fiscal del Item
              global_attribute2  -- Transaction Type del Item
      INTO    p_global_attribute2,
              p_global_attribute3
      FROM    ar_memo_lines
      WHERE   memo_line_id     = p_memo_line_id;
    END IF;

    SELECT global_attribute4
    INTO p_vat_tax_code
    FROM ra_cust_trx_types
    WHERE cust_trx_type_id = p_cust_trx_type_id;

        IF (p_vat_tax_code IS NULL) THEN
                p_errmsg := 'El tipo de transaccion Id: ' || p_cust_trx_type_id ||
                                'no tiene configurado el codigo de impuesto' ;
                xx_ex_error_pk.ADD('El tipo de transaccion Id: ' || p_cust_trx_type_id
                                      ||'no tiene configurado el codigo de impuesto');
                        RETURN FALSE;
        END IF;

    p_global_attribute_category := 'JL.'||l_country||'.ARXTWMAI.LINES';


    xx_debug_pk.debug('getItemGlobals -');
    RETURN TRUE;

EXCEPTION
    WHEN NO_DATA_FOUND THEN
            p_errmsg := 'No se encontraron los flexfields globales para el Memo:'
                            ||p_memo_line_id;
            xx_ex_error_pk.ADD('No se encontraron los flexfields globales para el Memo:'
                                  ||p_memo_line_id);
        RETURN FALSE;
    WHEN OTHERS THEN
            p_errmsg := 'Error funcion:getItemGlobals - '||SQLERRM;
        xx_ex_error_pk.ADD('Error funcion:getItemGlobals - '||SQLERRM);
        RETURN FALSE;
END; --}


-------------------------------------------------------------
-- Esta funcion la direccion del cliente teniendo en cuenta
-- el address_id
-------------------------------------------------------------
FUNCTION getAdressName(
                p_address_id   IN  NUMBER,
                p_address_name OUT VARCHAR2,
                p_errmsg       OUT VARCHAR2) RETURN BOOLEAN
IS
BEGIN


    xx_debug_pk.debug('getAdressName +');

       SELECT hl.address1
       INTO p_address_name
       FROM   hz_cust_acct_sites_all hcas
            , hz_locations           hl
            , hz_party_sites         hps
       WHERE hcas.cust_acct_site_id  = p_address_id
       AND   hcas.party_site_id      = hps.party_site_id
       AND   hl.location_id          = hps.location_id
       ;
        RETURN TRUE;

    xx_debug_pk.debug('Address Name:'||p_address_name);
    xx_debug_pk.debug('getAdressName -');

    RETURN TRUE;

EXCEPTION
    WHEN NO_DATA_FOUND THEN
        p_errmsg := 'Error al buscar la direccion del cliente.'
                ||' No se encontro el address_id: '
                ||  p_address_id;
        xx_ex_error_pk.ADD('Error al buscar la direccion del cliente.'
                ||' No se encontro el address_id: '
                ||  p_address_id);
        RETURN FALSE;

    WHEN OTHERS THEN
        xx_ex_error_pk.ADD('Error funcion:getAddressName - '||SQLERRM);
        RETURN FALSE;
END;


-------------------------------------------------------------
-- Esta funcion el nombre del cliente teniendo en cuenta
-- el customer_id
-------------------------------------------------------------
FUNCTION getCustomerName(
                p_customer_id   IN  NUMBER,
                p_customer_name OUT VARCHAR2,
                p_errmsg        OUT VARCHAR2) RETURN BOOLEAN
IS
BEGIN


    xx_debug_pk.debug('getCustomerName +');

    SELECT  hp.party_name
      INTO  p_customer_name
      FROM  hz_cust_accounts   hca
          , hz_parties         hp
     WHERE  hca.cust_account_id  = p_customer_id
     AND    hp.party_id          = hca.party_id ;

    xx_debug_pk.debug('Customer Name:'  ||p_customer_name);
    xx_debug_pk.debug('getCustomerName -');

    RETURN TRUE;

EXCEPTION
    WHEN NO_DATA_FOUND THEN
        p_errmsg := 'Error al buscar la el nombre del cliente.'
                ||' No se encontro el customer_id: '
                ||  p_customer_id;
        xx_ex_error_pk.ADD('Error al buscar la el nombre del cliente.'
                ||' No se encontro el customer_id: '
                ||  p_customer_id);
        RETURN FALSE;

    WHEN OTHERS THEN
        xx_ex_error_pk.ADD('Error funcion:getCustomerName - '||SQLERRM);
        RETURN FALSE;
END;


--------------------------------------------------------------------
-- Funcion que obtiene el BATCH localizado
-- dada la letra , las condiciones del cliente
-- el  punto de venta y el tipo de transaccion
-- Si se pasa como parametro FOREIGN: significa que quiere el batch importado.
-- Como la letra  y el punto de venta esta asociado al importado, no hay
-- que buscar nada mas, el que obtiene es el asociado.
-- Si se pasa como parametro INV: Sign. que quiere el batch manual, con lo cual
-- busca las condiciones relac. al importado y despues busca el batch manual
-- que apunta al importado detectado anteriormente.
-- Recibe como parametro la direccion de envio y facturacion del cliente
-- para saber cual tomar.
-- Retorna el Id y el Name del batch asociado
--------------------------------------------------------------------
FUNCTION getBatchSource (
    p_cust_trx_type_id      IN  NUMBER,
    p_batch_source_type     IN  VARCHAR2, -- valores posibles FOREIGN o INV
    p_bill_address_id       IN  NUMBER,
    p_ship_address_id       IN  NUMBER,
    p_date                  IN  DATE,
    p_batch_source_id       OUT NUMBER,
    p_batch_source_name     OUT VARCHAR,
    p_errmsg                OUT VARCHAR2)
RETURN BOOLEAN
IS
  l_contributor_class_code    VARCHAR2(150);
  l_organization_class_code   VARCHAR2(150);
  l_tax_category_id           NUMBER;
  l_org_attribute_name        VARCHAR2(30);
  l_org_attribute_value       VARCHAR2(30);
  l_address_id                NUMBER;
  v_dummy                     VARCHAR2(60);
  l_cust_attribute_name       VARCHAR2(30);
  l_cust_attribute_value      VARCHAR2(30);
  l_document_letter           VARCHAR2(1);
  l_so_org_id                 NUMBER;
  l_batch_source_id           NUMBER;
  l_batch_source_name         VARCHAR2(50);
  l_cus_cls_flag              VARCHAR2(1);
  error_condition             EXCEPTION;
  l_org_id                    NUMBER;
  l_country                   HR_ORGANIZATION_UNITS_V.country%type;


BEGIN

    xx_debug_pk.debug('Get_Batch_Source_Id +');
    xx_debug_pk.debug('PARAMETERS IN:');
    xx_debug_pk.debug('p_cust_trx_type_id:'  ||p_cust_trx_type_id);
    xx_debug_pk.debug('p_batch_source_type:' ||p_batch_source_type);
    xx_debug_pk.debug('p_bill_address_id:'   ||p_bill_address_id);
    xx_debug_pk.debug('p_ship_address_id:'   ||p_ship_address_id);
    xx_debug_pk.debug('p_date:'              ||p_date);

    -- R12
    l_org_id := mo_global.get_current_org_id;
    --

    select country
      into l_country
      from HR_ORGANIZATION_UNITS_V
     where organization_id = l_org_id;

    -- Si es nula la direccion de envio tomo la de facturacion
    -- si no es la de envio

    l_address_id := p_ship_address_id;
    IF (p_ship_address_id IS NULL) THEN --{
        l_address_id := p_bill_address_id;
    END IF; --}

    -- Obtengo el codigo de contribuyente de la direccion del cliente
    BEGIN
    SELECT ra.global_attribute8
    INTO   l_contributor_class_code
    FROM   hz_cust_acct_sites ra
    WHERE  ra.cust_acct_site_id = l_address_id ;


    xx_debug_pk.debug('Contributor class code '|| l_contributor_class_code);

    IF  l_contributor_class_code IS NULL THEN --{
        xx_debug_pk.debug('Esta en nulo el global attribute8 '||
                'de tabla de direcciones de clientes');
        xx_ex_error_pk.ADD('La clase de contribuyente no esta definida '||
                'para la direccion de envio o facturacion actual');
        p_errmsg := 'La clase de contribuyente no esta definida '||
                'para la direccion de envio o facturacion actual';
        RETURN FALSE;
    END IF; --}

    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            xx_debug_pk.debug('Address Id invalid '|| l_address_id);
            xx_ex_error_pk.ADD('El domicilio de facturacion del cliente '||
            'no es valido.Id: '|| l_address_id);
            p_errmsg := 'El domicilio de facturacion del cliente '||
            'no es valido.Id: '|| l_address_id;
        RETURN FALSE;
    END;

     -- Get Organization class code
    l_so_org_id := Oe_Profile.value('SO_ORGANIZATION_ID');
    IF ( l_so_org_id IS NULL ) THEN --{
        xx_ex_error_pk.ADD('El perfil so_organization_id no esta seteado.');
        p_errmsg := 'El perfil so_organization_id esta en nulo.Verifique ';
        RETURN FALSE;
    END IF; --}

    BEGIN
        SELECT hrl.global_attribute1
        INTO   l_organization_class_code
        FROM   hr_locations hrl,
        hr_organization_units hrou
        WHERE  hrou.organization_id = l_so_org_id
        AND    hrl.location_id = hrou.location_id;

        -- busca si es nula la clase de org.
        IF ( l_organization_class_code IS NULL ) THEN
            xx_ex_error_pk.ADD('La clase asociada de la organizacion: '
            || '(Global attribute1) esta en nulo:' || l_so_org_id);
            p_errmsg := 'La clase asociada de la organizacion: '
            || '(Global attribute1) esta en nulo:' || l_so_org_id;
        RETURN FALSE;
        END IF;

        xx_debug_pk.debug('Organization class code '
                           ||l_organization_class_code);

    EXCEPTION WHEN NO_DATA_FOUND THEN
        xx_debug_pk.debug('Inv Org Id invalid :'|| l_so_org_id,0);
        p_errmsg := 'Nulo o Invalido.Ingrese una organizacion de inventario'||
            ' correcta. Perfil (SO_ORGANIZATION_ID): ' ||  l_so_org_id;
        xx_ex_error_pk.ADD('Nulo o Invalido.Ingrese una organizacion de ' ||
            ' inventario correcta. Perfil (SO_ORGANIZATION_ID): '||l_so_org_id);

        RETURN FALSE;
    END;

    -- VRIzzo: Inicio de MOdificacion (23-OCT-2007)
    -- Se agrego el IF

    IF l_country != 'CO' THEN

       -- Get VAT tax category from document letter table
       BEGIN
           SELECT DISTINCT tax_category_id
           INTO   l_tax_category_id
           FROM   jl_ar_ar_doc_letter
           WHERE  SYSDATE BETWEEN  start_date_active AND end_date_active;

       EXCEPTION WHEN NO_DATA_FOUND THEN
           xx_debug_pk.debug('No estan seteadas letras : jl_ar_ar_doc_letter');
           p_errmsg := 'Configure las letras de documento en la ventana '||
                       ' de Asignaciones de Letra de Documento de IVA.' ;
           xx_debug_pk.debug('Configure las letras de documento en la ventana '||
                       ' de Asignaciones de Letra de Documento de IVA.');
           xx_ex_error_pk.ADD(p_errmsg);

           RETURN FALSE;
       END;
    END IF ;
    -- VRIzzo: FIN de MOdificacion (23-OCT-2007)

    -- Get condition and value for organization class code and tax category
    IF l_organization_class_code IS NOT NULL AND
     l_tax_category_id IS NOT NULL THEN
    BEGIN
          SELECT tax_attribute_name, tax_attribute_value
          INTO   l_org_attribute_name, l_org_attribute_value
          FROM   jl_zz_ar_tx_att_cls cls, jl_zz_ar_tx_categ cat
          WHERE  cls.tax_attr_class_type = 'ORGANIZATION_CLASS'
          AND    cls.tax_attr_class_code = l_organization_class_code
          AND    cls.tax_category_id = l_tax_category_id
          AND    cls.tax_category_id = cat.tax_category_id
          AND    cls.tax_attribute_name = cat.org_tax_attribute;

          xx_debug_pk.debug('Organization condition '
                            ||l_org_attribute_name);
          xx_debug_pk.debug('Organization condition value '||
                            l_org_attribute_value);

    EXCEPTION WHEN NO_DATA_FOUND THEN
            xx_debug_pk.debug('Organization attributes not found');
            p_errmsg := 'Las clases de condicion para el codigo de '||
                        'clase de organizacion no estan definidas '||
            'para la direccion de organizacion de inventario actual.';
            xx_ex_error_pk.ADD('Las clases de condicion para el codigo de'||
                        'clase de organizacion no estan definidas '||
            'para la direccion de organizacion de inventario actual.');
            RETURN FALSE;
    END;
    END IF;


    -- Get condition and value for contributor class code and tax category
    IF l_contributor_class_code IS NOT NULL AND

        l_tax_category_id IS NOT NULL THEN

        SELECT NVL(cas.global_attribute9,'N')
        INTO  l_cus_cls_flag
        FROM  hz_cust_acct_sites cas
        WHERE cas.cust_acct_site_id = l_address_id;

        IF l_cus_cls_flag = 'Y' THEN
            BEGIN
                SELECT tax_attribute_name, tax_attribute_value
                INTO   l_cust_attribute_name, l_cust_attribute_value
                FROM   jl_zz_ar_tx_cus_cls cus, jl_zz_ar_tx_categ cat
                WHERE  cus.tax_attr_class_code =  l_contributor_class_code
                AND    cus.address_id       = l_address_id
                AND    cus.tax_category_id  = l_tax_category_id
                AND    cus.tax_category_id  = cat.tax_category_id
                AND    cus.tax_attribute_name = cat.cus_tax_attribute;

                xx_debug_pk.debug(  'Contributor condition '
                                    ||l_cust_attribute_name);
                xx_debug_pk.debug(  'Contributor condition value '
                                    ||l_cust_attribute_value);

                EXCEPTION WHEN NO_DATA_FOUND THEN
                    xx_debug_pk.debug('Contributor condition not found ');
                    p_errmsg := 'Los detalles de clase de impuesto no'
                    ||' estan definidos para la direccion de envio o fact.'
                    ||' del cliente.';
                    xx_ex_error_pk.ADD('Los detalles de clase de impuesto '
                    ||'no estan definidos para la direccion de envio o '
                    ||'fact. del cliente.');
                    RETURN FALSE;
            END;
        ELSE
            BEGIN
                SELECT  tax_attribute_name,
                        tax_attribute_value
                INTO    l_cust_attribute_name,
                        l_cust_attribute_value
                FROM    jl_zz_ar_tx_att_cls att,
                        jl_zz_ar_tx_categ cat
                WHERE   att.tax_attr_class_type = 'CONTRIBUTOR_CLASS'
                AND     att.tax_attr_class_code =  l_contributor_class_code
                AND     att.tax_category_id = l_tax_category_id
                AND     att.tax_category_id = cat.tax_category_id ;

                xx_debug_pk.debug('Contributor condition '
                        ||l_cust_attribute_name);
                xx_debug_pk.debug('Contributor condition value '
                        ||l_cust_attribute_value);

            EXCEPTION WHEN NO_DATA_FOUND THEN
                xx_debug_pk.debug('Contributor condition not found ');
                p_errmsg := 'Los detalles de clase de impuesto no estan '||
                'definidos para la direccion de envio o fact. del cliente';
                xx_ex_error_pk.ADD('Los detalles de clase de impuesto no'
                ||' estan definidos para la direccion de envio o fact. del'
                ||' cliente');

                RETURN FALSE;

            END;
        END IF;
    END IF;


    --  Get document letter for Organization and contributor conditions
    --  and values and tax category
    IF  l_org_attribute_name    IS NOT NULL AND
        l_org_attribute_value   IS NOT NULL AND
        l_cust_attribute_name   IS NOT NULL AND
        l_cust_attribute_value  IS NOT NULL THEN

       BEGIN

            SELECT document_letter
            INTO   l_document_letter
            FROM   jl_ar_ar_doc_letter
            WHERE tax_category_id        = l_tax_category_id
            AND  org_tax_attribute_name  = l_org_attribute_name
            AND  org_tax_attribute_value = l_org_attribute_value
            AND  con_tax_attribute_name  = l_cust_attribute_name
            AND  con_tax_attribute_value = l_cust_attribute_value
            AND  NVL (p_date, SYSDATE)
                BETWEEN start_date_active AND end_date_active;

            xx_debug_pk.debug('Document letter is '||l_document_letter);

       EXCEPTION WHEN NO_DATA_FOUND THEN
            xx_debug_pk.debug('Document letter not found ');
            p_errmsg := 'Configure una letra de documento en la ventana '
                        ||'de Asignaciones de Letra de Documento de IVA.';
            xx_ex_error_pk.ADD('Configure una letra de documento en la '
                        ||'ventana '
                        ||'de Asignaciones de Letra de Documento de IVA.');
            RETURN FALSE;
       END;
    END IF;

    IF l_document_letter IS NOT NULL THEN

        -- Me fijo si el Id de tipo de transaccion es valido
        BEGIN
            SELECT name
            INTO v_dummy
            FROM ra_cust_trx_types
            WHERE cust_trx_type_id = p_cust_trx_type_id;

        EXCEPTION
            WHEN NO_DATA_FOUND THEN
                p_errmsg := 'No existe el tipo de transaccion -Id: ' ||
                p_cust_trx_type_id || ' pasado como parametro';
                xx_ex_error_pk.ADD('No existe el tipo de transaccion -Id: ' ||
                p_cust_trx_type_id || ' pasado como parametro');
            RETURN FALSE;
        END;

        BEGIN
            -- Siempre selecciono primero el Batch Importado
            -- si solo necesito el importado, no sigue

            SELECT  ty.batch_source_id, src.name
            INTO    l_batch_source_id,
                    l_batch_source_name
            FROM
                    jg_zz_ar_src_trx_ty ty,
                    ra_batch_sources src
            WHERE
                    ty.cust_trx_type_id = p_cust_trx_type_id
            AND     ty.batch_source_id = src.batch_source_id
            AND     src.global_attribute3 = l_document_letter
            AND     src.batch_source_type =  'FOREIGN'
            AND     ty.enable_flag = 'Y'
            AND     src.status = 'A'
            AND     TRUNC(SYSDATE) BETWEEN start_date
            AND     NVL(end_date, TRUNC(SYSDATE));

            xx_debug_pk.debug(  'Batch Importado detectado: '
                                ||l_batch_source_id);

        EXCEPTION WHEN NO_DATA_FOUND THEN
            xx_debug_pk.debug('Imported Batch source not found');
            p_errmsg := 'No existe un origen de lote importado para la '||
            'combinacion de tipo de transaccion ('  ||
            v_dummy || ') tipo ('|| p_batch_source_type ||
            ') y letra ('|| l_document_letter ||
            '). Revise la config. de relaciones de origenes y tipos de '||
            'transaccion';
            xx_ex_error_pk.ADD('No existe un origen de lote importado para la'
            ||'combinacion de tipo de transaccion ('  ||
            v_dummy  || ') tipo ('|| p_batch_source_type ||
            ') y letra ('|| l_document_letter ||
            '). Revise la config. de relaciones de origenes y tipos de '||
            'transaccion');
            xx_ex_error_pk.ADD(p_errmsg);
             RETURN FALSE;

        WHEN TOO_MANY_ROWS THEN
            xx_debug_pk.debug('More than one batch source found');
            p_errmsg := 'Multiples registros en lotes importados para la '||
            'combinacion: tipo de transaccion ('  ||
            v_dummy ||
            ') tipo ('|| p_batch_source_type || ') y letra ('||
            l_document_letter ||
            '). Revise la config. de relaciones de origenes y tipos de '||
            'transaccion';
            xx_ex_error_pk.ADD('Multiples registros en lotes importados '||
            'para la combinacion: tipo de transaccion ('  ||
            v_dummy||
            ') tipo ('|| p_batch_source_type || ') y letra ('||
            l_document_letter ||
            '). Revise la config. de relaciones de origenes y tipos de '||
            'transaccion');
            xx_ex_error_pk.ADD(p_errmsg);
            RETURN FALSE;
        END;
    END IF;

    IF (p_batch_source_type = 'INV') THEN

      IF l_country != 'CO' THEN
        -- Si el parametro fue pedir el Manual, tengo que obtener el manual
        -- que relaciona al importado para este tipo de transaccion
        -- deberia encontrar solo uno para este tipo de transaccion
        BEGIN
        SELECT src2.batch_source_id
        INTO   l_batch_source_id
        FROM   ra_batch_sources src2
        WHERE
               src2.global_attribute1 = TO_CHAR (l_batch_source_id)
        AND    src2.status = 'A';

        EXCEPTION
          WHEN NO_DATA_FOUND THEN
          xx_debug_pk.debug('Manual Batch source not found');
                p_errmsg := 'No existe un origen de lote Manual para la '||
                'combinacion de tipo de transaccion ('  ||
                v_dummy  || ') tipo ('|| p_batch_source_type ||
                ') y letra ('|| l_document_letter ||
                '). Origen de Lote Importado:'||
                l_batch_source_name||
                '. Revise la config. de relaciones de origenes y tipos de '||
                'transaccion';
                xx_debug_pk.debug('No existe un origen de lote Manual '||
                'para la combinacion de tipo de transaccion ('  ||
                v_dummy ||  ') tipo ('|| p_batch_source_type ||
                ') y letra ('|| l_document_letter ||
                '). Origen de Lote Importado:'||
                l_batch_source_name||
                '. Revise la config. de relaciones de origenes y tipos de '||
                'transaccion');
                xx_ex_error_pk.ADD(p_errmsg);
                 RETURN FALSE;

        WHEN TOO_MANY_ROWS THEN
                xx_debug_pk.debug('More than one manual batch source found');
                p_errmsg := 'Multiples registros en lotes Manual para '||
                'combinacion: tipo de transaccion ('  ||
                v_dummy ||
                  ') tipo ('|| p_batch_source_type || ') y letra ('||
                l_document_letter ||
                '). Revise la config. de relaciones de origenes y tipos de '||
                'transaccion';

                xx_debug_pk.debug('Multiples registros en lotes '||
                'Manual para combinacion: tipo de transaccion ('  ||
                v_dummy ||
                  ') tipo ('|| p_batch_source_type || ') y letra ('||
                l_document_letter ||
                '). Revise la config. de relaciones de origenes y tipos de '||
                'transaccion');
                xx_ex_error_pk.ADD(p_errmsg);
                RETURN FALSE;
        END;
      ELSE

         BEGIN
            SELECT src.batch_source_id
              INTO l_batch_source_id
              FROM oe_transaction_types_v ott
                 , ra_batch_sources src
             WHERE cust_trx_type_id = p_cust_trx_type_id
               AND src.status = 'A'
               AND src.batch_source_type =  'FOREIGN'
               AND ott.INVOICE_SOURCE_ID = src.batch_source_id
               AND TRUNC(SYSDATE) BETWEEN start_date
               AND NVL(end_date, TRUNC(SYSDATE));
         EXCEPTION
              WHEN NO_DATA_FOUND THEN
                   xx_debug_pk.debug('Batch Importado source not found');
                   p_errmsg := 'No existe un origen de lote Importado para la '||
                   'combinacion de tipo de pedido y tipo de transaccion';
                   xx_ex_error_pk.ADD(p_errmsg);
                   RETURN FALSE;
              WHEN TOO_MANY_ROWS THEN
                   xx_debug_pk.debug('More than one Foreign batch source found');
                   p_errmsg := 'Multiples registros en lotes Importado para '||
                   'combinacion de tipo de pedido y tipo de transaccion';
                   xx_ex_error_pk.ADD(p_errmsg);
                   RETURN FALSE;
         END;

      END IF ; --> FIN de l_country != 'CO'
    END IF;

    BEGIN
        IF l_batch_source_id IS NOT NULL
        THEN
            SELECT name
            INTO   p_batch_source_name
            FROM   ra_batch_sources
            WHERE  batch_source_id = l_batch_source_id;
        END IF;
        p_batch_source_id := l_batch_source_id;
      END;


    xx_debug_pk.debug('getBatchSource -');
    RETURN TRUE;
END;

-------------------------------------------------------------------------
-- Esta Funcion es copia de una funcion standard privada de de OM para
-- redondear. (oe_invoice_pub.Rounded_Amount)
--
-------------------------------------------------------------------------
FUNCTION Get_Tipo_Cantidad_Facturar
                       (p_condicion_venta        IN   VARCHAR2,
                        p_concepto_id            IN   NUMBER,
                        x_tipo_cantidad_facturar OUT  VARCHAR2,
                        x_errmsg                 OUT  VARCHAR2)
RETURN BOOLEAN
IS

v_concepto_fob_id   NUMBER;
v_precision         NUMBER;
v_ext_precision     NUMBER;
v_min_acct_unit     NUMBER;
v_concepto_a_fc     NUMBER;
BEGIN

    xx_debug_pk.debug('Get_Tipo_Cantidad_Facturar +');
    xx_debug_pk.debug('Parametros : Condicion Venta -> ' ||p_condicion_venta
                || ' Concepto_ID -> ' || p_concepto_id);

    IF (NOT xx_ex_fob_details_pk.get_concepto_id (
                                 'FOB'
                               , v_concepto_fob_id
                               , x_errmsg
                               )) THEN

       xx_debug_pk.debug('Get_Tipo_Cantidad_Facturar - Error al recuperar'
                 || ' concepto FOB');
       RETURN xx_ex_gral_pk.g_salida_error;

    END IF;

    -- Si es el concepto FOB sigo de largo ya que no se parametriza
    -- y siempre le corresponde la cantidad_neta.
    IF p_concepto_id = v_concepto_fob_id THEN
       x_tipo_cantidad_facturar := 'NETA';
       xx_debug_pk.debug('Get_Tipo_Cantidad_Facturar -');
       RETURN xx_ex_gral_pk.g_salida_ok;
    END IF;

    -- Recupera el tipo de cantidad a facturar.
    -- Lo agrupa porque el mismo concepto puede estar dado de alta
    -- dos veces (Cabecera y Linea). Lo que no se permite es que
    -- tengan configurados dos tipos de cantidades distintas.
    SELECT concepto_id, cant_a_facturar_lookup_code
    INTO   v_concepto_a_fc, x_tipo_cantidad_facturar
    FROM   xx_ex_cptos_por_cond_venta
    WHERE  concepto_id     = p_concepto_id
    AND    condicion_venta = p_condicion_venta
    AND    NVL(fecha_inactivo, SYSDATE) >= SYSDATE
    GROUP BY concepto_id, cant_a_facturar_lookup_code;

    xx_debug_pk.debug('Parametros Salida: Tipo Cantidad Factuar'
                      || x_tipo_cantidad_facturar);
    xx_debug_pk.debug('Get_Tipo_Cantidad_Facturar -');

    RETURN xx_ex_gral_pk.g_salida_ok;

EXCEPTION
    WHEN TOO_MANY_ROWS THEN
        x_errmsg := 'GetTipoCantidadFacturar. Existen distintos tipos de '||
                    'cantidad a facturar para la misma condicion de venta ('||
                    p_condicion_venta||') concepto_id (' ||p_concepto_id||')';
        xx_ex_error_pk.ADD( x_errmsg);
        RETURN xx_ex_gral_pk.g_salida_error;
    WHEN OTHERS THEN
        x_errmsg    := 'Error general en GetTipoCantidadFacturar.' || SQLERRM ||
                        ' - p_condicion_venta(' || p_condicion_venta ||
                        ') - p_concepto_id(' || p_concepto_id ||
                        ') -x_tipo_cantidad_facturar(' || x_tipo_cantidad_facturar || ')';
        xx_ex_error_pk.ADD( x_errmsg);
        RETURN xx_ex_gral_pk.g_salida_error;
END Get_Tipo_Cantidad_Facturar;


-------------------------------------------------------------------------
-- Esta Funcion es copia de una funcion standard privada de de OM para
-- redondear. (oe_invoice_pub.Rounded_Amount)
--
-------------------------------------------------------------------------
FUNCTION roundedAmount (p_currency_code      IN   VARCHAR2,
                        p_unrounded_amount   IN   NUMBER,
                        p_rounded_amount     OUT  NUMBER,
                        p_errmsg             OUT  VARCHAR2)
RETURN BOOLEAN
IS

v_precision         NUMBER;
v_ext_precision     NUMBER;
v_min_acct_unit     NUMBER;
BEGIN

    xx_debug_pk.debug('Rounded_Amount +');
    xx_debug_pk.debug('Monto Original sin redondear:'||p_unrounded_amount);
    xx_debug_pk.debug('Moneda:'||p_currency_code);

    Fnd_Currency.GET_INFO(Currency_Code => p_currency_code,
                       PRECISION     => v_precision,
                       ext_precision => v_ext_precision,
                       min_acct_unit => v_min_acct_unit);

    IF (v_min_acct_unit = 0 OR v_min_acct_unit IS NULL) THEN
      p_rounded_amount := ROUND(p_unrounded_amount,  v_precision);
    ELSE
      p_rounded_amount := ROUND(p_unrounded_amount/v_min_acct_unit)*v_min_acct_unit;
    END IF;

    xx_debug_pk.debug('Monto Original redondeado:'||p_rounded_amount);
    xx_debug_pk.debug('Rounded_Amount -');


    RETURN TRUE;

EXCEPTION
    WHEN OTHERS THEN
        p_errmsg    := 'RoundedAmount -' || SQLERRM;
        xx_ex_error_pk.ADD('Error general en RoundedAmount'
                    ||'. '||SQLERRM);
        p_errmsg := 'Error general en RoundedAmount'
                    ||'. '||SQLERRM;
        RETURN FALSE;
END RoundedAmount;

-------------------------------------------------------------------------
-- insert_interface_line
--                Inserta una linea en la tabla de interface.
-------------------------------------------------------------------------
FUNCTION insInterfaceLine (
        p_interface_line    RA_INTERFACE_LINES_ALL%ROWTYPE,
        p_interface_line_id OUT     NUMBER,
        p_errmsg            OUT    VARCHAR2
)
RETURN BOOLEAN
IS

v_seq   NUMBER;
l_warehouse_id   NUMBER;
ins_warehouse_id NUMBER;
BEGIN


        xx_debug_pk.debug('InsInterfaceLine +');
        --
        /******************   Modificacion LH - 04/10/07   ********************/
        --
        SELECT Nvl(attribute6, 5555)
        INTO   l_warehouse_id
        FROM   ra_cust_trx_types
        WHERE  1=1
        AND    cust_trx_type_id =  p_interface_line.cust_trx_type_id;
        --
        IF l_warehouse_id != 5555 THEN
            --
            xx_debug_pk.debug('LH - l_warehouse_id '||To_Char(l_warehouse_id));
            ins_warehouse_id := l_warehouse_id;
            --
        ELSE
            --
            ins_warehouse_id := p_interface_line.warehouse_id;
            --
        END IF;
        /****************** Fin Modificacion LH - 04/10/07 ********************/
        -- Se recupera la secuencia
        SELECT  ra_customer_trx_lines_s.NEXTVAL
        INTO    v_seq
        FROM    dual;

        -- Se asigna la secuencia al registro de interface
        -- a insertar
        p_interface_line_id :=v_seq;

        INSERT INTO ra_interface_lines_all
-- RDOHMEN: Agregado 19-NOV-2003
          (
            interface_line_id,
            interface_line_context,
            interface_line_attribute1,
            interface_line_attribute2,
            interface_line_attribute3,
            interface_line_attribute4,
            interface_line_attribute5,
            interface_line_attribute6,
            interface_line_attribute7,
            interface_line_attribute8,
            batch_source_name,
            set_of_books_id,
            line_type,
            description,
            currency_code,
            amount,
            cust_trx_type_name,
            cust_trx_type_id,
            term_name,
            term_id,
            orig_system_batch_name,
            orig_system_bill_customer_ref,
            orig_system_bill_customer_id,
            orig_system_bill_address_ref,
            orig_system_bill_address_id,
            orig_system_bill_contact_ref,
            orig_system_bill_contact_id,
            orig_system_ship_customer_ref,
            orig_system_ship_customer_id,
            orig_system_ship_address_ref,
            orig_system_ship_address_id,
            orig_system_ship_contact_ref,
            orig_system_ship_contact_id,
            orig_system_sold_customer_ref,
            orig_system_sold_customer_id,
            link_to_line_id,
            link_to_line_context,
            link_to_line_attribute1,
            link_to_line_attribute2,
            link_to_line_attribute3,
            link_to_line_attribute4,
            link_to_line_attribute5,
            link_to_line_attribute6,
            link_to_line_attribute7,
            receipt_method_name,
            receipt_method_id,
            conversion_type,
            conversion_date,
            conversion_rate,
            customer_trx_id,
            trx_date,
            gl_date,
            document_number,
            trx_number,
            line_number,
            quantity,
            quantity_ordered,
            unit_selling_price,
            unit_standard_price,
            printing_option,
            interface_status,
            request_id,
            related_batch_source_name,
            related_trx_number,
            related_customer_trx_id,
            previous_customer_trx_id,
            credit_method_for_acct_rule,
            credit_method_for_installments,
            reason_code,
            tax_rate,
            tax_code,
            tax_precedence,
            exception_id,
            exemption_id,
            ship_date_actual,
            fob_point,
            ship_via,
            waybill_number,
            invoicing_rule_name,
            invoicing_rule_id,
            accounting_rule_name,
            accounting_rule_id,
            accounting_rule_duration,
            rule_start_date,
            primary_salesrep_number,
            primary_salesrep_id,
            sales_order,
            sales_order_line,
            sales_order_date,
            sales_order_source,
            sales_order_revision,
            purchase_order,
            purchase_order_revision,
            purchase_order_date,
            agreement_name,
            agreement_id,
            memo_line_name,
            memo_line_id,
            inventory_item_id,
            mtl_system_items_seg1,
            mtl_system_items_seg2,
            mtl_system_items_seg3,
            mtl_system_items_seg4,
            mtl_system_items_seg5,
            mtl_system_items_seg6,
            mtl_system_items_seg7,
            mtl_system_items_seg8,
            mtl_system_items_seg9,
            mtl_system_items_seg10,
            mtl_system_items_seg11,
            mtl_system_items_seg12,
            mtl_system_items_seg13,
            mtl_system_items_seg14,
            mtl_system_items_seg15,
            mtl_system_items_seg16,
            mtl_system_items_seg17,
            mtl_system_items_seg18,
            mtl_system_items_seg19,
            mtl_system_items_seg20,
            reference_line_id,
            reference_line_context,
            reference_line_attribute1,
            reference_line_attribute2,
            reference_line_attribute3,
            reference_line_attribute4,
            reference_line_attribute5,
            reference_line_attribute6,
            reference_line_attribute7,
            territory_id,
            territory_segment1,
            territory_segment2,
            territory_segment3,
            territory_segment4,
            territory_segment5,
            territory_segment6,
            territory_segment7,
            territory_segment8,
            territory_segment9,
            territory_segment10,
            territory_segment11,
            territory_segment12,
            territory_segment13,
            territory_segment14,
            territory_segment15,
            territory_segment16,
            territory_segment17,
            territory_segment18,
            territory_segment19,
            territory_segment20,
            attribute_category,
            attribute1,
            attribute2,
            attribute3,
            attribute4,
            attribute5,
            attribute6,
            attribute7,
            attribute8,
            attribute9,
            attribute10,
            attribute11,
            attribute12,
            attribute13,
            attribute14,
            attribute15,
            header_attribute_category,
            header_attribute1,
            header_attribute2,
            header_attribute3,
            header_attribute4,
            header_attribute5,
            header_attribute6,
            header_attribute7,
            header_attribute8,
            header_attribute9,
            header_attribute10,
            header_attribute11,
            header_attribute12,
            header_attribute13,
            header_attribute14,
            header_attribute15,
            comments,
            internal_notes,
            initial_customer_trx_id,
            ussgl_transaction_code_context,
            ussgl_transaction_code,
            acctd_amount,
            customer_bank_account_id,
            customer_bank_account_name,
            uom_code,
            uom_name,
            document_number_sequence_id,
            link_to_line_attribute10,
            link_to_line_attribute11,
            link_to_line_attribute12,
            link_to_line_attribute13,
            link_to_line_attribute14,
            link_to_line_attribute15,
            link_to_line_attribute8,
            link_to_line_attribute9,
            reference_line_attribute10,
            reference_line_attribute11,
            reference_line_attribute12,
            reference_line_attribute13,
            reference_line_attribute14,
            reference_line_attribute15,
            reference_line_attribute8,
            reference_line_attribute9,
            interface_line_attribute10,
            interface_line_attribute11,
            interface_line_attribute12,
            interface_line_attribute13,
            interface_line_attribute14,
            interface_line_attribute15,
            interface_line_attribute9,
            vat_tax_id,
            reason_code_meaning,
            last_period_to_credit,
            paying_customer_id,
            paying_site_use_id,
            tax_exempt_flag,
            tax_exempt_reason_code,
            tax_exempt_reason_code_meaning,
            tax_exempt_number,
            sales_tax_id,
            created_by,
            creation_date,
            last_updated_by,
            last_update_date,
            last_update_login,
            location_segment_id,
            movement_id,
            org_id,
            amount_includes_tax_flag,
            header_gdf_attr_category,
            header_gdf_attribute1,
            header_gdf_attribute2,
            header_gdf_attribute3,
            header_gdf_attribute4,
            header_gdf_attribute5,
            header_gdf_attribute6,
            header_gdf_attribute7,
            header_gdf_attribute8,
            header_gdf_attribute9,
            header_gdf_attribute10,
            header_gdf_attribute11,
            header_gdf_attribute12,
            header_gdf_attribute13,
            header_gdf_attribute14,
            header_gdf_attribute15,
            header_gdf_attribute16,
            header_gdf_attribute17,
            header_gdf_attribute18,
            header_gdf_attribute19,
            header_gdf_attribute20,
            header_gdf_attribute21,
            header_gdf_attribute22,
            header_gdf_attribute23,
            header_gdf_attribute24,
            header_gdf_attribute25,
            header_gdf_attribute26,
            header_gdf_attribute27,
            header_gdf_attribute28,
            header_gdf_attribute29,
            header_gdf_attribute30,
            line_gdf_attr_category,
            line_gdf_attribute1,
            line_gdf_attribute2,
            line_gdf_attribute3,
            line_gdf_attribute4,
            line_gdf_attribute5,
            line_gdf_attribute6,
            line_gdf_attribute7,
            line_gdf_attribute8,
            line_gdf_attribute9,
            line_gdf_attribute10,
            line_gdf_attribute11,
            line_gdf_attribute12,
            line_gdf_attribute13,
            line_gdf_attribute14,
            line_gdf_attribute15,
            line_gdf_attribute16,
            line_gdf_attribute17,
            line_gdf_attribute18,
            line_gdf_attribute19,
            line_gdf_attribute20,
            reset_trx_date_flag,
            payment_server_order_num,
            approval_code,
            address_verification_code,
            warehouse_id,
            translated_description,
            cons_billing_number,
            promised_commitment_amount,
            payment_set_id
          )
-- RDOHMEN: Fin Agregado 19-NOV-2003
        VALUES(
            v_seq,
            p_interface_line.interface_line_context,
            p_interface_line.interface_line_attribute1,
            p_interface_line.interface_line_attribute2,
            p_interface_line.interface_line_attribute3,
            p_interface_line.interface_line_attribute4,
            p_interface_line.interface_line_attribute5,
            p_interface_line.interface_line_attribute6,
            p_interface_line.interface_line_attribute7,
            p_interface_line.interface_line_attribute8,
            p_interface_line.batch_source_name,
            p_interface_line.set_of_books_id,
            p_interface_line.line_type,
            p_interface_line.description,
            p_interface_line.currency_code,
            p_interface_line.amount,
            p_interface_line.cust_trx_type_name,
            p_interface_line.cust_trx_type_id,
            p_interface_line.term_name,
            p_interface_line.term_id,
            p_interface_line.orig_system_batch_name,
            p_interface_line.orig_system_bill_customer_ref,
            p_interface_line.orig_system_bill_customer_id,
            p_interface_line.orig_system_bill_address_ref,
            p_interface_line.orig_system_bill_address_id,
            p_interface_line.orig_system_bill_contact_ref,
            p_interface_line.orig_system_bill_contact_id,
            p_interface_line.orig_system_ship_customer_ref,
            p_interface_line.orig_system_ship_customer_id,
            p_interface_line.orig_system_ship_address_ref,
            p_interface_line.orig_system_ship_address_id,
            p_interface_line.orig_system_ship_contact_ref,
            p_interface_line.orig_system_ship_contact_id,
            p_interface_line.orig_system_sold_customer_ref,
            p_interface_line.orig_system_sold_customer_id,
            p_interface_line.link_to_line_id,
            p_interface_line.link_to_line_context,
            p_interface_line.link_to_line_attribute1,
            p_interface_line.link_to_line_attribute2,
            p_interface_line.link_to_line_attribute3,
            p_interface_line.link_to_line_attribute4,
            p_interface_line.link_to_line_attribute5,
            p_interface_line.link_to_line_attribute6,
            p_interface_line.link_to_line_attribute7,
            p_interface_line.receipt_method_name,
            p_interface_line.receipt_method_id,
            p_interface_line.conversion_type,
            p_interface_line.conversion_date,
            p_interface_line.conversion_rate,
            p_interface_line.customer_trx_id,
            p_interface_line.trx_date,
            p_interface_line.gl_date,
            p_interface_line.document_number,
            p_interface_line.trx_number,
            p_interface_line.line_number,
            p_interface_line.quantity,
            p_interface_line.quantity_ordered,
            p_interface_line.unit_selling_price,
            p_interface_line.unit_standard_price,
            p_interface_line.printing_option,
            p_interface_line.interface_status,
            p_interface_line.request_id,
            p_interface_line.related_batch_source_name,
            p_interface_line.related_trx_number,
            p_interface_line.related_customer_trx_id,
            p_interface_line.previous_customer_trx_id,
            p_interface_line.credit_method_for_acct_rule,
            p_interface_line.credit_method_for_installments,
            p_interface_line.reason_code,
            p_interface_line.tax_rate,
            p_interface_line.tax_code,
            p_interface_line.tax_precedence,
            p_interface_line.exception_id,
            p_interface_line.exemption_id,
            p_interface_line.ship_date_actual,
            p_interface_line.fob_point,
            p_interface_line.ship_via,
            p_interface_line.waybill_number,
            p_interface_line.invoicing_rule_name,
            p_interface_line.invoicing_rule_id,
            p_interface_line.accounting_rule_name,
            p_interface_line.accounting_rule_id,
            p_interface_line.accounting_rule_duration,
            p_interface_line.rule_start_date,
            p_interface_line.primary_salesrep_number,
            p_interface_line.primary_salesrep_id,
            p_interface_line.sales_order,
            p_interface_line.sales_order_line,
            p_interface_line.sales_order_date,
            p_interface_line.sales_order_source,
            p_interface_line.sales_order_revision,
            p_interface_line.purchase_order,
            p_interface_line.purchase_order_revision,
            p_interface_line.purchase_order_date,
            p_interface_line.agreement_name,
            p_interface_line.agreement_id,
            p_interface_line.memo_line_name,
            p_interface_line.memo_line_id,
            p_interface_line.inventory_item_id,
            p_interface_line.mtl_system_items_seg1,
            p_interface_line.mtl_system_items_seg2,
            p_interface_line.mtl_system_items_seg3,
            p_interface_line.mtl_system_items_seg4,
            p_interface_line.mtl_system_items_seg5,
            p_interface_line.mtl_system_items_seg6,
            p_interface_line.mtl_system_items_seg7,
            p_interface_line.mtl_system_items_seg8,
            p_interface_line.mtl_system_items_seg9,
            p_interface_line.mtl_system_items_seg10,
            p_interface_line.mtl_system_items_seg11,
            p_interface_line.mtl_system_items_seg12,
            p_interface_line.mtl_system_items_seg13,
            p_interface_line.mtl_system_items_seg14,
            p_interface_line.mtl_system_items_seg15,
            p_interface_line.mtl_system_items_seg16,
            p_interface_line.mtl_system_items_seg17,
            p_interface_line.mtl_system_items_seg18,
            p_interface_line.mtl_system_items_seg19,
            p_interface_line.mtl_system_items_seg20,
            p_interface_line.reference_line_id,
            p_interface_line.reference_line_context,
            p_interface_line.reference_line_attribute1,
            p_interface_line.reference_line_attribute2,
            p_interface_line.reference_line_attribute3,
            p_interface_line.reference_line_attribute4,
            p_interface_line.reference_line_attribute5,
            p_interface_line.reference_line_attribute6,
            p_interface_line.reference_line_attribute7,
            p_interface_line.territory_id,
            p_interface_line.territory_segment1,
            p_interface_line.territory_segment2,
            p_interface_line.territory_segment3,
            p_interface_line.territory_segment4,
            p_interface_line.territory_segment5,
            p_interface_line.territory_segment6,
            p_interface_line.territory_segment7,
            p_interface_line.territory_segment8,
            p_interface_line.territory_segment9,
            p_interface_line.territory_segment10,
            p_interface_line.territory_segment11,
            p_interface_line.territory_segment12,
            p_interface_line.territory_segment13,
            p_interface_line.territory_segment14,
            p_interface_line.territory_segment15,
            p_interface_line.territory_segment16,
            p_interface_line.territory_segment17,
            p_interface_line.territory_segment18,
            p_interface_line.territory_segment19,
            p_interface_line.territory_segment20,
            p_interface_line.attribute_category,
            p_interface_line.attribute1,
            p_interface_line.attribute2,
            p_interface_line.attribute3,
            p_interface_line.attribute4,
            p_interface_line.attribute5,
            p_interface_line.attribute6,
            p_interface_line.attribute7,
            p_interface_line.attribute8,
            p_interface_line.attribute9,
            p_interface_line.attribute10,
            p_interface_line.attribute11,
            p_interface_line.attribute12,
            p_interface_line.attribute13,
            p_interface_line.attribute14,
            p_interface_line.attribute15,
            p_interface_line.header_attribute_category,
            p_interface_line.header_attribute1,
            p_interface_line.header_attribute2,
            p_interface_line.header_attribute3,
            p_interface_line.header_attribute4,
            p_interface_line.header_attribute5,
            p_interface_line.header_attribute6,
            p_interface_line.header_attribute7,
            p_interface_line.header_attribute8,
            p_interface_line.header_attribute9,
            p_interface_line.header_attribute10,
            p_interface_line.header_attribute11,
            p_interface_line.header_attribute12,
            p_interface_line.header_attribute13,
            p_interface_line.header_attribute14,
            p_interface_line.header_attribute15,
            p_interface_line.comments,
            p_interface_line.internal_notes,
            p_interface_line.initial_customer_trx_id,
            p_interface_line.ussgl_transaction_code_context,
            p_interface_line.ussgl_transaction_code,
            p_interface_line.acctd_amount,
            p_interface_line.customer_bank_account_id,
            p_interface_line.customer_bank_account_name,
            p_interface_line.uom_code,
            p_interface_line.uom_name,
            p_interface_line.document_number_sequence_id,
            p_interface_line.link_to_line_attribute10,
            p_interface_line.link_to_line_attribute11,
            p_interface_line.link_to_line_attribute12,
            p_interface_line.link_to_line_attribute13,
            p_interface_line.link_to_line_attribute14,
            p_interface_line.link_to_line_attribute15,
            p_interface_line.link_to_line_attribute8,
            p_interface_line.link_to_line_attribute9,
            p_interface_line.reference_line_attribute10,
            p_interface_line.reference_line_attribute11,
            p_interface_line.reference_line_attribute12,
            p_interface_line.reference_line_attribute13,
            p_interface_line.reference_line_attribute14,
            p_interface_line.reference_line_attribute15,
            p_interface_line.reference_line_attribute8,
            p_interface_line.reference_line_attribute9,
            to_char(ins_warehouse_id),  --ADR p_interface_line.interface_line_attribute10,
            p_interface_line.interface_line_attribute11,
            p_interface_line.interface_line_attribute12,
            p_interface_line.interface_line_attribute13,
            p_interface_line.interface_line_attribute14,
            p_interface_line.interface_line_attribute15,
            p_interface_line.interface_line_attribute9,
            p_interface_line.vat_tax_id,
            p_interface_line.reason_code_meaning,
            p_interface_line.last_period_to_credit,
            p_interface_line.paying_customer_id,
            p_interface_line.paying_site_use_id,
            p_interface_line.tax_exempt_flag,
            p_interface_line.tax_exempt_reason_code,
            p_interface_line.tax_exempt_reason_code_meaning,
            p_interface_line.tax_exempt_number,
            p_interface_line.sales_tax_id,
            p_interface_line.created_by,
            p_interface_line.creation_date,
            p_interface_line.last_updated_by,
            p_interface_line.last_update_date,
            p_interface_line.last_update_login,
            p_interface_line.location_segment_id,
            p_interface_line.movement_id,
            p_interface_line.org_id,
            p_interface_line.amount_includes_tax_flag,
            p_interface_line.header_gdf_attr_category,
            p_interface_line.header_gdf_attribute1,
            p_interface_line.header_gdf_attribute2,
            p_interface_line.header_gdf_attribute3,
            p_interface_line.header_gdf_attribute4,
            p_interface_line.header_gdf_attribute5,
            p_interface_line.header_gdf_attribute6,
            p_interface_line.header_gdf_attribute7,
            p_interface_line.header_gdf_attribute8,
            p_interface_line.header_gdf_attribute9,
            p_interface_line.header_gdf_attribute10,
            p_interface_line.header_gdf_attribute11,
            p_interface_line.header_gdf_attribute12,
            p_interface_line.header_gdf_attribute13,
            p_interface_line.header_gdf_attribute14,
            p_interface_line.header_gdf_attribute15,
            p_interface_line.header_gdf_attribute16,
            p_interface_line.header_gdf_attribute17,
            p_interface_line.header_gdf_attribute18,
            p_interface_line.header_gdf_attribute19,
            p_interface_line.header_gdf_attribute20,
            p_interface_line.header_gdf_attribute21,
            p_interface_line.header_gdf_attribute22,
            p_interface_line.header_gdf_attribute23,
            p_interface_line.header_gdf_attribute24,
            p_interface_line.header_gdf_attribute25,
            p_interface_line.header_gdf_attribute26,
            p_interface_line.header_gdf_attribute27,
            p_interface_line.header_gdf_attribute28,
            p_interface_line.header_gdf_attribute29,
            p_interface_line.header_gdf_attribute30,
            p_interface_line.line_gdf_attr_category,
            p_interface_line.line_gdf_attribute1,
            p_interface_line.line_gdf_attribute2,
            p_interface_line.line_gdf_attribute3,
            p_interface_line.line_gdf_attribute4,
            p_interface_line.line_gdf_attribute5,
            p_interface_line.line_gdf_attribute6,
            p_interface_line.line_gdf_attribute7,
            p_interface_line.line_gdf_attribute8,
            p_interface_line.line_gdf_attribute9,
            p_interface_line.line_gdf_attribute10,
            p_interface_line.line_gdf_attribute11,
            p_interface_line.line_gdf_attribute12,
            p_interface_line.line_gdf_attribute13,
            p_interface_line.line_gdf_attribute14,
            p_interface_line.line_gdf_attribute15,
            p_interface_line.line_gdf_attribute16,
            p_interface_line.line_gdf_attribute17,
            p_interface_line.line_gdf_attribute18,
            p_interface_line.line_gdf_attribute19,
            p_interface_line.line_gdf_attribute20,
            p_interface_line.reset_trx_date_flag,
            p_interface_line.payment_server_order_num,
            p_interface_line.approval_code,
            p_interface_line.address_verification_code,
            /************   Modificacion LH - 04/10/07   ***********/
            --p_interface_line.warehouse_id,
            ins_warehouse_id,
            /************ Fin Modificacion LH - 04/10/07 ***********/
            p_interface_line.translated_description,
            p_interface_line.cons_billing_number,
            p_interface_line.promised_commitment_amount,
            p_interface_line.payment_set_id);

        xx_debug_pk.debug(  'Se inserto un registro RA_INTERFACE_LINES_ALL.'
                            ||'Interface_line_id:'||v_seq);

        xx_debug_pk.debug('InsInterfaceLine -');

        RETURN TRUE;
EXCEPTION
    WHEN OTHERS THEN
        p_errmsg          := 'InsInterFaceLines -' || SQLERRM;
        xx_ex_error_pk.ADD('Error general al insertar en RA_INTERFACE_LINES_ALL'
                    ||'. '||SQLERRM);
        p_errmsg := 'Error general al insertar en RA_INTERFACE_LINES_ALL'
                    ||'. '||SQLERRM;

        RETURN FALSE;
END insInterfaceLine;


-- ---------------------------------------------------------------
-- Esta funcion devuelve el tipo de linea memo.
-- ---------------------------------------------------------------
FUNCTION    getMemoLineType (
            p_memo_line_id      IN  NUMBER,
            p_memo_line_type    OUT VARCHAR2,
            p_errmsg            OUT VARCHAR2)
            RETURN BOOLEAN
IS
BEGIN

    xx_debug_pk.debug('getMemoLineType +');

    SELECT  line_type
    INTO    p_memo_line_type
    FROM    ar_memo_lines
    WHERE   memo_line_id = p_memo_line_id;


    xx_debug_pk.debug('getMemoLineType -');
    RETURN TRUE;
EXCEPTION
    WHEN NO_DATA_FOUND THEN

        xx_ex_error_pk.ADD('No existe la linea de memo  '
                    ||' para el memo_line_id:'
                    || p_memo_line_id);
        p_errmsg := 'No existe la linea de memo '
                    ||' para el memo_line_id:'
                    || p_memo_line_id;

        RETURN FALSE;
    WHEN OTHERS THEN
        xx_ex_error_pk.ADD('Error general al recuperar la linea de memo '
                    ||' para el memo_line_id:'
                    || p_memo_line_id
                    ||'. '||SQLERRM);
        p_errmsg := 'Error general al recuperar la linea de memo '
                    ||' para el memo_line_id:'
                    || p_memo_line_id
                    ||'. '||SQLERRM;

        RETURN FALSE;
END getMemoLineType;


-- ---------------------------------------------------------------
-- Esta funcion devuelve el el site_us_id teniendo en cuenta el
-- address_id y el site_use_code.
-- ---------------------------------------------------------------
FUNCTION    getSiteUse (
            p_address_id        IN   NUMBER,
            p_tipo              IN   VARCHAR2,
            p_site_use_id       OUT  NUMBER,
            p_errmsg            OUT VARCHAR2)
            RETURN BOOLEAN
IS
BEGIN

    xx_debug_pk.debug('getSiteUser +');

    SELECT hcsu.site_use_id
      INTO p_site_use_id
      FROM hz_cust_site_uses        hcsu
         , hz_cust_acct_sites_all   hcas
         , hz_locations             hl
         , hz_party_sites           hps
      where hcas.cust_acct_site_id  = hcsu.cust_acct_site_id
      AND   hcas.party_site_id      = hps.party_site_id
      AND   hl.location_id          = hps.location_id
      AND   hcas.cust_acct_site_id  = p_address_id
      AND   hcsu.site_use_code      = p_tipo
      ;

    xx_debug_pk.debug('getSiteUser -');

    RETURN TRUE;

EXCEPTION
    WHEN NO_DATA_FOUND THEN

        xx_ex_error_pk.ADD('No existe el site para el uso:  '
                    ||p_tipo
                    ||' para el address ID:'
                    || p_address_id);
        p_errmsg := 'No existe el site para el uso:  '
                    ||p_tipo
                    ||' para el address ID:'
                    || p_address_id;

        RETURN FALSE;
    WHEN OTHERS THEN
        xx_ex_error_pk.ADD('Error general al recuperar el site para el uso '
                    ||p_tipo
                    ||' para el address ID:'
                    || p_address_id
                    ||'. '||SQLERRM);
        p_errmsg := 'Error general al recuperar site para el uso '
                    ||p_tipo
                    ||' para el address ID:'
                    || p_address_id
                    ||'. '||SQLERRM;

        RETURN FALSE;
END getSiteUse;


-- ---------------------------------------------------------------
-- Esta funcion devuelve el Conversion Rate tiendo en cuenta el
-- Rate Date y el Conversion Type.
-- ---------------------------------------------------------------
FUNCTION getExchangeRate(
        p_currency_code_from    IN VARCHAR2,
        p_currency_code_to      IN VARCHAR2,
        p_rate_date             IN DATE,
        p_rate_type             IN VARCHAR2,
        p_rate                  OUT NUMBER,
        p_errmsg                OUT VARCHAR2) RETURN
BOOLEAN IS

l_conversion_rate       NUMBER;

BEGIN
    xx_debug_pk.debug('getExchangeRate +');

    /** Se recupera la tasa de conversion  **/
    SELECT  conversion_rate
    INTO    l_conversion_rate
    FROM    gl_daily_rates
    WHERE   from_currency           = p_currency_code_from
    AND        to_currency                = p_currency_code_to
    AND     conversion_date         = TRUNC (p_rate_date)
    AND     conversion_type         = p_rate_type;

    p_rate := l_conversion_rate;

    xx_debug_pk.debug('getExchangeRate -');

    RETURN TRUE;

EXCEPTION
    WHEN NO_DATA_FOUND THEN

        xx_ex_error_pk.ADD('No esta definida la tasa de conversion '
                    ||'para la moneda: '||p_currency_code_from
                    ||', el tipo de conversion: '|| p_rate_type
                    ||' y la fecha: '|| p_rate_date);
        p_rate := NULL;
        p_errmsg := 'No esta definida la tasa de conversion '
                    ||'para la moneda: '||p_currency_code_from
                    ||', el tipo de conversion: '|| p_rate_type
                    ||' y la fecha: '|| p_rate_date;

        RETURN FALSE;
    WHEN OTHERS THEN
        xx_ex_error_pk.ADD('Error general al recuperar la tasa de conversion '
                    ||'para la moneda: '||p_currency_code_from
                    ||', el tipo de conversion: '|| p_rate_type
                    ||' y la fecha: '|| p_rate_date
                    ||'. '||SQLERRM);
        p_rate := NULL;
        p_errmsg := 'Error general al recuperar la tasa de conversion '
                    ||'para la moneda: '||p_currency_code_from
                    ||', el tipo de conversion: '|| p_rate_type
                    ||' y la fecha: '|| p_rate_date
                    ||'. '||SQLERRM;

        RETURN FALSE;
END getExchangeRate;


-------------------------------------------------------------------------
-- getBatchSourceId
--                Recupera el batch_source_id dado un batch_source_name
-------------------------------------------------------------------------
FUNCTION getBatchSourceId ( p_batch_source_name IN VARCHAR2,
                            p_batch_source_id   OUT NUMBER,
                            p_errmsg            OUT VARCHAR2)
RETURN BOOLEAN
IS

BEGIN --{

    xx_debug_pk.debug('getBatchSourceId +');

    /** Se recupera el Batch_source_id **/
    SELECT batch_source_id
      INTO p_batch_source_id
      FROM ra_batch_sources
     WHERE name = p_batch_source_name;

    xx_debug_pk.debug('getBatchSourceId -');
    RETURN TRUE;

EXCEPTION
    WHEN NO_DATA_FOUND THEN
        xx_ex_error_pk.ADD('No se encontro el Origen de Lote. ('
                ||'batch_source_name='
                ||p_batch_source_name
                ||')');
        p_errmsg := 'No se encontro el Origen de Lote. ('
                ||'batch_source_name='
                ||p_batch_source_name
                ||')';
        RETURN FALSE;
    WHEN OTHERS THEN
        xx_ex_error_pk.ADD('Error recuperando el Origen de Lote. ('
                ||'batch_source_name='
                ||p_batch_source_name
                ||'). '||SQLERRM);
        p_errmsg := 'Error recuperando el Origen de Lote. ('
                ||'batch_source_name='
                ||p_batch_source_name
                ||'). '||SQLERRM;
        RETURN FALSE;

END getBatchSourceId; --}


-------------------------------------------------------------------------
-- getInterLineRec
--                Recupera una linea de la ra_interface_lines_all
-------------------------------------------------------------------------
FUNCTION getCustTrxTypeRec (    p_cust_trx_type_id  IN NUMBER,
                                p_cust_trx_type_rec OUT
                                ra_cust_trx_types%ROWTYPE,
                                p_errmsg            OUT VARCHAR2)
RETURN BOOLEAN
IS

BEGIN --{

    xx_debug_pk.debug('getCustTrxTypeRec +');

    /** Se recupera el registro RA_CUST_TRX_TYPES **/
    SELECT *
      INTO p_cust_trx_type_rec
      FROM ra_cust_trx_types
     WHERE cust_trx_type_id = p_cust_trx_type_id;

    xx_debug_pk.debug('getCustTrxTypeRec -');

    RETURN TRUE;
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        xx_ex_error_pk.ADD('No se encontro el tipo de transaccion. ('
                ||'cust_trx_type_id='
                ||p_cust_trx_type_id
                ||')');
        p_errmsg := 'No se encontro el tipo de transaccion. ('
                ||'cust_trx_type_id='
                ||p_cust_trx_type_id
                ||')';
        RETURN FALSE;
    WHEN OTHERS THEN
        xx_ex_error_pk.ADD('Error recuperando el tipo de transaccion. ('
                ||'cust_trx_type_id='
                ||p_cust_trx_type_id
                ||'). '||SQLERRM);
        p_errmsg := 'Error recuperando el tipo de transaccion. ('
                ||'cust_trx_type_id='
                ||p_cust_trx_type_id
                ||'). '||SQLERRM;
        RETURN FALSE;

END getCustTrxTypeRec; --}


-------------------------------------------------------------------------
-- getInterLineRec
--                Recupera una linea de la ra_interface_lines_all
-------------------------------------------------------------------------
FUNCTION getInterLineRec (  p_interface_line_id     IN NUMBER,
                            p_interface_line_rec    OUT
                            ra_interface_lines_all%ROWTYPE,
                            p_errmsg                OUT VARCHAR2)
RETURN BOOLEAN
IS
/* Se recupera el registro ra_interface_lines */
BEGIN --{

    xx_debug_pk.debug('getInterLineRec +');

    SELECT  *
    INTO    p_interface_line_rec
    FROM    ra_interface_lines_all
    WHERE   interface_line_id = p_interface_line_id;

    xx_debug_pk.debug('getInterLineRec -');

    RETURN TRUE;
EXCEPTION
    WHEN NO_DATA_FOUND THEN
        xx_ex_error_pk.ADD('No se encontro la linea de interface. ('
                ||'interface_line_id='
                ||p_interface_line_id
                ||')');
        p_errmsg := 'No se encontro la linea de interface. ('
                ||'interface_line_id='
                ||p_interface_line_id
                ||')';
        RETURN FALSE;
    WHEN OTHERS THEN
        xx_ex_error_pk.ADD('Error recuperando la linea de interface. ('
                ||'interface_line_id='
                ||p_interface_line_id
                ||'). '||SQLERRM);
        p_errmsg := 'Error recuperando la linea de interface. ('
                ||'interface_line_id='
                ||p_interface_line_id
                ||'). '||SQLERRM;
        RETURN FALSE;

END getInterLineRec; --}


-------------------------------------------------------------------------
-- getInterLines
--                Recupera una linea de la ra_interface_lines_all
-------------------------------------------------------------------------
FUNCTION getInterLines (
                p_interface_line_id IN NUMBER,
                p_lines_rec OUT ar_invoice_api_pub.trx_line_rec_type,
                p_errmsg   OUT VARCHAR2)
RETURN BOOLEAN
IS

l_temp_line_rec     ar_invoice_api_pub.trx_line_rec_type;
v_inter_line_rec    ra_interface_lines_all%ROWTYPE;
v_trx_type_rec      ra_cust_trx_types_all%ROWTYPE;
BEGIN --{


    xx_debug_pk.debug('getInterLines +');

    -- Store Message ON
    xx_ex_error_pk.error_On;


    /** Se recupera el registro de la tabla ra_interface_lines **/
    IF NOT (getInterLineRec (
                    p_interface_line_id,
                    v_inter_line_rec,
                    p_errmsg)) THEN --{
            RETURN FALSE;
    END IF; --}


    /** Se recupera el registro de tipo de transaccion ra_cust_trx_types**/
    IF NOT (getCustTrxTypeRec ( v_inter_line_rec.cust_trx_type_id,
                                v_trx_type_rec,
                                p_errmsg)) THEN --{
            RETURN FALSE;
    END IF; --}


    /** Se completan los campos del registro Line_Tbl_Type **/
    p_lines_rec := l_temp_line_rec;

    p_lines_rec.trx_header_id    := v_inter_line_rec.header_attribute3;
    -- R12s
    -- Comente cuando asignaba NULL a trx_line_id. Le agregue las asignaciones
    -- de valores.
    -- p_lines_rec.trx_line_id := NULL;
    p_lines_rec.trx_line_id      := p_interface_line_id;
    p_lines_rec.warehouse_id     := v_inter_line_rec.warehouse_id;

-- R12
--    p_lines_rec.Accounting_rule_duration
--                     := v_inter_line_rec.Accounting_rule_duration;
    p_lines_rec.Accounting_rule_id
                     := v_inter_line_rec.Accounting_rule_id;
    p_lines_rec.Attribute1
                     := v_inter_line_rec.Attribute1;
    p_lines_rec.Attribute10
                     := v_inter_line_rec.Attribute10;
    p_lines_rec.Attribute11
                     := v_inter_line_rec.Attribute11;
    p_lines_rec.Attribute12
                     := v_inter_line_rec.Attribute12;
    p_lines_rec.Attribute13
                     := v_inter_line_rec.Attribute13;
    p_lines_rec.Attribute14
                     := v_inter_line_rec.Attribute14;
    p_lines_rec.Attribute15
                     := v_inter_line_rec.Attribute15;
    p_lines_rec.Attribute2
                     := v_inter_line_rec.Attribute2;
    p_lines_rec.Attribute3
                     := v_inter_line_rec.Attribute3;
    p_lines_rec.Attribute4
                     := v_inter_line_rec.Attribute4;
    p_lines_rec.Attribute5
                     := v_inter_line_rec.Attribute5;
    p_lines_rec.Attribute6
                     := v_inter_line_rec.Attribute6;
    p_lines_rec.Attribute7
                     := v_inter_line_rec.Attribute7;
    p_lines_rec.Attribute8
                     := v_inter_line_rec.Attribute8;
    p_lines_rec.Attribute9
                     := v_inter_line_rec.Attribute9;
    p_lines_rec.Attribute_category
                     := v_inter_line_rec.Attribute_category;
    p_lines_rec.Description
                     := v_inter_line_rec.Description;

    --R12: p_lines_rec.Extended_amount := v_inter_line_rec.amount;
    p_lines_rec.amount := v_inter_line_rec.amount;

    p_lines_rec.Global_attribute1
                     := v_inter_line_rec.LINE_GDF_ATTRIBUTE1;
    p_lines_rec.Global_attribute10
                     := v_inter_line_rec.LINE_GDF_ATTRIBUTE10;
    p_lines_rec.Global_attribute11
                     := v_inter_line_rec.LINE_GDF_ATTRIBUTE11;
    p_lines_rec.Global_attribute12
                     := v_inter_line_rec.LINE_GDF_ATTRIBUTE12;
    p_lines_rec.Global_attribute13
                     := v_inter_line_rec.LINE_GDF_ATTRIBUTE13;
    p_lines_rec.Global_attribute14
                     := v_inter_line_rec.LINE_GDF_ATTRIBUTE14;
    p_lines_rec.Global_attribute15
                     := v_inter_line_rec.LINE_GDF_ATTRIBUTE15;
    p_lines_rec.Global_attribute16
                     := v_inter_line_rec.LINE_GDF_ATTRIBUTE16;
    p_lines_rec.Global_attribute17
                     := v_inter_line_rec.LINE_GDF_ATTRIBUTE17;
    p_lines_rec.Global_attribute18
                     := v_inter_line_rec.LINE_GDF_ATTRIBUTE18;
    p_lines_rec.Global_attribute19
                     := v_inter_line_rec.LINE_GDF_ATTRIBUTE19;
    p_lines_rec.Global_attribute2
                     := v_inter_line_rec.LINE_GDF_ATTRIBUTE2;
    p_lines_rec.Global_attribute20
                     := v_inter_line_rec.LINE_GDF_ATTRIBUTE20;
    p_lines_rec.Global_attribute3
                     := v_inter_line_rec.LINE_GDF_ATTRIBUTE3;
    p_lines_rec.Global_attribute4
                     := v_inter_line_rec.LINE_GDF_ATTRIBUTE4;
    p_lines_rec.Global_attribute5
                     := v_inter_line_rec.LINE_GDF_ATTRIBUTE5;
    p_lines_rec.Global_attribute6
                     := v_inter_line_rec.LINE_GDF_ATTRIBUTE6;
    p_lines_rec.Global_attribute7
                     := v_inter_line_rec.LINE_GDF_ATTRIBUTE7;
    p_lines_rec.Global_attribute8
                     := v_inter_line_rec.LINE_GDF_ATTRIBUTE8;
    p_lines_rec.Global_attribute9
                     := v_inter_line_rec.LINE_GDF_ATTRIBUTE9;
    p_lines_rec.Global_attribute_category
                     := v_inter_line_rec.LINE_GDF_ATTR_CATEGORY;
    p_lines_rec.Interface_line_attribute1
                     := v_inter_line_rec.Interface_line_attribute1;
    p_lines_rec.Interface_line_attribute10
                     := v_inter_line_rec.Interface_line_attribute10;
    p_lines_rec.Interface_line_attribute11
                     := v_inter_line_rec.Interface_line_attribute11;
    p_lines_rec.Interface_line_attribute12
                     := v_inter_line_rec.Interface_line_attribute12;
    p_lines_rec.Interface_line_attribute13
                     := v_inter_line_rec.Interface_line_attribute13;
    p_lines_rec.Interface_line_attribute14
                     := v_inter_line_rec.Interface_line_attribute14;
    p_lines_rec.Interface_line_attribute15
                     := v_inter_line_rec.Interface_line_attribute15;
    p_lines_rec.Interface_line_attribute2
                     := v_inter_line_rec.Interface_line_attribute2;
    p_lines_rec.Interface_line_attribute3
                     := v_inter_line_rec.Interface_line_attribute3;
    p_lines_rec.Interface_line_attribute4
                     := v_inter_line_rec.Interface_line_attribute4;
    p_lines_rec.Interface_line_attribute5
                     := v_inter_line_rec.Interface_line_attribute5;
    p_lines_rec.Interface_line_attribute6
                     := v_inter_line_rec.Interface_line_attribute6;
    p_lines_rec.Interface_line_attribute7
                     := v_inter_line_rec.Interface_line_attribute7;
    p_lines_rec.Interface_line_attribute8
                     := v_inter_line_rec.Interface_line_attribute8;
    p_lines_rec.Interface_line_attribute9
                     := v_inter_line_rec.Interface_line_attribute9;
    p_lines_rec.Interface_line_context
                     := v_inter_line_rec.Interface_line_context;
    p_lines_rec.Inventory_item_id
                     := v_inter_line_rec.Inventory_item_id;
    --R12p_lines_rec.Last_period_to_credit
    --                 := v_inter_line_rec.Last_period_to_credit;
    p_lines_rec.Line_number
                     := v_inter_line_rec.Line_number;
    p_lines_rec.Line_type
                     := v_inter_line_rec.Line_type;

    p_lines_rec.link_to_trx_line_id := v_inter_line_rec.Link_to_line_id;
-- R12
--    p_lines_rec.Link_to_cust_trx_line_id
--                     := v_inter_line_rec.Link_to_line_id;
--    p_lines_rec.Location_segment_id
--                     := v_inter_line_rec.Location_segment_id;
    p_lines_rec.Memo_line_id
                     := v_inter_line_rec.Memo_line_id;
/*R12
    -- Get memo line type.
    IF (  v_inter_line_rec.Memo_line_id IS NOT NULL )
    THEN --{

        IF NOT (getMemoLineType (   v_inter_line_rec.Memo_line_id,
                                    p_lines_rec.Memo_line_type,
                                    p_errmsg))
        THEN --{
                RETURN FALSE;
        END IF; --}

    END IF; --}
*/
    p_lines_rec.Movement_id
                     := v_inter_line_rec.Movement_id;
-- R12
--    p_lines_rec.Org_id
--                     := v_inter_line_rec.Org_id;
--    p_lines_rec.Previous_customer_trx_id
--                     := v_inter_line_rec.Previous_customer_trx_id;

    -- De acuerdo al tipo de transaccion completa la cantidad
    IF (v_trx_type_rec.TYPE = 'CM')
    THEN
        -- R12
        p_lines_rec.Quantity_invoiced := v_inter_line_rec.quantity * - 1;
    ELSE
        p_lines_rec.Quantity_invoiced := v_inter_line_rec.quantity;
    END IF;

    p_lines_rec.Quantity_ordered
                     := v_inter_line_rec.Quantity_ordered;
    p_lines_rec.Reason_code
                     := v_inter_line_rec.Reason_code;
    p_lines_rec.Rule_start_date
                     := v_inter_line_rec.Rule_start_date;
    p_lines_rec.Sales_order
                     := v_inter_line_rec.Sales_order;
    p_lines_rec.Sales_order_date
                     := v_inter_line_rec.Sales_order_date;
    p_lines_rec.Sales_order_line
                     := v_inter_line_rec.Sales_order_line;
--R12
--    p_lines_rec.Sales_order_revision
--                     := v_inter_line_rec.Sales_order_revision;
    p_lines_rec.Sales_order_source
                     := v_inter_line_rec.Sales_order_source;
--R12
--    p_lines_rec.Sales_tax_id
--                     := v_inter_line_rec.Sales_tax_id;
--R12
--    p_lines_rec.Set_of_books_id
--                     := v_inter_line_rec.Set_of_books_id;
    p_lines_rec.Tax_exempt_flag
                     := v_inter_line_rec.Tax_exempt_flag;
    p_lines_rec.Tax_exempt_number
                     := v_inter_line_rec.Tax_exempt_number;
    p_lines_rec.Tax_exempt_reason_code
                     := v_inter_line_rec.Tax_exempt_reason_code;
    p_lines_rec.Tax_precedence
                     := v_inter_line_rec.Tax_precedence;
    p_lines_rec.Tax_rate
                     := v_inter_line_rec.Tax_rate;
    p_lines_rec.Unit_selling_price
                     := v_inter_line_rec.Unit_selling_price;
    p_lines_rec.Unit_standard_price
                     := v_inter_line_rec.Unit_standard_price;
    p_lines_rec.Uom_code
                     := v_inter_line_rec.Uom_code;
    p_lines_rec.Vat_tax_id
                     := v_inter_line_rec.Vat_tax_id;
    p_lines_rec.amount_includes_tax_flag
                     := v_inter_line_rec.amount_includes_tax_flag;

    xx_debug_pk.debug('getInterLines -');
    RETURN TRUE;

EXCEPTION

    WHEN OTHERS THEN
         xx_ex_error_pk.ADD('Error invocando getInterLines: '||SQLERRM);
         p_errmsg := 'Error invocando getInterLines: '||SQLERRM;
         RETURN FALSE;

END getInterLines; --}

-------------------------------------------------------------------------
-- getInterHeader
--                Recupera la cabecera de una transaccion de la tabla
--                ra_interface_lines_all dado un interface_line_id
-------------------------------------------------------------------------
FUNCTION getInterHeader (
                p_interface_line_id NUMBER,
                p_header_rec        OUT ar_invoice_api_pub.trx_header_Tbl_type,
                p_errmsg            OUT VARCHAR2) RETURN BOOLEAN IS

    -- -------------
    -- Variables
    -- -------------
    v_functional_currency       VARCHAR2 (3) := Arp_Global.functional_currency;
    v_batch_source_id           NUMBER;
    v_bill_site_use_id          NUMBER;
    v_ship_site_use_id          NUMBER;
    v_set_of_books_id           NUMBER;
    v_inter_line_rec            ra_interface_lines_all%ROWTYPE;
    v_cust_trx_type_rec         ra_cust_trx_types%ROWTYPE;

BEGIN

    xx_debug_pk.debug('getInterHeader +');

    -- Store Message ON
    xx_ex_error_pk.error_On;


    /** Se recupera el registro de la tabla ra_interface_lines **/
    IF NOT (getInterLineRec (
                    p_interface_line_id,
                    v_inter_line_rec,
                    p_errmsg)) THEN --{
            RETURN FALSE;
    END IF; --}


    /** Se recuper el registro de la tabla ra_cust_trx_types_all **/
    IF NOT (getCustTrxTypeRec ( v_inter_line_rec.cust_trx_type_id,
                                v_cust_trx_type_rec,
                                p_errmsg)) THEN --{
            RETURN FALSE;
    END IF; --}


    /** Obtengo el SiteId para la direccion de Bill-To **/
    IF NOT (getSiteUse (v_inter_line_rec.orig_system_bill_address_id
                        ,'BILL_TO'
                        ,v_bill_site_use_id
                        ,p_errmsg)) THEN --{
            RETURN FALSE;
    END IF; --}


    /** Obtengo el SiteId para la direccion de Ship-To **/
    IF NOT (getSiteUse (v_inter_line_rec.orig_system_ship_address_id
                        ,'SHIP_TO'
                        ,v_ship_site_use_id
                        ,p_errmsg)) THEN --{
            RETURN FALSE;
    END IF; --}

    /** Obtengo el Batch_source_id **/
    IF NOT (getBatchSourceId (  v_inter_line_rec.batch_source_name,
                                v_batch_source_id,
                                p_errmsg)) THEN --{
            RETURN FALSE;
    END IF; --}

    /** Se recupera el SET_OF_BOOKS_ID **/
    Fnd_Profile.get ('GL_SET_OF_BKS_ID',v_set_of_books_id);

    xx_debug_pk.debug('Trx Currency Code:'       ||
                                v_inter_line_rec.currency_code);
    xx_debug_pk.debug('Functional Currency Code:'||
                                v_functional_currency);
    xx_debug_pk.debug('Line Exchange_rate_type:' ||
                                v_inter_line_rec.conversion_type);
    xx_debug_pk.debug('Line Exchange_date:'      ||
                                v_inter_line_rec.conversion_date);
    xx_debug_pk.debug('Line Exchange_rate:'      ||
                                v_inter_line_rec.conversion_rate);

    /** Se debe verificar si la moneda es la funcional y        **/
    /** si caso afirmativo deben ser nulo los siguientes campos **/
    IF (v_inter_line_rec.currency_code = v_functional_currency)
    THEN --{
        p_header_rec(1).exchange_rate_type      := NULL;
        p_header_rec(1).exchange_date           := NULL;
        p_header_rec(1).exchange_rate           := NULL;
    ELSE --

            p_header_rec(1).exchange_rate_type :=
                                        v_inter_line_rec.conversion_type;
            p_header_rec(1).exchange_date      :=
                                        NVL(v_inter_line_rec.conversion_date,
                                        v_inter_line_rec.trx_date);
            p_header_rec(1).exchange_rate      :=
                                        v_inter_line_rec.conversion_rate;
    END IF; --}

    xx_debug_pk.debug('Header Exchange_rate_type:'
                                        ||p_header_rec(1).exchange_rate_type);
    xx_debug_pk.debug('Header Exchange_date:'||p_header_rec(1).exchange_date);
    xx_debug_pk.debug('Header Exchange_rate:'||p_header_rec(1).exchange_rate);

-- R12
--    p_header_rec(1).request_id         :=
--                            Fnd_Global.conc_request_id;
--    p_header_rec(1).set_of_books_id    :=
--                            v_set_of_books_id;
--    p_header_rec(1).customer_trx_id    :=
--                            NULL;
    p_header_rec(1).trx_header_id    := v_inter_line_rec.header_attribute3;

    p_header_rec(1).trx_number         :=
                            v_inter_line_rec.trx_number;
    p_header_rec(1).cust_trx_type_id   :=
                            v_inter_line_rec.cust_trx_type_id;
-- R12
--    p_header_rec(1).batch_source_id    :=
--                            v_batch_source_id;
    p_header_rec(1).trx_date           :=
                            v_inter_line_rec.trx_date;
    p_header_rec(1).bill_to_customer_id:=
                            v_inter_line_rec.orig_system_bill_customer_id;
    p_header_rec(1).paying_customer_id :=
                            v_inter_line_rec.orig_system_bill_customer_id;
    p_header_rec(1).ship_to_customer_id:=
                            v_inter_line_rec.orig_system_ship_customer_id;
    p_header_rec(1).sold_to_customer_id:=
                            v_inter_line_rec.orig_system_sold_customer_id;
    p_header_rec(1).bill_to_site_use_id       :=
                            v_bill_site_use_id;
    p_header_rec(1).paying_site_use_id        :=
                            v_bill_site_use_id;
    p_header_rec(1).ship_to_site_use_id       :=
                            v_ship_site_use_id;
-- R12
--    p_header_rec(1).invoice_currency_code     :=
--                          v_inter_line_rec.currency_code;
    p_header_rec(1).trx_currency     :=
                            v_inter_line_rec.currency_code;
    p_header_rec(1).comments                  :=
                            v_inter_line_rec.comments;
    p_header_rec(1).term_id                   :=
                            v_inter_line_rec.term_id;
    p_header_rec(1).internal_notes            :=
                            v_inter_line_rec.internal_notes;
    p_header_rec(1).primary_salesrep_id:=
                            v_inter_line_rec.primary_salesrep_id;
    p_header_rec(1).receipt_method_id  :=
                            v_inter_line_rec.receipt_method_id;
    p_header_rec(1).bill_to_address_id :=
                            v_inter_line_rec.orig_system_bill_address_id;
    p_header_rec(1).ship_to_address_id :=
                            v_inter_line_rec.orig_system_ship_address_id;
-- R12
--    p_header_rec(1).created_from       := 'XX_EX_FACTURACION_PUB_PK';
    p_header_rec(1).status_trx         := 'OP';
-- R12
--    p_header_rec(1).complete_flag      := 'N';
    p_header_rec(1).customer_bank_account_id          :=
                            v_inter_line_rec.customer_bank_account_id;
    p_header_rec(1).ship_date_actual    :=
                            v_inter_line_rec.ship_date_actual;
    p_header_rec(1).purchase_order      :=
                            v_inter_line_rec.purchase_order;
    p_header_rec(1).purchase_order_date :=
                            v_inter_line_rec.purchase_order_date;
    p_header_rec(1).purchase_order_revision :=
                            v_inter_line_rec.purchase_order_revision;
    p_header_rec(1).interface_header_context:=
                            v_inter_line_rec.interface_line_context;
    p_header_rec(1).interface_header_attribute1       :=
                            v_inter_line_rec.interface_line_attribute1 ;
    p_header_rec(1).interface_header_attribute2       :=
                            v_inter_line_rec.interface_line_attribute2;
    p_header_rec(1).interface_header_attribute3       :=
                            v_inter_line_rec.interface_line_attribute3;
    p_header_rec(1).interface_header_attribute4       :=
                            v_inter_line_rec.interface_line_attribute4;
    p_header_rec(1).interface_header_attribute5       :=
                            v_inter_line_rec.interface_line_attribute5;
    p_header_rec(1).interface_header_attribute6       :=
                            v_inter_line_rec.interface_line_attribute6;
    p_header_rec(1).interface_header_attribute7       :=
                            v_inter_line_rec.interface_line_attribute7;
    p_header_rec(1).interface_header_attribute8       :=
                            v_inter_line_rec.interface_line_attribute8;
    p_header_rec(1).interface_header_attribute9       :=
                            v_inter_line_rec.interface_line_attribute9;
    p_header_rec(1).interface_header_attribute10      :=
                            v_inter_line_rec.interface_line_attribute10;
    p_header_rec(1).interface_header_attribute11      :=
                            v_inter_line_rec.interface_line_attribute11;
    p_header_rec(1).interface_header_attribute12      :=
                            v_inter_line_rec.interface_line_attribute12;
    p_header_rec(1).interface_header_attribute13      :=
                            v_inter_line_rec.interface_line_attribute13;
    p_header_rec(1).interface_header_attribute14      :=
                            v_inter_line_rec.interface_line_attribute14;
    p_header_rec(1).interface_header_attribute15      :=
                            v_inter_line_rec.interface_line_attribute15;
    p_header_rec(1).attribute_category := v_inter_line_rec.header_attribute_category;
    p_header_rec(1).attribute1         := v_inter_line_rec.header_attribute1;
    p_header_rec(1).attribute2         := v_inter_line_rec.header_attribute2;
    p_header_rec(1).attribute3         := v_inter_line_rec.header_attribute3;
    p_header_rec(1).attribute4         := v_inter_line_rec.header_attribute4;
    p_header_rec(1).attribute5         := v_inter_line_rec.header_attribute5;
    p_header_rec(1).attribute6         := v_inter_line_rec.header_attribute6;
    p_header_rec(1).attribute7         := v_inter_line_rec.header_attribute7;
    p_header_rec(1).attribute8         := v_inter_line_rec.header_attribute8;
    p_header_rec(1).attribute9         := v_inter_line_rec.header_attribute9;
    p_header_rec(1).attribute10        := v_inter_line_rec.header_attribute10;
    p_header_rec(1).attribute11        := v_inter_line_rec.header_attribute11;
    p_header_rec(1).attribute12        := v_inter_line_rec.header_attribute12;
    p_header_rec(1).attribute13        := v_inter_line_rec.header_attribute13;
    p_header_rec(1).attribute14        := v_inter_line_rec.header_attribute14;
    p_header_rec(1).attribute15        := v_inter_line_rec.header_attribute15;
    p_header_rec(1).waybill_number     := v_inter_line_rec.waybill_number;
    p_header_rec(1).global_attribute1  := v_inter_line_rec.header_gdf_attribute1;
    p_header_rec(1).global_attribute2  := v_inter_line_rec.header_gdf_attribute2;
    p_header_rec(1).global_attribute3  := v_inter_line_rec.header_gdf_attribute3;
    p_header_rec(1).global_attribute4  := v_inter_line_rec.header_gdf_attribute4;
    p_header_rec(1).global_attribute5  := v_inter_line_rec.header_gdf_attribute5;
    p_header_rec(1).global_attribute6  := v_inter_line_rec.header_gdf_attribute6;
    p_header_rec(1).global_attribute7  := v_inter_line_rec.header_gdf_attribute7;
    p_header_rec(1).global_attribute8  := v_inter_line_rec.header_gdf_attribute8;
    p_header_rec(1).global_attribute9  := v_inter_line_rec.header_gdf_attribute9;
    p_header_rec(1).global_attribute10 := v_inter_line_rec.header_gdf_attribute10;
    p_header_rec(1).global_attribute11 := v_inter_line_rec.header_gdf_attribute11;
    p_header_rec(1).global_attribute12 := v_inter_line_rec.header_gdf_attribute12;
    p_header_rec(1).global_attribute13 := v_inter_line_rec.header_gdf_attribute13;
    p_header_rec(1).global_attribute14 := v_inter_line_rec.header_gdf_attribute14;
    p_header_rec(1).global_attribute15 := v_inter_line_rec.header_gdf_attribute15;
    p_header_rec(1).global_attribute16 := v_inter_line_rec.header_gdf_attribute16;
    p_header_rec(1).global_attribute17 := v_inter_line_rec.header_gdf_attribute17;
    p_header_rec(1).global_attribute18 := v_inter_line_rec.header_gdf_attribute18;
    p_header_rec(1).global_attribute19 := v_inter_line_rec.header_gdf_attribute19;
    p_header_rec(1).global_attribute21 := v_inter_line_rec.header_gdf_attribute21;
    p_header_rec(1).global_attribute22 := v_inter_line_rec.header_gdf_attribute22;
    p_header_rec(1).global_attribute23 := v_inter_line_rec.header_gdf_attribute23;
    p_header_rec(1).global_attribute24 := v_inter_line_rec.header_gdf_attribute24;
    p_header_rec(1).global_attribute25 := v_inter_line_rec.header_gdf_attribute25;
    p_header_rec(1).global_attribute26 := v_inter_line_rec.header_gdf_attribute26;
    p_header_rec(1).global_attribute27 := v_inter_line_rec.header_gdf_attribute27;
    p_header_rec(1).global_attribute28 := v_inter_line_rec.header_gdf_attribute28;
    p_header_rec(1).global_attribute29 := v_inter_line_rec.header_gdf_attribute29;
    p_header_rec(1).global_attribute20 := v_inter_line_rec.header_gdf_attribute20;
    p_header_rec(1).global_attribute30 := v_inter_line_rec.header_gdf_attribute30;
    p_header_rec(1).global_attribute_category         :=
                            v_inter_line_rec.header_gdf_attr_category;
    p_header_rec(1).agreement_id       := v_inter_line_rec.agreement_id;
    p_header_rec(1).fob_point          := v_inter_line_rec.fob_point;
    p_header_rec(1).paying_customer_id := v_inter_line_rec.paying_customer_id;
    p_header_rec(1).paying_site_use_id := v_inter_line_rec.paying_site_use_id;
-- R12
--    p_header_rec(1).payment_server_order_num       :=
--                            v_inter_line_rec.payment_server_order_num;
--    p_header_rec(1).sold_to_customer_id   :=
--                            v_inter_line_rec.orig_system_sold_customer_id ;
--    p_header_rec(1).primary_salesrep_id            :=
--                            v_inter_line_rec.primary_salesrep_id;
--    p_header_rec(1).purchase_order     :=
--                            v_inter_line_rec.purchase_order;
--    p_header_rec(1).purchase_order_date:=
--                            v_inter_line_rec.purchase_order_date;
--    p_header_rec(1).purchase_order_revision    :=
--                            v_inter_line_rec.purchase_order_revision;
    p_header_rec(1).receipt_method_id  :=
                            v_inter_line_rec.receipt_method_id;
    p_header_rec(1).related_customer_trx_id    :=
                            v_inter_line_rec.related_customer_trx_id;
    p_header_rec(1).territory_id    :=
                            v_inter_line_rec.territory_id;

    p_header_rec(1).org_id := v_inter_line_rec.org_id;

    xx_debug_pk.debug('getInterHeader -');
    RETURN TRUE;

EXCEPTION

    WHEN OTHERS THEN
         xx_ex_error_pk.ADD('Error invocando getInterHeader: '||SQLERRM);
         p_errmsg := 'Error invocando getInterHeader: '||SQLERRM;
         RETURN FALSE;
END;

-------------------------------------------------------------------------
-- delgroupLines
--                Elimina lineas agrupadas de la tabla de interface
-------------------------------------------------------------------------
FUNCTION updPackingList (
                p_customer_trx_id    IN  NUMBER,
                p_fact_completa      IN  VARCHAR2,
                p_facturacion_id     IN  NUMBER,
                p_errmsg             OUT VARCHAR2)
RETURN BOOLEAN IS

/*
select  rctl.attribute5 facturacion_linea_id,
        rctl.customer_trx_line_id,
        efl.packing_list_line_id
from    ra_customer_trx_lines   rctl,
        xx_ex_facturacion_lineas  efl
where   customer_trx_id = p_customer_trx_id
and     rctl.attribute5 = efl.facturacion_linea_id;
*/
--------------
-- CURSORES
--------------
CURSOR c_trx_lines (p_customer_trx_id NUMBER) IS
SELECT  rctl.attribute5 facturacion_linea_id,
        rctl.customer_trx_line_id,
        efl.packing_list_line_id,
        line_id,
        rct.customer_trx_id
FROM    ra_customer_trx_all   rct,
        ra_customer_trx_lines_all   rctl,
        xx_ex_facturacion_lineas_all  efl,
        xx_ex_conceptos_all  con
WHERE   rct.customer_trx_id = p_customer_trx_id
AND     rct.customer_trx_id= rctl.customer_trx_id
AND     rctl.interface_line_attribute6 = TO_CHAR(efl.line_id)
--Adr Begin
--AND     rct.attribute1 = TO_CHAR(efl.facturacion_id)
AND     efl.facturacion_id = p_facturacion_id
--Adr End
/** Solo Levanto las lineas de facturacion que corresponden a la linea Fob **/
AND     con.concepto_id = rctl.attribute3
AND     con.concepto    = 'FOB';

BEGIN
    xx_debug_pk.debug('updPackingList +');
    xx_debug_pk.debug('PARAMETERS IN:');
    xx_debug_pk.debug('p_customer_trx_id:'||p_customer_trx_id);
    xx_debug_pk.debug('p_fact_completa:'||p_fact_completa);

    FOR r_trx_lines IN c_trx_lines(p_customer_trx_id) LOOP

        UPDATE  xx_ex_packing_list_lines
           SET  customer_trx_line_id     = r_trx_lines.customer_trx_line_id,
                facturado_flag           = 'Y',
                facturacion_completa_flag= p_fact_completa
         WHERE  packing_list_line_id     = r_trx_lines.packing_list_line_id;


    END LOOP;

    xx_debug_pk.debug('updPackingList -');

    RETURN TRUE;

EXCEPTION

    WHEN OTHERS THEN
         xx_ex_error_pk.ADD('Error invocando updPackingList: '||SQLERRM);
         p_errmsg := 'Error invocando updPackingList: '||SQLERRM;
         RETURN FALSE;
END updPackingList;

-------------------------------------------------------------------------
-- delgroupLines
--                Elimina lineas agrupadas de la tabla de interface
-------------------------------------------------------------------------
FUNCTION delGroupLines (
                p_facturacion_id    IN  NUMBER,
                p_errmsg            OUT VARCHAR2)
RETURN BOOLEAN IS
V_DEL NUMBER;
BEGIN
    xx_debug_pk.debug('delGroupLines +');

    SELECT COUNT(Header_attribute8)
    INTO V_DEL
    FROM ra_interface_lines
    --WHERE   header_attribute1 = p_facturacion_id;
    WHERE   Header_attribute8 = p_facturacion_id
    AND header_attribute_category = Fnd_Profile.value ('XX_EX_CONTEXT_FACTURACION');

    xx_debug_pk.debug('Se borrar?'||V_DEL||' registros con HEADER_ATTRIBUTE8='||p_facturacion_id);

    DELETE FROM ra_interface_lines
    --WHERE   header_attribute1 = p_facturacion_id;
    WHERE   header_attribute8 = p_facturacion_id
     AND header_attribute_category = Fnd_Profile.value ('XX_EX_CONTEXT_FACTURACION')
    ;

    xx_debug_pk.debug('Fueron borrados '||V_DEL||' registros con HEADER_ATTRIBUTE8='||p_facturacion_id);

    xx_debug_pk.debug('delGroupLines -');

    RETURN TRUE;

EXCEPTION

    WHEN OTHERS THEN
         xx_ex_error_pk.ADD('Error invocando delGroupLines: '||SQLERRM);
         p_errmsg := 'Error invocando delGroupLines: '||SQLERRM;
         RETURN FALSE;
END delGroupLines;

-------------------------------------------------------------------------
-- groupLines
--                Agrupa las lineas en diferentes transacciones teniendo
--  en cuenta los campos de agrupacion Standard Obligatorias y el ademas
--  el permiso de embarque.  Campos Attribute Utilizados:
--  permiso de embarque = attributeXX
--  group_id            = attributeXX
-------------------------------------------------------------------------
FUNCTION genGroupLines (
                p_facturacion_id    IN  NUMBER,
                p_errmsg            OUT VARCHAR2)
RETURN BOOLEAN IS

v_group     NUMBER;

CURSOR c_group (p_facturacion_id NUMBER) IS
SELECT
batch_source_name,
NVL(agreement_id,'-1') agreement_id,
NVL(comments,'-1') comments,
NVL(cons_billing_number,'-1') cons_billing_number,
NVL(conversion_date,TRUNC(SYSDATE)) conversion_date,
NVL(conversion_rate,'-1') conversion_rate,
NVL(conversion_type,'-1') conversion_type,
NVL(credit_method_for_acct_rule,'-1') credit_method_for_acct_rule,
NVL(credit_method_for_installments,'-1') credit_method_for_installments,
NVL(currency_code,'-1') currency_code,
NVL(customer_bank_account_id,'-1') customer_bank_account_id,
NVL(cust_trx_type_id,'-1') cust_trx_type_id,
NVL(document_number,'-1') document_number,
NVL(document_number_sequence_id,'-1') document_number_sequence_id,
NVL(gl_date,TRUNC(SYSDATE)) gl_date,
NVL(header_attribute1,'-1') header_attribute1,
NVL(header_attribute2,'-1') header_attribute2,
-- ADR 12/02/07 se descomenta ex-group_id
nvl(header_attribute3,'-1') header_attribute3,
NVL(header_attribute4,'-1') header_attribute4,
NVL(header_attribute5,'-1') header_attribute5,
NVL(header_attribute6,'-1') header_attribute6,
NVL(header_attribute7,'-1') header_attribute7,
NVL(header_attribute8,'-1') header_attribute8,
NVL(header_attribute9,'-1') header_attribute9,
NVL(header_attribute10,'-1') header_attribute10,
NVL(header_attribute11,'-1') header_attribute11,
NVL(header_attribute12,'-1') header_attribute12,
NVL(header_attribute13,'-1') header_attribute13,
NVL(header_attribute14,'-1') header_attribute14,
NVL(header_attribute15,'-1') header_attribute15,
NVL(header_attribute_category,'-1') header_attribute_category,
NVL(header_gdf_attribute1,'-1') header_gdf_attribute1,
NVL(header_gdf_attribute2,'-1') header_gdf_attribute2,
NVL(header_gdf_attribute3,'-1') header_gdf_attribute3,
NVL(header_gdf_attribute4,'-1') header_gdf_attribute4,
NVL(header_gdf_attribute5,'-1') header_gdf_attribute5,
NVL(header_gdf_attribute6,'-1') header_gdf_attribute6,
NVL(header_gdf_attribute7,'-1') header_gdf_attribute7,
NVL(header_gdf_attribute8,'-1') header_gdf_attribute8,
NVL(header_gdf_attribute9,'-1') header_gdf_attribute9,
NVL(header_gdf_attribute10,'-1') header_gdf_attribute10,
NVL(header_gdf_attribute11,'-1') header_gdf_attribute11,
NVL(header_gdf_attribute12,'-1') header_gdf_attribute12,
NVL(header_gdf_attribute13,'-1') header_gdf_attribute13,
NVL(header_gdf_attribute14,'-1') header_gdf_attribute14,
NVL(header_gdf_attribute15,'-1') header_gdf_attribute15,
NVL(initial_customer_trx_id,'-1') initial_customer_trx_id,
NVL(internal_notes,'-1') internal_notes,
NVL(invoicing_rule_id,'-1') invoicing_rule_id,
NVL(orig_system_bill_address_id,'-1') orig_system_bill_address_id,
NVL(orig_system_bill_contact_id,'-1') orig_system_bill_contact_id,
NVL(orig_system_bill_customer_id,'-1') orig_system_bill_customer_id,
NVL(orig_system_ship_address_id,'-1') orig_system_ship_address_id,
NVL(orig_system_ship_contact_id,'-1') orig_system_ship_contact_id,
NVL(orig_system_ship_customer_id,'-1') orig_system_ship_customer_id,
NVL(orig_system_sold_customer_id,'-1') orig_system_sold_customer_id,
NVL(orig_system_batch_name,'-1') orig_system_batch_name,
--nvl(payment_server_order_id,'-1') payment_server_order_id,
NVL(previous_customer_trx_id,'-1') previous_customer_trx_id,
NVL(primary_salesrep_id,'-1') primary_salesrep_id,
NVL(printing_option,'-1') printing_option,
NVL(purchase_order,'-1') purchase_order,
NVL(purchase_order_date,TRUNC(SYSDATE)) purchase_order_date,
NVL(purchase_order_revision,'-1') purchase_order_revision,
NVL(reason_code,'-1') reason_code,
NVL(receipt_method_id,'-1') receipt_method_id,
NVL(related_customer_trx_id,'-1') related_customer_trx_id,
set_of_books_id set_of_books_id,
NVL(term_id,'-1') term_id,
NVL(territory_id,'-1') territory_id,
NVL(trx_date,TRUNC(SYSDATE)) trx_date,
NVL(trx_number,'-1') trx_number
FROM    ra_interface_lines
--ADR
--WHERE   header_attribute1   = p_facturacion_id
WHERE   header_attribute8   = p_facturacion_id
AND     interface_status   != 'P'
-- R12
AND     header_attribute_category = Fnd_Profile.value ('XX_EX_CONTEXT_FACTURACION')
GROUP BY
batch_source_name,
NVL(agreement_id,'-1'),
NVL(comments,'-1'),
NVL(cons_billing_number,'-1'),
NVL(conversion_date,TRUNC(SYSDATE)),
NVL(conversion_rate,'-1'),
NVL(conversion_type,'-1'),
NVL(credit_method_for_acct_rule,'-1'),
NVL(credit_method_for_installments,'-1'),
NVL(currency_code,'-1'),
NVL(customer_bank_account_id,'-1'),
NVL(cust_trx_type_id,'-1'),
NVL(document_number,'-1'),
NVL(document_number_sequence_id,'-1'),
NVL(gl_date,TRUNC(SYSDATE)),
NVL(header_attribute1,'-1'),
NVL(header_attribute2,'-1'),
-- ADR se descomenta
nvl(header_attribute3,'-1'),
NVL(header_attribute4,'-1'),
NVL(header_attribute5,'-1'),
NVL(header_attribute6,'-1'),
NVL(header_attribute7,'-1'),
NVL(header_attribute8,'-1'),
NVL(header_attribute9,'-1'),
NVL(header_attribute10,'-1'),
NVL(header_attribute11,'-1'),
NVL(header_attribute12,'-1'),
NVL(header_attribute13,'-1'),
NVL(header_attribute14,'-1'),
NVL(header_attribute15,'-1'),
NVL(header_attribute_category,'-1'),
NVL(header_gdf_attribute1,'-1'),
NVL(header_gdf_attribute2,'-1'),
NVL(header_gdf_attribute3,'-1'),
NVL(header_gdf_attribute4,'-1'),
NVL(header_gdf_attribute5,'-1'),
NVL(header_gdf_attribute6,'-1'),
NVL(header_gdf_attribute7,'-1'),
NVL(header_gdf_attribute8,'-1'),
NVL(header_gdf_attribute9,'-1'),
NVL(header_gdf_attribute10,'-1'),
NVL(header_gdf_attribute11,'-1'),
NVL(header_gdf_attribute12,'-1'),
NVL(header_gdf_attribute13,'-1'),
NVL(header_gdf_attribute14,'-1'),
NVL(header_gdf_attribute15,'-1'),
NVL(initial_customer_trx_id,'-1'),
NVL(internal_notes,'-1'),
NVL(invoicing_rule_id,'-1'),
NVL(orig_system_bill_address_id,'-1'),
NVL(orig_system_bill_contact_id,'-1'),
NVL(orig_system_bill_customer_id,'-1'),
NVL(orig_system_ship_address_id,'-1'),
NVL(orig_system_ship_contact_id,'-1'),
NVL(orig_system_ship_customer_id,'-1'),
NVL(orig_system_sold_customer_id,'-1'),
NVL(orig_system_batch_name,'-1'),
--nvl(payment_server_order_id,'-1'),
NVL(previous_customer_trx_id,'-1'),
NVL(primary_salesrep_id,'-1'),
NVL(printing_option,'-1'),
NVL(purchase_order,'-1'),
NVL(purchase_order_date,TRUNC(SYSDATE)),
NVL(purchase_order_revision,'-1'),
NVL(reason_code,'-1'),
NVL(receipt_method_id,'-1'),
NVL(related_customer_trx_id,'-1'),
set_of_books_id,
NVL(term_id,'-1'),
NVL(territory_id,'-1'),
NVL(trx_date,TRUNC(SYSDATE)),
NVL(trx_number,'-1');

BEGIN

    xx_debug_pk.debug('genGroupLines +');

    -- Se recorren las lineas agrupadas
    FOR r_group IN c_group (p_facturacion_id) LOOP

        -- Id secuencia de agrupacion
        SELECT  xx_ex_interface_group_s.NEXTVAL
        INTO    v_group
        FROM    DUAL;

        UPDATE  ra_interface_lines
           -- ADR 12/02/07
           --SET  header_attribute3 = v_group
           SET  header_attribute10 = v_group
         WHERE  batch_source_name
                            = r_group.batch_source_name
           AND  NVL(agreement_id,'-1')
                            = r_group.agreement_id
           AND  NVL(comments,'-1')
                            = r_group.comments
           AND  NVL(cons_billing_number,'-1')
                            = r_group.cons_billing_number
           AND  NVL(conversion_date,TRUNC(SYSDATE))
                            = r_group.conversion_date
           AND  NVL(conversion_rate,'-1')
                            = r_group.conversion_rate
           AND  NVL(conversion_type,'-1')
                            = r_group.conversion_type
           AND  NVL(credit_method_for_acct_rule,'-1')
                            = r_group.credit_method_for_acct_rule
           AND  NVL(credit_method_for_installments,'-1')
                            = r_group.credit_method_for_installments
           AND  NVL(currency_code,'-1')
                            = r_group.currency_code
           AND  NVL(customer_bank_account_id,'-1')
                            = r_group.customer_bank_account_id
           AND  NVL(cust_trx_type_id,'-1')
                            = r_group.cust_trx_type_id
           AND  NVL(document_number,'-1')
                            = r_group.document_number
           AND  NVL(document_number_sequence_id,'-1')
                            = r_group.document_number_sequence_id
           AND  NVL(gl_date,TRUNC(SYSDATE))
                            = r_group.gl_date
           AND  NVL(header_attribute1,'-1')
                            = r_group.header_attribute1
           AND  NVL(header_attribute2,'-1')
                            = r_group.header_attribute2
           -- ADR 12/02/07 se descomenta
           and  nvl(header_attribute3,'-1')
                            = r_group.header_attribute3
           AND  NVL(header_attribute4,'-1')
                            = r_group.header_attribute4
           AND  NVL(header_attribute5,'-1')
                            = r_group.header_attribute5
           AND  NVL(header_attribute6,'-1')
                            = r_group.header_attribute6
           AND  NVL(header_attribute7,'-1')
                            = r_group.header_attribute7
           -- R12
           -- Tiene el P_FACTURACION_ID Siempre
           AND  header_attribute8
                            = r_group.header_attribute8
           AND  NVL(header_attribute9,'-1')
                            = r_group.header_attribute9
           -- ADR 12/02/07 Se comenta
           --AND  NVL(header_attribute10,'-1')
           --                 = r_group.header_attribute10
           AND  NVL(header_attribute11,'-1')
                            = r_group.header_attribute11
           AND  NVL(header_attribute12,'-1')
                            = r_group.header_attribute12
           AND  NVL(header_attribute13,'-1')
                            = r_group.header_attribute13
           AND  NVL(header_attribute14,'-1')
                            = r_group.header_attribute14
           AND  NVL(header_attribute15,'-1')
                            = r_group.header_attribute15
           -- R12
           -- Tiene el Contexto EXPO Siempre
           AND  header_attribute_category
                            = r_group.header_attribute_category
           AND  NVL(header_gdf_attribute1,'-1')
                            = r_group.header_gdf_attribute1
           AND  NVL(header_gdf_attribute2,'-1')
                            = r_group.header_gdf_attribute2
           AND  NVL(header_gdf_attribute3,'-1')
                            = r_group.header_gdf_attribute3
           AND  NVL(header_gdf_attribute4,'-1')
                            = r_group.header_gdf_attribute4
           AND  NVL(header_gdf_attribute5,'-1')
                            = r_group.header_gdf_attribute5
           AND  NVL(header_gdf_attribute6,'-1')
                            = r_group.header_gdf_attribute6
           AND  NVL(header_gdf_attribute7,'-1')
                            = r_group.header_gdf_attribute7
           AND  NVL(header_gdf_attribute8,'-1')
                            = r_group.header_gdf_attribute8
           AND  NVL(header_gdf_attribute9,'-1')
                            = r_group.header_gdf_attribute9
           AND  NVL(header_gdf_attribute10,'-1')
                            = r_group.header_gdf_attribute10
           AND  NVL(header_gdf_attribute11,'-1')
                            = r_group.header_gdf_attribute11
           AND  NVL(header_gdf_attribute12,'-1')
                            = r_group.header_gdf_attribute12
           AND  NVL(header_gdf_attribute13,'-1')
                            = r_group.header_gdf_attribute13
           AND  NVL(header_gdf_attribute14,'-1')
                            = r_group.header_gdf_attribute14
           AND  NVL(header_gdf_attribute15,'-1')
                            = r_group.header_gdf_attribute15
           AND  NVL(initial_customer_trx_id,'-1')
                            = r_group.initial_customer_trx_id
           AND  NVL(internal_notes,'-1')
                            = r_group.internal_notes
           AND  NVL(invoicing_rule_id,'-1')
                            = r_group.invoicing_rule_id
           AND  NVL(orig_system_bill_address_id,'-1')
                            = r_group.orig_system_bill_address_id
           AND  NVL(orig_system_bill_contact_id,'-1')
                            = r_group.orig_system_bill_contact_id
           AND  NVL(orig_system_bill_customer_id,'-1')
                            = r_group.orig_system_bill_customer_id
           AND  NVL(orig_system_ship_address_id,'-1')
                            = r_group.orig_system_ship_address_id
           AND  NVL(orig_system_ship_contact_id,'-1')
                            = r_group.orig_system_ship_contact_id
           AND  NVL(orig_system_ship_customer_id,'-1')
                            = r_group.orig_system_ship_customer_id
           AND  NVL(orig_system_sold_customer_id,'-1')
                            = r_group.orig_system_sold_customer_id
           AND  NVL(orig_system_batch_name,'-1')
                            = r_group.orig_system_batch_name
--           and  nvl(payment_server_order_id,'-1')
--                            = r_group.payment_server_order_id
           AND  NVL(previous_customer_trx_id,'-1')
                            = r_group.previous_customer_trx_id
           AND  NVL(primary_salesrep_id,'-1')
                            = r_group.primary_salesrep_id
           AND  NVL(printing_option,'-1')
                            = r_group.printing_option
           AND  NVL(purchase_order,'-1')
                            = r_group.purchase_order
           AND  NVL(purchase_order_date,TRUNC(SYSDATE))
                            = r_group.purchase_order_date
           AND  NVL(purchase_order_revision,'-1')
                            = r_group.purchase_order_revision
           AND  NVL(reason_code,'-1')
                            = r_group.reason_code
           AND  NVL(receipt_method_id,'-1')
                            = r_group.receipt_method_id
           AND  NVL(related_customer_trx_id,'-1')
                            = r_group.related_customer_trx_id
           AND  set_of_books_id
                            = r_group.set_of_books_id
           AND  NVL(term_id,'-1')
                            = r_group.term_id
           AND  NVL(territory_id,'-1')
                            = r_group.territory_id
           AND  NVL(trx_date,TRUNC(SYSDATE))
                            = r_group.trx_date
           AND  NVL(trx_number,'-1')
                            = r_group.trx_number;
        xx_debug_pk.debug('/*------------------------------------------');
        xx_debug_pk.debug('       Se genero el GROUP_ID:'||v_group);
        xx_debug_pk.debug(' ------------------------------------------*/');

    END LOOP;

    xx_debug_pk.debug('genGroupLines -');
    RETURN TRUE;

EXCEPTION

    WHEN OTHERS THEN
         xx_ex_error_pk.ADD('Error invocando genGroupLines: '||SQLERRM);
         p_errmsg := 'Error invocando genGroupLines: '||SQLERRM;
         RETURN FALSE;
END genGroupLines;


-------------------------------------------------------------------------
-- genTrxFromInterface
--                Genera una transaccion tomando las lineas de interface
--  agrupadas ( group_id = header_attribute3 )
-------------------------------------------------------------------------
FUNCTION genTrxFromInterface (
                p_group_id          IN  NUMBER,
                p_complete_flag     IN  VARCHAR2 DEFAULT 'N',
                p_create_trx_number IN  VARCHAR2 DEFAULT 'N',
                p_created_from      IN  VARCHAR2,
                p_customer_trx_id   OUT NUMBER,
                p_errmsg            OUT VARCHAR2)
RETURN BOOLEAN IS

    -- -------------
    -- Variables
    -- -------------
    -- R12
    v_salescredit_lines_tbl     ar_invoice_api_pub.Trx_Salescredits_Tbl_Type;
    v_line_num                  RA_CUSTOMER_TRX_LINES_ALL.LINE_NUMBER%TYPE;
    v_header_rec                ar_invoice_api_pub.trx_header_Tbl_type;
    v_lines_tbl                 ar_invoice_api_pub.Trx_Line_Tbl_Type;
    v_lines_rec                 ar_invoice_api_pub.trx_line_rec_type;
    v_first_time                BOOLEAN := TRUE;

    l_aux         varchar2(10);
    -- -------------
    -- Cursores
    -- -------------
    CURSOR c_lines_group (p_group_id NUMBER) IS
    SELECT  interface_line_id
    FROM    ra_interface_lines
    -- ADR 12/02/07
    --WHERE   header_attribute3 = p_group_id
    WHERE   header_attribute10 = to_char(p_group_id)
    AND header_attribute_category = Fnd_Profile.value ('XX_EX_CONTEXT_FACTURACION')
    ORDER BY interface_line_attribute6,
             inventory_item_id;

BEGIN --{

    xx_debug_pk.debug('genTrxFromInterface +');
    xx_debug_pk.debug('PARAMETERS IN:');
    xx_debug_pk.debug('p_group_id:'||p_group_id);
    xx_debug_pk.debug('p_complete_flag:'||p_complete_flag);
    xx_debug_pk.debug('p_create_trx_number:'||p_create_trx_number);

    -- Store Message ON
    xx_ex_error_pk.error_On;



    -- Recorrer las lineas de la agrupacion
    FOR r_lines_group IN c_lines_group (p_group_id) LOOP --{

        -- Recuperar la linea de la tabla de interface
        IF NOT (Xx_Ex_Facturacion_Pub_Pk.getInterLines (
                                        r_lines_group.interface_line_id,
                                        v_lines_rec,
                                        p_errmsg)) THEN --{
            RETURN FALSE;
        END IF; --}

        -- Se actualizan los interface_line_attribute5 con el interface_line_id
        -- para hacer univoco el flexfield de la transaccion.
        v_lines_rec.Interface_line_attribute5 := r_lines_group.interface_line_id;

        -- Debugging Flexfield de Transaccion
        xx_debug_pk.debug('------  FLEXFIELD DE TRANSACCION DE LINEA  ------');
        xx_debug_pk.debug('v_lines_rec.Interface_line_attribute1:'
                                ||v_lines_rec.Interface_line_attribute1);
        xx_debug_pk.debug('v_lines_rec.Interface_line_attribute2:'
                                ||v_lines_rec.Interface_line_attribute2);
        xx_debug_pk.debug('v_lines_rec.Interface_line_attribute3:'
                                ||v_lines_rec.Interface_line_attribute3);
        xx_debug_pk.debug('v_lines_rec.Interface_line_attribute4:'
                                ||v_lines_rec.Interface_line_attribute4);
        xx_debug_pk.debug('v_lines_rec.Interface_line_attribute5:'
                                ||v_lines_rec.Interface_line_attribute5);
        xx_debug_pk.debug('v_lines_rec.Interface_line_attribute6:'
                                ||v_lines_rec.Interface_line_attribute6);
        xx_debug_pk.debug('v_lines_rec.Interface_line_attribute7:'
                                ||v_lines_rec.Interface_line_attribute7);
        xx_debug_pk.debug('v_lines_rec.Interface_line_attribute8:'
                                ||v_lines_rec.Interface_line_attribute8);
        xx_debug_pk.debug('v_lines_rec.Interface_line_attribute9:'
                                ||v_lines_rec.Interface_line_attribute9);
        xx_debug_pk.debug('v_lines_rec.Interface_line_attribute10:'
                                ||v_lines_rec.Interface_line_attribute10);
        xx_debug_pk.debug('v_lines_rec.Interface_line_attribute11:'
                                ||v_lines_rec.Interface_line_attribute11);
        xx_debug_pk.debug('v_lines_rec.warehouse_id:'
                                ||v_lines_rec.warehouse_id);
        xx_debug_pk.debug('-------------------------------------------------');

        v_lines_rec.global_attribute5 := NULL;
        v_lines_rec.global_attribute6 := NULL;
        v_lines_rec.global_attribute7 := NULL;

        -- Adiciona la linea a insertar a una estructura en memoria que
        -- contiene todas las lineas que conforman la transaccion
        IF (NOT XX_Ex_R_Trx_Pub_Pk.addLine(  v_lines_rec,
                                        v_lines_tbl,
                                        v_line_num,
                                        p_errmsg) ) THEN --{
            RETURN FALSE;
        END IF; --}

        -- Se recupera en unel header de la transaccion. Todas las lineas agrupadas que
        -- contiene una transaccion tienen el mismo header, se recupera uno
        -- cualquiera de una de las lineas.
        IF (v_first_time) THEN --{
            v_first_time := FALSE;

            -- Recupera el header
            IF (NOT Xx_Ex_Facturacion_Pub_Pk.getInterHeader (
                                    r_lines_group.interface_line_id,
                                    v_header_rec,
                                    p_errmsg) )
            THEN --{
                RETURN FALSE;
            END IF; --}
        END IF; --}
    END LOOP; --}

    xx_debug_pk.debug('-------------------------------------------');
    xx_debug_pk.debug('Group Id:'||p_group_id);
    xx_debug_pk.debug('Cantidad de lineas Trx:'||v_lines_tbl.COUNT);

    xx_debug_pk.debug('current_org_id:'
                                ||mo_global.get_current_org_id);

    xx_debug_pk.debug('Cantidad de errores en la pila:' || NVL(xx_ex_error_pk.CountError, 0));
    -- Se genera la transaccion en AR
    IF (NOT XX_Ex_R_Trx_Pub_Pk.generateTrx (v_header_rec,
                                v_header_rec(1).trx_date,
                                v_lines_tbl,
                                v_salescredit_lines_tbl,
                                p_complete_flag,
                                p_create_trx_number,
                                p_created_from,
                                p_customer_trx_id,
                                p_errmsg
                                ) ) THEN --{
        RETURN FALSE;
    END IF; --}

    -- Adr BEGIN x warehouse
    select complete_flag
    into   l_aux
    from   ra_customer_trx
    where  customer_trx_id = p_customer_trx_id;
    xx_debug_pk.debug('complete_flag: ' || l_aux);

    xx_debug_pk.debug('Seteo el warehouse');
    update ra_customer_Trx_lines
    set    warehouse_id = to_number(interface_line_attribute10)
    where  customer_Trx_id = p_customer_trx_id
           and line_type = 'LINE';
    -- Adr END x warehouse

    xx_debug_pk.debug('Customer Trx Id:'||p_customer_trx_id);
    xx_debug_pk.debug('-------------------------------------------');
    xx_debug_pk.debug('genTrxFromInterface -');

    RETURN TRUE;

EXCEPTION

    WHEN OTHERS THEN
         xx_ex_error_pk.ADD('Error invocando genTrxFromInterface: '||SQLERRM);
         p_errmsg := 'Error invocando genTrxFromInterface: '||SQLERRM;
         RETURN FALSE;
END genTrxFromInterface; --}

-------------------------------------------------------------------------
-- genInterLinesFromFac
--                Inserta lineas desde la tabla XX_EX_FACTURACION_ALL
-- XX_EX_FACTURACION_LINEAS_ALL en la tabla RA_INTERFACE_LINES_ALL.
-- Inserta todas las lineas que pertencen a un Facturacion_Id, recupera el
-- line id e inserta la linea oe_orden_lines_all en la tabla
-- ra_interface_lines_all utilizando una funcion standard de OM.
-- Una vez insertado el registro se modifican algunos campos por la
-- customizacion de la linea. Se explotan algunas lineas en varia lineas
-- dependiendo de XX_EX_FOB_DETAILS.
-- Es llamda desde el Form de Generacion de Facturacion en el Boton de
-- generar Preview.
-------------------------------------------------------------------------
FUNCTION genInterLinesFromFac (
                p_facturacion_id    IN  NUMBER,
                p_modo_facturacion  IN  VARCHAR2,
                p_errmsg            OUT VARCHAR2)
RETURN BOOLEAN IS

-- -------------
-- Variables
-- -------------
v_result_out                VARCHAR2(30);
v_return_status             VARCHAR2(30);
v_rounded_amount            NUMBER;
v_batch_source_id           NUMBER;
v_batch_source_name         VARCHAR2(50);
v_global_attribute_category VARCHAR2 (50);
v_global_attribute2         VARCHAR2 (50);
v_global_attribute3         VARCHAR2 (50);
v_tax_code                  ar_vat_tax_all.tax_code%TYPE;
v_vat_tax_id                NUMBER;
v_interface_line_id         NUMBER;
v_interface_line_rec        ra_interface_lines_all%ROWTYPE;
v_previous_line_rec         Oe_Order_Pub.Line_Rec_Type;
v_memo_line_id              NUMBER;
v_memo_description          VARCHAR2(240);
v_description               VARCHAR2(240);
v_context                   VARCHAR2(240);
v_cantidad_facturada        NUMBER;
v_tipo_cantidad             VARCHAR2(30);
--> Acvera - 22-JUL-2005 - Issue 74
v_valor_pu                  NUMBER;
v_valor_tara                NUMBER;
--> Acvera - 22-JUL-2005 - Fin Modificacion.

l_warehouse_id              NUMBER;
-- Se agrega validacion sobre lineas de interfaz
v_exists_inter_lines        VARCHAR2(1);

-- -------------------------------------------------
-- Cursores
-- -------------------------------------------------
-- Recorre las lineas que se desean insertar en la
-- tabla de interface
-- -------------------------------------------------
CURSOR c_lines (p_facturacion_id NUMBER) IS
SELECT  efl.line_id,
        ef.fecha_facturacion,
        epel.permiso_embarque_id,
        eoh.fecha_base_cv_lookup_code,
        eoh.condicion_pago_lookup_code,
        eoh.condicion_pago_trx_id,
        eoh.precio_revisable_flag,
        SUM(efl.cantidad_facturada) cantidad_facturada,
        SUM(epll.picked_gross_quantity) cantidad_facturada_bruta,
        --> Acvera - 21-JUL-2005 - Issue 74.
        SUM(epll.tare) cantidad_facturada_tara,
        ef.calculo_cptos_factura_flag,
        --> Acvera - 21-JUL-2005 - Fin modificacion <--
        efl.facturacion_id,
        ooh.fob_point_code condicion_venta
FROM    xx_ex_permisos_emb_lineas epel,
        xx_ex_order_headers       eoh,
        oe_order_headers        ooh,
        oe_order_lines          ool,
        xx_ex_packing_list_lines  epll,
        xx_ex_facturacion         ef,
        xx_ex_facturacion_lineas  efl
WHERE   efl.facturacion_id         = p_facturacion_id
  AND   eoh.header_id              = ool.header_id
  AND   ooh.header_id              = ool.header_id
  AND   ool.line_id                = efl.line_id
  AND   epll.packing_list_line_id  = efl.packing_list_line_id
  AND   efl.facturacion_id         = ef.facturacion_id
  AND   epel.permiso_emb_linea_id  = efl.permiso_emb_linea_id
  AND   p_modo_facturacion <> 'PRE_FAC'
GROUP BY efl.line_id,
        eoh.fecha_base_cv_lookup_code,
        ef.fecha_facturacion,
        epel.permiso_embarque_id,
        eoh.condicion_pago_lookup_code,
        eoh.condicion_pago_trx_id,
        eoh.precio_revisable_flag,
        --> Acvera - 21-JUL-2005 - Issue 74.
        ef.calculo_cptos_factura_flag,
        --> Acvera - 21-JUL-2005 - Fin Modificacion.
        efl.facturacion_id,
        ooh.fob_point_code
UNION
SELECT  efl.line_id,
        ef.fecha_facturacion,
        epel.permiso_embarque_id,
        eoh.fecha_base_cv_lookup_code,
        eoh.condicion_pago_lookup_code,
        eoh.condicion_pago_trx_id,
        eoh.precio_revisable_flag,
        SUM(efl.cantidad_facturada) cantidad_facturada,
        Sum(Nvl(epel.ordered_quantity, Nvl(ool.shipped_quantity, ool.ordered_quantity))) cantidad_facturada_bruta,
        --> Acvera - 21-JUL-2005 - Issue 74.
        Sum(Nvl(epel.ordered_quantity, Nvl(ool.shipped_quantity, ool.ordered_quantity))) cantidad_facturada_tara,
        ef.calculo_cptos_factura_flag,
        --> Acvera - 21-JUL-2005 - Fin modificacion <--
        efl.facturacion_id,
        ooh.fob_point_code condicion_venta
FROM    xx_ex_permisos_emb_lineas epel,
        xx_ex_order_headers       eoh,
        oe_order_headers        ooh,
        oe_order_lines          ool,
        xx_ex_facturacion         ef,
        xx_ex_facturacion_lineas  efl
WHERE   efl.facturacion_id         = p_facturacion_id
  AND   eoh.header_id              = ool.header_id
  AND   ooh.header_id              = ool.header_id
  AND   ool.line_id                = efl.line_id
  AND   efl.facturacion_id         = ef.facturacion_id
  AND   epel.permiso_emb_linea_id  = efl.permiso_emb_linea_id
  AND NOT EXISTS (SELECT 1
                  FROM ra_customer_trx_lines rctl
                  WHERE rctl.interface_line_attribute6 = ool.line_id
                  AND   rctl.interface_line_context = 'ORDER ENTRY')
  AND   p_modo_facturacion  = 'PRE_FAC'
GROUP BY efl.line_id,
        eoh.fecha_base_cv_lookup_code,
        ef.fecha_facturacion,
        epel.permiso_embarque_id,
        eoh.condicion_pago_lookup_code,
        eoh.condicion_pago_trx_id,
        eoh.precio_revisable_flag,
        --> Acvera - 21-JUL-2005 - Issue 74.
        ef.calculo_cptos_factura_flag,
        --> Acvera - 21-JUL-2005 - Fin Modificacion.
        efl.facturacion_id,
        ooh.fob_point_code;

CURSOR c_inter_lines (p_line_id         VARCHAR2) IS
SELECT  ril.interface_line_attribute6 line_id,
        ril.interface_line_id,
        ril.currency_code,
        ril.unit_selling_price,
        ril.orig_system_bill_customer_id,
        ril.orig_system_ship_address_id,
        ril.orig_system_bill_address_id,
        ril.cust_trx_type_id,
        ril.warehouse_id,
        ril.inventory_item_id,
        ril.memo_line_id,
        ril.attribute3 concepto_id
        -- ADR 07/02/21  BEGIN
        , ril.attribute12
        , ril.attribute13
        , ril.attribute14
        , ril.attribute15
        -- ADR 07/02/21  END
FROM    ra_interface_lines ril
WHERE   ril.interface_line_attribute6 = p_line_id
--ADR
--AND     ril.header_attribute1 IS NULL
AND     ril.header_attribute8 IS NULL
AND     interface_status != 'P';

-- Este cursor se  utiliza para hacer split de la linea del
-- pedido. Se recorren los conceptos asociados a la linea
-- del pedido.
CURSOR c_split (p_line_id                    NUMBER,
                p_permiso_embarque_id        NUMBER,
                --> Acvera - 22-JUL-2005 - Issue 74
                p_condicion_venta            VARCHAR2,
                p_calculo_cptos_factura_flag VARCHAR2
                --> Acvera - 22-JUL-2005 - Fin Modificacion.
                ) IS
SELECT  ec.concepto,
        ec.concepto_id,
        efd.precio_unit_moneda_pedido,
        ec.memo_line_id,
        ec.utiliza_memo_line_flag,
        ec.descripcion,
        efd2.precio_unitario_total,
        --> Acvera - 22-JUL-2005 - Issue 74
        NULL tipo_concepto,
        efd.fob_detail_id
        --> Acvera - 22-JUL-2005 - Fin Modificacion.
FROM    xx_ex_fob_details_all efd,
        xx_ex_conceptos_all    ec,
         (SELECT round(SUM(precio_unit_moneda_pedido),10) precio_unitario_total
            FROM   xx_ex_fob_details_all
          WHERE  line_id           = xx_ex_gral_pk.get_source_line_id(p_line_id)
            AND    permiso_embarque_id = p_permiso_embarque_id
            AND    afecta_fob = 'Y'  /** NORA **/
        ) efd2
WHERE   efd.line_id             = xx_ex_gral_pk.get_source_line_id(p_line_id)
AND     efd.permiso_embarque_id = p_permiso_embarque_id
AND     ec.concepto_id          = efd.concepto_id
AND     efd.afecta_fob          = 'Y'
--fgm
UNION ALL
SELECT  ec.concepto,
        ec.concepto_id,
        efd.precio_unit_moneda_pedido,
        ec.memo_line_id,
        ec.utiliza_memo_line_flag,
        ec.descripcion,
        efd2.precio_unitario_total,
        --> Acvera - 22-JUL-2005 - Issue 74
        NULL tipo_concepto,
        efd.fob_detail_id
        --> Acvera - 22-JUL-2005 - Fin Modificacion.
FROM    xx_ex_fob_details_all efd,
        xx_ex_conceptos_all    ec,
         (SELECT round(SUM(precio_unit_moneda_pedido),10) precio_unitario_total
            FROM   xx_ex_fob_details_all
          WHERE  line_id           = p_line_id
            AND    permiso_embarque_id = p_permiso_embarque_id
            AND    afecta_fob = 'Y'  /** NORA **/
        ) efd2
WHERE   efd.line_id             = p_line_id
AND     efd.permiso_embarque_id = p_permiso_embarque_id
AND     ec.concepto_id          = efd.concepto_id
AND     efd.afecta_fob          = 'Y'
--> Acvera - 21-JUL-2005 - Issue 74.
--  Se agrega este select, para levantar la linea correspondiente a Aviso 7.
UNION ALL
SELECT  ec.concepto,     -- ojo, es el concepto de aviso7
        ec.concepto_id,  -- ojo, es el concepto_id de aviso7
        NULL,            -- efd.precio_unit_moneda_pedido,
        ec.memo_line_id, -- aviso7 no soporta memo_lines
        ec.utiliza_memo_line_flag,
        ec.descripcion,  -- Descripcion de Aviso7
        NULL,             -- efd2.precio_unitario_total
        'AVISO7' tipo_concepto,
        NULL
FROM    xx_ex_cptos_por_cond_venta eccv,
        xx_ex_conceptos_all        ec
WHERE   eccv.condicion_venta    = p_condicion_venta
AND     eccv.nivel              = 'FACTURACION'
AND     eccv.concepto_id        = ec.concepto_id
AND     TRUNC(SYSDATE) <= NVL(TRUNC(ec.fecha_inactivo),SYSDATE) -- recupera conceptos activos
AND     p_calculo_cptos_factura_flag = 'Y';
--> Acvera - 21-JUL-2005 - Fin Modificaci?n. Issue 74.

 l_org_id  number;
 v_cotizacion number;

BEGIN --{


      xx_debug_pk.force_on (p_output               => 'DB_TABLE',
                            p_level                => 1,
                            p_directory            => NULL,
                            p_file                 => NULL,
                            p_other_statement      => NULL,
                            p_message_length       => 4000
                           );  

    xx_debug_pk.debug('genInterLinesFromFac +');
    xx_debug_pk.debug('PARAMETERS IN:');
    xx_debug_pk.debug('p_facturacion_id:'||p_facturacion_id);

    -- Store Message ON
    xx_ex_error_pk.error_On;
    xx_ex_error_pk.initialize;

    -- R12 seteo entorno
    SELECT org_id
      INTO l_org_id
      FROM xx_ex_facturacion_all
     WHERE facturacion_id = p_facturacion_id;

    mo_global.init('AR');
    mo_global.SET_POLICY_CONTEXT ('S',to_char(l_org_id));

    -- Inicializa el usuario conectado.
    initialize;

    -- Se recupera el Contexto para ser utilizado en los FF Descriptivos
    -- de cabecera y linea de transaccion.
    Fnd_Profile.get ('XX_EX_CONTEXT_FACTURACION', v_context);

    -- Se borran las agrupaciones previas
    IF  NOT (delGroupLines (
                    p_facturacion_id,
                    p_errmsg))  THEN --{
        rollback;
        RETURN FALSE;
    END IF; --}

    -- --------------------------------------------------------------------------
    -- PASO 1
    -- Recorrer las lineas para facturar
    -- Se avanzan las lineas de pedido de ventas incluidas en la facturacion
    -- esto hace que se generen las lineas en la RA_INTERFACE_LINES_ALL
    -- --------------------------------------------------------------------------
    FOR r_lines IN c_lines (p_facturacion_id) LOOP --{

        -- Funcion Standard de OM que inserta una linea en la tabla de
        -- interface.
        BEGIN
            xx_debug_pk.debug('Antes de OE_Line_Util.Query_Row -');
            xx_debug_pk.debug('PARAMETERS IN:');
            xx_debug_pk.debug('Line ID:'  ||r_lines.line_id);

                        -- CRISDOM!!!
            Oe_Line_Util.Query_Row(p_line_id  => r_lines.line_id,
                                               x_line_rec => v_previous_line_rec);
            xx_debug_pk.debug('PARAMETERS OUT:');
            xx_debug_pk.debug('v_flow_status_code:'||v_previous_line_rec.flow_status_code);
                        -- CRISDOM!!!

            xx_debug_pk.debug('Antes de Oe_Invoice_Pub.interface_Line -');
            xx_debug_pk.debug('PARAMETERS IN:');
            xx_debug_pk.debug('Line ID:'  ||r_lines.line_id);
            xx_debug_pk.debug('Item Type:'||'LINE');

            Oe_Invoice_Pub.interface_line(  r_lines.line_id,
                                            'LINE',
                                            v_result_out,
                                            v_return_status);
            xx_debug_pk.debug('PARAMETERS OUT:');
            xx_debug_pk.debug('v_result_out:'   ||v_result_out);
            xx_debug_pk.debug('v_return_status:'||v_return_status);

            --Si existen errores, informo los mensajes de Error.
            IF NOT ((v_return_status = 'S' AND nvl(v_result_out, 'XXXX') = 'COMPLETE') )
            THEN --
                p_errmsg := ('Error al insertar la linea de la Orden '
                                  ||'en la tabla de interfase.');
                xx_ex_error_pk.ADD('Error al insertar la linea de la Orden '
                                  ||'en la tabla de interfase.'  );
                xx_ex_error_pk.ADD('Error al llamar a la funcion standard '
                                  ||'oe_invoice_pub.interface_line.'  );
                FOR I IN 1..Oe_Msg_Pub.G_msg_count LOOP
                xx_ex_error_pk.ADD(Oe_Msg_Pub.get(Oe_Msg_Pub.G_NEXT,'F'));
                END LOOP;
                rollback;
                RETURN FALSE;
            END IF; --}

                        -- CRISDOM!!!
            xx_debug_pk.debug('Actualizo el status de la linea ..');
            xx_debug_pk.debug('Line ID:'||r_lines.line_id);
            UPDATE OE_ORDER_LINES_ALL ol
            SET    ol.flow_status_code  = v_previous_line_rec.flow_status_code,
                               ol.last_update_date  = SYSDATE
            WHERE  ol.line_id           = r_lines.line_id
                          AND  ol.flow_status_code != v_previous_line_rec.flow_status_code;
                        -- CRISDOM!!!
        EXCEPTION
            WHEN OTHERS THEN
                p_errmsg := ('Error al insertar la linea de la Orden '
                                  ||'en la tabla de interfase.Error:');
                xx_ex_error_pk.ADD('Error al insertar la linea de la Orden '
                                  ||'en la tabla de interfase.');
                xx_ex_error_pk.ADD('Error al llamar a la funcion standard '
                                  ||'oe_invoice_pub.interface_line.'  );
                FOR I IN 1..Oe_Msg_Pub.G_msg_count LOOP
                xx_ex_error_pk.ADD(Oe_Msg_Pub.get(Oe_Msg_Pub.G_NEXT,'F'));
                END LOOP;
                rollback;
                RETURN FALSE;
        END;

    END LOOP; --}

    -- --------------------------------------------------------------------------
    -- PASO 2
    -- Se recorren los registros insertado en la RA_INTERFACE_LINES
    --   para explotar (split) las lineas en varias lineas de acuerdo
    --   a la tabla xx_ex_fob_details. Por EJ. se crean lineas por FLETE y SEGURO
    --
    -- --------------------------------------------------------------------------
    xx_debug_pk.debug('--------------  SPLIT DE LA LINEA  --------------');

    FOR r_lines IN c_lines (p_facturacion_id) LOOP --{

        -- FBARROS 16-01-2009
        v_exists_inter_lines := 'N';
        xx_debug_pk.debug( 'primer cursor ');
        FOR r_inter_lines IN c_inter_lines (r_lines.line_id) LOOP --{

            v_exists_inter_lines := 'Y';
            xx_debug_pk.debug( 'segundo cursor ');
            xx_debug_pk.debug(  'SPLIT Facturacion_Id:'
                                ||p_facturacion_id
                                ||' Line_Id:'||r_lines.line_id
                                ||' Interface_line_id:'
                                ||r_inter_lines.interface_line_id
                                || ' permiso_embarque_id:'
                                || to_char(r_lines.permiso_embarque_id));

            -- Recorren los conceptos de la linea para hacer el split
            FOR r_split IN  c_split (   r_lines.line_id,
                                        r_lines.permiso_embarque_id,
                                        --> Acvera - 22-JUL-2005 - Issue 74
                                        r_lines.condicion_venta,
                                        r_lines.calculo_cptos_factura_flag
                                        --> Acvera - 22-JUL-2005 - Fin Modificacion.
                                        ) LOOP


                -- Control que la sumatoria del precio unitario de los
                -- conceptos sea igual al precio unitario de la linea.
                 xx_debug_pk.debug(  ' Valido Precio Unitario '
                  || ' Unit Selling ' || r_inter_lines.unit_selling_price
                  || ' Precio Unitario ' || r_split.precio_unitario_total,
                  xx_debug_pk.g_level);

                 IF (   r_inter_lines.unit_selling_price
                     <> r_split.precio_unitario_total) THEN --{
                     /** NORA **/
                    p_errmsg := ('Error el precio unitario de la linea del '
                        ||'pedido: '||r_inter_lines.unit_selling_price
                        ||' es diferente a la sumatoria del precio '
                        ||'unitario de los conceptos: '|| r_split.precio_unitario_total
                        ||'. No se puede hacer el split de la linea. Line_id:'
                        ||r_lines.line_id||' - Permiso_Embarque_id:'
                        ||r_lines.permiso_embarque_id);
                    xx_ex_error_pk.ADD(p_errmsg);
                rollback;
                RETURN FALSE;
                END IF; --}

                -- Si el concepto es FOB no se inserta una linea nueva
                -- se modifica la linea actual.
                 xx_debug_pk.debug(  ' Actualizo Concepto FOB '
                  || ' Concepto = ' || r_split.concepto,
                  xx_debug_pk.g_level);

                -- Evaluo si es JUVIAR para setear los valores de tipo de 
                -- cambio desde el permiso de embarque y no el Corporate
                
                IF l_org_id = 164 THEN -- JUVIAR
                    BEGIN
                        SELECT cotizacion
                          INTO v_cotizacion
                          FROM xx_ex_permisos_embarque_all
                         WHERE permiso_embarque_id = r_lines.permiso_embarque_id;
                    EXCEPTION
                        WHEN OTHERS THEN
                            p_errmsg := ('Error obteniendo la cotizacion del permiso de embarque');
                            xx_ex_error_pk.ADD(p_errmsg);
                    END;
                END IF;
                
                IF  r_split.concepto = ('FOB') THEN --{

                    -- Se cambia el precio unitario
                    UPDATE ra_interface_lines
                       SET unit_selling_price =
                                            r_split.precio_unit_moneda_pedido,
                           unit_standard_price =
                                            r_split.precio_unit_moneda_pedido,
                           attribute_category  = v_context,
                           attribute3          = r_split.concepto_id,
                           -- FGBM Debo blanquear los HeaderAttributes
                           -- y los line Attributes . Para no pasar los
                           -- valore que habia en el pedido.
                          header_attribute_category      =  NULL,
                          header_attribute1  = NULL, header_attribute2 = NULL,
                          header_attribute3  = NULL, header_attribute4 = NULL,
                          header_attribute5  = NULL, header_attribute6 = NULL,
                          header_attribute7  = NULL, header_attribute8 = NULL,
                          header_attribute9  = NULL, header_attribute10 = NULL,
                          header_attribute11 = NULL, header_attribute12 = NULL,
                          header_attribute13 = NULL, header_attribute14 = NULL,
                          header_attribute15 = NULL,
                          attribute1  = NULL, attribute2  = NULL,
                          attribute4  = NULL, attribute5  = NULL,
                          attribute6  = NULL, attribute7  = NULL,
                          attribute8  = NULL, attribute9  = NULL,
                          attribute10 = NULL, attribute11 = NULL
                          ,conversion_type = 
                          CASE 
                            WHEN l_org_id = 164 THEN 'User' ELSE 'Corporate' -- JUVIAR 
                          END,  
                          conversion_rate = 
                          CASE 
                            WHEN l_org_id = 164 THEN v_cotizacion ELSE null -- JUVIAR 
                          END,
                          conversion_date =
                          CASE 
                            WHEN l_org_id = 164 THEN TRUNC(SYSDATE) ELSE null -- JUVIAR 
                          END
                          -- ADR 07/02/21 BEGIN
                          --attribute12 = NULL, attribute13 = NULL,
                          --attribute14 = NULL, attribute15 = NULL
                          -- ADR 07/02/21 END
                     WHERE interface_line_id = r_inter_lines.interface_line_id;

                ELSE -- Si no es FOB crear una linea nueva con ese concepto.

                    -- Recupero el registro de interface
                    IF NOT (getInterLineRec(r_inter_lines.interface_line_id,
                                        v_interface_line_rec,
                                        p_errmsg)) THEN --{
                        rollback;
                        RETURN FALSE;
                    END IF; --}

                    -- Si utiliza Memo line es TRUE grabo el campo
                    -- Si no solo grabo la descripcion..
                    IF r_split.utiliza_memo_line_flag = 'Y' THEN -- {

                       -- Se recupera el memo_line_id en los detalles
                       -- del Concepto, se busca por articulo y categoria
                       -- si no encuetra nada especial definido se toma el
                       -- el definido en la tabla de concepto.
                       IF NOT (getFobMemoLineId(r_split.concepto_id,
                                        r_inter_lines.inventory_item_id,
                                        r_inter_lines.warehouse_id,
                                        v_memo_line_id,
                                        p_errmsg)) THEN --{
                           rollback;
                           RETURN FALSE;
                       END IF; --}

                       -- Transformo el registro asigno el memo_line_id.
                       -- Si el mem_line_id es nulo se toma el el definido
                       -- en la tabla de conceptos.
                        v_interface_line_rec.memo_line_id :=
                                    NVL(v_memo_line_id,r_split.memo_line_id);

                       -- Como se utiliza el Memo Line ID debo Blanquear
                       -- los datos referentes al articulo.
                       v_interface_line_rec.warehouse_id           := '';
                       v_interface_line_rec.inventory_item_id      := '';
                       v_interface_line_rec.uom_code               := '';

                       -- Se recupera la descripcion de la linea memo_line_id
                       IF NOT (getMemoLineDesc (NVL(v_memo_line_id,
                                                 r_split.memo_line_id),
                                      v_memo_description,
                                      p_errmsg)) THEN --{
                           rollback;
                           RETURN FALSE;
                       END IF; --}
                       v_description := v_memo_description;

                    ELSE
                       -- Transformo el registro.
                       v_description := r_split.descripcion;
                    END IF; --}

                    -- Transformo el registro.
                    v_interface_line_rec.description         := v_description;


                    --> Acvera - 21-JUL-2005 - Issue 74.

                    --> Si el concepto es C_AVISO7 se calcula el PU con
                    --  funcion dinamica y se guarda el concepto_id en att3.
                    IF r_split.tipo_concepto = C_AVISO7 THEN

                       --> Obtiene Precio Unitario del concepto definido en el perfil
                       IF NOT XX_EX_PERMISOS_EMBARQUE_S0_PK.Exe_Dinamic_PU_Cpto
                                       ( r_split.concepto_id         --> p_concepto_id
                                       , r_lines.line_id             --> p_line_id
                                       , r_lines.permiso_embarque_id --> p_permiso_embarque_id
                                       , v_valor_pu                  --> x_valor_pu
                                       , p_errmsg                    --> x_errmsg THEN
                                       ) THEN
                          rollback;
                          RETURN FALSE;
                       END IF;

                       --> Calcula el precio unitario de tara del concepto sobre el que
                       --  se ajusta.
                       v_valor_tara := v_valor_pu;

                       v_interface_line_rec.unit_selling_price := v_valor_tara;
                       v_interface_line_rec.unit_standard_price := v_valor_tara;

                    ELSE

                       v_interface_line_rec.unit_selling_price  := r_split.precio_unit_moneda_pedido;
                       v_interface_line_rec.unit_standard_price := r_split.precio_unit_moneda_pedido;

                    END IF;
                    --> Acvera - 21-JUL-2005 -  Fin Modificacion. Issue 74.

                    v_interface_line_rec.interface_status    := 'S';
                    v_interface_line_rec.request_id          := -1;
                    -- v_interface_line_rec.interface_line_context := '';

                    -- Se graba la facturacion id y el contexto.
                    v_interface_line_rec.header_attribute_category := v_context;

                    -- Se guarda el contexto y el concepto_id
                    v_interface_line_rec.attribute_category := v_context;
                    v_interface_line_rec.attribute3     := r_split.concepto_id;

                    v_interface_line_rec.header_attribute1  := NULL;
                    v_interface_line_rec.header_attribute2  := NULL;
                    v_interface_line_rec.header_attribute3  := NULL;
                    v_interface_line_rec.header_attribute4  := NULL;
                    v_interface_line_rec.header_attribute5  := NULL;
                    v_interface_line_rec.header_attribute6  := NULL;
                    v_interface_line_rec.header_attribute7  := NULL;
                    v_interface_line_rec.header_attribute8  := NULL;
                    v_interface_line_rec.header_attribute9  := NULL;
                    v_interface_line_rec.header_attribute10 := NULL;
                    v_interface_line_rec.header_attribute11 := NULL;
                    v_interface_line_rec.header_attribute12 := NULL;
                    v_interface_line_rec.header_attribute13 := NULL;
                    v_interface_line_rec.header_attribute14 := NULL;
                    v_interface_line_rec.header_attribute15 := NULL;
                    v_interface_line_rec.attribute1         := NULL;
                    v_interface_line_rec.attribute2         := NULL;
                    v_interface_line_rec.attribute4         := NULL;
                    v_interface_line_rec.attribute5         := NULL;
                    v_interface_line_rec.attribute6         := NULL;
                    v_interface_line_rec.attribute7         := NULL;
                    v_interface_line_rec.attribute8         := NULL;
                    v_interface_line_rec.attribute9         := NULL;
                    v_interface_line_rec.attribute10        := NULL;
                    v_interface_line_rec.attribute11        := NULL;
                    -- ADR 07/02/21 BEGIN
                    v_interface_line_rec.attribute12        := r_inter_lines.attribute12;
                    v_interface_line_rec.attribute13        := r_inter_lines.attribute13;
                    v_interface_line_rec.attribute14        := r_inter_lines.attribute14;
                    v_interface_line_rec.attribute15        := r_inter_lines.attribute15;                    
                    v_interface_line_rec.conversion_type    := 
                          CASE 
                            WHEN l_org_id = 164 THEN 'User' ELSE 'Corporate' -- JUVIAR 
                          END;
                    v_interface_line_rec.conversion_rate    := 
                          CASE 
                            WHEN l_org_id = 164 THEN v_cotizacion ELSE null -- JUVIAR 
                          END;
                    v_interface_line_rec.conversion_date    :=
                          CASE 
                            WHEN l_org_id = 164 THEN TRUNC(SYSDATE) ELSE null -- JUVIAR 
                          END;
                    -- ADR 07/02/21 END;

                    -- Inserto el nuevo registro de interface
                    IF NOT (insInterfaceLine(   v_interface_line_rec,
                                                v_interface_line_id,
                                                p_errmsg)) THEN --{
                        rollback;
                        RETURN FALSE;
                    END IF; --}
                END IF; -- concepto = 'FOB'
            END LOOP; --} r_split
        END LOOP; --} r_inter_lines
        -- --------------------------------------------------------------------------
        -- Valido que se recorra al menos una linea
        -- --------------------------------------------------------------------------
        IF v_exists_inter_lines = 'N' THEN
           p_errmsg := 'Error General:: No se crearon lineas en la RA_INTERFACE_LINES'
                    || ' valide porque no fueron avanzadas las lineas de OM '
                    || ' Line Id ' ||  r_lines.line_id ;
           rollback;
           RETURN FALSE;

        END IF;
    END LOOP; --} r_lines
    xx_debug_pk.debug('------------  FIN SPLIT DE LA LINEA  ------------');


    -- --------------------------------------------------------------------------
    -- PASO 3
    -- Despues de insertar los registros en la tabla de interface se
    -- recorren para  modificar los datos necesarios.
    -- Como por ejemplo la cantidad facturada, segurn Parametrizacion de EXPO.
    --
    -- --------------------------------------------------------------------------
    FOR r_lines IN c_lines (p_facturacion_id) LOOP --{

        xx_debug_pk.debug(  'Procesando Facturacion_Id:'||p_facturacion_id
                            ||' Line_Id:'||r_lines.line_id);

        FOR r_inter_lines IN c_inter_lines (r_lines.line_id) LOOP --{

            -- Se controla que la cantidad a facturar no sea nula.
            IF (r_lines.cantidad_facturada IS NULL
                OR r_lines.cantidad_facturada_bruta IS NULL ) THEN --{
                p_errmsg := ('Error la cantidad a Facturada NETA y BRUTA no '
                    || ' puede ser nula. (Tabla: XX_EX_FACTURACION_LINEAS_ALL)');
                xx_ex_error_pk.ADD(p_errmsg);
                rollback;
                RETURN FALSE;
            END IF; --}


            -- Se controla que la Fecha de Facturacion no sea nula.
            IF (r_lines.fecha_facturacion IS NULL) THEN --{
                p_errmsg := ('Error la Fecha de Facturacion no puede ser '
                             ||'nula. (Tabla: XX_EX_FACTURACION_ALL)');
                xx_ex_error_pk.ADD(p_errmsg);
                rollback;
                RETURN FALSE;
            END IF; --}


            -- Se controla que la Fecha de Facturacion no sea nula.
            IF (r_lines.fecha_facturacion IS NULL) THEN --{
                p_errmsg := ('Error la Fecha de Facturacion no puede ser '
                             ||'nula. (Tabla: XX_EX_FACTURACION_ALL)');
                xx_ex_error_pk.ADD(p_errmsg );
                rollback;
                RETURN FALSE;
            END IF; --}

            -- Se controla que el Unit Selling Price no sea nulo.
            IF (r_inter_lines.unit_selling_price IS NULL) THEN --{
                p_errmsg := ('Error el Unit Selling Price no puede ser '
                             ||'nulo. (Tabla: RA_INTERFACE_LINES_ALL)');
                xx_ex_error_pk.ADD(p_errmsg);
                rollback;
                RETURN FALSE;
            END IF; --}

            -- --------------------------------------------------------------
            -- Obtengo si voy a utilizar la cantidad a Facturar Bruta o Neta
            -- (Nuevo: Acvera - 22-JUL-2005 - Issue 74, o la cantidad Tara)
            -- --------------------------------------------------------------
            IF NOT (get_tipo_cantidad_facturar(
                              r_lines.condicion_venta
                             ,r_inter_lines.concepto_id
                             ,v_tipo_cantidad
                             ,p_errmsg)) THEN
                rollback;
                RETURN FALSE;
            END IF;

            IF v_tipo_cantidad = 'NETA' THEN
               v_cantidad_facturada := r_lines.cantidad_facturada;
            ELSIF v_tipo_cantidad = 'BRUTA' THEN
               v_cantidad_facturada := r_lines.cantidad_facturada_bruta;
            --> Acvera - 22-JUL-2005 - Issue 74
            ELSIF v_tipo_cantidad = 'TARA' THEN
               IF r_lines.cantidad_facturada IS NULL THEN
                  p_errmsg := ('Error al validar el tipo de Cantidad a Facturar: '||
                               'La Cantidad Facturada Tara no puede ser nula.');
                  xx_ex_error_pk.ADD(p_errmsg);
                  rollback;
                  RETURN FALSE;
               END IF;

               v_cantidad_facturada := r_lines.cantidad_facturada_tara;
            --> Acvera - 22-JUL-2005 - Fin Modificaci?n.

            ELSE
               v_cantidad_facturada := -1;
               p_errmsg := ('Error al validar el tipo de Cantidad a Facturar.'
                      ||' Tipo: ' || v_tipo_cantidad || ', no esta soportado');
               xx_ex_error_pk.ADD(p_errmsg);
               rollback;
               RETURN FALSE;
            END IF;


            -- Se realiza el redondeo del importe
            IF  NOT (RoundedAmount( r_inter_lines.currency_code,
                                    v_cantidad_facturada *
                                    r_inter_lines.unit_selling_price,
                                    v_rounded_amount,
                                    p_errmsg)) THEN --{
                rollback;
                RETURN FALSE;
            END IF; --}


            -- Obtencion del Batch Source Manual
            IF NOT (getBatchSource (
                                 r_inter_lines.cust_trx_type_id
                                ,'INV'  -- busco el manual
                                ,r_inter_lines.orig_system_bill_address_id
                                ,r_inter_lines.orig_system_ship_address_id
                                ,r_lines.fecha_facturacion
                                ,v_batch_source_id
                                ,v_batch_source_name
                                ,p_errmsg)) THEN --{
                rollback;
                RETURN FALSE;
            END  IF; --}

            v_global_attribute2 := NULL;
            v_global_attribute3 := NULL;
            -- Se recupera de los global Attributes
            IF (r_inter_lines.inventory_item_id IS NOT NULL) THEN --{
                IF NOT (getItemGlobals (
                                 r_inter_lines.warehouse_id
                                ,r_inter_lines.inventory_item_id
                                ,r_inter_lines.cust_trx_type_id
                                ,v_global_attribute_category
                                ,v_global_attribute2
                                ,v_global_attribute3
                                ,v_tax_code
                                ,p_errmsg)) THEN --{
                    rollback;
                    RETURN FALSE;
                END IF; --}
            ELSE
                IF NOT (getItemGlobals (
                                 r_inter_lines.memo_line_id
                                ,r_inter_lines.cust_trx_type_id
                                ,v_global_attribute_category
                                ,v_global_attribute2
                                ,v_global_attribute3
                                ,v_tax_code
                                ,p_errmsg)) THEN --{
                    rollback;
                    RETURN FALSE;
                END IF; --}

            END IF; --}

            -- Se recupera del vat_tax_id
                    IF NOT (getVatTaxId (v_tax_code
                                ,v_vat_tax_id
                                ,p_errmsg)) THEN --{
                rollback;
                RETURN FALSE;
            END IF; --}

            xx_debug_pk.debug(
                      'Antes de Update ra_interface_lines.Interface_Line_Id:'
                    ||r_inter_lines.interface_line_id);
            xx_debug_pk.debug('SET quantity ='|| v_cantidad_facturada);
            xx_debug_pk.debug('    amount='|| v_rounded_amount);
            xx_debug_pk.debug('    trx_date ='|| r_lines.fecha_facturacion);
            xx_debug_pk.debug('    tax_code='|| v_tax_code);
            xx_debug_pk.debug('    vat_tax_id ='|| v_vat_tax_id);
            xx_debug_pk.debug('    batch_source_name ='|| v_batch_source_name);
            -- ADR 12/02/07
            -- los header_attribute1 al 4 se pasan a header_attribute8 al 11
            xx_debug_pk.debug('    header_attribute8 ='
                                     || r_lines.facturacion_id);
            xx_debug_pk.debug('    header_attribute9='
                                     || r_lines.permiso_embarque_id);
            xx_debug_pk.debug('    header_attribute11='
                                     || r_lines.condicion_pago_lookup_code);
            xx_debug_pk.debug('    header_attribute5='
                                     || r_lines.condicion_pago_trx_id);
            xx_debug_pk.debug('    header_attribute6='
                                     || r_lines.fecha_base_cv_lookup_code);
            xx_debug_pk.debug('    header_attribute7='
                                     || r_lines.precio_revisable_flag);
            xx_debug_pk.debug('    line_gdf_attr_category='
                                     || v_global_attribute_category);
            xx_debug_pk.debug('    line_gdf_attribute2='|| v_global_attribute2);
            xx_debug_pk.debug('    line_gdf_attribute3='|| v_global_attribute3);


            -- Adr Begin x warehouse_id
            select nvl (to_number (attribute6), r_inter_lines.warehouse_id)
            into   l_warehouse_id
            from   ra_cust_trx_types
            where  1=1
                   and cust_trx_type_id = r_inter_lines.cust_trx_type_id;

            xx_debug_pk.debug('r_inter_lines.warehouse_id: ' || to_char(l_warehouse_id));
            -- Adr End x warehouse_id

            -- Se actualiza la linea de interface
            UPDATE  ra_interface_lines
               SET  quantity            =   v_cantidad_facturada,
                    quantity_ordered    =   v_cantidad_facturada,
                    amount              =   v_rounded_amount,
                    trx_date            =   r_lines.fecha_facturacion,
                    tax_code            =   v_tax_code,
                    vat_tax_id          =   v_vat_tax_id,
                    batch_source_name   =   v_batch_source_name,
                    header_attribute_category   = v_context ,
                    -- ADR 12/02/07
                    header_attribute1   = FND_PROFILE.value('XX_AR_PLANTA'),
                    header_attribute3   = interface_line_attribute1,
                    -- los header_attribute1 al 4 se pasan a header_attribute8 al 11
                    header_attribute8   =   r_lines.facturacion_id,
                    header_attribute9   =   r_lines.permiso_embarque_id,
                    header_attribute11  =   r_lines.condicion_pago_lookup_code,
                    -- Fin ADR
                    header_attribute5   =   r_lines.condicion_pago_trx_id,
                    header_attribute6   =   r_lines.fecha_base_cv_lookup_code,
                    header_attribute7   =   r_lines.precio_revisable_flag,
                    line_gdf_attr_category =   v_global_attribute_category,
                    -- R12
                    line_gdf_attribute2    =   nvl(v_global_attribute2, line_gdf_attribute2),
                    line_gdf_attribute3    =   nvl(v_global_attribute3, line_gdf_attribute3),
                    -- ADR Begin x warehouse_id
                    warehouse_id               = l_warehouse_id,
                    interface_line_attribute10 = to_char(l_warehouse_id)
                    -- ADR End x warehouse_id
             WHERE  interface_line_id = r_inter_lines.interface_line_id
               AND  header_attribute8 IS NULL
               AND  interface_status != 'P'; -- Facturacion Id
        END LOOP; --}
    END LOOP; --}

    -- Se agrupan las lineas
    IF NOT (genGroupLines (
                    p_facturacion_id,
                    p_errmsg))  THEN --{
        rollback;
        RETURN FALSE;
    END IF; --}

    xx_debug_pk.debug('genInterLinesFromFac -');
    RETURN TRUE;

EXCEPTION

    WHEN OTHERS THEN
         xx_ex_error_pk.ADD('Error invocando insInterLinesFromFac: '||SQLERRM);
         p_errmsg := 'Error invocando insInterLinesFromFac: '||SQLERRM;
         rollback;
         RETURN FALSE;
END genInterLinesFromFac; --}


-------------------------------------------------------------------------
-- genTrx
-- Genera las transacciones. Teniendo en cuenta un Id de Facturacion
-- Recorre las lineas agrupas de la tabla ra_interface_lines y genera
-- las transacciones. Si es Pre Facturacion las transacciones quedaran
-- incompletas pero con el numero legal ya asignado, si es Post
--Facturacion las transacciones generadas quedaran completas
-------------------------------------------------------------------------
FUNCTION genTrx (
                p_facturacion_id    IN  NUMBER,
                p_errmsg            OUT VARCHAR2)
RETURN BOOLEAN IS

-------------------------------
-- Excepion a utilizar
-------------------------------
fail_api                EXCEPTION;
fail_trx_number         EXCEPTION;
fail_descompletar       EXCEPTION;
fail_continuar_flujo    EXCEPTION;
-- -------------------------------
-- GA - 06-MAY-2004 - Se agrega
-- fail_actualizar_lineas. -->
-- -------------------------------
fail_actualizar_lineas  EXCEPTION;
-- -------------------------------
-- GA - 06-MAY-2004 - <--
-- -------------------------------

e_fail_descompletar1      EXCEPTION;
e_fail_autoaccounting     EXCEPTION;


-- -------------
-- Variables
-- -------------
v_new_trx_number    ra_customer_trx.trx_number%TYPE;
v_customer_trx_id   NUMBER;
v_modo_facturacion  VARCHAR2(30);
v_fact_completa     VARCHAR2(1);
v_created_from      VARCHAR2(30);
crisdom varchar2(10);
-- -------------
-- Cursores
-- -------------
-- Recorre las lineas insertadas en la ra_interface_lines
-- por Facturacion_id
CURSOR  c_inter_lines_trx (facturacion_id VARCHAR2) IS
--ADR 12/02/07
--SELECT  DISTINCT header_attribute3 group_id
SELECT  DISTINCT header_attribute10 group_id
FROM    ra_interface_lines ril
-- ADR 12/02/07
--WHERE   ril.header_attribute1 = facturacion_id
WHERE   ril.header_attribute8 = facturacion_id
AND     interface_status in ('S','E');

-- Recorre las lineas insertadas ra_customer_trx_all
-- por Facturacion_id
CURSOR  c_trx (p_customer_trx_id NUMBER) IS
SELECT  rct.customer_trx_id,
        rct.complete_flag,
        rct.trx_number,
        --ADR 12/02/07
        --rct.attribute1,      -- Facturacion_Id
        rct.attribute8,      -- Facturacion_Id
        --attribute2 permiso_embarque_id,
        --attribute4 condicion_pago_lookup_code,
        attribute9  permiso_embarque_id,
        attribute11 condicion_pago_lookup_code,
        -- Fin ADR
        attribute5 condicion_pago_trx_id,
        attribute6 fecha_base_cv_lookup_code,
        attribute7 precio_revisable_flag
FROM    ra_customer_trx rct
WHERE   rct.customer_trx_id = p_customer_trx_id;

-- CRISDOM!!!
-- Recorre las lineas insertadas en la ra_interface_lines
-- por Facturacion_id. Recupero el line_id
CURSOR  c_order_lines_trx (facturacion_id VARCHAR2) IS
SELECT  DISTINCT interface_line_attribute6 line_id
FROM    ra_interface_lines ril
-- ADR 12/02/07
--WHERE   ril.header_attribute1 = facturacion_id;
WHERE   ril.header_attribute8 = facturacion_id;

-- Adr x warehouse
cursor cur_trx_lines (p_customer_trx_id number)
is
    select customer_trx_line_id
    from   ra_customer_trx_lines
    where  customer_trx_id = p_customer_trx_id
           and line_type = 'LINE';

aux varchar2(200);
l_aux_w_id    number;

l_ccid                 number;
l_concat_segments      varchar2(800);
l_num_failed_dist_rows number;

BEGIN --{

    -- Store Message ON
    xx_ex_error_pk.error_On;
    xx_ex_error_pk.initialize;

--    aux:=xx_debug_pk.Set_debug_Mode('FILE');

    xx_debug_pk.debug('genTrx +');
    xx_debug_pk.debug('PARAMETERS IN:');
    xx_debug_pk.debug('p_facturacion_id:'||p_facturacion_id);

    -- Inicializa el usuario conectado.
    initialize;

    -- Se recupera el modo de facturacion
    BEGIN
        SELECT  modo_facturacion_lookup_code
        INTO    v_modo_facturacion
        FROM    xx_ex_facturacion
        WHERE   facturacion_id = p_facturacion_id;

        IF  (v_modo_facturacion = 'POST_FAC') THEN
                v_created_from := 'XX_EX_POSTFACTURACION';
        ELSIF  (v_modo_facturacion = 'PRE_FAC') THEN
                v_created_from := 'XX_EX_PREFACTURACION';
        END IF;
        xx_debug_pk.debug('Modo de Facturacion:'||v_modo_facturacion);
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
        p_errmsg := 'Error No se encontro el Factutacion_ID: '||p_facturacion_id||
                    ' en la tabla: xx_ex_facturacion_all. '||SQLERRM;
        xx_ex_error_pk.ADD(p_errmsg);
        RETURN FALSE;
    END;


    -- Se generan las facturas recorriendo las
    -- lineas insertadas y agrupadas
    FOR r_inter_lines_trx IN c_inter_lines_trx (p_facturacion_id) LOOP

        -- SAVEPOINT de la transaccion
        SAVEPOINT transaccion;
        -- Se inicializa la variable
        v_customer_trx_id := null;

        -- Se generan todas las transacciones completas, sin numeracion legal,
        -- y despues se descompletan si son PRE_FAC. Esto se realiza para
        -- para que se disparen todas las validaciones antes de generar
        -- el numero legal.
        xx_debug_pk.debug('Cantidad de errores en la pila:' || NVL(xx_ex_error_pk.CountError, 0));
        IF NOT (genTrxFromInterface (
                        r_inter_lines_trx.group_id,
                        'N', -- complete_flag
                        'N', --create_trx_number
                        v_created_from,
                        v_customer_trx_id,
                        p_errmsg)) THEN --{
            RAISE fail_api;
        END IF; --}
select complete_flag
into crisdom
from ra_customer_trx_all
where customer_trx_id = v_customer_trx_id;
  xx_debug_pk.debug('LA TRX ESTA:'||crisdom||'-'||v_customer_trx_id);
  xx_debug_pk.debug('Cantidad de errores en la pila:' || NVL(xx_ex_error_pk.CountError, 0));

        -- Se actualiza la tabla de interface con el
        -- customer_trx_id generado
        UPDATE  ra_interface_lines
           SET  customer_trx_id     = v_customer_trx_id,
                interface_status    = 'P'
        -- ADR 12/02/07
        --WHERE   header_attribute3   = r_inter_lines_trx.group_id;
        WHERE   header_attribute10   = r_inter_lines_trx.group_id
        AND header_attribute_category = Fnd_Profile.value ('XX_EX_CONTEXT_FACTURACION')
        ;
        xx_debug_pk.debug(  'Se genero la transaccion Customer_trx_id:'
                            ||v_customer_trx_id);


        -- Si no existen errores se procede a actualizar los estados
        -- del packing list, Generar los Consumos, Insertar en xx_ex_customer_trx
        IF  (NVL(xx_ex_error_pk.CountError, 0) = 0) THEN --{
            -- Dependiendo del modo de facturacion, si es Pre Fact. la trans.
            -- se genera imcompleta, en caso contrario se genera completa
            IF     (v_modo_facturacion = 'PRE_FAC') THEN --{
                    v_fact_completa := 'N';
            ELSE    v_fact_completa := 'Y';
            END IF; --}
            xx_debug_pk.debug(  'V_FACT_COMPLETA=:'||v_fact_completa);


            -- CRISDOM!! ver validaciones
            -- Se realiza el consumo de la MP
            IF  (v_fact_completa = 'Y') THEN --{
                -- VRizzo: Inicio de Modificacion (10-MAR-2004)
                IF NOT (xx_ex_calculo_comisiones_pk.generar_comision_fc
                                                  ( v_customer_trx_id
                                                  , p_errmsg)) THEN --{
                   xx_ex_error_pk.ADD('No pudo generar las Comisiones de '||
                   'Agentes para el Customer Trx ID: '||v_customer_trx_id);
                   RAISE fail_api;
                END IF; --}
                -- VRizzo: Fin de Modificacion (10-MAR-2004)
                IF NOT (Xx_Ex_Consumo_Mp_Pk.generar_consumos(
                                       'FACTURA',
                                        v_customer_trx_id,
                                        p_errmsg)) THEN --{
                  xx_ex_error_pk.ADD('No pudo generar el consumo de MP. Customer_trx_Id'
                                    ||v_customer_trx_id);
                  RAISE fail_api;
                END IF; --}
            END IF; --}
            -- CRISDOM!!!

            -- Se actualizan los campos del Packing List
            IF NOT (updPackingList( v_customer_trx_id,
                                  v_fact_completa,
                                  p_facturacion_id,
                                  p_errmsg)) THEN --{
                  xx_ex_error_pk.ADD('No pudo actualizar el Packing List. Customer_trx_id:'
                                    ||v_customer_trx_id);
                  RAISE fail_api;
            END IF; --}

            xx_debug_pk.debug(  '--- v_customer_trx_id:'||v_customer_trx_id);
            -- Este cursor solo devuelve un solo registro con los datos de la transaccion
            -- facturada.
            FOR r_trx   IN c_trx (v_customer_trx_id) LOOP --{
            xx_debug_pk.debug(  '--- r_trx.customer_trx_id:'||r_trx.customer_trx_id);
                -- Se insertan las transacciones en la tabla xx_ex_Customer_trx
                IF NOT (insExpCustomerTrx (
                                    r_trx.customer_trx_id,
                                    r_trx.permiso_embarque_id,
                                    r_trx.condicion_pago_lookup_code,
                                    r_trx.condicion_pago_trx_id,
                                    r_trx.fecha_base_cv_lookup_code,
                                    r_trx.precio_revisable_flag,
                                    p_errmsg)) THEN --{
                      xx_ex_error_pk.ADD('No pudo insertar en la tabla xx_ex_Customer_trx.');
                      RAISE fail_api;
                END IF; --}

                -- Adr BEGIN x warehouse
                xx_debug_pk.debug ('Antes de incompleteTrx');
                if (not incompleteTrx (r_trx.customer_trx_id
                                       , p_errmsg))
                then --{
                    xx_ex_error_pk.ADD('No pudo descompletar la transaccion.');
                    raise e_fail_descompletar1;
                end if; --}
                xx_debug_pk.debug ('Despues de Xx_ex_R_Trx_Pub_pk.incompleteTrx');

                -- Autoaccounting for revenue
                for c_trx_line in cur_trx_lines (r_trx.customer_trx_id)
                loop --{
                    arp_auto_accounting.do_autoaccounting (
                               'U',
                               'ALL',
                               r_trx.customer_trx_id,
                               c_trx_line.customer_trx_line_id,
                               null,
                               null,
                               null,
                               null,
                               null,
                               null,
                               null,
                               null,
                               null,
                               null,
                               null,
                               l_ccid,
                               l_concat_segments,
                               l_num_failed_dist_rows);

                    if (l_num_failed_dist_rows > 0)
                    then --{
                        xx_debug_pk.debug ('Autoaccounting error failed_dist_rows: '
                                           || to_char(l_num_failed_dist_rows));
                        raise e_fail_autoaccounting;
                    end if; --}
                end loop; --}

                xx_debug_pk.debug ('Antes de completeTrx');
                if (not completeTrx (r_trx.customer_trx_id
                                     , p_errmsg))
                then --{
                    xx_ex_error_pk.add('No pudo completar la transaccion.');
                    raise e_fail_descompletar1;
                end if; --}

                xx_debug_pk.debug ('Despues de Xx_ex_R_Trx_Pub_pk.completeTrx');


                -- Adr END x warehouse

                -- Se genera el numero legal
                xx_debug_pk.debug(  'Numero de Transaccion antes ded numero legal Trx_Number:'
                                    ||r_trx.trx_number);
                xx_debug_pk.debug(  'Antes de xx_ex_r_trx_pub_pk.generateTrxNumber:');
                xx_debug_pk.debug(  'PARAMETERS IN:');
                xx_debug_pk.debug(  'Customer_Trx_Id:'
                                    ||r_trx.customer_trx_id);
                IF  NOT (Xx_Ex_R_Trx_Pub_Pk.generateTrxNumber(
                                        r_trx.customer_trx_id,
                                        v_new_trx_number,
                                        p_errmsg)) THEN --{
                    xx_ex_error_pk.ADD('No se genero el numero de la transaccion.');
                    RAISE fail_trx_number;
                END IF; --}
                xx_debug_pk.debug(  'PARAMETERS OUT:');
                xx_debug_pk.debug(  'Trx_Number:'||v_new_trx_number);

                -- Veo el warehouse_id
                select distinct warehouse_id
                into   l_aux_w_id
                from   ra_customer_Trx_lines
                where  customer_Trx_id = r_trx.customer_trx_id
                       and line_type = 'LINE';

                xx_debug_pk.debug ('Warehouse en trx_lines: ' || to_char(l_aux_w_id) );

                if l_aux_w_id is null
                then
                    update ra_customer_Trx_lines
                    set    warehouse_id = to_number(interface_line_attribute10)
                    where  customer_Trx_id = r_trx.customer_trx_id
                           and line_type = 'LINE';
                end if;


                -- Por default se genera descompleta se completa si corresponde
                IF ((nvl (fnd_profile.value ('XX_EX_PRE_FACT_COMPLETE_FLAG'), 'N') = 'N')
                     AND (v_fact_completa = 'N'))
                THEN --{

                    -- SAVEPOINT
                    SAVEPOINT descompletar;
                    -- Se descompleta la transaccion
                    IF NOT (Xx_ex_R_Trx_Pub_pk.incompleteTrx(
                                            r_trx.customer_trx_id,
                                            p_errmsg)) THEN --{
                        xx_ex_error_pk.ADD('No pudo descompletar la transaccion.');
                        RAISE fail_descompletar;
                    END IF; --}
                END IF; --}
            END LOOP; --}


        END IF; --}
    END LOOP;

    -- AVANZAR WORKFLOW
    IF  (v_modo_facturacion = 'POST_FAC') THEN
                -- Si no existen errores continuo el circuito de workflow
            IF (NVL(xx_ex_error_pk.CountError, 0) = 0) THEN --{
                    FOR r_line IN c_order_lines_trx(p_facturacion_id) LOOP --{

                -- SAVEPOINT de WF
                SAVEPOINT workflow;

                xx_debug_pk.debug('Antes de continuar el circuito de WF');
                xx_debug_pk.debug('  PARAMETERS IN:');
                xx_debug_pk.debug('  Line_Id:'||r_line.line_id);
                                IF NOT (Xx_ex_Wf_Facturacion_Pk.continuar_flujo(
                           r_line.line_id,
                           Xx_Ex_Wf_Facturacion_Pk.g_facturacion,
                           p_errmsg)) THEN
                    xx_ex_error_pk.ADD('No pudo continuar el flujo.');
                    RAISE fail_continuar_flujo;
                                END IF;
                        END LOOP;
                ELSE
                xx_ex_error_pk.ADD('Existen errores no se continuo el flujo de workflow.');
        END IF; --}

    -- -------------------------------------------------------------------------
    -- A. Vera - 15-JUN-2005 - Se reemplaza el 'No' por el NULL para que no haga
    -- update en 'No' el campo invoice_interface_status_code. Queda NULL.
    -- -------------------------------------------------------------------------

    -- ----------------------------------------------
    -- GA - 06-MAY-2004 - Se agrega la actualizacion
    -- del campo invoice_interface_status_code de la
    -- tabla oe_order_lines. -->
    -- ----------------------------------------------
        ELSIF  (v_modo_facturacion = 'PRE_FAC') THEN
        FOR r_line IN c_order_lines_trx(p_facturacion_id) LOOP --{

                        BEGIN
                                UPDATE oe_order_lines
                                SET invoice_interface_status_code = NULL -->Acvera 27-JUL-2005
                                WHERE line_id = r_line.line_id;
                        EXCEPTION
                        WHEN OTHERS THEN
                                xx_ex_error_pk.ADD('Se produjo un error al actualizar '||
                                                                        'la oe_order_lines para la linea: ' ||
                                                                        r_line.line_id || '. ' ||
                                                                        SQLERRM);
                                RAISE fail_actualizar_lineas;
                        END;
                END LOOP; --}
    -- ----------------------------------------------
    -- GA - 06-MAY-2004 - Fin agregado.  <--
    -- ----------------------------------------------

    -- -------------------------------------------------------------------------
    -- A. Vera - 15-JUN-2005 - Fin modificacion.
    -- -------------------------------------------------------------------------
    END IF;


    -----------
    -- COMMIT
    -----------
    COMMIT;

    xx_debug_pk.debug('genTrx -');
    RETURN TRUE;

EXCEPTION
    WHEN fail_api THEN
        p_errmsg := 'Existen errores no se generaron facturas.'||
                    ' Se realiza rollback de la transaction';
        xx_ex_error_pk.ADD('Existen errores no se generaron facturas.'||
                    ' Se realiza rollback de la transaction');
        ROLLBACK;
        RETURN FALSE;
    WHEN fail_trx_number THEN
        p_errmsg :='Existen errores al generar la numeracion de la '||
              'transaccion. Pero se han generado transaccione. '||
              'No se realiza rollback para no perder la numeracion generada. '||
              'Revise el log de errores.';
        xx_ex_error_pk.ADD(p_errmsg);
        ROLLBACK to transaccion;
        COMMIT;
        RETURN FALSE;
    WHEN fail_descompletar THEN
        p_errmsg :='Existen errores al descompletar la transaccion. '||
              'Pero se han generado transacciones. '||
              'No se realiza rollback para no perder la numeracion generada. '||
              'Revise el log de errores.';
        xx_ex_error_pk.ADD(p_errmsg);
        ROLLBACK to descompletar;
        COMMIT;
        RETURN FALSE;
    WHEN e_fail_autoaccounting THEN
        p_errmsg := 'Error ejecutando autoaccounting. '
                    || 'Cantidad de lineas de distribucion con error: '
                    || to_char(l_num_failed_dist_rows);
        ROLLBACK;
        RETURN FALSE;

    WHEN e_fail_descompletar1 THEN
        p_errmsg :='Existen errores al completar/descompletar la transacci?n. '||
              'Si bien se han generado transacciones. '||
              'Se realiza rollback '                   ||
              'Revise el log de errores.';
        xx_ex_error_pk.ADD(p_errmsg);
        ROLLBACK;
        RETURN FALSE;
    WHEN fail_continuar_flujo THEN
        p_errmsg :='Existen errores al avanzar el flujo de Workflow. '||
              'Pero se han generado todas transacciones. '||
              'No se realiza rollback para no perder los numeros generados. '||
              'Revise las transacciones que tienen pendientes el avance del flujo de workflow, revise el log de errores.';
        xx_ex_error_pk.ADD(p_errmsg);
        ROLLBACK to workflow;
        COMMIT;
        RETURN FALSE;
    WHEN fail_actualizar_lineas THEN
        p_errmsg := 'Se produjo un error al actualizar '||
                    'la oe_order_lines para la linea. ' ||
                    'Revise el log de errores.';
        xx_ex_error_pk.ADD(p_errmsg);
        RETURN FALSE;
    WHEN OTHERS THEN
        xx_ex_error_pk.ADD('Error invocando genTrx: '||SQLERRM);
        p_errmsg := 'Error invocando genTrx: '||SQLERRM;
        RETURN FALSE;
END genTrx; --}

-------------------------------------------------------------------
-- Devuelve Y/N indicando si el tipo de pedido es de exportaciones
-- No se implemento con boolean por utilizarce en una vista de form
-------------------------------------------------------------------
FUNCTION Tipo_Pedido_Expo (p_order_type         IN VARCHAR2)
RETURN VARCHAR2 IS

l_tipo_pedido_expo   VARCHAR2(30);
BEGIN
    xx_debug_pk.debug('Tipo_pedido_expo +', xx_debug_pk.g_level);


    SELECT  NVL(tipo_pedido_exportaciones, 'N')
    INTO    l_tipo_pedido_expo
    FROM    oe_order_types_v        oot,
            xx_ex_transaction_types   ett
    WHERE   ett.transaction_type_id = oot.order_type_id
    AND     oot.name                = p_order_type;

   xx_debug_pk.debug('l_tipo_pedido_expo: '|| l_tipo_pedido_expo);
   xx_debug_pk.debug('Tipo_pedido_expo -', xx_debug_pk.g_level);
   RETURN l_tipo_pedido_expo;

EXCEPTION
WHEN OTHERS THEN
   xx_debug_pk.debug('l_tipo_pedido_expo: '|| 'N');
   xx_debug_pk.debug('XX EX Error tipo_pedido_expo. '|| SQLERRM);
   RETURN 'N';
END Tipo_Pedido_Expo;

------------------------------------------------------------ R12 ------------------------------------------------

FUNCTION get_fact_date(p_addess_id IN NUMBER, p_header_id IN NUMBER , p_err_msg OUT varchar2) RETURN date
IS

l_cust_trx_type_id   number;
l_address_id         number;
l_batch_source_id    number;
l_batch_source_id_F  number;
l_batch_source_id_I  number;
l_batch_source_name  varchar2(50);
l_err_msg            varchar2(250);
l_salida             boolean;
l_order_type_id      number;
l_max_trx_date       date;
l_max_trx_date_F     date;
l_max_trx_date_I     date;
l_order_number       number;
XX_ERR               EXCEPTION;


BEGIN
	   xx_debug_pk.debug('get_fact_date (+)');
   xx_debug_pk.debug('p_addess_id            : '||p_addess_id);
   xx_debug_pk.debug('p_header_id            : '||p_header_id);
 BEGIN

      BEGIN
       --Busco el tipo de pedido de OM que tiene ese pedido en particular.
       SELECT ooh.order_type_id
             ,ooh.order_number
         INTO l_order_type_id
             ,l_order_number
         FROM oe_order_headers ooh
        WHERE ooh.header_id = p_header_id;

   xx_debug_pk.debug('QUERY 1');
   xx_debug_pk.debug('l_order_type_id            : '||l_order_type_id);
   xx_debug_pk.debug('l_order_number             : '||l_order_number);

     EXCEPTION
        WHEN OTHERS THEN
        l_err_msg := 'Error- No se encontro tipo de pedido de Om para el pedido nro: '||l_order_number;
        RAISE XX_ERR;
     END;

     BEGIN
       --Busco el tipo de trx de AR que me origina ese tipo de pedido de OM.
        SELECT ott.cust_trx_type_id
          INTO l_cust_trx_type_id
          FROM oe_transaction_types ott
         WHERE ott.transaction_type_id  = l_order_type_id;

   xx_debug_pk.debug('QUERY 2');
   xx_debug_pk.debug('l_cust_trx_type_id            : '||l_cust_trx_type_id);


     EXCEPTION
        WHEN OTHERS THEN
        l_err_msg := 'Error- No se encontro tipo de transaccion de AR para el pedido nro: '||l_order_number;
        RAISE XX_ERR;

     END;

     BEGIN
       -- Busco los origenes de lote que me puede generar ese tipo de transaccion de AR (solo para 'IMPORTADO')
       IF  NOT getBatchSource(l_cust_trx_type_id,
                              'FOREIGN',
                              p_addess_id,
                              p_addess_id,
                              sysdate,
                              l_batch_source_id_F,
                              l_batch_source_name,
                              l_err_msg)
           THEN
		   		xx_debug_pk.debug('l_batch_source_id FOREIGN > ' || l_batch_source_id_F);
                l_err_msg := 'Error- No se encontro origen de lote para el pedido nro: '||l_order_number;
                RAISE XX_ERR;


       END IF;
	   --
	   --AGREGADO
	   --
	   IF  NOT getBatchSource(l_cust_trx_type_id,
                              'INV',
                              p_addess_id,
                              p_addess_id,
                              sysdate,
                              l_batch_source_id_I,
                              l_batch_source_name,
                              l_err_msg)
           THEN
		   		xx_debug_pk.debug('l_batch_source_id INV > ' || l_batch_source_id_I);
                l_err_msg := 'Error- No se encontro origen de lote para el pedido nro: '||l_order_number;
                RAISE XX_ERR;
       END IF;

   	   	   	xx_debug_pk.debug('GETBATCHSOURCE');
   			xx_debug_pk.debug('l_batch_source_name          : '||l_batch_source_name);

     END;


	 xx_debug_pk.debug('l_batch_source_id INV >> ' || l_batch_source_id_I);
	 xx_debug_pk.debug('l_batch_source_id FOREIGN > ' || l_batch_source_id_F);


     BEGIN
       --Busco la maxima fecha para esos id¿s.

	   SELECT NVL(max(trx_date), to_date('01/01/1900','DD/MM/YYYY'))
         INTO l_max_trx_date_F
         FROM ra_customer_trx
       	 WHERE batch_source_id  = l_batch_source_id_F
         AND cust_trx_type_id = l_cust_trx_type_id;

	 --
	 --AGREGADO
	 --
	   SELECT NVL(max(trx_date), to_date('01/01/1900','DD/MM/YYYY'))
         INTO l_max_trx_date_I
         FROM ra_customer_trx
       	 WHERE batch_source_id  = l_batch_source_id_I
         AND cust_trx_type_id = l_cust_trx_type_id;

	   --COMPARO LAS FECHAS, QUEDA LA MAYOR
    	 IF (l_max_trx_date_F >= l_max_trx_date_I) THEN

				  l_max_trx_date:=l_max_trx_date_F;

		 ELSE

			   	   l_max_trx_date:=l_max_trx_date_I;

		 END IF;




     xx_debug_pk.debug('QUERY 3');
     xx_debug_pk.debug('l_max_trx_date            : '||to_char(l_max_trx_date,'dd-mm-yyyy'));

     EXCEPTION
        WHEN OTHERS THEN
        l_err_msg := 'Error- No se encontro fecha maxima para el pedido nro: '||l_order_number;
        RAISE XX_ERR;

     END;

     RETURN trunc(l_max_trx_date);

 END;


 EXCEPTION
   WHEN XX_ERR THEN
      p_err_msg := l_err_msg;
      RETURN null;

   xx_debug_pk.debug('get_fact_date (-)');

END get_fact_date;

END xx_ex_Facturacion_Pub_pk;
/