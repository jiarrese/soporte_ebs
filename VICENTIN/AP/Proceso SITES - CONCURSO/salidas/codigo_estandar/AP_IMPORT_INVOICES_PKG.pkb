CREATE OR REPLACE PACKAGE BODY AP_IMPORT_INVOICES_PKG AS
/* $Header: apiimptb.pls 120.64.12010000.89 2026/07/15 09:55:38 ashrevur ship $ */


G_CURRENT_RUNTIME_LEVEL CONSTANT NUMBER := FND_LOG.G_CURRENT_RUNTIME_LEVEL;
G_LEVEL_STATEMENT       CONSTANT NUMBER := FND_LOG.LEVEL_STATEMENT;

--==============================================================
-- delete attachment association
-- called by import_purge
-- (this function is also called by APXIIPRG.rdf)
--
--==============================================================
FUNCTION delete_attachments(p_invoice_id IN NUMBER)
        RETURN NUMBER IS
  l_attachments_count   NUMBER := 0;
  debug_info            VARCHAR2(500);
BEGIN
   select count(1)
   into   l_attachments_count
   from   fnd_attached_documents
   where  entity_name = 'AP_INVOICES_INTERFACE'
   and    pk1_value = to_char(p_invoice_id);  --bug 35086304

   -- only delete if there is an attachment
   if ( l_attachments_count > 0 ) then
     -- assuming deleting only the association with related documents
     -- need to see if that's always the case
     fnd_attached_documents2_pkg.delete_attachments(
                X_entity_name           => 'AP_INVOICES_INTERFACE',
                X_pk1_value             => p_invoice_id,
                X_delete_document_flag  => 'N' );
   end if;
   return l_attachments_count;

EXCEPTION

 WHEN OTHERS then
    IF (SQLCODE < 0) then
      IF AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y' THEN
        AP_IMPORT_UTILITIES_PKG.Print(
          AP_IMPORT_INVOICES_PKG.g_debug_switch, SQLERRM);
      END IF;
    END IF;
    RETURN 0;
END delete_attachments;


--Payment Request: Added p_invoice_interface_id and p_needs_invoice_approval
--for importing payment request type invoices
FUNCTION IMPORT_INVOICES(
        p_batch_name              IN            VARCHAR2,
        p_gl_date                 IN            DATE,
        p_hold_code               IN            VARCHAR2,
        p_hold_reason             IN            VARCHAR2,
        p_commit_cycles           IN            NUMBER,
        p_source                  IN            VARCHAR2,
        p_group_id                IN            VARCHAR2,
        p_conc_request_id         IN            NUMBER,
        p_debug_switch            IN            VARCHAR2,
        p_org_id                  IN            NUMBER,
        p_batch_error_flag           OUT NOCOPY VARCHAR2,
        p_invoices_fetched           OUT NOCOPY NUMBER,
        p_invoices_created           OUT NOCOPY NUMBER,
        p_total_invoice_amount       OUT NOCOPY NUMBER,
        p_print_batch                OUT NOCOPY VARCHAR2,
        p_calling_sequence        IN            VARCHAR2,
        p_invoice_interface_id    IN            NUMBER DEFAULT NULL,
        p_needs_invoice_approval  IN            VARCHAR2 DEFAULT 'N',
        p_commit                  IN            VARCHAR2 DEFAULT 'Y',
        p_skip_validation         IN            VARCHAR2 DEFAULT 'N')
RETURN BOOLEAN IS

-- Define invoice cursor

/* For bug3988118.
 * Need to add UPPER for the flag values as the user can populate any
 * value in the import tables and we do not validate if it is
 * directly populated with 'y' or 'Y' or 'n' or 'N'
 * Added UPPER for exclusive_payment_flag and invoice_includes_prepay_flag
 * */

/* For bug 3972507
 * Changed trim to rtrim in order to rtrim only
 * trailing spaces */

-- Bug 4145391. Modified the select for the cursor to improve performance.
-- Removed the p_group_id where clause and added it to the cursor
-- import_invoices_group

/* Bug 6349739- Modified cursors import_invoices and
 * import_invoices_group for RETEK invoices to set
 * calc_tax_during_import_flag to 'N' for RETEK invoices */

 --Modified below cursor for bug #9254176
  --Added rtrim for all varchar2 fields.

 --Bug 13711758: Changed rtrim() to trim() on description / DFF attributes to sync with Lines.
--Modified below cursor for bug #25231889

CURSOR  import_invoices is
SELECT  invoice_id,
        rtrim(invoice_num) invoice_num,
        rtrim(invoice_type_lookup_code) invoice_type_lookup_code,
        invoice_date,
        po_number,
        vendor_id,
        vendor_num,
        vendor_name,
        vendor_site_id,
        vendor_site_code,
        invoice_amount,
        rtrim(invoice_currency_code) invoice_currency_code,
        exchange_rate,
        rtrim(exchange_rate_type) exchange_rate_type,
        exchange_date,
        terms_id,
        terms_name,
        terms_date,
        trim(description) description,  --Bug 13711758
        awt_group_id,
        awt_group_name,
        pay_awt_group_id,--bug6639866
        pay_awt_group_name,--bug6639866
        amount_applicable_to_discount,
        sysdate,
        last_updated_by,
        last_update_login,
        sysdate,
        created_by,
        rtrim(status) status,
	--Bug 13711758 Start
        trim(attribute_category) attribute_category,
        trim(attribute1) attribute1,
        trim(attribute2) attribute2,
        trim(attribute3) attribute3,
        trim(attribute4) attribute4,
        trim(attribute5) attribute5,
        trim(attribute6) attribute6,
        trim(attribute7) attribute7,
        trim(attribute8) attribute8,
        trim(attribute9) attribute9,
        trim(attribute10) attribute10,
        trim(attribute11) attribute11,
        trim(attribute12) attribute12,
        trim(attribute13) attribute13,
        trim(attribute14) attribute14,
        trim(attribute15) attribute15,
        trim(global_attribute_category) global_attribute_category,
        trim(global_attribute1) global_attribute1,
        trim(global_attribute2) global_attribute2,
        trim(global_attribute3) global_attribute3,
        trim(global_attribute4) global_attribute4,
        trim(global_attribute5) global_attribute5,
        trim(global_attribute6) global_attribute6,
        trim(global_attribute7) global_attribute7,
        trim(global_attribute8) global_attribute8,
        trim(global_attribute9) global_attribute9,
        trim(global_attribute10) global_attribute10,
        trim(global_attribute11) global_attribute11,
        trim(global_attribute12) global_attribute12,
        trim(global_attribute13) global_attribute13,
        trim(global_attribute14) global_attribute14,
        trim(global_attribute15) global_attribute15,
        trim(global_attribute16) global_attribute16,
        trim(global_attribute17) global_attribute17,
        trim(global_attribute18) global_attribute18,
        trim(global_attribute19) global_attribute19,
        trim(global_attribute20) global_attribute20,
	--Bug 13711758 end
        rtrim(payment_currency_code) payment_currency_code,
        payment_cross_rate,
        rtrim(payment_cross_rate_type) payment_cross_rate_type,
        payment_cross_rate_date,
        doc_category_code,
        rtrim(voucher_num) voucher_num,
        rtrim(payment_method_code) payment_method_code,
        rtrim(pay_group_lookup_code) pay_group_lookup_code,
        trunc(goods_received_date),  /*16240104*/
        trunc(invoice_received_date), /*16240104*/
        trunc(gl_date),  /*16240104*/
        accts_pay_code_combination_id,
        -- bug 6509776
        RTRIM(accts_pay_code_concatenated,'-'),
     -- ussgl_transaction_code,  - Bug 4277744
        UPPER(exclusive_payment_flag),
        prepay_num,
        prepay_line_num,
        prepay_apply_amount,
        prepay_gl_date,
        UPPER(invoice_includes_prepay_flag),
        no_xrate_base_amount,
        requester_id,
        org_id,
        operating_unit,
        rtrim(source) source,
        group_id,
        request_id,
        workflow_flag,
        vendor_email_address,
        NVL(calc_tax_during_import_flag, 'N'), -- bug 6349739,bug6328293
        control_amount,
        add_tax_to_inv_amt_flag,
        tax_related_invoice_id,
	rtrim(taxation_country) taxation_country,
        rtrim(document_sub_type) document_sub_type,
        rtrim(supplier_tax_invoice_number) supplier_tax_invoice_number,
        supplier_tax_invoice_date,
        supplier_tax_exchange_rate,
        tax_invoice_recording_date,
        tax_invoice_internal_seq,
        legal_entity_id,
        null,
        ap_import_utilities_pkg.get_tax_only_rcv_matched_flag(invoice_id),
        ap_import_utilities_pkg.get_tax_only_flag(invoice_id),
        apply_advances_flag,
	application_id,
	product_table,
	reference_key1,
	reference_key2,
	reference_key3,
	reference_key4,
	reference_key5,
	reference_1,
	reference_2,
	net_of_retainage_flag,
        rtrim(cust_registration_code) cust_registration_code,
        rtrim(cust_registration_number) cust_registration_number,
	paid_on_behalf_employee_id,
        party_id,  -- Added for Payment Requests
        party_site_id,
	rtrim(pay_proc_trxn_type_code) pay_proc_trxn_type_code,
        rtrim(payment_function) payment_function,
        rtrim(payment_priority) payment_priority,
        rtrim(BANK_CHARGE_BEARER) BANK_CHARGE_BEARER,
        rtrim(REMITTANCE_MESSAGE1) REMITTANCE_MESSAGE1,
        rtrim(REMITTANCE_MESSAGE2) REMITTANCE_MESSAGE2,
        rtrim(REMITTANCE_MESSAGE3) REMITTANCE_MESSAGE3,
        rtrim(UNIQUE_REMITTANCE_IDENTIFIER) UNIQUE_REMITTANCE_IDENTIFIER,
        URI_CHECK_DIGIT,
        SETTLEMENT_PRIORITY,
        rtrim(PAYMENT_REASON_CODE) PAYMENT_REASON_CODE,
        rtrim(PAYMENT_REASON_COMMENTS) PAYMENT_REASON_COMMENTS,
        rtrim(DELIVERY_CHANNEL_CODE) DELIVERY_CHANNEL_CODE,
        EXTERNAL_BANK_ACCOUNT_ID,
        --Bug 7357218 Quick Pay and Dispute Resolution Project
        ORIGINAL_INVOICE_AMOUNT ,
        DISPUTE_REASON,
	--Third Party Payments
	rtrim(REMIT_TO_SUPPLIER_NAME) REMIT_TO_SUPPLIER_NAME,
	REMIT_TO_SUPPLIER_ID	,
	rtrim(REMIT_TO_SUPPLIER_SITE) REMIT_TO_SUPPLIER_SITE,
	REMIT_TO_SUPPLIER_SITE_ID,
	RELATIONSHIP_ID,
	REMIT_TO_SUPPLIER_NUM
	/* Added for bug 10226070 */
	,REQUESTER_LAST_NAME
    	,REQUESTER_FIRST_NAME
	/* Added for bug 13074325 */
	,REQUESTER_EMPLOYEE_NUM
  --bug 15862708 null columns to sync data with the new
  --columns added in the record type
  ,null
  ,null
  ,null
  ,null
  ,null
  --bug 16092065 starts
  ,null
  ,null
  ,null
  --bug 16092065 ends
  FROM  ap_invoices_interface
 WHERE  ((status is NULL) OR (status = 'REJECTED'))
   AND  source = p_source
   AND  NVL(invoice_type_lookup_code, 'STANDARD') <> 'PAYMENT REQUEST'
   AND  NVL(workflow_flag,'D') = 'D'
   AND  (    (p_commit_cycles IS NULL)
          OR (rownum <= p_commit_cycles))
   AND  (    (org_id   IS NOT NULL AND
              p_org_id IS NOT NULL AND
              org_id   = p_org_id)
          OR (p_org_id IS NULL     AND
              org_id   IS NOT NULL AND
              (mo_global.check_access(org_id)= 'Y'))
          OR (p_org_id is NOT NULL AND  org_id IS NULL)
          OR (p_org_id is NULL     AND  org_id IS NULL))
 ORDER BY org_id,
          invoice_id,
          vendor_id,
          vendor_num,
          vendor_name,
          vendor_site_id,
          vendor_site_code,
          invoice_num
 For UPDATE of invoice_id NOWAIT;

--Added below cursor for bug #25231889
CURSOR  import_invoices_int is
SELECT  invoice_id,
        rtrim(invoice_num) invoice_num,
        rtrim(invoice_type_lookup_code) invoice_type_lookup_code,
        invoice_date,
        po_number,
        vendor_id,
        vendor_num,
        vendor_name,
        vendor_site_id,
        vendor_site_code,
        invoice_amount,
        rtrim(invoice_currency_code) invoice_currency_code,
        exchange_rate,
        rtrim(exchange_rate_type) exchange_rate_type,
        exchange_date,
        terms_id,
        terms_name,
        terms_date,
        trim(description) description,  --Bug 13711758
        awt_group_id,
        awt_group_name,
        pay_awt_group_id,--bug6639866
        pay_awt_group_name,--bug6639866
        amount_applicable_to_discount,
        sysdate,
        last_updated_by,
        last_update_login,
        sysdate,
        created_by,
        rtrim(status) status,
	--Bug 13711758 Start
        trim(attribute_category) attribute_category,
        trim(attribute1) attribute1,
        trim(attribute2) attribute2,
        trim(attribute3) attribute3,
        trim(attribute4) attribute4,
        trim(attribute5) attribute5,
        trim(attribute6) attribute6,
        trim(attribute7) attribute7,
        trim(attribute8) attribute8,
        trim(attribute9) attribute9,
        trim(attribute10) attribute10,
        trim(attribute11) attribute11,
        trim(attribute12) attribute12,
        trim(attribute13) attribute13,
        trim(attribute14) attribute14,
        trim(attribute15) attribute15,
        trim(global_attribute_category) global_attribute_category,
        trim(global_attribute1) global_attribute1,
        trim(global_attribute2) global_attribute2,
        trim(global_attribute3) global_attribute3,
        trim(global_attribute4) global_attribute4,
        trim(global_attribute5) global_attribute5,
        trim(global_attribute6) global_attribute6,
        trim(global_attribute7) global_attribute7,
        trim(global_attribute8) global_attribute8,
        trim(global_attribute9) global_attribute9,
        trim(global_attribute10) global_attribute10,
        trim(global_attribute11) global_attribute11,
        trim(global_attribute12) global_attribute12,
        trim(global_attribute13) global_attribute13,
        trim(global_attribute14) global_attribute14,
        trim(global_attribute15) global_attribute15,
        trim(global_attribute16) global_attribute16,
        trim(global_attribute17) global_attribute17,
        trim(global_attribute18) global_attribute18,
        trim(global_attribute19) global_attribute19,
        trim(global_attribute20) global_attribute20,
	--Bug 13711758 end
        rtrim(payment_currency_code) payment_currency_code,
        payment_cross_rate,
        rtrim(payment_cross_rate_type) payment_cross_rate_type,
        payment_cross_rate_date,
        doc_category_code,
        rtrim(voucher_num) voucher_num,
        rtrim(payment_method_code) payment_method_code,
        rtrim(pay_group_lookup_code) pay_group_lookup_code,
        trunc(goods_received_date),  /*16240104*/
        trunc(invoice_received_date), /*16240104*/
        trunc(gl_date),  /*16240104*/
        accts_pay_code_combination_id,
        -- bug 6509776
        RTRIM(accts_pay_code_concatenated,'-'),
     -- ussgl_transaction_code,  - Bug 4277744
        UPPER(exclusive_payment_flag),
        prepay_num,
        prepay_line_num,
        prepay_apply_amount,
        prepay_gl_date,
        UPPER(invoice_includes_prepay_flag),
        no_xrate_base_amount,
        requester_id,
        org_id,
        operating_unit,
        rtrim(source) source,
        group_id,
        request_id,
        workflow_flag,
        vendor_email_address,
        NVL(calc_tax_during_import_flag, 'N'), -- bug 6349739,bug6328293
        control_amount,
        add_tax_to_inv_amt_flag,
        tax_related_invoice_id,
	rtrim(taxation_country) taxation_country,
        rtrim(document_sub_type) document_sub_type,
        rtrim(supplier_tax_invoice_number) supplier_tax_invoice_number,
        supplier_tax_invoice_date,
        supplier_tax_exchange_rate,
        tax_invoice_recording_date,
        tax_invoice_internal_seq,
        legal_entity_id,
        null,
        ap_import_utilities_pkg.get_tax_only_rcv_matched_flag(invoice_id),
        ap_import_utilities_pkg.get_tax_only_flag(invoice_id),
        apply_advances_flag,
	application_id,
	product_table,
	reference_key1,
	reference_key2,
	reference_key3,
	reference_key4,
	reference_key5,
	reference_1,
	reference_2,
	net_of_retainage_flag,
        rtrim(cust_registration_code) cust_registration_code,
        rtrim(cust_registration_number) cust_registration_number,
	paid_on_behalf_employee_id,
        party_id,  -- Added for Payment Requests
        party_site_id,
	rtrim(pay_proc_trxn_type_code) pay_proc_trxn_type_code,
        rtrim(payment_function) payment_function,
        rtrim(payment_priority) payment_priority,
        rtrim(BANK_CHARGE_BEARER) BANK_CHARGE_BEARER,
        rtrim(REMITTANCE_MESSAGE1) REMITTANCE_MESSAGE1,
        rtrim(REMITTANCE_MESSAGE2) REMITTANCE_MESSAGE2,
        rtrim(REMITTANCE_MESSAGE3) REMITTANCE_MESSAGE3,
        rtrim(UNIQUE_REMITTANCE_IDENTIFIER) UNIQUE_REMITTANCE_IDENTIFIER,
        URI_CHECK_DIGIT,
        SETTLEMENT_PRIORITY,
        rtrim(PAYMENT_REASON_CODE) PAYMENT_REASON_CODE,
        rtrim(PAYMENT_REASON_COMMENTS) PAYMENT_REASON_COMMENTS,
        rtrim(DELIVERY_CHANNEL_CODE) DELIVERY_CHANNEL_CODE,
        EXTERNAL_BANK_ACCOUNT_ID,
        --Bug 7357218 Quick Pay and Dispute Resolution Project
        ORIGINAL_INVOICE_AMOUNT ,
        DISPUTE_REASON,
	--Third Party Payments
	rtrim(REMIT_TO_SUPPLIER_NAME) REMIT_TO_SUPPLIER_NAME,
	REMIT_TO_SUPPLIER_ID	,
	rtrim(REMIT_TO_SUPPLIER_SITE) REMIT_TO_SUPPLIER_SITE,
	REMIT_TO_SUPPLIER_SITE_ID,
	RELATIONSHIP_ID,
	REMIT_TO_SUPPLIER_NUM
	/* Added for bug 10226070 */
	,REQUESTER_LAST_NAME
    	,REQUESTER_FIRST_NAME
	/* Added for bug 13074325 */
	,REQUESTER_EMPLOYEE_NUM
  --bug 15862708 null columns to sync data with the new
  --columns added in the record type
  ,null
  ,null
  ,null
  ,null
  ,null
  --bug 16092065 starts
  ,null
  ,null
  ,null
  --bug 16092065 ends
  FROM  ap_invoices_interface
 WHERE  ((status is NULL) OR (status = 'REJECTED'))
   AND  source = p_source
   AND  invoice_id = p_invoice_interface_id
   AND  NVL(workflow_flag,'D') = 'D'
   AND  (    (p_commit_cycles IS NULL)
          OR (rownum <= p_commit_cycles))
   AND  (    (org_id   IS NOT NULL AND
              p_org_id IS NOT NULL AND
              org_id   = p_org_id)
          OR (p_org_id IS NULL     AND
              org_id   IS NOT NULL AND
              (mo_global.check_access(org_id)= 'Y'))
          OR (p_org_id is NOT NULL AND  org_id IS NULL)
          OR (p_org_id is NULL     AND  org_id IS NULL))
 ORDER BY org_id,
          invoice_id,
          vendor_id,
          vendor_num,
          vendor_name,
          vendor_site_id,
          vendor_site_code,
          invoice_num
 For UPDATE of invoice_id NOWAIT;


--Modified below cursor for bug #9254176
--Added rtrim for all varchar2 fields.

--Bug 13711758: Changed rtrim() to trim() on description / DFF attributes to sync with Lines.

CURSOR  import_invoices_group is
SELECT  invoice_id,
        rtrim(invoice_num) invoice_num,
        rtrim(invoice_type_lookup_code) invoice_type_lookup_code,
        invoice_date,
        po_number,
        vendor_id,
        vendor_num,
        vendor_name,
        vendor_site_id,
        vendor_site_code,
        invoice_amount,
        rtrim(invoice_currency_code) invoice_currency_code,
        exchange_rate,
        rtrim(exchange_rate_type) exchange_rate_type,
        exchange_date,
        terms_id,
        terms_name,
        terms_date,
        trim(description) description, --Bug 13711758
        awt_group_id,
        awt_group_name,
        pay_awt_group_id,--bug6639866
        pay_awt_group_name,--bug6639866
        amount_applicable_to_discount,
        sysdate,
        last_updated_by,
        last_update_login,
        sysdate,
        created_by,
        rtrim(status) status,
        --Bug 13711758 start
	      trim(attribute_category) attribute_category,
        trim(attribute1) attribute1,
        trim(attribute2) attribute2,
        trim(attribute3) attribute3,
        trim(attribute4) attribute4,
        trim(attribute5) attribute5,
        trim(attribute6) attribute6,
        trim(attribute7) attribute7,
        trim(attribute8) attribute8,
        trim(attribute9) attribute9,
        trim(attribute10) attribute10,
        trim(attribute11) attribute11,
        trim(attribute12) attribute12,
        trim(attribute13) attribute13,
        trim(attribute14) attribute14,
        trim(attribute15) attribute15,
        trim(global_attribute_category) global_attribute_category,
        trim(global_attribute1) global_attribute1,
        trim(global_attribute2) global_attribute2,
        trim(global_attribute3) global_attribute3,
        trim(global_attribute4) global_attribute4,
        trim(global_attribute5) global_attribute5,
        trim(global_attribute6) global_attribute6,
        trim(global_attribute7) global_attribute7,
        trim(global_attribute8) global_attribute8,
        trim(global_attribute9) global_attribute9,
        trim(global_attribute10) global_attribute10,
        trim(global_attribute11) global_attribute11,
        trim(global_attribute12) global_attribute12,
        trim(global_attribute13) global_attribute13,
        trim(global_attribute14) global_attribute14,
        trim(global_attribute15) global_attribute15,
        trim(global_attribute16) global_attribute16,
        trim(global_attribute17) global_attribute17,
        trim(global_attribute18) global_attribute18,
        trim(global_attribute19) global_attribute19,
        trim(global_attribute20) global_attribute20,
	--Bug 13711758 end
        rtrim(payment_currency_code) payment_currency_code,
        payment_cross_rate,
        rtrim(payment_cross_rate_type) payment_cross_rate_type,
        payment_cross_rate_date,
        doc_category_code,
        rtrim(voucher_num) voucher_num,
        rtrim(payment_method_code) payment_method_code,
        rtrim(pay_group_lookup_code) pay_group_lookup_code,
        trunc(goods_received_date), /*16240104*/
        trunc(invoice_received_date), /*16240104*/
        trunc(gl_date),  /*16240104*/
        accts_pay_code_combination_id,
        -- bug 6509776
        RTRIM(accts_pay_code_concatenated,'-'),
     -- ussgl_transaction_code,  - Bug 4277744
        UPPER(exclusive_payment_flag),
        prepay_num,
        prepay_line_num,
        prepay_apply_amount,
        prepay_gl_date,
        UPPER(invoice_includes_prepay_flag),
        no_xrate_base_amount,
        requester_id,
        org_id,
        operating_unit,
        rtrim(source) source,
        group_id,
        request_id,
        workflow_flag,
        vendor_email_address,
        NVL(calc_tax_during_import_flag, 'N'), -- bug 6349739,bug6328293
        control_amount,
        add_tax_to_inv_amt_flag,
        tax_related_invoice_id,
	      rtrim(taxation_country) taxation_country,
        rtrim(document_sub_type) document_sub_type,
        rtrim(supplier_tax_invoice_number) supplier_tax_invoice_number,
        supplier_tax_invoice_date,
        supplier_tax_exchange_rate,
        tax_invoice_recording_date,
        tax_invoice_internal_seq,
        legal_entity_id,
        null,
        ap_import_utilities_pkg.get_tax_only_rcv_matched_flag(invoice_id),
        ap_import_utilities_pkg.get_tax_only_flag(invoice_id),
        apply_advances_flag,
        application_id,
        product_table,
        reference_key1,
        reference_key2,
        reference_key3,
        reference_key4,
        reference_key5,
        reference_1,
        reference_2,
        net_of_retainage_flag,
        rtrim(cust_registration_code) cust_registration_code,
        rtrim(cust_registration_number) cust_registration_number,
        paid_on_behalf_employee_id,
        party_id,  -- Added for Payment Requests
        party_site_id,
        rtrim(pay_proc_trxn_type_code) pay_proc_trxn_type_code,
        rtrim(payment_function) payment_function,
        rtrim(payment_priority) payment_priority,
        rtrim(BANK_CHARGE_BEARER) BANK_CHARGE_BEARER,
        rtrim(REMITTANCE_MESSAGE1) REMITTANCE_MESSAGE1,
        rtrim(REMITTANCE_MESSAGE2) REMITTANCE_MESSAGE2,
        rtrim(REMITTANCE_MESSAGE3) REMITTANCE_MESSAGE3,
        rtrim(UNIQUE_REMITTANCE_IDENTIFIER) UNIQUE_REMITTANCE_IDENTIFIER,
        URI_CHECK_DIGIT,
        SETTLEMENT_PRIORITY,
        rtrim(PAYMENT_REASON_CODE) PAYMENT_REASON_CODE,
        rtrim(PAYMENT_REASON_COMMENTS) PAYMENT_REASON_COMMENTS,
        rtrim(DELIVERY_CHANNEL_CODE) DELIVERY_CHANNEL_CODE,
        EXTERNAL_BANK_ACCOUNT_ID,
        --Bug 7357218 Quick Pay and Dispute Resolution Project
        ORIGINAL_INVOICE_AMOUNT,
        DISPUTE_REASON,
	--Third Party Payments
	rtrim(REMIT_TO_SUPPLIER_NAME) REMIT_TO_SUPPLIER_NAME,
	REMIT_TO_SUPPLIER_ID,
	rtrim(REMIT_TO_SUPPLIER_SITE) REMIT_TO_SUPPLIER_SITE,
	REMIT_TO_SUPPLIER_SITE_ID,
	RELATIONSHIP_ID,
	REMIT_TO_SUPPLIER_NUM
	/* Added for bug 10226070 */
	,REQUESTER_LAST_NAME
    	,REQUESTER_FIRST_NAME
	/* Added for bug 13074325 */
	,REQUESTER_EMPLOYEE_NUM
  --bug 15862708
  ,null
  ,null
  ,null
  ,null
  ,null
  --bug 16092065 starts
  ,null
  ,null
  ,null
  --bug 16092065 ends
  FROM  ap_invoices_interface
 WHERE  ((status is NULL) OR (status = 'REJECTED'))
   AND  source = p_source
   AND  group_id = p_group_id
   AND  ((p_invoice_interface_id IS NULL AND
          NVL(invoice_type_lookup_code, 'STANDARD') <> 'PAYMENT REQUEST')
          OR (invoice_id = p_invoice_interface_id))
   AND  NVL(workflow_flag,'D') = 'D'
   AND  (    (p_commit_cycles IS NULL)
          OR (rownum <= p_commit_cycles))
   AND  (    (org_id   IS NOT NULL AND
              p_org_id IS NOT NULL AND
              org_id   = p_org_id)
          OR (p_org_id IS NULL     AND
              org_id   IS NOT NULL AND
              (mo_global.check_access(org_id)= 'Y'))
          OR (p_org_id is NOT NULL AND  org_id IS NULL)
          OR (p_org_id is NULL     AND  org_id IS NULL))
 ORDER BY org_id,
          invoice_id,
          vendor_id,
          vendor_num,
          vendor_name,
          vendor_site_id,
          vendor_site_code,
          invoice_num
 For UPDATE of invoice_id NOWAIT;

    l_invoice_rec                   AP_IMPORT_INVOICES_PKG.r_invoice_info_rec;
    l_invoice_lines_tab             AP_IMPORT_INVOICES_PKG.t_lines_table;
    l_default_last_updated_by       NUMBER;
    l_default_last_update_login     NUMBER;
    l_multi_currency_flag           VARCHAR2(1);
    l_make_rate_mandatory_flag      VARCHAR2(1);
    l_default_exchange_rate_type    VARCHAR2(30);
    l_base_currency_code            VARCHAR2(15);
    l_batch_control_flag            VARCHAR2(1);
    l_base_min_acct_unit            NUMBER;
    l_base_precision                NUMBER;
    l_sequence_numbering            VARCHAR2(1);
    l_awt_include_tax_amt           VARCHAR2(1);
    l_gl_date_from_get_info         DATE;
 -- l_ussgl_transcation_code        VARCHAR2(30);  - Bug 4277744
    l_transfer_po_desc_flex_flag    VARCHAR2(1);
    l_gl_date_from_receipt_flag     VARCHAR2(25);
    l_purch_encumbrance_flag        VARCHAR2(1);
    l_retainage_ccid		    NUMBER;
    l_pa_installed                  VARCHAR2(1):='N';
    l_chart_of_accounts_id          NUMBER;
    l_positive_price_tolerance      NUMBER;
    l_negative_price_tolerance      NUMBER;
    l_qty_tolerance                 NUMBER;
    l_qty_rec_tolerance             NUMBER;
    l_amt_tolerance		    NUMBER;
    l_amt_rec_tolerance		    NUMBER;
    l_max_qty_ord_tolerance         NUMBER;
    l_max_qty_rec_tolerance         NUMBER;
    l_max_amt_ord_tolerance	    NUMBER;
    l_max_amt_rec_tolerance	    NUMBER;
    l_goods_ship_amt_tolerance      NUMBER;
    l_goods_rate_amt_tolerance      NUMBER;
    l_goods_total_amt_tolerance     NUMBER;
    l_services_ship_amt_tolerance   NUMBER;
    l_services_rate_amt_tolerance   NUMBER;
    l_services_total_amt_tolerance  NUMBER;
    l_inv_doc_cat_override          VARCHAR2(1):='N';
    l_pay_curr_invoice_amount       NUMBER;
    l_invoice_amount_limit          NUMBER;
    l_hold_future_payments_flag     VARCHAR2(1);
    l_supplier_hold_reason          VARCHAR2(240);
    l_invoice_status                VARCHAR2(1) :='Y';
    l_gl_date                       DATE;
    l_min_acct_unit                 NUMBER;
    l_precision                     NUMBER;
    l_payment_priority              NUMBER;
    l_batch_id                      NUMBER;
    l_batch_name                    VARCHAR2(50);
    l_continue_flag                 VARCHAR2(1) := 'Y';
    l_fatal_error_flag              VARCHAR2(1) := 'N';
    l_base_invoice_id               NUMBER(15);
    l_invoice_currency_code         VARCHAR2(15);
    l_batch_exists_flag             VARCHAR2(1) := 'N';
    l_batch_type                    VARCHAR2(30);
    l_valid_invoices_count          NUMBER:=0;
    l_match_mode                    VARCHAR2(25);
    l_dbseqnm                       VARCHAR2(30);
    l_dbseqid                       NUMBER;
    l_seqval                        NUMBER;
    l_apply_prepay_log              LONG;
    l_invoices_fetched              NUMBER:=0;
    l_actual_invoice_total          NUMBER:=0;
    import_invoice_failure          EXCEPTION;
    current_calling_sequence        VARCHAR2(2000);
    debug_info                      VARCHAR2(500);
    l_total_invoice_amount          NUMBER :=0;
    l_calc_user_xrate               VARCHAR2(1);
    l_approval_workflow_flag        VARCHAR2(1);
    l_freight_code_combination_id   NUMBER;
    l_old_org_id                    NUMBER;
    l_default_org_id                NUMBER;
    l_ou_count                      NUMBER;
    l_default_ou_name               VARCHAR2(240);
    l_derived_operating_unit        VARCHAR2(240);
    l_null_org_id                   BOOLEAN;
    l_total_count                   NUMBER := 0;
    l_set_of_books_id               NUMBER;
    l_error_code                    VARCHAR2(500);

    l_prepay_appl_log               ap_prepay_pkg.Prepay_Appl_Log_Tab;
    l_prepay_period_name            VARCHAR2(25);
    --Contract Payments
    l_prepay_invoice_id		    NUMBER;
    l_prepay_case_name		    VARCHAR2(50);
    l_inv_amount_unpaid		    NUMBER;
    l_amount_to_apply		    NUMBER;

    l_allow_interest_invoices	    VARCHAR2(1); --bugfix:4113223
    l_option_defined_org            NUMBER;   -- bug 5140002

    TYPE numlist is TABLE OF ap_interface_rejections.parent_id%TYPE;

    enums numlist;
    --bug:4930111
    l_add_days_settlement_date  NUMBER;
    --bug 4931755
    l_disc_is_inv_less_tax_flag VARCHAR2(1);
    l_exclude_freight_from_disc VARCHAR2(1);

    l_exclusive_tax_amount	NUMBER;
    l_inv_hdr_amount		NUMBER;
    l_payment_status_flag	VARCHAR2(50);
    l_message1			VARCHAR2(50);
    l_message2			VARCHAR2(50);
    l_reset_match_status	VARCHAR2(50);
    l_liability_adjusted_flag	VARCHAR2(50);
    l_revalidate_ps       	VARCHAR2(50);
    -- Bug 5448579
    l_moac_org_table             AP_IMPORT_INVOICES_PKG.moac_ou_tab_type;
    l_fsp_org_table              AP_IMPORT_INVOICES_PKG.fsp_org_tab_type;
    l_index_org_id              NUMBER;
    l_asset_book_type           FA_BOOK_CONTROLS.book_type_code%TYPE;

     -- Bug 5645581.
    l_inv_gl_date                DATE;   --Bug 5382889. LE Timezone
    l_rts_txn_le_date            DATE;   --Bug 5382889. LE Timezone
    l_inv_le_date                DATE;   --Bug 5382889. LE Timezone
    l_sys_le_date                DATE;   --Bug 5382889. LE Timezone

    -- Bug 7282839 start added variables to calculate tax for base currency.
    l_base_exclusive_tax_amount number;
    l_exchange_rate             number;
    -- Bug 7282839 end

    -- added for bug 8237318
    l_stmt      varchar2(5000);

    --7567527
    l_parameter_list	        wf_parameter_list_t;
    l_event_key			VARCHAR2(100);
    l_event_name		VARCHAR2(100) := 'oracle.apps.ap.invoice.import';

    --Bug8876668
    l_reject_status_code  VARCHAR2(1) :='Y';
    l_period_name gl_period_statuses.period_name%TYPE := ''; /* Added for bug#12356854 */
    --bug 15862708 start
    tab_invoice_table AP_IMPORT_INVOICES_PKG.t_invoice_table;
    tab_lines_table   AP_IMPORT_INVOICES_PKG.t_lines_table;
    l_inv_index  NUMBER := 0;
    l_line_index NUMBER := 0;
    k            NUMBER := 0;
	j            NUMBER := 0;
    l_get_info_rec  AP_IMPORT_INVOICES_PKG.get_info_rec;
    calculate_tax_failure           EXCEPTION; --bug 15862708
	LINES_TAB   AP_IMPORT_INVOICES_PKG.LINES_TABLE := AP_IMPORT_INVOICES_PKG.LINES_TABLE();
	  k_fir      NUMBER := 0;
    --bug 15862708 ends
	 l_invoices_created   NUMBER:=0;  --bug 14530013
   --bug 16384844
   l_inv_curr_code VARCHAR2(100);
   l_pay_curr_code VARCHAR2(100);
   l_temp_line_status VARCHAR2(100);  /* bug 18740778 */
   l_current_invoice_status VARCHAR2(100);  /* bug 18740778 */
   check_lines_failure EXCEPTION; /* bug 18740778 */
   /*Bug 18601940 Start*/
   l_po_header_id_fr        AP_INVOICE_LINES_INTERFACE.PO_HEADER_ID%TYPE;
   l_po_line_id_fr          AP_INVOICE_LINES_INTERFACE.PO_LINE_ID%TYPE;
   l_po_release_id_fr       AP_INVOICE_LINES_INTERFACE.PO_RELEASE_ID%TYPE;
   l_po_line_location_id_fr AP_INVOICE_LINES_INTERFACE.PO_LINE_LOCATION_ID%TYPE;
   /*Bug 18601940 End*/


 l_accounting_event_id  NUMBER;  --13552761
 l_errcode  VARCHAR2(50);  -- Bug 23202633
 l_complex_prep NUMBER := 0 ; /*Bug27279191 - Bug26978455 - variable to verify if prepayment for complex PO needs to be applied*/
 l_complex_prep_tax NUMBER := 0 ; /*Bug27279191 - variable to verify if complex PO has tax for which prepayment needs to be applied*/
 l_complx_prep_tax_notpo NUMBER := 0 ; /*Bug29504978 - variable to verify if prepayment matched to complex PO has tax from TCC and not from PO*/
 l_count        NUMBER := 0 ; /*Bug27211509*/

BEGIN
     /*Bug 14723659:Start*/
      AP_IMPORT_INVOICES_PKG.g_inv_sysdate := TRUNC(sysdate);
     /*Bug 14723659:End*/

    --bug 15862708 start
    debug_info := '(Import_invoices start time:'||to_char(sysdate, 'DD-Mon-YYYY HH24:MI:SS');
    IF (AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y') THEN
      AP_IMPORT_UTILITIES_PKG.Print(
        AP_IMPORT_INVOICES_PKG.g_debug_switch,debug_info);
    END IF;
    --bug 15862708 ends
  -- Update the calling sequence and initialize variables

  current_calling_sequence := 'Import_invoices<- '||p_calling_sequence;

  p_batch_error_flag                      := 'N';
  l_gl_date_from_get_info                 := TRUNC(p_gl_date);

  AP_IMPORT_INVOICES_PKG.g_debug_switch   := p_debug_switch;
  AP_IMPORT_INVOICES_PKG.g_source         := p_source;
  AP_IMPORT_INVOICES_PKG.g_program_application_id := FND_GLOBAL.prog_appl_id;
  AP_IMPORT_INVOICES_PKG.g_program_id := FND_GLOBAL.conc_program_id;
  AP_IMPORT_INVOICES_PKG.g_conc_request_id := p_conc_request_id;

    --bug 16656238
  IF (G_LEVEL_STATEMENT >= G_CURRENT_RUNTIME_LEVEL) THEN
      AP_IMPORT_INVOICES_PKG.g_debug_switch  := 'Y';
  END IF;

 debug_info := 'Request_id'||p_conc_request_id;
  IF (AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y') THEN
      AP_IMPORT_UTILITIES_PKG.Print(
        AP_IMPORT_INVOICES_PKG.g_debug_switch,debug_info);
  END IF;
  -- Retropricing
  IF AP_IMPORT_INVOICES_PKG.g_source = 'PPA' THEN
     AP_IMPORT_INVOICES_PKG.g_invoices_table      := 'AP_PPA_INVOICES_GT';
     AP_IMPORT_INVOICES_PKG.g_invoice_lines_table := 'AP_PPA_INVOICE_LINES_GT';
     AP_IMPORT_INVOICES_PKG.g_instructions_table  := 'AP_PPA_INSTRUCTIONS_GT';
  ELSE
     AP_IMPORT_INVOICES_PKG.g_invoices_table      := 'AP_INVOICES_INTERFACE';
     AP_IMPORT_INVOICES_PKG.g_invoice_lines_table := 'AP_INVOICE_LINES_INTERFACE';
     AP_IMPORT_INVOICES_PKG.g_instructions_table  := NULL;
  END IF;

   -- Bug 5448579
  ----------------------------------------------------------------
  debug_info := '(Import_invoice 0.1) Calling Caching Function for Org Id/Name';
  IF (AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y') THEN
      AP_IMPORT_UTILITIES_PKG.Print(
        AP_IMPORT_INVOICES_PKG.g_debug_switch,debug_info);
  END IF;
  IF (AP_IMPORT_UTILITIES_PKG.Cache_Org_Id_Name (
           P_Moac_Org_Table      => AP_IMPORT_INVOICES_PKG.g_moac_ou_tab,
           P_Fsp_Org_Table       => AP_IMPORT_INVOICES_PKG.g_fsp_ou_tab,
           P_Calling_Sequence    => current_calling_sequence ) <> TRUE) THEN
    IF (AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y') THEN
              AP_IMPORT_UTILITIES_PKG.Print(
                AP_IMPORT_INVOICES_PKG.g_debug_switch,
               'Cache_Org_Id_Name <-'||current_calling_sequence);
    END IF;
    Raise import_invoice_failure;
  END IF;


  debug_info := '(Import_Invoices 0.2)  Calling Caching Function for Currency';
  IF (AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y') THEN
      AP_IMPORT_UTILITIES_PKG.Print(
        AP_IMPORT_INVOICES_PKG.g_debug_switch,debug_info);
  END IF;
  IF (AP_IMPORT_UTILITIES_PKG.Cache_Fnd_Currency (
           P_Fnd_Currency_Table   =>  AP_IMPORT_INVOICES_PKG.g_fnd_currency_tab,
           P_Calling_Sequence     => current_calling_sequence ) <> TRUE) THEN
    IF (AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y') THEN
              AP_IMPORT_UTILITIES_PKG.Print(
                AP_IMPORT_INVOICES_PKG.g_debug_switch,
               'Cache_Fnd_Currency <-'||current_calling_sequence);
    END IF;
    Raise import_invoice_failure;
  END IF;


  debug_info := '(Import_Invoices 0.3) Calling Caching Function for Payment Method';
  IF (AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y') THEN
     AP_IMPORT_UTILITIES_PKG.Print(
      AP_IMPORT_INVOICES_PKG.g_debug_switch,debug_info);
  END IF;
  IF (AP_IMPORT_UTILITIES_PKG.Cache_Payment_Method (
           P_Payment_Method_Table => AP_IMPORT_INVOICES_PKG.g_payment_method_tab,
           P_Calling_Sequence      => current_calling_sequence ) <> TRUE) THEN
    IF (AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y') THEN
              AP_IMPORT_UTILITIES_PKG.Print(
                AP_IMPORT_INVOICES_PKG.g_debug_switch,
               'Cache_Payment_Method <-'||current_calling_sequence);
    END IF;
    Raise import_invoice_failure;
  END IF;

  debug_info := '(Import_Invoices 0.4) Calling Caching Function for Payment Group';
  IF (AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y') THEN
      AP_IMPORT_UTILITIES_PKG.Print(
        AP_IMPORT_INVOICES_PKG.g_debug_switch,debug_info);
  END IF;
  IF (AP_IMPORT_UTILITIES_PKG.Cache_Pay_Group (
           P_Pay_Group_Table      => AP_IMPORT_INVOICES_PKG.g_pay_group_tab,
           P_Calling_Sequence     => current_calling_sequence ) <> TRUE) THEN
    IF (AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y') THEN
              AP_IMPORT_UTILITIES_PKG.Print(
                AP_IMPORT_INVOICES_PKG.g_debug_switch,
               'Cache_Pay_Group <-'||current_calling_sequence);
    END IF;
    Raise import_invoice_failure;
  END IF;

  debug_info :=  '(Import_Invoices 0.5) Caching Structure Id';
  IF (AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y') THEN
      AP_IMPORT_UTILITIES_PKG.Print(
        AP_IMPORT_INVOICES_PKG.g_debug_switch,debug_info);
  END IF;

  BEGIN

      SELECT structure_id
      INTO   AP_IMPORT_INVOICES_PKG.g_structure_id
      FROM   mtl_default_sets_view
      WHERE  functional_area_id = 2;

  EXCEPTION WHEN OTHERS THEN
    NULL;

  END;


  fnd_plsql_cache.generic_1tom_init(
             'PeriodName',
             lg_many_controller,
             lg_generic_storage);

  fnd_plsql_cache.generic_1tom_init(
             'ValidateSegs',
             lg_many_controller1,
             lg_generic_storage1);

  fnd_plsql_cache.generic_1tom_init(
             'CodeCombinations',
             lg_many_controller2,
             lg_generic_storage2);

  -- Bug 5572876
  fnd_plsql_cache.generic_1tom_init(
             'IncomeTaxType',
             lg_incometax_controller,
             lg_incometax_storage);

  -- 5572876
  fnd_plsql_cache.generic_1tom_init(
             'IncomeTaxRegion',
             lg_incometaxr_controller,
             lg_incometaxr_storage);

  --------------------------------------------------------
  -- Step 1
  -- Check control table for the import batch
  --------------------------------------------------------

  debug_info := '(Import_invoice 1) Check control table for the import batch';

  IF (AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y') THEN
    AP_IMPORT_UTILITIES_PKG.Print(
      AP_IMPORT_INVOICES_PKG.g_debug_switch,debug_info);
  END IF;
/*
  IF (AP_IMPORT_UTILITIES_PKG.check_control_table(
    p_source,
    p_group_id,
    current_calling_sequence) <> TRUE) THEN

    IF (AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y') THEN
      AP_IMPORT_UTILITIES_PKG.Print(
        AP_IMPORT_INVOICES_PKG.g_debug_switch,'check_control_table<-'
           ||current_calling_sequence);
    END IF;
    Raise import_invoice_failure;
  END IF;
 */
  --------------------------------------------------------
  -- Step 2
  -- AP_IMPORT_UTILITIES_PKG.Print source if debug is turned on and
  -- get default last updated by and last update login information.
  --------------------------------------------------------
  debug_info := '(Import_invoice 2) Print Source';

  IF (AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y') THEN
    AP_IMPORT_UTILITIES_PKG.Print(
      AP_IMPORT_INVOICES_PKG.g_debug_switch,debug_info);
  END IF;

  IF (AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y') THEN
    AP_IMPORT_UTILITIES_PKG.Print(
      AP_IMPORT_INVOICES_PKG.g_debug_switch, 'p_source' || p_source);
  END IF;

  l_default_last_updated_by   := to_number(FND_GLOBAL.USER_ID);
  l_default_last_update_login := to_number(FND_GLOBAL.LOGIN_ID);

  ----------------------------------------------------------------
  --  Step 3  Delete any rejections from previous failed imports
  --  of this invoice line
  ----------------------------------------------------------------

  debug_info := '(Import Invoice 3) Delete Rejections from previous failed '||
                'imports';
  IF (AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y') THEN
    AP_IMPORT_UTILITIES_PKG.Print(
      AP_IMPORT_INVOICES_PKG.g_debug_switch,debug_info);
  END IF;

  debug_info := '(Check_lines 3a) Select all the Rejected Invoices';
  IF (AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y') THEN
    AP_IMPORT_UTILITIES_PKG.Print(
      AP_IMPORT_INVOICES_PKG.g_debug_switch,debug_info);
  END IF;

  -- Bug 4145391. To improve the performance of the import program coding two
  -- different select stmts based on the parameter p_group_id

/* BUG 8237318 - Begin modified the existing query to dynamic sql to skip the null checks
   for passing parameters in the query. */
   -- Bug 39383931 Start
   l_stmt := 'SELECT invoice_id '
            ||' FROM ap_invoices_interface WHERE source = :b_source '
	        ||' AND ((status is NULL) or (status = ''REJECTED'')) ';



   IF p_group_id IS NOT NULL THEN
    l_stmt := l_stmt || ' AND group_id = :b_group_id ';
   END IF;

   IF p_invoice_interface_id IS NULL THEN
    l_stmt := l_stmt || ' AND NVL(invoice_type_lookup_code, ''STANDARD'') <> ''PAYMENT REQUEST'' ';
   ELSE
    l_stmt := l_stmt || ' AND invoice_id = ' || p_invoice_interface_id || ' ';
   END IF;

   IF p_org_id IS NULL THEN
    l_stmt := l_stmt || ' AND ( (org_id IS NULL) OR (org_id IS NOT NULL AND mo_global.check_access(org_id)= ''Y'' ) ) ';
   ELSE
    l_stmt := l_stmt || ' AND ( (org_id IS NULL) OR (org_id IS NOT NULL AND org_id  = ' || p_org_id || ') ) ';
   END IF;

   l_stmt := l_stmt || ' AND nvl(workflow_flag,''D'') = ''D'' ';

   IF p_group_id IS NOT NULL THEN
     EXECUTE IMMEDIATE l_stmt BULK COLLECT INTO enums
       USING p_source, p_group_id;
   ELSE
     EXECUTE IMMEDIATE l_stmt BULK COLLECT INTO enums
       USING p_source;
   END IF;
   -- Bug 39383931 End

/*  IF (p_group_id IS NULL) THEN
      SELECT invoice_id
        BULK COLLECT INTO enums
        FROM ap_invoices_interface
       WHERE ((status is NULL) or (status = 'REJECTED'))
         AND source = p_source
         AND ((p_invoice_interface_id IS NULL AND
               NVL(invoice_type_lookup_code, 'STANDARD') <> 'PAYMENT REQUEST')
                 OR (invoice_id = p_invoice_interface_id))
         AND nvl(workflow_flag,'D') = 'D'
         AND ((org_id      is NOT NULL  AND
               p_org_id    is NOT NULL  AND
               org_id  = p_org_id)
              or (p_org_id is     NULL  AND
                  org_id   is NOT NULL  AND
                 (mo_global.check_access(org_id)= 'Y'))
              or (p_org_id is NOT NULL  AND
                  org_id   is     NULL)
              or (p_org_id is     NULL  AND
                  org_id   is     NULL));
  ELSE
      SELECT invoice_id
        BULK COLLECT INTO enums
        FROM ap_invoices_interface
       WHERE ((status is NULL) or (status = 'REJECTED'))
         AND source = p_source
         AND group_id = p_group_id
         AND ((p_invoice_interface_id IS NULL AND
               NVL(invoice_type_lookup_code, 'STANDARD') <> 'PAYMENT REQUEST')
                 OR (invoice_id = p_invoice_interface_id))
         AND nvl(workflow_flag,'D') = 'D'
         AND ((org_id      is NOT NULL  AND
               p_org_id    is NOT NULL  AND
               org_id  = p_org_id)
              or (p_org_id is     NULL  AND
                  org_id   is NOT NULL  AND
                 (mo_global.check_access(org_id)= 'Y'))
              or (p_org_id is NOT NULL  AND
                  org_id   is     NULL)
              or (p_org_id is     NULL  AND
                  org_id   is     NULL));
  END IF; */

/* BUG 8237318 - End modified the existing query to dynamic sql to skip the null checks
   for passing parameters in the query. */
  debug_info := '(Check_lines 3b) Delete invoices from ap_interface_rejections';

  IF (AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y') THEN
    AP_IMPORT_UTILITIES_PKG.Print(
      AP_IMPORT_INVOICES_PKG.g_debug_switch,debug_info);
  END IF;

  -- Retropricing
  --The PPA Rejections will be deleted from ap_interface_rejections
  -- in the After Report Trigger of APXIIMPT.
  IF enums.COUNT > 0 THEN

    ForALL i IN enums.FIRST .. enums.LAST
      DELETE FROM ap_interface_rejections
       WHERE parent_table = 'AP_INVOICES_INTERFACE'
         AND parent_id = enums(i);

    ForALL i IN enums.FIRST .. enums.LAST
      DELETE FROM ap_interface_rejections
       WHERE parent_table = 'AP_INVOICE_LINES_INTERFACE'
         AND parent_id IN (SELECT invoice_line_id
                             FROM ap_invoice_lines_interface
                            WHERE invoice_id = enums(i));
  END IF;
 --Start of Bug 6801046
  debug_info := '(Check_lines 3c) Update requestid on the Selected Invoices';

  IF (AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y') THEN
    AP_IMPORT_UTILITIES_PKG.Print(
      AP_IMPORT_INVOICES_PKG.g_debug_switch,debug_info);
  END IF;

  IF enums.COUNT > 0 THEN
      ForALL i IN enums.FIRST .. enums.LAST
      UPDATE  AP_INVOICES_INTERFACE
         SET request_id = AP_IMPORT_INVOICES_PKG.g_conc_request_id
       WHERE invoice_id = enums(i);
  END IF;
  --End of Bug 6801046
  ----------------------------------------------------------------
  -- Step 4  Update the org_id whenever null IF operating unit
  -- is not null.
  ----------------------------------------------------------------
  debug_info := '(Import Invoice 4) Update the org_id';
  IF (AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y') THEN
    AP_IMPORT_UTILITIES_PKG.Print(
      AP_IMPORT_INVOICES_PKG.g_debug_switch,debug_info);
  END IF;

  debug_info := '(Import_Invoices 4a) Updating Interface WHERE org_id '||
                'is null but operating unit is not null';
  IF (AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y') THEN
    AP_IMPORT_UTILITIES_PKG.Print(
      AP_IMPORT_INVOICES_PKG.g_debug_switch,debug_info);
  END IF;


  --Bug 6839034 Added additional filters to the update below
  -- Coding 2 different update stmts based on p_group_id to improve performance
/* BUG 8237318 - begin modified the existing query to dynamic sql to skip the null checks
   for passing parameters in the query. */

    -- Bug 39383931 Start
    l_stmt := 'UPDATE ap_invoices_interface i '
            ||' SET org_id =  (SELECT hr.organization_id org_id '
	    ||' FROM   hr_operating_units hr,per_business_groups per  '
            ||' WHERE  hr.business_group_id = per.business_group_id '
	    /* Commented for bug 11871938 */
	    /* ||'  AND    mo_global.check_access(hr.organization_id) = ''Y'' ' */
            ||'  AND    hr.name = i.operating_unit) '
	    ||' WHERE i.org_id is null AND i.operating_unit is not null '
            ||' AND ((status is NULL) OR (status = ''REJECTED'')) AND   source = :b_source '
	    ||' AND   NVL(workflow_flag,''D'') = ''D'' ';



   IF p_group_id IS NOT NULL THEN
    l_stmt := l_stmt || ' AND group_id = :b_group_id ';
   END IF;

   IF p_invoice_interface_id IS NULL THEN
    l_stmt := l_stmt || ' AND NVL(invoice_type_lookup_code, ''STANDARD'') <> ''PAYMENT REQUEST'' ';
   ELSE
    l_stmt := l_stmt || ' AND invoice_id = ' || p_invoice_interface_id || ' ';
   END IF;

  IF p_group_id IS NOT NULL THEN
    EXECUTE IMMEDIATE l_stmt
      USING p_source, p_group_id;
  ELSE
    EXECUTE IMMEDIATE l_stmt
      USING p_source;
  END IF;
  -- Bug 39383931 End

/*  IF (p_group_id IS NULL) THEN
    UPDATE ap_invoices_interface i
     SET org_id =  (SELECT hr.organization_id org_id
		    FROM   hr_operating_units hr,
			   per_business_groups per
		    WHERE  hr.business_group_id = per.business_group_id
		    AND    mo_global.check_access(hr.organization_id) = 'Y'
                    AND    hr.name = i.operating_unit)
     WHERE i.org_id is null
     AND i.operating_unit is not null
     AND ((status is NULL) OR (status = 'REJECTED'))
     AND   source = p_source
     AND ((p_invoice_interface_id IS NULL AND
         NVL(invoice_type_lookup_code, 'STANDARD') <> 'PAYMENT REQUEST')
         OR (invoice_id = p_invoice_interface_id))
     AND   NVL(workflow_flag,'D') = 'D' ;

  --Bug 6839034 Added ELSE part
  ELSE

    UPDATE ap_invoices_interface i
     SET org_id =  (SELECT hr.organization_id org_id
                    FROM   hr_operating_units hr,
                           per_business_groups per
                    WHERE  hr.business_group_id = per.business_group_id
                    AND    mo_global.check_access(hr.organization_id) = 'Y'
                    AND    hr.name = i.operating_unit)
     WHERE i.org_id is null
     AND   i.operating_unit is not null
     AND ((status is NULL) OR (status = 'REJECTED'))
     AND   source = p_source
     AND  group_id = p_group_id
     AND ((p_invoice_interface_id IS NULL AND
         NVL(invoice_type_lookup_code, 'STANDARD') <> 'PAYMENT REQUEST')
         OR (invoice_id = p_invoice_interface_id))
     AND   NVL(workflow_flag,'D') = 'D' ;

  END IF;
 */
/* BUG 8237318 - END modified the existing query to dynamic sql to skip the null checks
   for passing parameters in the query. */
  --bug 16384844 starts
  -- Bug 39383931 Start
  l_stmt := 'SELECT distinct invoice_currency_code,payment_currency_code '
            ||' FROM ap_invoices_interface WHERE source = :b_source '
	        ||' AND ((status is NULL) or (status = ''REJECTED'')) ';

   IF p_group_id IS NOT NULL THEN
    l_stmt := l_stmt || ' AND group_id = :b_group_id ';
   END IF;

   IF p_invoice_interface_id IS NULL THEN
    l_stmt := l_stmt || ' AND NVL(invoice_type_lookup_code, ''STANDARD'') <> ''PAYMENT REQUEST'' ';
   ELSE
    l_stmt := l_stmt || ' AND invoice_id = ' || p_invoice_interface_id || ' ';
   END IF;

   IF p_org_id IS NULL THEN
    l_stmt := l_stmt || ' AND ( (org_id IS NULL) OR (org_id IS NOT NULL AND mo_global.check_access(org_id)= ''Y'' ) ) ';
   ELSE
    l_stmt := l_stmt || ' AND ( (org_id IS NULL) OR (org_id IS NOT NULL AND org_id  = ' || p_org_id || ') ) ';
   END IF;

   l_stmt := l_stmt || ' AND nvl(workflow_flag,''D'') = ''D'' ';

   BEGIN
     IF p_group_id IS NOT NULL THEN
       EXECUTE IMMEDIATE l_stmt  INTO l_inv_curr_code,l_pay_curr_code
         USING p_source, p_group_id;
     ELSE
       EXECUTE IMMEDIATE l_stmt  INTO l_inv_curr_code,l_pay_curr_code
         USING p_source;
     END IF;
     -- Bug 39383931 End
   EXCEPTION
   WHEN OTHERS THEN
      l_inv_curr_code :=NULL;
      l_pay_curr_code :=NULL;
   END;

 --bug 16384844 ends

  debug_info := '(Import_Invoices 4b) Getting Deafult Operating Unit '||
                'Information';
  IF (AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y') THEN
    AP_IMPORT_UTILITIES_PKG.Print(
      AP_IMPORT_INVOICES_PKG.g_debug_switch,debug_info);
  END IF;


  Mo_Utils.get_default_ou(
    l_default_org_id,
    l_default_ou_name,
    l_ou_count);

  ----------------------------------------------------------------
  -- Step 5  Get number of invoices to process.
  ----------------------------------------------------------------
  debug_info := '(Import Invoices 5) Get The Total Number of Invoices '||
                'In Interface';
  IF (AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y') THEN
    AP_IMPORT_UTILITIES_PKG.Print(
      AP_IMPORT_INVOICES_PKG.g_debug_switch,debug_info);
  END IF;

  -- Bug 4145391. To improve the performance of the import program coding two
  -- different select stmts based on the parameter p_group_id
/* BUG 8237318 - Begin modified the existing query to dynamic sql to skip the null checks
   for passing parameters in the query. */

  -- Bug 39383931 Start
  l_stmt := 'SELECT count(*) FROM ap_invoices_interface '
            ||'  WHERE source = :b_source '
            ||' AND ((status is NULL) or (status = ''REJECTED'')) ';



   IF p_group_id IS NOT NULL THEN
    l_stmt := l_stmt || ' AND group_id =  :b_group_id ';
   END IF;

   IF p_invoice_interface_id IS NULL THEN
    l_stmt := l_stmt || ' AND NVL(invoice_type_lookup_code, ''STANDARD'') <> ''PAYMENT REQUEST'' ';
   ELSE
    l_stmt := l_stmt || ' AND invoice_id = ' || p_invoice_interface_id || ' ';
   END IF;

   --Bug13616489 - corrected the else part
   IF p_org_id IS NULL THEN
    l_stmt := l_stmt || ' AND ( (org_id IS NULL) OR (org_id IS NOT NULL AND mo_global.check_access(org_id)= ''Y'' ) ) ';
   ELSE
    --l_stmt := l_stmt || ' AND ( (org_id IS NULL) OR ( org_id  = ' || p_org_id || ') ) ';
	l_stmt := l_stmt || ' AND ( (org_id IS NULL) OR (org_id IS NOT NULL AND org_id  = ' || p_org_id || ') ) ';
   END IF;

   --Bug13616489 - removed ROWNUM condition as l_total_count is used to get the commit cycles for which we need the total count of invoices.
   --l_stmt := l_stmt || ' AND nvl(workflow_flag,''D'') = ''D'' AND  ROWNUM = 1 ';
   l_stmt := l_stmt || ' AND nvl(workflow_flag,''D'') = ''D'' ';

   --Bug13616489 - added debug stmt
   debug_info := '(Import_Invoices 5a) Total Invoices l_stmt:'||l_stmt;
   IF (AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y') THEN
	    AP_IMPORT_UTILITIES_PKG.Print(
	      AP_IMPORT_INVOICES_PKG.g_debug_switch,debug_info);
   END IF;

   BEGIN
    IF p_group_id IS NOT NULL THEN
      EXECUTE IMMEDIATE l_stmt INTO l_total_count
        USING p_source, p_group_id;
    ELSE
      EXECUTE IMMEDIATE l_stmt INTO l_total_count
        USING p_source;
    END IF;
    -- Bug 39383931 End

        IF (l_total_count = 0) THEN
          l_continue_flag := 'N';
        END IF;

		--Bug13616489 - added debug stmt
		debug_info := '(Import_Invoices 4c) Total Invoices: l_total_count:'||l_total_count;
		IF (AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y') THEN
			AP_IMPORT_UTILITIES_PKG.Print(
			  AP_IMPORT_INVOICES_PKG.g_debug_switch,debug_info);
		END IF;
		--Bug13616489 - added debug stmt
		debug_info := '(Import_Invoices 4d) l_continue_flag:'||l_continue_flag;
		IF (AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y') THEN
			AP_IMPORT_UTILITIES_PKG.Print(
			  AP_IMPORT_INVOICES_PKG.g_debug_switch,debug_info);
		END IF;

   EXCEPTION
     WHEN NO_DATA_FOUND THEN
          l_continue_flag := 'N';
   END;


/*  IF (p_group_id IS NULL) THEN
      BEGIN
        SELECT count(*)
          INTO l_total_count
          FROM ap_invoices_interface
         WHERE ((status is NULL) or (status = 'REJECTED'))
           AND  source = p_source
           AND  ((p_invoice_interface_id IS NULL AND
                  NVL(invoice_type_lookup_code, 'STANDARD') <> 'PAYMENT REQUEST')
                      OR (invoice_id = p_invoice_interface_id))
           AND  nvl(workflow_flag,'D') = 'D'
           AND ((org_id      is NOT NULL AND
                 p_org_id    is NOT NULL AND
                org_id  = p_org_id)
                or (p_org_id is     NULL AND
                    org_id   is NOT NULL AND
                   (mo_global.check_access(org_id)= 'Y'))
                or (p_org_id is NOT NULL AND
                    org_id   is     NULL)
                or (p_org_id is     NULL AND
                    org_id   is     NULL))
           AND  ROWNUM = 1;

        IF (l_total_count = 0) THEN
          l_continue_flag := 'N';
        END IF;

      EXCEPTION
        WHEN NO_DATA_FOUND THEN
          l_continue_flag := 'N';
      END;

  ELSE
      BEGIN
        SELECT count(*)
          INTO l_total_count
          FROM ap_invoices_interface
         WHERE ((status is NULL) or (status = 'REJECTED'))
           AND  source = p_source
           AND  group_id = p_group_id
           AND  ((p_invoice_interface_id IS NULL AND
                  NVL(invoice_type_lookup_code, 'STANDARD') <> 'PAYMENT REQUEST')
                      OR (invoice_id = p_invoice_interface_id))
           AND  nvl(workflow_flag,'D') = 'D'
           AND ((org_id      is NOT NULL AND
                 p_org_id    is NOT NULL AND
                org_id  = p_org_id)
                or (p_org_id is     NULL AND
                    org_id   is NOT NULL AND
                   (mo_global.check_access(org_id)= 'Y'))
                or (p_org_id is NOT NULL AND
                    org_id   is     NULL)
                or (p_org_id is     NULL AND
                    org_id   is     NULL))
           AND  ROWNUM = 1;

        IF (l_total_count = 0) THEN
          l_continue_flag := 'N';
        END IF;

      EXCEPTION
        WHEN NO_DATA_FOUND THEN
          l_continue_flag := 'N';
      END;
  END IF;
*/

/* BUG 8237318 - End modified the existing query to dynamic sql to skip the null checks
   for passing parameters in the query. */

  -- Bug 5448579
  debug_info := '(Import_invoice 5.5)  Unwinding Caching Org Id/Name';
  IF (AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y') THEN
      AP_IMPORT_UTILITIES_PKG.Print(
        AP_IMPORT_INVOICES_PKG.g_debug_switch,debug_info);
  END IF;

  FOR i IN 1..g_moac_ou_tab.COUNT
  LOOP
    l_index_org_id := g_moac_ou_tab(i).org_id;
    l_moac_org_table(l_index_org_id).org_id := g_moac_ou_tab(i).org_id;
    l_moac_org_table(l_index_org_id).org_name := g_moac_ou_tab(i).org_name;

   debug_info := 'Index Value: '||l_index_org_id
                 ||', MOAC Cached Org_Id: '||l_moac_org_table(l_index_org_id).org_id
                 ||', MOAC Cached Operating Unit: '|| l_moac_org_table(l_index_org_id).org_name;

   IF (AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y') THEN
      AP_IMPORT_UTILITIES_PKG.Print(
        AP_IMPORT_INVOICES_PKG.g_debug_switch,debug_info);
   END IF;
  END LOOP;

  FOR i IN 1..g_fsp_ou_tab.COUNT
  LOOP
    l_index_org_id := g_fsp_ou_tab(i).org_id;
    l_fsp_org_table(l_index_org_id).org_id := g_fsp_ou_tab(i).org_id;

    debug_info := 'Index Value: '||l_index_org_id
                 ||', FSP Cached Org_Id: '||l_fsp_org_table(l_index_org_id).org_id;

   IF (AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y') THEN
      AP_IMPORT_UTILITIES_PKG.Print(
        AP_IMPORT_INVOICES_PKG.g_debug_switch,debug_info);
   END IF;

  END LOOP;

  ----------------------------------------------------------------
  -- Step 6  LOOP through invoices/Instructions(Retropricing)
  ----------------------------------------------------------------
  WHILE (l_continue_flag = 'Y') LOOP

      --resetting the values for every loop
      l_valid_invoices_count :=0;    --bug 14530013
      l_actual_invoice_total :=0;    --bug 14530013

    --bug 15862708 start
       tab_invoice_table.DELETE;
       tab_lines_table.DELETE;
      AP_IMPORT_VALIDATION_PKG.lg_cascade_rept_flag.DELETE;

    --bug 15862708 ends

    debug_info := '(Import_invoice 6) Open import_invoices cursor';
    IF (AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y') THEN
      AP_IMPORT_UTILITIES_PKG.Print(
        AP_IMPORT_INVOICES_PKG.g_debug_switch,debug_info);
    END IF;

    -- Bug 4145391. To improve the performance of the import program coding two
    -- different cursors based on the parameter p_group_id
    IF (p_group_id IS NULL) THEN
       IF p_invoice_interface_id IS NULL THEN  --bug 25231889
          OPEN import_invoices;
       ELSE
          OPEN import_invoices_int;
       END IF;
    ELSE
        OPEN import_invoices_group;
    END IF;

     debug_info := '(Import_invoice -->Execution started for first loop:'
         ||to_char(sysdate,'YY-MON-DD HH24:MI:SS');

      IF AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y' THEN
        AP_IMPORT_UTILITIES_PKG.Print(
        AP_IMPORT_INVOICES_PKG.g_debug_switch,debug_info);
      END IF;

LOOP
    BEGIN --veramach bug 7121842
      -- Retropricing:
      -- Invoice/Instructions LOOP, cursor size always be less or equal to p_commit_cycle
      ---------------------------------------------------------------
      -- Step 7 FETCH invoice interface record INTO invoice record
      ---------------------------------------------------------------

      debug_info := '(Import_invoice 7) FETCH import_invoices';
      IF (AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y') THEN
        AP_IMPORT_UTILITIES_PKG.Print(
          AP_IMPORT_INVOICES_PKG.g_debug_switch,debug_info);
      END IF;

      -- Bug 4145391
      IF (p_group_id IS NULL) THEN
          IF p_invoice_interface_id IS NULL THEN  --bug 25231889
             FETCH import_invoices INTO l_invoice_rec;
             EXIT WHEN import_invoices%NOTFOUND
                    OR import_invoices%NOTFOUND IS NULL;
          ELSE
             FETCH import_invoices_int INTO l_invoice_rec;
             EXIT WHEN import_invoices_int%NOTFOUND
                    OR import_invoices_int%NOTFOUND IS NULL;
          END IF;
      ELSE
          FETCH import_invoices_group INTO l_invoice_rec;
          EXIT WHEN import_invoices_group%NOTFOUND
                 OR import_invoices_group%NOTFOUND IS NULL;
      END IF;

      -- reset global variable for each invoice. bug 10158760
      --AP_IMPORT_INVOICES_PKG.g_inv_has_tax_line := 'N'; --bug 15862708
      l_invoice_rec.inv_has_tax_line :='N';
      --
      AP_IMPORT_INVOICES_PKG.g_inv_sysdate := TRUNC(sysdate);

      -- Set invoice counter to get invoice count for fetched invoices

      l_invoices_fetched := l_invoices_fetched + 1;
      -- show output values (only IF debug_switch = 'Y')

      IF (AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y') THEN
        AP_IMPORT_UTILITIES_PKG.Print(
         AP_IMPORT_INVOICES_PKG.g_debug_switch,
         '------------------> invoice_id = '
         ||to_char(l_invoice_rec.invoice_id)
         ||' invoice_num  = '      ||l_invoice_rec.invoice_num
         ||' invoice_type_lookup_code  = '
         ||  l_invoice_rec.invoice_type_lookup_code
         ||' invoice_date  = '     ||to_char(l_invoice_rec.invoice_date)
         ||' po_number  = '        ||l_invoice_rec.po_number
         ||' vendor_id  = '        ||to_char(l_invoice_rec.vendor_id)
         ||' vendor_num  = '       ||l_invoice_rec.vendor_num
         ||' vendor_name  = '      ||l_invoice_rec.vendor_name
         ||' vendor_site_id  = '   ||to_char(l_invoice_rec.vendor_site_id)
         ||' vendor_site_code  = ' ||l_invoice_rec.vendor_site_code
         ||' party_id   = '        ||to_char(l_invoice_rec.party_id)
         ||' party_site_id  = '    ||to_char(l_invoice_rec.party_site_id)
         ||' pay_proc_trxn_type_code = ' ||l_invoice_rec.pay_proc_trxn_type_code
         ||' payment_function = '  ||l_invoice_rec.payment_function
         ||' invoice_amount = '    ||to_char(l_invoice_rec.invoice_amount)
         ||' base_currency_code = '    ||l_base_currency_code
         ||' invoice_currency_code  = '||l_invoice_rec.invoice_currency_code
         ||' payment_currency_code  = '||l_invoice_rec.payment_currency_code
         ||' exchange_rate  = '    ||to_char(l_invoice_rec.exchange_rate)
         ||' exchange_rate_type = '||l_invoice_rec.exchange_rate_type
         ||' exchange_date  = '    ||to_char(l_invoice_rec.exchange_date)
         ||' terms_id  = '         ||to_char(l_invoice_rec.terms_id)
         ||' terms_name  = '       ||l_invoice_rec.terms_name
         ||' description  = '      ||l_invoice_rec.description
         ||' awt_group_id  = '     ||to_char(l_invoice_rec.awt_group_id)
         ||' awt_group_name  = '   ||l_invoice_rec.awt_group_name
         ||' pay_awt_group_id  = '     ||to_char(l_invoice_rec.pay_awt_group_id)
         ||' pay_awt_group_name  = '   ||l_invoice_rec.pay_awt_group_name  --bug6639866
         ||' last_update_date  = ' ||to_char(l_invoice_rec.last_update_date)
         ||' last_updated_by  = '  ||to_char(l_invoice_rec.last_updated_by)
         ||' last_update_login  = '||to_char(l_invoice_rec.last_update_login)
         ||' creation_date  = '    ||to_char(l_invoice_rec.creation_date)
         ||' attribute_category = '||l_invoice_rec.attribute_category
         ||' attribute1 = '        ||l_invoice_rec.attribute1
         ||' attribute2 = '        ||l_invoice_rec.attribute2
         ||' attribute3 = '        ||l_invoice_rec.attribute3
         ||' attribute4 = '        ||l_invoice_rec.attribute4
         ||' attribute5 = '        ||l_invoice_rec.attribute5
         ||' attribute6 = '        ||l_invoice_rec.attribute6
         ||' attribute7 = '        ||l_invoice_rec.attribute7
         ||' attribute8 = '        ||l_invoice_rec.attribute8
         ||' attribute9 = '        ||l_invoice_rec.attribute9
         ||' attribute10 = '       ||l_invoice_rec.attribute10
         ||' attribute11 = '       ||l_invoice_rec.attribute11
         ||' attribute12 = '       ||l_invoice_rec.attribute12
         ||' attribute13 = '       ||l_invoice_rec.attribute13
         ||' attribute14 = '       ||l_invoice_rec.attribute14
         ||' attribute15 = '       ||l_invoice_rec.attribute15
         ||' global_attribute_category = '
         ||  l_invoice_rec.global_attribute_category
         ||' global_attribute1 = ' ||l_invoice_rec.global_attribute1
         ||' global_attribute2 = ' ||l_invoice_rec.global_attribute2
         ||' global_attribute3 = ' ||l_invoice_rec.global_attribute3
         ||' global_attribute4 = ' ||l_invoice_rec.global_attribute4
         ||' global_attribute5 = ' ||l_invoice_rec.global_attribute5
         ||' global_attribute6 = ' ||l_invoice_rec.global_attribute6
         ||' global_attribute7 = ' ||l_invoice_rec.global_attribute7
         ||' global_attribute8 = ' ||l_invoice_rec.global_attribute8
         ||' global_attribute9 = ' ||l_invoice_rec.global_attribute9
         ||' global_attribute10 = '||l_invoice_rec.global_attribute10
         ||' global_attribute11 = '||l_invoice_rec.global_attribute11
         ||' global_attribute12 = '||l_invoice_rec.global_attribute12
         ||' global_attribute13 = '||l_invoice_rec.global_attribute13
         ||' global_attribute14 = '||l_invoice_rec.global_attribute14
         ||' global_attribute15 = '||l_invoice_rec.global_attribute15
         ||' global_attribute16 = '||l_invoice_rec.global_attribute16
         ||' global_attribute17 = '||l_invoice_rec.global_attribute17
         ||' global_attribute18 = '||l_invoice_rec.global_attribute18
         ||' global_attribute19 = '||l_invoice_rec.global_attribute19
         ||' global_attribute20 = '||l_invoice_rec.global_attribute20
         ||' doc_category_code  = '||l_invoice_rec.doc_category_code
         ||' voucher_num  = '      ||l_invoice_rec.voucher_num
         ||' payment_method_code = '
         ||  l_invoice_rec.payment_method_code
         ||' pay_group_lookup_code = '||l_invoice_rec.pay_group_lookup_code
         ||' goods_received_date = '
         ||  to_char(l_invoice_rec.goods_received_date)
         ||' invoice_received_date = '
         ||  to_char(l_invoice_rec.invoice_received_date)
         ||' exclusive_payment_flag = '
         ||  l_invoice_rec.exclusive_payment_flag
         ||' prepay_num = '         ||l_invoice_rec.prepay_num
         ||' prepay_line_num = '    ||l_invoice_rec.prepay_line_num
         ||' prepay_apply_amount = '||l_invoice_rec.prepay_apply_amount
         ||' prepay_gl_date = '     ||l_invoice_rec.prepay_gl_date
         ||' set_of_books_id = '||l_invoice_rec.set_of_books_id
         ||' legal_entity_id = '||l_invoice_rec.legal_entity_id
         ||' tax_only_flag = '||l_invoice_rec.tax_only_flag
         ||' tax_only_rcv_matched_flag = '||l_invoice_rec.tax_only_rcv_matched_flag
	 --Third Party Payments
	 ||' remit_to_supplier_name = '||l_invoice_rec.remit_to_supplier_name
	 ||' remit_to_supplier_id = '||l_invoice_rec.remit_to_supplier_id
	 ||' remit_to_supplier_site = '||l_invoice_rec.remit_to_supplier_site
	 ||' remit_to_supplier_site_id = '||l_invoice_rec.remit_to_supplier_site_id
	 ||' relationship_id = '||l_invoice_rec.relationship_id
	 ||' remit_to_supplier_num = '||l_invoice_rec.remit_to_supplier_num
	);
      END IF;

      ---------------------------------------------------------------
      -- Step 8 Check for inconsistent OU
      ----------------------------------------------------------------
      debug_info := '(Import Invoices 8) Checking for Inconsistent OU';
      IF (AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y') THEN
        AP_IMPORT_UTILITIES_PKG.Print(
          AP_IMPORT_INVOICES_PKG.g_debug_switch,debug_info);
      END IF;

	IF l_invoice_rec.org_id is NULL THEN

		IF (l_ou_count > 1 AND p_org_id is NULL) THEN
          		IF (AP_IMPORT_UTILITIES_PKG.insert_rejections
                		(AP_IMPORT_INVOICES_PKG.g_invoices_table,
                 		l_invoice_rec.invoice_id,
                		'NO OPERATING UNIT',
                		l_default_last_updated_by,
                		l_default_last_update_login,
                		current_calling_sequence) <>  TRUE) THEN

            			IF (AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y') THEN
              			AP_IMPORT_UTILITIES_PKG.Print(
                		AP_IMPORT_INVOICES_PKG.g_debug_switch,
                		'insert_rejections<- '||current_calling_sequence);
            			END IF;

            			Raise import_invoice_failure;
          		END IF; --Insert rejections

          		l_invoice_status := 'N';
          		l_null_org_id    := TRUE;

        ELSIF (l_ou_count = 1 AND p_org_id is NULL) THEN

          		UPDATE ap_invoices_interface
             		SET org_id     =  l_default_org_id
           		WHERE invoice_id =  l_invoice_rec.invoice_id ;

          		l_invoice_rec.org_id := l_default_org_id;
          		l_invoice_status     := 'Y';
          		l_null_org_id        := TRUE;

        ELSIF (p_org_id is NOT NULL) THEN

          		UPDATE ap_invoices_interface
             		SET org_id     =  p_org_id
           		WHERE invoice_id =  l_invoice_rec.invoice_id ;

          		l_invoice_rec.org_id := p_org_id;
          		l_invoice_status     := 'Y';
          		l_null_org_id        := TRUE;

		END IF; -- OU count AND p_org_id

		/* Added for bug 11655050 */
		/* Added Invoice status validation for bug 11838897 */
        	IF (l_invoice_rec.operating_unit IS NOT NULL
		    AND l_invoice_rec.org_id IS NOT NULL) THEN

			l_derived_operating_unit := l_moac_org_table(l_invoice_rec.org_id).org_name;
            		debug_info := 'When org_id of invoice is null, Derived Operating Unit: '||l_derived_operating_unit;
            		IF (AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y') THEN
				          AP_IMPORT_UTILITIES_PKG.Print(
                		  AP_IMPORT_INVOICES_PKG.g_debug_switch,debug_info);
            		END IF;

            		IF l_invoice_rec.operating_unit <> l_derived_operating_unit THEN
                		IF (AP_IMPORT_UTILITIES_PKG.insert_rejections
                   		(AP_IMPORT_INVOICES_PKG.g_invoices_table,
                    		l_invoice_rec.invoice_id,
                    		'INCONSISTENT OPERATING UNITS',
                    		l_default_last_updated_by,
                    		l_default_last_update_login,
                    		current_calling_sequence) <> TRUE) THEN

                    			IF (AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y') THEN
                       			AP_IMPORT_UTILITIES_PKG.Print(
                         		AP_IMPORT_INVOICES_PKG.g_debug_switch,
                         		'insert_rejections<- '||current_calling_sequence);
                    			END IF;

                    			Raise import_invoice_failure;
                		END IF; -- Insert rejections

                		l_invoice_status := 'N';
                		l_null_org_id    := FALSE;

            		ELSE -- operating units are consistent
				        l_invoice_status := 'Y';
                		l_null_org_id    := FALSE;

            		END IF;
        	END IF; -- operating_unit is not null
        	/* Addition for bug 11655050 ends */


	ELSE -- invoice_rec.org_id is not null

      /* Following block is for bug 5140002 */
      /*  BEGIN

          SELECT org_id
          INTO  l_option_defined_org
          FROM  financials_system_parameters
          WHERE org_id = l_invoice_rec.org_id;

        EXCEPTION
          WHEN NO_DATA_FOUND THEN
             IF (AP_IMPORT_UTILITIES_PKG.insert_rejections
                (AP_IMPORT_INVOICES_PKG.g_invoices_table,
                 l_invoice_rec.invoice_id,
                 'UNDEFINED OPERATING UNIT',
                 l_default_last_updated_by,
                 l_default_last_update_login,
                 current_calling_sequence) <> TRUE) THEN

              IF (AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y') THEN
                AP_IMPORT_UTILITIES_PKG.Print(
                  AP_IMPORT_INVOICES_PKG.g_debug_switch,
                   'insert_rejections<- '||current_calling_sequence);
              END IF;
              Raise import_invoice_failure;
            END IF; -- Insert rejections

            l_invoice_status := 'N';
            l_null_org_id    := FALSE;

        END ; */

        -- Big 5448579. Replace the above lock
        	IF l_fsp_org_table.exists(l_invoice_rec.org_id) THEN
			   Null;

        	ELSE

			IF (AP_IMPORT_UTILITIES_PKG.insert_rejections
				(AP_IMPORT_INVOICES_PKG.g_invoices_table,
					l_invoice_rec.invoice_id,
					'UNDEFINED OPERATING UNIT',
					l_default_last_updated_by,
					l_default_last_update_login,
					current_calling_sequence) <> TRUE) THEN

				IF (AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y') THEN
					AP_IMPORT_UTILITIES_PKG.Print(
						AP_IMPORT_INVOICES_PKG.g_debug_switch,
						'insert_rejections<- '||current_calling_sequence);
				END IF;
				RAISE import_invoice_failure;
			END IF; -- Insert rejections

            		l_invoice_status := 'N';
            		l_null_org_id    := FALSE;

        	END IF;

        	IF l_invoice_rec.operating_unit is NOT NULL THEN
         	-- Bug 5448579
         	-- l_derived_operating_unit :=
         	--     mo_global.get_ou_name(l_invoice_rec.org_id);
			l_derived_operating_unit := l_moac_org_table(l_invoice_rec.org_id).org_name;

			debug_info := ' Derived Operating Unit: '||l_derived_operating_unit;
			IF (AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y') THEN
				AP_IMPORT_UTILITIES_PKG.Print(
				AP_IMPORT_INVOICES_PKG.g_debug_switch,debug_info);
			END IF;

			IF l_invoice_rec.operating_unit <> l_derived_operating_unit THEN
				IF (AP_IMPORT_UTILITIES_PKG.insert_rejections
					(AP_IMPORT_INVOICES_PKG.g_invoices_table,
					l_invoice_rec.invoice_id,
					'INCONSISTENT OPERATING UNITS',
					l_default_last_updated_by,
					l_default_last_update_login,
					current_calling_sequence) <> TRUE) THEN

					IF (AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y') THEN
						AP_IMPORT_UTILITIES_PKG.Print(
						AP_IMPORT_INVOICES_PKG.g_debug_switch,
						'insert_rejections<- '||current_calling_sequence);
					END IF;

					Raise import_invoice_failure;
				END IF; -- Insert rejections

				l_invoice_status := 'N';
				l_null_org_id    := FALSE;

			ELSE -- operating units are consistent

				l_invoice_status := 'Y';
				l_null_org_id    := FALSE;

			END IF;

        	ELSE -- operating unit name was null in invoice rec

			l_invoice_status := 'Y';
			l_null_org_id    := FALSE;

        	END IF;

	END IF; -- invoice rec org id is null


      -----------------------------------------------------
      -- Step 9 Set the org context AND cache lookup codes
      -- AND parameters.  IF batch control enabled, get batch
      -- id IF org id has changed.
      -----------------------------------------------------
      debug_info := '(Import Invoice 9a) Setting the org Context';
      IF (AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y') THEN
        AP_IMPORT_UTILITIES_PKG.Print(
          AP_IMPORT_INVOICES_PKG.g_debug_switch,debug_info);
      END IF;

      -- Commented l_invoice_status condition for Bug 9452076.
      -- AP_IMPORT_UTILITIES_PKG.get_info needs to be invoked to fetch
      -- the setup information even though org exception exists.
      --IF l_invoice_status = 'Y' THEN
        IF l_invoice_rec.org_id <> NVL(l_old_org_id, -3115) THEN
          Mo_Global.set_policy_context('S', l_invoice_rec.org_id);

          -- bug7531219 setting the ledger context to get only
          -- valid Balancing and Management segments for the ledger
          BEGIN
                GL_GLOBAL.set_aff_validation(context_type => 'OU',
                                               context_id => l_invoice_rec.org_id);
          EXCEPTION
                WHEN OTHERS THEN
				NULL;
          END;

          debug_info := '(Import_invoice 9b) Call get_info to get '||
                        'required info';
          IF (AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y') THEN
            AP_IMPORT_UTILITIES_PKG.Print(
              AP_IMPORT_INVOICES_PKG.g_debug_switch,debug_info);
          END IF;
-- bug 15862708 commented the below procedure and added new procedure which will return
-- record type as output instead of local variables
/*
          IF (AP_IMPORT_UTILITIES_PKG.get_info(
                l_invoice_rec.org_id,              -- IN
                l_set_of_books_id,                 -- OUT NOCOPY
                l_multi_currency_flag,             -- OUT NOCOPY
                l_make_rate_mandatory_flag,        -- OUT NOCOPY
                l_default_exchange_rate_type,      -- OUT NOCOPY
                l_base_currency_code,              -- OUT NOCOPY
                l_batch_control_flag,              -- OUT NOCOPY
                l_invoice_currency_code,           -- OUT NOCOPY
                l_base_min_acct_unit,              -- OUT NOCOPY
                l_base_precision,                  -- OUT NOCOPY
                l_sequence_numbering,              -- OUT NOCOPY
                l_awt_include_tax_amt,             -- OUT NOCOPY
                l_gl_date_from_get_info,           -- IN OUT NOCOPY
             -- l_ussgl_transcation_code,          -- OUT NOCOPY  -Bug 4277744
                l_transfer_po_desc_flex_flag,      -- OUT NOCOPY
                l_gl_date_from_receipt_flag,       -- OUT NOCOPY
                l_purch_encumbrance_flag,          -- OUT NOCOPY
		        l_retainage_ccid,		   -- OUT NOCOPY
                l_pa_installed,                    -- OUT NOCOPY
                l_chart_of_accounts_id,            -- OUT NOCOPY
                l_inv_doc_cat_override,            -- OUT NOCOPY
                l_calc_user_xrate,                 -- OUT NOCOPY
                current_calling_sequence,
                l_approval_workflow_flag,          -- OUT NOCOPY
                l_freight_code_combination_id,     -- OUT NOCOPY
		        l_allow_interest_invoices,	   -- OUT NOCOPY
		        l_add_days_settlement_date,	   -- OUT NOCOPY  --bug4930111
                l_disc_is_inv_less_tax_flag,       -- OUT NOCOPY  --bug4931755
                AP_IMPORT_INVOICES_PKG.g_source,   -- IN          --bug5382889 LE TimeZone
                l_invoice_rec.invoice_date,        -- IN          --bug5382889 LE TimeZone
                l_invoice_rec.goods_received_date, -- IN          --bug5382889 LE TimeZone
                l_asset_book_type                  -- OUT NOCOPY  --Bug 5448579
		) <> TRUE) THEN
            IF (AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y') THEN
              AP_IMPORT_UTILITIES_PKG.Print(
                AP_IMPORT_INVOICES_PKG.g_debug_switch,
               'get_info<-'||current_calling_sequence);
            END IF;
            Raise import_invoice_failure;
          END IF;
 */
 --bug 15862708 replaced above proc with the below one
        IF (AP_IMPORT_INVOICES_PKG.get_info_1 (
               l_invoice_rec.org_id             ,     --IN
               l_gl_date_from_get_info  ,             --IN OUT
               p_calling_sequence   ,                 --IN
               p_source             ,                 --IN  --bug 5382889. LE TimeZone
               l_invoice_rec.invoice_date       ,     --IN     -- bug 5382889. LE TimeZone
               l_invoice_rec.goods_received_date,     --IN  -- bug 5382889. LE TimeZone
               l_get_info_rec                         -- OUT
        ) <> TRUE) THEN
            IF (AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y') THEN
              AP_IMPORT_UTILITIES_PKG.Print(
                AP_IMPORT_INVOICES_PKG.g_debug_switch,
               'get_info<-'||current_calling_sequence);
            END IF;
            RAISE import_invoice_failure;
        END IF;
		--Bug19687897
          IF (AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y') THEN
            AP_IMPORT_UTILITIES_PKG.Print(AP_IMPORT_INVOICES_PKG.g_debug_switch,'------------------> '
            ||' p_org_id = '                      ||to_char(l_invoice_rec.org_id)
            ||' p_set_of_books_id = '             || to_char(l_get_info_rec.p_set_of_books_id)
            ||' l_multi_currency_flag  = '        ||l_get_info_rec.p_multi_currency_flag
            ||' l_make_rate_mANDatory_flag  = '   ||l_get_info_rec.p_make_rate_mandatory_flag
            ||' l_default_exchange_rate_type  = ' ||l_get_info_rec.p_default_exchange_rate_type
            ||' l_base_currency_code  = '         ||l_get_info_rec.p_base_currency_code
            ||' l_batch_control_flag  = '         ||l_get_info_rec.p_batch_control_flag
            ||' l_payment_cross_rate  = '         ||to_char(l_invoice_rec.payment_cross_rate)
            ||' l_base_min_acct_unit  = '         ||to_char(l_get_info_rec.p_base_min_acct_unit)
            ||' l_base_precision  = '             ||to_char(l_get_info_rec.p_base_precision)
            ||' l_sequence_numbering  = '         ||l_get_info_rec.p_sequence_numbering
            ||' l_awt_include_tax_amt  = '        ||l_get_info_rec.p_awt_include_tax_amt
            ||' l_gl_date_from_get_info = '       ||to_char(l_get_info_rec.p_gl_date)
         -- Removed for bug 4277744
         -- ||' l_ussgl_transcation_code  = '     ||l_ussgl_transcation_code
            ||' l_gl_date_from_receipt_flag = '   ||l_get_info_rec.p_gl_date_from_receipt_flag
            ||' l_purch_encumbrance_flag = '      ||l_get_info_rec.p_purch_encumbrance_flag
            ||' l_chart_of_accounts_id  = '       ||to_char(l_get_info_rec.p_chart_of_accounts_id)
            ||' l_pa_installed  = '               ||l_get_info_rec.P_pa_installed
            ||' l_positive_price_tolerance = '    ||to_char(l_positive_price_tolerance)
            ||' l_negative_price_tolerance  = '   ||to_char(l_negative_price_tolerance)
            ||' l_qty_tolerance  = '              ||to_char(l_qty_tolerance)
            ||' l_max_qty_ord_tolerance = '       ||to_char(l_max_qty_ord_tolerance)
            ||' l_inv_doc_cat_override  = '       ||l_get_info_rec.p_inv_doc_cat_override
	        ||' l_allow_interest_invoices = '     ||l_get_info_rec.p_allow_interest_invoices);
          END IF;

          IF (AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y') THEN
            AP_IMPORT_UTILITIES_PKG.Print(AP_IMPORT_INVOICES_PKG.g_debug_switch,'------------------> '
            ||' l_transfer_desc_flex_flag  = '    ||l_get_info_rec.p_transfer_desc_flex_flag
            ||' l_retainage_ccid  = '             ||l_get_info_rec.p_retainage_ccid
            ||' l_calc_user_xrate  = '            ||l_get_info_rec.p_calc_user_xrate
            ||' l_approval_workflow_flag  = '     ||l_get_info_rec.p_approval_workflow_flag
            ||' l_freight_code_combination_id  = '||l_get_info_rec.p_freight_code_combination_id
            ||' l_add_days_settlement_date  = '   ||l_get_info_rec.p_add_days_settlement_date
            ||' l_disc_is_inv_less_tax_flag  = '  ||l_get_info_rec.p_disc_is_inv_less_tax_flag
            ||' l_asset_book_type  = '            ||l_get_info_rec.p_asset_book_type);
          END IF;
		 --Bug19687897

         /*Bug28807878 Start*/
         l_gl_date_from_receipt_flag := l_get_info_rec.p_gl_date_from_receipt_flag ;
          IF (AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y') THEN
           AP_IMPORT_UTILITIES_PKG.Print(AP_IMPORT_INVOICES_PKG.g_debug_switch,'gl_date_from_receipt_flag : '||l_gl_date_from_receipt_flag);
          END IF;
         /*Bug28807878 End*/


  -- Retek Integration bug 6349739
  IF AP_IMPORT_INVOICES_PKG.g_source = 'RETEK' THEN
      -- get the segment delimiter
      AP_IMPORT_INVOICES_PKG.g_segment_delimiter := FND_FLEX_EXT.GET_DELIMITER(
                                                    'SQLGL',
                                                    'GL#',
   						                            l_get_info_rec.p_chart_of_accounts_id); --Bug19687897

       debug_info := '(Import_invoice 9b.1) Segmet Delimeter for RETEK Invoices '|| AP_IMPORT_INVOICES_PKG.g_segment_delimiter;
       IF (AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y') THEN
           AP_IMPORT_UTILITIES_PKG.Print(AP_IMPORT_INVOICES_PKG.g_debug_switch,debug_info);
       END IF;
  END IF;
          --------------------------------------------------------
          -- Step 9c
          -- Get batch_id first IF batch_control is on
          -- This batch_id is for the Invoice Batch Name
          -- Retropricing: It seems the get_batch_id will be called
          -- again and again for new batches creating a gap in the
          -- batch sequence
          --------------------------------------------------------
		  l_batch_control_flag :=l_get_info_rec.p_batch_control_flag;

          IF (NVL(l_batch_control_flag,'N') = 'Y'
              AND l_batch_id IS NULL /* Added for bug#7294733 */
             )
          THEN
            debug_info := '(Import_invoice 9c) Get batch_id IF '||
                          'batch_control is on';
            IF (AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y') THEN
              AP_IMPORT_UTILITIES_PKG.Print(
                AP_IMPORT_INVOICES_PKG.g_debug_switch,debug_info);
            END IF;

              IF (AP_IMPORT_UTILITIES_PKG.get_batch_id(
                    p_batch_name,
                    l_batch_id,
                    l_batch_type,
                    current_calling_sequence) <> TRUE) THEN

                IF (AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y') THEN
                   AP_IMPORT_UTILITIES_PKG.Print(
                     AP_IMPORT_INVOICES_PKG.g_debug_switch,
                     'get_batch_id<-'||current_calling_sequence);
                END IF;

                /*Added following code to raise fatal error in case when
                import program is executed for duplicated batch name for
                Bug 16554255*/

                IF ( l_batch_id is NULL )  THEN
                p_batch_error_flag := 'Y';
                RETURN(TRUE);
                END IF;

                /* RAISE import_invoice_failure;  */ /*Commented for bug 16554255*/
              END IF;
            --
            IF (AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y') THEN
              AP_IMPORT_UTILITIES_PKG.Print(
                AP_IMPORT_INVOICES_PKG.g_debug_switch,
                   '------------------> l_batch_id = '  || to_char(l_batch_id)
                  ||' l_batch_type = '||l_batch_type);
            END IF;

            ----------------------------------------------------------------
            -- IF there is no batch id AND batch control is turned on
            -- batch error is raised AND STOP PROCESSING. Fatal error message
            -- should be Printed on the report in this case.We do not have
            -- a reject code in this case.
            ----------------------------------------------------------------
            IF ( l_batch_id is NULL )  THEN
              p_batch_error_flag := 'Y';
              RETURN(TRUE);
            ELSE
              p_print_batch := 'Y';
            END IF;

          END IF; -- NVL(l_batch_control_flag,'N') = 'Y'
        END IF; -- org id is <> old org id
      --END IF; -- invoice status = Y. Commented for bug 9452076.

	    /*Start of changes for Bug#37571414*/
          ------------------------------------------------------------
		  -- Step 9d
          -- Added for bug#37571414
          -- If source is Intercompany
          -- and Profile 'AP: Inventory Item population for Drop Ship Orders' is set to 'N'
          -- we need to remove inventory_item_id from the AP_INVOICE_LINES_INTERFACE table for the invoice.
          --------------------------------------------------------

		  IF ((AP_IMPORT_INVOICES_PKG.g_source = 'Intercompany') AND (NVL(FND_PROFILE.VALUE('AP_INVENTORY_ITEM_FOR_DROP_SHIP'), 'Y')='N'))
          THEN
			BEGIN
				debug_info := '(Import_invoice 9d) Source is' ||AP_IMPORT_INVOICES_PKG.g_source ||' and Profile AP: Inventory Item population for Drop Ship Orders is set to N';
				IF (AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y') THEN
					AP_IMPORT_UTILITIES_PKG.Print(AP_IMPORT_INVOICES_PKG.g_debug_switch,debug_info);
				END IF;
				Update AP_INVOICE_LINES_INTERFACE
				SET INVENTORY_ITEM_ID=NULL
				WHERE INVOICE_ID=l_invoice_rec.invoice_id;
				debug_info := 'Updated the INVENTORY_ITEM_ID value to null in AP_INVOICE_LINES_INTERFACE Table for invoice_id ' ||l_invoice_rec.invoice_id;
				IF (AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y') THEN
					AP_IMPORT_UTILITIES_PKG.Print(AP_IMPORT_INVOICES_PKG.g_debug_switch,debug_info);
				END IF;
			EXCEPTION
			WHEN OTHERS THEN
				debug_info := 'Exception occured While updating the INVENTORY_ITEM_ID value in AP_INVOICE_LINES_INTERFACE Table-'||SQLERRM||' ; '||SQLCODE;
				IF (AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y') THEN
					AP_IMPORT_UTILITIES_PKG.Print(AP_IMPORT_INVOICES_PKG.g_debug_switch,debug_info);
				END IF;
			END;

		  END IF;

		   /*End of changes for Bug#37571414*/


      ----------------------------------------------------------------
      -- Retropricing:  IF source = 'PPA' Go to Step 16.
      ----------------------------------------------------------------
      IF AP_IMPORT_INVOICES_PKG.g_source <> 'PPA' THEN

      /*Bug29991218 Start - Added to check invoice status to determine if
        -- further processing is needed*/
        IF l_invoice_status = 'Y' THEN
      --
          -----------------------------------------------------
          -- Step 10 Get GL Date
          -----------------------------------------------------
          --
          IF (l_invoice_rec.gl_date is NOT NULL) THEN
                debug_info := '(Import Invoice 10a) Default GL Date From Invoice ';
                IF (AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y') THEN
                  AP_IMPORT_UTILITIES_PKG.Print(
                   AP_IMPORT_INVOICES_PKG.g_debug_switch,debug_info);
                END IF;
          ELSE
            debug_info := '(Import Invoice 10b) Default GL Date Based on Calculation ';
            IF (AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y') THEN
              AP_IMPORT_UTILITIES_PKG.Print(
                AP_IMPORT_INVOICES_PKG.g_debug_switch,debug_info);
            END IF;

            -- Bug 5654581. Moving Gl_Date Related code here
	     /* Added AND condition to following IF for bug 9804420 */
            IF  (AP_IMPORT_INVOICES_PKG.g_source = 'ERS'
		         AND p_gl_date IS NULL) THEN     -- bug 5382889, LE TimeZone
              debug_info := 'Determine gl_date for ERS invoice';

              IF (AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y') THEN
                 AP_IMPORT_UTILITIES_PKG.Print
                  (AP_IMPORT_INVOICES_PKG.g_debug_switch, debug_info);
              END IF;

              l_rts_txn_le_date :=  INV_LE_TIMEZONE_PUB.Get_Le_Day_For_Ou(
                          p_trxn_date    => nvl(l_invoice_rec.goods_received_date,
                                                l_invoice_rec.invoice_date)
                         ,p_ou_id        => l_invoice_rec.org_id);

              l_inv_le_date :=  INV_LE_TIMEZONE_PUB.Get_Le_Day_For_Ou(
                          p_trxn_date    => l_invoice_rec.invoice_date
                         ,p_ou_id        => l_invoice_rec.org_id);

              l_sys_le_date :=  INV_LE_TIMEZONE_PUB.Get_Le_Day_For_Ou(
                          p_trxn_date    => sysdate
                         ,p_ou_id        => l_invoice_rec.org_id);


             /* The gl_date id determined from the flag gl_date_from_receipt_flag
              If the flag = 'I' -- take Invoice_date
                    = 'S' -- take System date
                   = 'N' -- take nvl(receipt_date, invoice_date)
                   = 'Y' -- take nvl(receipt_date, sysdate)
              Note here that the Invoice date is no longer the same as the receipt_date,
              i.e. the RETURN tranasaction_date , so case I and N are no longer the same */

              debug_info := 'Determine invoice gl_date from LE Timezone API ';
              IF (AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y') THEN
                AP_IMPORT_UTILITIES_PKG.Print
                  (AP_IMPORT_INVOICES_PKG.g_debug_switch, debug_info);
              END IF;

              IF (l_get_info_rec.p_gl_date_from_receipt_flag = 'I') THEN
                l_inv_gl_date := l_inv_le_date;
              ELSIF (l_get_info_rec.p_gl_date_from_receipt_flag = 'N') THEN
                l_inv_gl_date := nvl(l_rts_txn_le_date, l_inv_le_date);
              ELSIF (l_get_info_rec.p_gl_date_from_receipt_flag = 'S') THEN
                l_inv_gl_date := l_sys_le_date;
              ELSIF (l_get_info_rec.p_gl_date_from_receipt_flag = 'Y') THEN
                l_inv_gl_date := nvl(l_rts_txn_le_date, l_sys_le_date);
              END IF;

              l_invoice_rec.gl_date  := l_inv_gl_date;

            ELSE

              IF p_gl_date IS NULL THEN
                --Bug25083596 Start
                  debug_info := ' GL Date is based on gl_date_reciept_flag option';
                  /*Bug28807878 Start*/
                  IF (AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y') THEN
                    AP_IMPORT_UTILITIES_PKG.Print
                      (AP_IMPORT_INVOICES_PKG.g_debug_switch,debug_info);
                  END IF;

                  IF (AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y') THEN
                    AP_IMPORT_UTILITIES_PKG.Print
                      (AP_IMPORT_INVOICES_PKG.g_debug_switch,'gl_date_from_receipt_flag : '||l_gl_date_from_receipt_flag);
                  END IF;

                /*Bug31937760 - start - for Credit Card Issuer Invoice gl date should be sysdate*/
                IF (l_invoice_rec.source = 'SelfService') THEN
                    debug_info := ' For Credit Card Issuer Invoice, setting it to sysdate';
                    IF (AP_IMPORT_INVOICES_PKG.g_debug_switch = 'N') THEN
                        AP_IMPORT_UTILITIES_PKG.Print
                        (AP_IMPORT_INVOICES_PKG.g_debug_switch,debug_info);
                    END IF;

                    l_invoice_rec.gl_date := AP_IMPORT_INVOICES_PKG.g_inv_sysdate;

                ELSE /*all other invoice types, same logic as before*/

                    /*Bug28807878 End*/
                    IF (l_gl_date_from_receipt_flag = 'S') THEN
                      debug_info := ' GL Date is Sysdate based on gl_date_reciept_flag option';
                      IF (AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y') THEN
                        AP_IMPORT_UTILITIES_PKG.Print
                          (AP_IMPORT_INVOICES_PKG.g_debug_switch,debug_info);
                      END IF;

                      l_invoice_rec.gl_date := AP_IMPORT_INVOICES_PKG.g_inv_sysdate;

                    ELSIF (l_gl_date_from_receipt_flag = 'I') THEN
                      debug_info := ' GL Date is Invoice Date based on gl_date_reciept_flag option';
                        IF (AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y') THEN
                          AP_IMPORT_UTILITIES_PKG.Print
                          (AP_IMPORT_INVOICES_PKG.g_debug_switch,debug_info);
                        END IF;

                        /* l_invoice_rec.gl_date := l_invoice_rec.invoice_date; Commented for bug#12356854 */
                        /* Added for bug#12356854 Start */
                        ap_utilities_pkg.get_gl_date_and_period_1
    		    ( l_invoice_rec.invoice_date,
    		      NULL,
    		      l_period_name,
    		      l_invoice_rec.gl_date,
    		      NULL,
    		      l_invoice_rec.org_id
                        );
                        /* Added for bug#12356854 End */
                    ELSIF (l_gl_date_from_receipt_flag = 'Y') THEN
                      debug_info := ' GL Date is GoodsRecievedDate/Sysdate based on gl_date_reciept_flag option';
                        IF (AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y') THEN
                          AP_IMPORT_UTILITIES_PKG.Print
                          (AP_IMPORT_INVOICES_PKG.g_debug_switch,debug_info);
                        END IF;

                        l_invoice_rec.gl_date := NVL(l_invoice_rec.goods_received_date, AP_IMPORT_INVOICES_PKG.g_inv_sysdate);

                    ELSE    -- l_gl_date_from_receipt_flag = 'N'
                      debug_info := ' GL Date is GoodsRecievedDate/InvoiceDate based on gl_date_reciept_flag option';
                      IF (AP_IMPORT_INVOICES_PKG.g_debug_switch = 'N') THEN
                        AP_IMPORT_UTILITIES_PKG.Print
                          (AP_IMPORT_INVOICES_PKG.g_debug_switch,debug_info);
                      END IF;

                        IF (l_invoice_rec.goods_received_date IS NULL) THEN
                            ap_utilities_pkg.get_gl_date_and_period_1
                                ( l_invoice_rec.invoice_date,
                                NULL,
                                l_period_name,
                                l_invoice_rec.gl_date,
                                NULL,
                                l_invoice_rec.org_id
                                );
                        ELSE
                            l_invoice_rec.gl_date := l_invoice_rec.goods_received_date ;
                        END IF;
                    END IF; --l_gl_date_from_receipt_flag

                    /*Bug31937760 - commented - code moved to if else for credit card issuer invoices
                    /*Bug31215679 - start
                    IF ((l_invoice_rec.gl_date IS NULL) AND (l_invoice_rec.source = 'SelfService')) THEN
                        debug_info := ' GL Date is Null for Credit Card Issuer Invoice, setting it to sysdate';
                        IF (AP_IMPORT_INVOICES_PKG.g_debug_switch = 'N') THEN
                            AP_IMPORT_UTILITIES_PKG.Print
                            (AP_IMPORT_INVOICES_PKG.g_debug_switch,debug_info);
                        END IF;

                        l_invoice_rec.gl_date := AP_IMPORT_INVOICES_PKG.g_inv_sysdate;
                    END IF ;
                    /*Bug31215679 - end*/
                    /*Bug31937760 - end*/

                    --Bug25083596 End
                END IF ;
                /*Bug31937760 - end*/

              ELSE

                debug_info := ' GL Date is Parameter Gl Date';
                IF (AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y') THEN
                   AP_IMPORT_UTILITIES_PKG.Print
                      (AP_IMPORT_INVOICES_PKG.g_debug_switch,debug_info);
                END IF;

                l_invoice_rec.gl_date := p_gl_date;
              END IF;

            END IF;   --- end g_source = 'ERS'

            /*
            IF l_gl_date_from_get_info is NULL THEN
              IF l_invoice_rec.invoice_date is NOT NULL THEN
                l_invoice_rec.gl_date := l_invoice_rec.invoice_date;
              ELSE
                l_invoice_rec.gl_date := AP_IMPORT_INVOICES_PKG.g_inv_sysdate;
              END IF;
            ELSIF l_gl_date_from_get_info is NOT NULL THEN
              l_invoice_rec.gl_date := l_gl_date_from_get_info;
            END IF; */
          END IF;

          l_invoice_rec.invoice_date := TRUNC(l_invoice_rec.invoice_date);
          l_invoice_rec.gl_date      := TRUNC(l_invoice_rec.gl_date);

		  /* bug 19892526 starts, added below code to check that gl_date is not null */

          IF l_invoice_rec.gl_date IS NULL THEN
				IF (AP_IMPORT_UTILITIES_PKG.insert_rejections
					(AP_IMPORT_INVOICES_PKG.g_invoices_table,
					l_invoice_rec.invoice_id,
					'ACCT DATE NOT IN OPEN PD',
					l_default_last_updated_by,
					l_default_last_update_login,
					current_calling_sequence) <> TRUE) THEN

					IF (AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y') THEN
						AP_IMPORT_UTILITIES_PKG.Print(
						AP_IMPORT_INVOICES_PKG.g_debug_switch,
						'insert_rejections<- '||current_calling_sequence);
					END IF;

					Raise import_invoice_failure;
				END IF; -- Insert rejections

				l_invoice_status := 'N';
           END IF;
         /* bug 19892526 ends */

        -- For bug 2984396. Added by LGOPALSA.
        -- Added trunc for all date variables.

         If l_invoice_rec.exchange_date is not null Then
              l_invoice_rec.exchange_date :=
                    trunc(l_invoice_rec.exchange_date);
         End if;

         If l_invoice_rec.goods_received_date is not null Then
              l_invoice_rec.goods_received_date :=
                    trunc(l_invoice_rec.goods_received_date);
         End if;

         If l_invoice_rec.invoice_received_date is not null Then
              l_invoice_rec.invoice_received_date :=
                    trunc(l_invoice_rec.invoice_received_date);
         End if;

         If l_invoice_rec.terms_date is not null Then
              l_invoice_rec.terms_date := trunc(l_invoice_rec.terms_date);
         End if;

      -- End for bug2984396.

        END IF ;
        /*Bug29991218 End*/

	  	  /* BUG 19892526 starts, checking invoice status to determine whether further processing is required*/
	    IF l_invoice_status = 'Y' THEN

          ----------------------------
          -- Step 11
          -- Validate invoice level
          ----------------------------

          debug_info := '(Import_invoice 11) Validate invoice ';
          IF (AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y') THEN
            AP_IMPORT_UTILITIES_PKG.Print(
              AP_IMPORT_INVOICES_PKG.g_debug_switch,debug_info);
          END IF;
          AP_IMPORT_UTILITIES_PKG.Print(
              AP_IMPORT_INVOICES_PKG.g_debug_switch, 'SOBID is :'||
                    l_invoice_rec.set_of_books_id);


          IF (AP_IMPORT_VALIDATION_PKG.v_check_invoice_validation
                   (l_invoice_rec,                  -- IN OUT
                    l_match_mode,                   -- OUT
                    l_min_acct_unit,                -- OUT
                    l_precision,                    -- OUT
		    l_positive_price_tolerance,     -- OUT
		    l_negative_price_tolerance,     -- OUT
		    l_qty_tolerance,                -- OUT
		    l_qty_rec_tolerance,            -- OUT
		    l_max_qty_ord_tolerance,        -- OUT
		    l_max_qty_rec_tolerance,        -- OUT
		    l_amt_tolerance,		    -- OUT
		    l_amt_rec_tolerance,	    -- OUT
		    l_max_amt_ord_tolerance,	    -- OUT
		    l_max_amt_rec_tolerance,	    -- OUT
		    l_goods_ship_amt_tolerance,     -- OUT
		    l_goods_rate_amt_tolerance,     -- OUT
		    l_goods_total_amt_tolerance,    -- OUT
		    l_services_ship_amt_tolerance,  -- OUT
		    l_services_rate_amt_tolerance,  -- OUT
		    l_services_total_amt_tolerance, -- OUT
             --bug 15862708 local variables changed to record type columns
             /*       l_base_currency_code,         -- IN
                    l_multi_currency_flag,          -- IN
                    l_set_of_books_id,              -- IN
                    l_default_exchange_rate_type,   -- IN
                    l_make_rate_mandatory_flag,     -- IN    */
                    l_get_info_rec.p_base_currency_code,           -- IN
                    l_get_info_rec.p_multi_currency_flag,          -- IN
                    l_get_info_rec.p_set_of_books_id,              -- IN
                    l_get_info_rec.p_default_exchange_rate_type,   -- IN
                    l_get_info_rec.p_make_rate_mandatory_flag,     -- IN
                    l_default_last_updated_by,      -- IN
                    l_default_last_update_login,    -- IN
                    l_fatal_error_flag,             -- OUT
                    l_invoice_status,               -- OUT
                    --l_calc_user_xrate,              -- IN  --bug 15862708
                    l_get_info_rec.p_calc_user_xrate, -- IN
                    l_prepay_period_name,	    -- IN OUT
                    l_prepay_invoice_id,	    -- OUT  --Contract Payments
		                l_prepay_case_name,		    -- OUT  --Contract Payments
                    p_conc_request_id,
		            --l_allow_interest_invoices, -- IN  --bug 15862708
                    l_get_info_rec.p_allow_interest_invoices,	    -- IN
                    current_calling_sequence) <> TRUE) THEN

            IF (AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y') THEN
              AP_IMPORT_UTILITIES_PKG.Print(
                AP_IMPORT_INVOICES_PKG.g_debug_switch,
                'v_check_invoice_validation<-'||current_calling_sequence);
            END IF;
            Raise import_invoice_failure;
          END IF;

        --bug 15862708 start
        l_invoice_rec.positive_price_tolerance := l_positive_price_tolerance;
        l_invoice_rec.qty_tolerance := l_qty_tolerance;
        l_invoice_rec.max_qty_ord_tolerance := l_max_qty_ord_tolerance;
        --bug 15862708 ends

       /* Start Bug 21627585
	--BUG 16092065 starts
        l_invoice_rec.PREPAY_PERIOD_NAME := l_prepay_period_name;
        l_invoice_rec.PREPAY_INV_ID := l_prepay_invoice_id;
        l_invoice_rec.PREPAY_CASE_NAME := l_prepay_case_name;
        --bug 16092065 ends
        End Comment For Bug 21627585 */

          --
          -- show output values (only IF debug_switch = 'Y')
          --
          IF (AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y') THEN
            AP_IMPORT_UTILITIES_PKG.Print( AP_IMPORT_INVOICES_PKG.g_debug_switch,
              '------------------> vendor_id = '||to_char(l_invoice_rec.vendor_id)
            ||' vendor_site_id = '          ||to_char(l_invoice_rec.vendor_site_id)
            ||' invoice_status = '          ||l_invoice_status
            ||' terms_id = '                ||to_char(l_invoice_rec.terms_id)
            ||' fatal_error_flag = '        ||l_fatal_error_flag
            ||' invoice_type_lookup_code = '
            ||l_invoice_rec.invoice_type_lookup_code
            ||' match_mode  = '             ||l_match_mode);
          END IF;

		   END IF; /* bug 19892526 ends */

          IF (( l_invoice_status = 'Y') AND
              (NVL(l_fatal_error_flag,'N') = 'N')) THEN

            --------------------------
            -- Step 12
            -- Validate invoice lines
            --------------------------
            debug_info := '(Import_invoice 12) Validate line';
            IF (AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y') THEN
              AP_IMPORT_UTILITIES_PKG.Print(
                AP_IMPORT_INVOICES_PKG.g_debug_switch, debug_info);
            END IF;
            AP_IMPORT_UTILITIES_PKG.Print(
              AP_IMPORT_INVOICES_PKG.g_debug_switch, 'SOBID is :'||l_invoice_rec.set_of_books_id);

            IF (AP_IMPORT_VALIDATION_PKG.v_check_lines_validation (
                    l_invoice_rec,                    -- IN
                    l_invoice_lines_tab,              -- OUT NOCOPY
                    l_invoice_rec.gl_date,            -- IN
                    --l_gl_date_from_receipt_flag,      -- IN  --bug 15862708
                    l_get_info_rec.p_gl_date_from_receipt_flag,      -- IN
                    l_positive_price_tolerance,       -- IN
                    --l_pa_installed,                 -- IN  --bug 15862708
                    l_get_info_rec.p_pa_installed,    -- IN
                    l_qty_tolerance,                  -- IN
                    l_amt_tolerance,		          -- IN
                    l_max_qty_ord_tolerance,          -- IN
		                l_max_amt_ord_tolerance,	      -- IN
                    l_min_acct_unit,                  -- IN
                    l_precision,                      -- IN
                    /* --bug 15862708
                    l_base_currency_code,             -- IN
                    l_base_min_acct_unit,             -- IN
                    l_base_precision,                 -- IN
                    l_set_of_books_id,                -- IN
                    l_asset_book_type,                -- IN -- Bug 5448579
                    l_chart_of_accounts_id,           -- IN
                    l_freight_code_combination_id,    -- IN
                    l_purch_encumbrance_flag,         -- IN
		            l_retainage_ccid,		          -- IN             */
                    l_get_info_rec.p_base_currency_code,             -- IN
                    l_get_info_rec.p_base_min_acct_unit,             -- IN
                    l_get_info_rec.p_base_precision,                 -- IN
                    l_get_info_rec.p_set_of_books_id,                -- IN
                    l_get_info_rec.p_asset_book_type,                -- IN -- Bug 5448579
                    l_get_info_rec.p_chart_of_accounts_id,           -- IN
                    l_get_info_rec.p_freight_code_combination_id,    -- IN
                    l_get_info_rec.p_purch_encumbrance_flag,         -- IN
		                l_get_info_rec.p_retainage_ccid,	             -- IN
                    l_default_last_updated_by,        -- IN
                    l_default_last_update_login,      -- IN
                    l_invoice_status,                 -- OUT NOCOPY
                    current_calling_sequence) <> TRUE) THEN

              IF (AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y') THEN
                AP_IMPORT_UTILITIES_PKG.Print(
                  AP_IMPORT_INVOICES_PKG.g_debug_switch,
                  'v_check_lines_validation<-'||current_calling_sequence);
              END IF;
            Raise import_invoice_failure;
            END IF;
          END IF;


          AP_IMPORT_UTILITIES_PKG.Print(
                AP_IMPORT_INVOICES_PKG.g_debug_switch, 'invoice_status is:'||l_invoice_status);

            -- assigning the following variable that was included in the
            -- header rec (denormalized)
            -- this variable will be used by Tax
           --bug 15862708 start
           -- l_invoice_rec.set_of_books_id := l_set_of_books_id;
           l_invoice_rec.set_of_books_id := l_get_info_rec.p_set_of_books_id;
           --bug 15862708 end
--bug 15862708 starts
  IF l_invoice_status='Y' then

    l_inv_index := l_inv_index+1;
    tab_invoice_table(l_inv_index):=l_invoice_rec;

    IF l_invoice_lines_tab.COUNT>0 THEN
     FOR i in l_invoice_lines_tab.FIRST .. l_invoice_lines_tab.LAST
      LOOP
        l_line_index := l_line_index+1;
        tab_lines_table(l_line_index):= l_invoice_lines_tab(i);
      END LOOP;
    END IF;

  END IF;
 --bug 15862708 ends

      -------------------------------------------------
      -- Step 17
      -- Change temporary status in ap_invoice_interface
      -------------------------------------------------
     BEGIN	--veramach bug 7121842
      IF (l_invoice_status = 'N') THEN
        -----------------------------------------------------
        -- Step 17.1. Change the invoice status to 'REJECTING'
        -----------------------------------------------------
        debug_info := '(Import_invoice 17.1) Change the invoice status to '||
                      'REJECTING';
        IF AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y' THEN
          AP_IMPORT_UTILITIES_PKG.Print(
            AP_IMPORT_INVOICES_PKG.g_debug_switch,debug_info);
        END IF;

        IF (AP_IMPORT_UTILITIES_PKG.change_invoice_status(
                'REJECTING',
                l_invoice_rec.invoice_id,
                current_calling_sequence) <> TRUE) THEN
          IF AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y' THEN
            AP_IMPORT_UTILITIES_PKG.Print(
              AP_IMPORT_INVOICES_PKG.g_debug_switch,
              'change_invoice_status<-'||current_calling_sequence);
          END IF;
          Raise import_invoice_failure;
        END IF;
      ELSE
        ------------------------------------------------------
        -- Step 17.2 Change the invoice status to 'PROCESSING'
        ------------------------------------------------------
        debug_info := '(Import_invoice 17.2) Change the invoice status to '||
                      'PROCESSING';
        IF AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y' THEN
          AP_IMPORT_UTILITIES_PKG.Print(
            AP_IMPORT_INVOICES_PKG.g_debug_switch,debug_info);
        END IF;

        IF (AP_IMPORT_UTILITIES_PKG.change_invoice_status(
                'PROCESSING',
                l_invoice_rec.invoice_id,
                current_calling_sequence) <> TRUE) THEN
          IF AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y' THEN
            AP_IMPORT_UTILITIES_PKG.Print(
              AP_IMPORT_INVOICES_PKG.g_debug_switch,
              'change_invoice_status<-'||current_calling_sequence);
          END IF;
          Raise import_invoice_failure;
        END IF;
      END IF;
      --veramach bug 7121842 start
     EXCEPTION
     WHEN import_invoice_failure THEN
     NULL;
     END;
      --veramach bug 7121842 end
      l_old_org_id := nvl(l_invoice_rec.org_id, nvl(p_org_id, NULL));
  ELSE --ppa invoices else block
  --bug 15862708 starts
    l_inv_index := l_inv_index+1;
    tab_invoice_table(l_inv_index):=l_invoice_rec;

            ----------------------------------------------------------------
        -- Step 17.2 Change the invoice status to 'PROCESSING' for PPA invoices
        -------------------------------------------------------------------
        debug_info := '(Import_invoice 17.2) Change the invoice status to '||
                      'PROCESSING';
        IF AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y' THEN
          AP_IMPORT_UTILITIES_PKG.Print(
            AP_IMPORT_INVOICES_PKG.g_debug_switch,debug_info);
        END IF;

        IF (AP_IMPORT_UTILITIES_PKG.change_invoice_status(
                'PROCESSING',
                l_invoice_rec.invoice_id,
                current_calling_sequence) <> TRUE) THEN
          IF AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y' THEN
            AP_IMPORT_UTILITIES_PKG.Print(
              AP_IMPORT_INVOICES_PKG.g_debug_switch,
              'change_invoice_status<-'||current_calling_sequence);
          END IF;
          Raise import_invoice_failure;
        END IF;
    l_old_org_id := nvl(l_invoice_rec.org_id, nvl(p_org_id, NULL));
     --bug 15862708 ends
  END IF; -- ppa Invoices end if
                --veramach bug 7121842 start
 EXCEPTION
 WHEN import_invoice_failure THEN
      l_invoice_status := 'N';
          -----------------------------------------------------
        -- Step 17.1. Change the invoice status to 'REJECTING'
        -----------------------------------------------------
        debug_info := '(Import_invoice 17.1) Change the invoice status to '||
                      'REJECTING';
        IF AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y' THEN
          AP_IMPORT_UTILITIES_PKG.Print(
            AP_IMPORT_INVOICES_PKG.g_debug_switch,debug_info);
        END IF;

        IF (AP_IMPORT_UTILITIES_PKG.change_invoice_status(
                'REJECTING',
                l_invoice_rec.invoice_id,
                current_calling_sequence) <> TRUE) THEN
          IF AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y' THEN
            AP_IMPORT_UTILITIES_PKG.Print(
              AP_IMPORT_INVOICES_PKG.g_debug_switch,
              'change_invoice_status<-'||current_calling_sequence);
          END IF;
          Raise import_invoice_failure;
        END IF;
 END;
                --veramach bug 7121842 end
END LOOP;   -- invoice LOOP

      debug_info := '(Import_invoice) CLOSE import_invoices';
    IF AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y' THEN
      AP_IMPORT_UTILITIES_PKG.Print(
        AP_IMPORT_INVOICES_PKG.g_debug_switch,debug_info);
    END IF;

      debug_info := '(Import_invoice -->Execution completed for first loop:'
         ||to_char(sysdate,'YY-MON-DD HH24:MI:SS');

      IF AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y' THEN
        AP_IMPORT_UTILITIES_PKG.Print(
        AP_IMPORT_INVOICES_PKG.g_debug_switch,debug_info);
      END IF;

    -- Bug 4145391
    IF (p_group_id IS NULL) THEN
       IF p_invoice_interface_id IS NULL THEN  --bug 25231889
          CLOSE import_invoices;
       ELSE
          CLOSE import_invoices_int;
       END IF;
    ELSE
        CLOSE import_invoices_group;
    END IF;
--bug 15862708 ends

 /*  --bug 15862708 if clause commented and the validate_default_import will be
     --called in bulk
          -- Payment Request: Do not call eTax API for Payment Requests
          IF ((l_invoice_status = 'Y') AND
                 (l_invoice_rec.invoice_type_lookup_code <> 'PAYMENT REQUEST')) THEN */

            --------------------------------------------------------------
            -- Step 13.  Call validate eTax API.  This API will validate
            -- tax information for taxable and tax lines.
            --------------------------------------------------------------
            debug_info := '(Import_invoice 13) Validate tax info for '||
                          'tax and taxable lines';
            IF (AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y') THEN
              AP_IMPORT_UTILITIES_PKG.Print(
                AP_IMPORT_INVOICES_PKG.g_debug_switch, debug_info);
            END IF;


            AP_IMPORT_UTILITIES_PKG.Print(
              AP_IMPORT_INVOICES_PKG.g_debug_switch, 'SOBID is :'||l_invoice_rec.set_of_books_id);
            --------------------------------------------------------------
            -- Call validate eTax API.  This API will validate tax info
            -- for taxable and tax lines.
            --------------------------------------------------------------
            debug_info := '(Import_invoice 13.1) Header table count '||tab_invoice_table.COUNT;
            IF (AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y') THEN
              AP_IMPORT_UTILITIES_PKG.Print(
                AP_IMPORT_INVOICES_PKG.g_debug_switch, debug_info);
            END IF;



	      IF tab_invoice_table.COUNT>0 THEN
			    k_fir := tab_invoice_table.FIRST;
        END IF;


 BEGIN
  IF  (tab_invoice_table.COUNT=1 AND tab_invoice_table(k_fir).invoice_type_lookup_code = 'PAYMENT REQUEST') THEN
  NULL;
	ELSE
   IF (tab_invoice_table.COUNT>0  AND tab_lines_table.COUNT>0 ) THEN
    IF NOT (ap_etax_services_pkg.validate_default_import(
                     /* p_invoice_rec             => l_invoice_rec,
                      p_invoice_lines_tab       => l_invoice_lines_tab, */ --bug 14009019
                      P_Invoice_Rec_table             => tab_invoice_table,
                      p_invoice_lines_table       => tab_lines_table,
                      p_calling_mode            => 'VALIDATE IMPORT',
                      p_all_error_messages      => 'Y',
                      p_invoice_status          => l_invoice_status,
                      p_error_code              => l_error_code,
                      p_calling_sequence        => current_calling_sequence)) THEN

                IF AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y'  THEN
                  AP_IMPORT_UTILITIES_PKG.Print(
                    AP_IMPORT_INVOICES_PKG.g_debug_switch,
                    'ap_etax_services_pkg.validate_default_import<-'||current_calling_sequence);
                END IF;

        --bug 14009019 starts
    IF tab_invoice_table.count>0 then
       FOR i in tab_invoice_table.first .. tab_invoice_table.last
       LOOP
         tab_invoice_table(i).import_status := 'N';

            IF (AP_IMPORT_UTILITIES_PKG.insert_rejections
                                (AP_IMPORT_INVOICES_PKG.g_invoices_table,  -- Bug 9452076.
                                  tab_invoice_table(i).invoice_id,
                                  'VALIDATE DEFAULT IMPORT FAIL',
                                  l_default_last_updated_by,
                                  l_default_last_update_login,
                                  current_calling_sequence) <> TRUE ) Then
              IF (AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y') then
                AP_IMPORT_UTILITIES_PKG.Print(
                AP_IMPORT_INVOICES_PKG.g_debug_switch,
                'insert_rejections<- '      ||current_calling_sequence);
              END IF;

            END IF;

                -----------------------------------------------------
        -- Step 17.1. Change the invoice status to 'REJECTING'
        -----------------------------------------------------
        debug_info := '(Import_invoice 17.1) Change the invoice status to '||
                      'REJECTING';
        IF AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y' THEN
          AP_IMPORT_UTILITIES_PKG.Print(
            AP_IMPORT_INVOICES_PKG.g_debug_switch,debug_info);
        END IF;

        IF (AP_IMPORT_UTILITIES_PKG.change_invoice_status(
                'REJECTING',
                tab_invoice_table(i).invoice_id,
                current_calling_sequence) <> TRUE) THEN
          IF AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y' THEN
            AP_IMPORT_UTILITIES_PKG.Print(
              AP_IMPORT_INVOICES_PKG.g_debug_switch,
              'change_invoice_status<-'||current_calling_sequence);
          END IF;
          Raise import_invoice_failure;
        END IF;

      END LOOP;
    END IF;

   --bug 14009019 ends

                -- If the validation call fails the import process fails.
                -- The validate_default_import will populate the rejections table
                -- for the import if required.
                -- If the API fails because the call to the eTax service fails
                -- the following code will get the messages from the message
                -- stack

                IF (l_error_code IS NOT NULL) THEN
                  -- Print the error returned from the service even if the debug
                  -- mode is off
                  AP_IMPORT_UTILITIES_PKG.Print('Y', l_error_code);

                ELSE
                  -- If the l_error_code is null is because the service returned
                  -- more than one error.  The calling module will need to get
                  -- them from the message stack
                  LOOP
                    l_error_code := FND_MSG_PUB.Get;

                    IF l_error_code IS NULL THEN
                      EXIT;
                    ELSE
                      AP_IMPORT_UTILITIES_PKG.Print('Y', l_error_code);
                    END IF;
                  END LOOP;

                END IF;
               --Raise import_invoice_failure;

       END IF;
   END IF;
  END IF;
	--      END IF;  --bug 14009019 if commented for bulk call
 EXCEPTION
 WHEN import_invoice_failure THEN
           debug_info := 'Exception occured in the validate default import '||sqlerrm;
            IF (AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y') THEN
              AP_IMPORT_UTILITIES_PKG.Print(
                AP_IMPORT_INVOICES_PKG.g_debug_switch, debug_info);
            END IF;
 END;
	--      END IF;  --bug 15862708 if commented for bulk call

            debug_info := '(Import_invoice 13) Validate tax info for '||
                          'tax and taxable lines completed: ' ||to_char(sysdate,'YY-MON-DD HH24:MI:SS');
            IF (AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y') THEN
              AP_IMPORT_UTILITIES_PKG.Print(
                AP_IMPORT_INVOICES_PKG.g_debug_switch, debug_info);
            END IF;

     l_invoice_lines_tab.delete;


       debug_info := '(Import_invoice -->Execution started for second loop:'
         ||to_char(sysdate,'YY-MON-DD HH24:MI:SS');

      IF AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y' THEN
        AP_IMPORT_UTILITIES_PKG.Print(
        AP_IMPORT_INVOICES_PKG.g_debug_switch,debug_info);
      END IF;


  --bug 15862708  loop after validate_default_import call
   IF tab_invoice_table.count>0 THEN

     FOR i in tab_invoice_table.first .. tab_invoice_table.last LOOP
     BEGIN /* bug 18740778 */
          l_invoice_rec := tab_invoice_table(i);
		  /* added below for bug#34653741*/
		 /*we are using l_get_info_rec which is populated in previous loop, re populating l_get_info_rec with current invoice values in current loop.*/
		   IF (AP_IMPORT_INVOICES_PKG.get_info_1 (
               l_invoice_rec.org_id             ,     --IN
               l_gl_date_from_get_info  ,             --IN OUT
               p_calling_sequence   ,                 --IN
               p_source             ,                 --IN  --bug 5382889. LE TimeZone
               l_invoice_rec.invoice_date       ,     --IN     -- bug 5382889. LE TimeZone
               l_invoice_rec.goods_received_date,     --IN  -- bug 5382889. LE TimeZone
               l_get_info_rec                         -- OUT
        ) <> TRUE) THEN
            IF (AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y') THEN
              AP_IMPORT_UTILITIES_PKG.Print(
                AP_IMPORT_INVOICES_PKG.g_debug_switch,
               'get_info<-'||current_calling_sequence);
            END IF;
            RAISE import_invoice_failure;
        END IF;
		 /* end of changes  for bug#34653741 */
    -- if logic for import processing, if 'Y' then proceed
    -- else update to 'REJECTING' and dont process

    IF nvl(tab_invoice_table(i).import_status,'Y') = 'Y' then

        debug_info := '(Import_invoice 13.3) check Invoice Status Loop 1 '||tab_invoice_table(i).invoice_id;
        IF (AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y') THEN
            AP_IMPORT_UTILITIES_PKG.Print(
            AP_IMPORT_INVOICES_PKG.g_debug_switch, debug_info);
        END IF;


        l_invoice_status := 'Y';
	l_current_invoice_status := 'Y';/* bug 18740778 */
        k :=1;

   --added for bulk processing with invoices of different orgs in
   -- the second loop
	      IF l_invoice_rec.org_id <> NVL(l_old_org_id, -3115) THEN
              Mo_Global.set_policy_context('S', l_invoice_rec.org_id);
              l_old_org_id := l_invoice_rec.org_id;

	      -- bug 25698424 setting the ledger context to get only
              -- valid Balancing and Management segments for the ledger
              BEGIN
                GL_GLOBAL.set_aff_validation(context_type => 'OU',
                                               context_id => l_invoice_rec.org_id);
              EXCEPTION
                 WHEN OTHERS THEN
		   NULL;
              END;

        END IF;

     BEGIN
		--modified for bug#36357458
				    IF LINES_TAB.count>0 THEN
					  LINES_TAB.delete;
					END IF;
		--end for bug#36357458
      IF AP_IMPORT_INVOICES_PKG.g_source <> 'PPA' THEN
          debug_info := '(Import_invoice 13.3.1) Deleting the LINES_TAB collection';
            IF (AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y') THEN
               AP_IMPORT_UTILITIES_PKG.Print(
               AP_IMPORT_INVOICES_PKG.g_debug_switch, debug_info);
            END IF;


            debug_info := '(Import_invoice 13.4) Before loop 2 ';
            IF (AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y') THEN
               AP_IMPORT_UTILITIES_PKG.Print(
               AP_IMPORT_INVOICES_PKG.g_debug_switch, debug_info);
            END IF;
            debug_info := '(Import_invoice 13.4) Before loop 2 '||tab_lines_table.count;
            IF (AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y') THEN
               AP_IMPORT_UTILITIES_PKG.Print(
               AP_IMPORT_INVOICES_PKG.g_debug_switch, debug_info);
            END IF;
       /* Start - bug 18740778 */

       IF (l_invoice_rec.vendor_site_id IS NOT NULL AND
       nvl(l_invoice_rec.invoice_type_lookup_code, 'STANDARD') <> 'PAYMENT REQUEST') Then   -- B# 8528132
       IF ( ap_import_utilities_pkg.get_tolerance_info(
       		l_invoice_rec.vendor_site_id,   -- IN
		l_positive_price_tolerance,     -- OUT
		l_negative_price_tolerance,     -- OUT
	        l_qty_tolerance,                -- OUT
	        l_qty_rec_tolerance,            -- OUT
	        l_max_qty_ord_tolerance,        -- OUT
	        l_max_qty_rec_tolerance,        -- OUT
		l_amt_tolerance,		-- OUT
		l_amt_rec_tolerance,		-- OUT
		l_max_amt_ord_tolerance,        -- OUT
	        l_max_amt_rec_tolerance,        -- OUT
	        l_goods_ship_amt_tolerance,     -- OUT
	        l_goods_rate_amt_tolerance,     -- OUT
	        l_goods_total_amt_tolerance,    -- OUT
		l_services_ship_amt_tolerance,  -- OUT
	        l_services_rate_amt_tolerance,  -- OUT
	        l_services_total_amt_tolerance, -- OUT
	        current_calling_sequence
	        ) <> TRUE) THEN

             if AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y' then
                AP_IMPORT_UTILITIES_PKG.Print(AP_IMPORT_INVOICES_PKG.g_debug_switch, 'get_tolerance_info() in import_invoices<-'||
	                     current_calling_sequence);
             end if;
             RAISE import_invoice_failure;
        END IF;
      END IF;

       /* End - bug 18740778 */

     FOR j IN tab_lines_table.FIRST .. tab_lines_table.LAST  LOOP

                debug_info := '(Import_invoice 13.5) Lines Loop 2 ';
                IF (AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y') THEN
                    AP_IMPORT_UTILITIES_PKG.Print(
                    AP_IMPORT_INVOICES_PKG.g_debug_switch, debug_info);
                END IF;

      IF tab_lines_table(j).invoice_id=l_invoice_rec.invoice_id then
                   --l_invoice_lines_tab(k) := tab_lines_table(j);

                l_temp_line_status := 'Y'; /* bug 22507584 */
                debug_info := '(Import_invoice 13.5.1) Assign Lines Collection,Lines Loop 2 '||tab_lines_table(j).line_number;
                IF (AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y') THEN
                    AP_IMPORT_UTILITIES_PKG.Print(
                    AP_IMPORT_INVOICES_PKG.g_debug_switch, debug_info);
                END IF;
                lines_tab.extend(1);

                debug_info := '(Import_invoice 13.5.2) Assign Lines Collection,Lines Loop 2 '||lines_tab.count;
                IF (AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y') THEN
                    AP_IMPORT_UTILITIES_PKG.Print(
                    AP_IMPORT_INVOICES_PKG.g_debug_switch, debug_info);
                END IF;

        /* commented - bug 18740778*//* BEGIN
				      SELECT DECODE(tab_lines_table(j).line_type_lookup_code, 'ITEM',
                       DECODE(tab_lines_table(j).match_type, NULL, 'NOT_MATCHED',tab_lines_table(j).match_type),
                       DECODE(tab_lines_table(j).rcv_transaction_id, NULL, 'NOT_MATCHED','OTHER_TO_RECEIPT'))
                  INTO lines_tab(k).match_type
                  FROM dual;
        EXCEPTION
				WHEN OTHERS THEN
				NULL;
				END;*//* commented - bug 18740778*/


     l_default_last_updated_by   := to_number(FND_GLOBAL.USER_ID); /* bug 18740778 */
     l_default_last_update_login := to_number(FND_GLOBAL.LOGIN_ID);/* bug 18740778 */



   /* Start - bug 18740778 */
   BEGIN




   --------------------------------------------------------
    -- check for extended PO Information
    -- only for ITEM Lines
    ---------------------------------------------------------
    debug_info := ' Call v_check_po_info only for ITEM Lines';
    IF (AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y') then
      AP_IMPORT_UTILITIES_PKG.Print(AP_IMPORT_INVOICES_PKG.g_debug_switch,
                                    debug_info);
    END IF;

    IF (nvl(tab_lines_table(j).line_type_lookup_code, 'ITEM' )
         IN ('ITEM','RETROITEM')) THEN
      debug_info := '(Check_lines in before insert) This is an ITEM Line';
      IF (AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y') then
        AP_IMPORT_UTILITIES_PKG.Print(AP_IMPORT_INVOICES_PKG.g_debug_switch,
                                      debug_info);
      END IF;


      debug_info := 'Quantity Invoiced :'||tab_lines_table(j).quantity_invoiced;
      IF (AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y') then
        AP_IMPORT_UTILITIES_PKG.Print(AP_IMPORT_INVOICES_PKG.g_debug_switch,
                                      debug_info);
      END IF;

      debug_info := 'Unit Price:'||tab_lines_table(j).unit_price;
      IF (AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y') then
        AP_IMPORT_UTILITIES_PKG.Print(AP_IMPORT_INVOICES_PKG.g_debug_switch,
                                      debug_info);
      END IF;


      debug_info := 'Amount:'||tab_lines_table(j).amount;
      IF (AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y') then
        AP_IMPORT_UTILITIES_PKG.Print(AP_IMPORT_INVOICES_PKG.g_debug_switch,
                                      debug_info);
      END IF;

      IF (AP_IMPORT_VALIDATION_PKG.v_check_line_ext_po_info(
           l_invoice_rec,                        -- IN
           tab_lines_table(j),                -- IN OUT
           l_invoice_rec.set_of_books_id,          -- IN
           l_positive_price_tolerance,             -- IN
           l_qty_tolerance,                    -- IN
	   l_amt_tolerance,			   -- IN
           l_max_qty_ord_tolerance,                -- IN
	   l_max_amt_ord_tolerance,		   -- IN
           l_default_last_updated_by,              -- IN
           l_default_last_update_login,            -- IN
           p_current_invoice_status => l_temp_line_status,  -- IN OUT NOCOPY
           p_calling_sequence       => current_calling_sequence)
          <> TRUE )THEN
        IF (AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y') then
          AP_IMPORT_UTILITIES_PKG.Print(AP_IMPORT_INVOICES_PKG.g_debug_switch,
            'v_check_line_ext_po_info<-' ||current_calling_sequence);
        END IF;
        RAISE check_lines_failure;
      END IF;

      --
      -- show output values (only if debug_switch = 'Y')
      --
      IF (AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y') then
        AP_IMPORT_UTILITIES_PKG.Print(AP_IMPORT_INVOICES_PKG.g_debug_switch,
          '------------------> l_temp_line_status = '|| l_temp_line_status);
      END IF;

      -- We need to set the current status to 'N' only if the temp line status
      -- returns 'N'. So all temp returns of 'N' will overwrite the current
      -- invoice status to 'N' which finally would be returned to the calling
      -- function.

    END IF; -- for ITEM line type lookup



     --------------------------------------------------------
    -- Check for receipt information if match option = 'R'
    --------------------------------------------------------
    debug_info := '(Check_lines 10) Call v_check_receipt_info';
    IF (AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y') then
      AP_IMPORT_UTILITIES_PKG.Print(
        AP_IMPORT_INVOICES_PKG.g_debug_switch,debug_info);
    END IF;


    IF (tab_lines_table(j).match_option = 'R') Then

    IF (AP_IMPORT_VALIDATION_PKG.v_check_receipt_ext_info (
         l_invoice_rec	,			 -- IN
         tab_lines_table(j),                     -- IN
         l_default_last_updated_by,              -- IN
         l_default_last_update_login,            -- IN
         p_temp_line_status           => l_temp_line_status, -- OUT NOCOPY
         p_calling_sequence           => current_calling_sequence)
         <> TRUE) THEN
      IF (AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y') then
        AP_IMPORT_UTILITIES_PKG.Print(AP_IMPORT_INVOICES_PKG.g_debug_switch,
        'v_check_receipt_ext_info<-' ||current_calling_sequence);
      END IF;
      RAISE check_lines_failure;
    END IF;

   END IF;

    IF (AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y') then
        AP_IMPORT_UTILITIES_PKG.Print(AP_IMPORT_INVOICES_PKG.g_debug_switch,
          '------------------> l_temp_line_status = '|| l_temp_line_status);
      END IF;






                   BEGIN
		    SELECT DECODE(tab_lines_table(j).line_type_lookup_code, 'ITEM',
                       DECODE(tab_lines_table(j).match_type, NULL, 'NOT_MATCHED',tab_lines_table(j).match_type),
                       DECODE(tab_lines_table(j).rcv_transaction_id, NULL, 'NOT_MATCHED','OTHER_TO_RECEIPT'))
                       INTO lines_tab(k).match_type
                       FROM dual;
                     EXCEPTION
	        	WHEN OTHERS THEN
			NULL;
			END;


	       /*Bug 18601940 Start*/
		   IF      lines_tab(k).match_type ='OTHER_TO_RECEIPT'
		   THEN
			   debug_info := '(Inside OTHER_TO_RECEIPT  case to fetch for PO details ';
					IF (AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y') THEN
						AP_IMPORT_UTILITIES_PKG.Print(
						AP_IMPORT_INVOICES_PKG.g_debug_switch, debug_info);
					END IF;
				BEGIN
					  SELECT    rcv.po_header_id,
								rcv.po_line_id,
								rcv.po_release_id,
								rcv.po_line_location_id
					  INTO
								l_po_header_id_fr,
								l_po_line_id_fr,
								l_po_release_id_fr,
								l_po_line_location_id_fr
					  FROM RCV_TRANSACTIONS rcv
					  WHERE rcv.transaction_id = tab_lines_table(j).RCV_TRANSACTION_ID;
				END;
			END IF;
           /*Bug 18601940 End*/



		   lines_tab(k).INVOICE_ID                     := tab_lines_table(j).INVOICE_ID                    ;
		   lines_tab(k).LINE_NUMBER                    := tab_lines_table(j).LINE_NUMBER;
		   lines_tab(k).LINE_TYPE_LOOKUP_CODE          := tab_lines_table(j).LINE_TYPE_LOOKUP_CODE;
		   lines_tab(k).REQUESTER_ID                   := tab_lines_table(j).REQUESTER_ID                  ;
		   lines_tab(k).DESCRIPTION                    := tab_lines_table(j).DESCRIPTION                   ;
		   lines_tab(k).LINE_SOURCE                    := 'IMPORTED'                                       ;
		   lines_tab(k).ORG_ID                         := tab_lines_table(j).ORG_ID                        ;
		   lines_tab(k).LINE_GROUP_NUMBER              := tab_lines_table(j).LINE_GROUP_NUMBER             ;
		   lines_tab(k).INVENTORY_ITEM_ID              := tab_lines_table(j).INVENTORY_ITEM_ID             ;
		   lines_tab(k).ITEM_DESCRIPTION               := tab_lines_table(j).ITEM_DESCRIPTION              ;
		   lines_tab(k).SERIAL_NUMBER                  := tab_lines_table(j).SERIAL_NUMBER                 ;
		   lines_tab(k).MANUFACTURER                   := tab_lines_table(j).MANUFACTURER                  ;
		   lines_tab(k).MODEL_NUMBER                   := tab_lines_table(j).MODEL_NUMBER                  ;
		   lines_tab(k).WARRANTY_NUMBER                := tab_lines_table(j).WARRANTY_NUMBER               ;
		   lines_tab(k).GENERATE_DISTS                 := tab_lines_table(j).GENERATE_DISTS                ;
		   --lines_tab(k).MATCH_TYPE                     := tab_lines_table(j).MATCH_TYPE                    ;
		   lines_tab(k).DISTRIBUTION_SET_ID            := tab_lines_table(j).DISTRIBUTION_SET_ID           ;
		   lines_tab(k).ACCOUNT_SEGMENT                := tab_lines_table(j).ACCOUNT_SEGMENT               ;
		   lines_tab(k).BALANCING_SEGMENT              := tab_lines_table(j).BALANCING_SEGMENT             ;
		   lines_tab(k).COST_CENTER_SEGMENT            := tab_lines_table(j).COST_CENTER_SEGMENT           ;
		   lines_tab(k).OVERLAY_DIST_CODE_CONCAT       := tab_lines_table(j).dist_code_concatenated      ;
		   lines_tab(k).DEFAULT_DIST_CCID              := tab_lines_table(j).dist_code_combination_id             ;
		   lines_tab(k).PRORATE_ACROSS_ALL_ITEMS       := tab_lines_table(j).prorate_across_flag      ;
		   lines_tab(k).ACCOUNTING_DATE                := tab_lines_table(j).ACCOUNTING_DATE               ;
		   lines_tab(k).PERIOD_NAME                    := tab_lines_table(j).PERIOD_NAME                   ;
		   lines_tab(k).DEFERRED_ACCTG_FLAG            := nvl(tab_lines_table(j).deferred_acctg_flag,'N')          ;
		   lines_tab(k).DEF_ACCTG_START_DATE           := tab_lines_table(j).DEF_ACCTG_START_DATE          ;
		   lines_tab(k).DEF_ACCTG_END_DATE             := tab_lines_table(j).DEF_ACCTG_END_DATE            ;
		   lines_tab(k).DEF_ACCTG_NUMBER_OF_PERIODS    := tab_lines_table(j).DEF_ACCTG_NUMBER_OF_PERIODS   ;
		   lines_tab(k).DEF_ACCTG_PERIOD_TYPE          := tab_lines_table(j).DEF_ACCTG_PERIOD_TYPE         ;
		   lines_tab(k).SET_OF_BOOKS_ID                := l_invoice_rec.SET_OF_BOOKS_ID               ;
		   lines_tab(k).AMOUNT                         := tab_lines_table(j).AMOUNT                        ;
		   lines_tab(k).BASE_AMOUNT                    := tab_lines_table(j).BASE_AMOUNT                   ;
		   lines_tab(k).ROUNDING_AMT                   := NULL                ;
		   lines_tab(k).QUANTITY_INVOICED              := tab_lines_table(j).QUANTITY_INVOICED             ;
		   lines_tab(k).UNIT_MEAS_LOOKUP_CODE          := tab_lines_table(j).unit_of_meas_lookup_code         ;
		   lines_tab(k).UNIT_PRICE                     := tab_lines_table(j).UNIT_PRICE                    ;
		   lines_tab(k).WFAPPROVAL_STATUS              := tab_lines_table(j).WFAPPROVAL_STATUS             ;
		   lines_tab(k).USSGL_TRANSACTION_CODE         := NULL           ;
		   lines_tab(k).DISCARDED_FLAG                 := 'N'                ;
		   lines_tab(k).ORIGINAL_AMOUNT                := NULL           ;
		   lines_tab(k).ORIGINAL_BASE_AMOUNT           := NULL           ;
		   lines_tab(k).ORIGINAL_ROUNDING_AMT          := NULL           ;
		   lines_tab(k).CANCELLED_FLAG                 := 'N'                ;
		   lines_tab(k).INCOME_TAX_REGION              := tab_lines_table(j).INCOME_TAX_REGION             ;
		   lines_tab(k).TYPE_1099                      := tab_lines_table(j).TYPE_1099                     ;
		   lines_tab(k).STAT_AMOUNT                    := tab_lines_table(j).STAT_AMOUNT                   ;
		   lines_tab(k).PREPAY_INVOICE_ID              := NULL            ;
		   lines_tab(k).PREPAY_LINE_NUMBER             := NULL           ;
		   lines_tab(k).INVOICE_INCLUDES_PREPAY_FLAG   := NULL  ;
		   lines_tab(k).CORRECTED_INV_ID               := tab_lines_table(j).CORRECTED_INV_ID              ;
		   lines_tab(k).CORRECTED_LINE_NUMBER          := tab_lines_table(j).price_correct_inv_line_num         ;
		   /*Bug 18601940 Start*/
                   lines_tab(k).PO_HEADER_ID                   :=  CASE
                                                                   WHEN lines_tab(k).match_type = 'OTHER_TO_RECEIPT'
                                                                   THEN l_po_header_id_fr
                                                                   ELSE tab_lines_table(j).PO_HEADER_ID
                                                                   END;
		   lines_tab(k).PO_LINE_ID                     :=  CASE
                                                                   WHEN lines_tab(k).match_type = 'OTHER_TO_RECEIPT'
                                                                   THEN l_po_line_id_fr
                                                                   ELSE tab_lines_table(j).PO_LINE_ID
                                                                   END;
		   lines_tab(k).PO_RELEASE_ID                  :=  CASE
                                                                   WHEN lines_tab(k).match_type = 'OTHER_TO_RECEIPT'
                                                                   THEN l_po_release_id_fr
                                                                   ELSE tab_lines_table(j).PO_RELEASE_ID
                                                                   END;
		   lines_tab(k).PO_LINE_LOCATION_ID            :=  CASE
                                                                   WHEN lines_tab(k).match_type = 'OTHER_TO_RECEIPT'
                                                                   THEN l_po_line_location_id_fr
                                                                   ELSE tab_lines_table(j).PO_LINE_LOCATION_ID
                                                                   END;
                  /*Bug 18601940 End*/
		   lines_tab(k).PO_DISTRIBUTION_ID             := tab_lines_table(j).PO_DISTRIBUTION_ID            ;
		   lines_tab(k).RCV_TRANSACTION_ID             := tab_lines_table(j).RCV_TRANSACTION_ID            ;
		   lines_tab(k).FINAL_MATCH_FLAG               := tab_lines_table(j).FINAL_MATCH_FLAG              ;
		   lines_tab(k).ASSETS_TRACKING_FLAG           := nvl(tab_lines_table(j).assets_tracking_flag, 'N')         ;
		   lines_tab(k).ASSET_BOOK_TYPE_CODE           := tab_lines_table(j).ASSET_BOOK_TYPE_CODE          ;
		   lines_tab(k).ASSET_CATEGORY_ID              := tab_lines_table(j).ASSET_CATEGORY_ID             ;
		   lines_tab(k).PROJECT_ID                     := tab_lines_table(j).PROJECT_ID                    ;
		   lines_tab(k).TASK_ID                        := tab_lines_table(j).TASK_ID                       ;
		   lines_tab(k).EXPENDITURE_TYPE               := tab_lines_table(j).EXPENDITURE_TYPE              ;
		   lines_tab(k).EXPENDITURE_ITEM_DATE          := tab_lines_table(j).EXPENDITURE_ITEM_DATE         ;
		   lines_tab(k).EXPENDITURE_ORGANIZATION_ID    := tab_lines_table(j).EXPENDITURE_ORGANIZATION_ID   ;
		   lines_tab(k).PA_QUANTITY                    := tab_lines_table(j).PA_QUANTITY                   ;
		   lines_tab(k).PA_CC_AR_INVOICE_ID            := tab_lines_table(j).PA_CC_AR_INVOICE_ID           ;
		   lines_tab(k).PA_CC_AR_INVOICE_LINE_NUM      := tab_lines_table(j).PA_CC_AR_INVOICE_LINE_NUM     ;
		   lines_tab(k).PA_CC_PROCESSED_CODE           := tab_lines_table(j).PA_CC_PROCESSED_CODE          ;
		   lines_tab(k).AWARD_ID                       := tab_lines_table(j).AWARD_ID                      ;
		   lines_tab(k).AWT_GROUP_ID                   := tab_lines_table(j).AWT_GROUP_ID                  ;
		   lines_tab(k).REFERENCE_1                    := tab_lines_table(j).REFERENCE_1                   ;
		   lines_tab(k).REFERENCE_2                    := tab_lines_table(j).REFERENCE_2                   ;
		   lines_tab(k).RECEIPT_VERIFIED_FLAG          := NULL         ;
		   lines_tab(k).RECEIPT_REQUIRED_FLAG          := NULL         ;
		   lines_tab(k).RECEIPT_MISSING_FLAG           := NULL        ;
		   lines_tab(k).JUSTIFICATION                  := tab_lines_table(j).JUSTIFICATION                 ;
		   lines_tab(k).EXPENSE_GROUP                  := tab_lines_table(j).EXPENSE_GROUP                 ;
		   lines_tab(k).START_EXPENSE_DATE             := tab_lines_table(j).EXPENSE_START_DATE            ;
		   lines_tab(k).END_EXPENSE_DATE               := tab_lines_table(j).EXPENSE_END_DATE              ;
		   lines_tab(k).RECEIPT_CURRENCY_CODE          := tab_lines_table(j).RECEIPT_CURRENCY_CODE         ;
		   lines_tab(k).RECEIPT_CONVERSION_RATE        := tab_lines_table(j).RECEIPT_CONVERSION_RATE       ;
		   lines_tab(k).RECEIPT_CURRENCY_AMOUNT        := tab_lines_table(j).RECEIPT_CURRENCY_AMOUNT       ;
		   lines_tab(k).DAILY_AMOUNT                   := NULL                  ;
		   lines_tab(k).WEB_PARAMETER_ID               := NULL             ;
		   lines_tab(k).ADJUSTMENT_REASON              := NULL             ;
		   lines_tab(k).MERCHANT_DOCUMENT_NUMBER       := tab_lines_table(j).MERCHANT_DOCUMENT_NUMBER      ;
		   lines_tab(k).MERCHANT_NAME                  := tab_lines_table(j).MERCHANT_NAME                 ;
		   lines_tab(k).MERCHANT_REFERENCE             := tab_lines_table(j).MERCHANT_REFERENCE            ;
		   lines_tab(k).MERCHANT_TAX_REG_NUMBER        := tab_lines_table(j).MERCHANT_TAX_REG_NUMBER       ;
		   lines_tab(k).MERCHANT_TAXPAYER_ID           := tab_lines_table(j).MERCHANT_TAXPAYER_ID          ;
		   lines_tab(k).COUNTRY_OF_SUPPLY              := tab_lines_table(j).COUNTRY_OF_SUPPLY             ;
		   lines_tab(k).CREDIT_CARD_TRX_ID             := tab_lines_table(j).CREDIT_CARD_TRX_ID            ;
		   lines_tab(k).COMPANY_PREPAID_INVOICE_ID     := tab_lines_table(j).COMPANY_PREPAID_INVOICE_ID    ;
		   lines_tab(k).CC_REVERSAL_FLAG               := tab_lines_table(j).CC_REVERSAL_FLAG              ;
		   /*Bug 14271140 Start*/
	           lines_tab(k).CREATION_DATE                  := nvl(tab_lines_table(j).CREATION_DATE,AP_IMPORT_INVOICES_PKG.g_inv_sysdate);
		   lines_tab(k).CREATED_BY                     := nvl(tab_lines_table(j).CREATED_BY,L_default_last_updated_by);
		   lines_tab(k).LAST_UPDATED_BY                := nvl(tab_lines_table(j).LAST_UPDATED_BY,L_default_last_updated_by);
		   lines_tab(k).LAST_UPDATE_DATE               := nvl(tab_lines_table(j).LAST_UPDATE_DATE,AP_IMPORT_INVOICES_PKG.g_inv_sysdate ) ;
		   lines_tab(k).LAST_UPDATE_LOGIN              := nvl(tab_lines_table(j).LAST_UPDATE_LOGIN,l_default_last_update_login)          ;
                   /*Bug 14271140 End*/
                   lines_tab(k).PROGRAM_APPLICATION_ID         := AP_IMPORT_INVOICES_PKG.g_program_application_id       ;
		   lines_tab(k).PROGRAM_ID                     := AP_IMPORT_INVOICES_PKG.g_program_id                    ;
		   lines_tab(k).PROGRAM_UPDATE_DATE            := AP_IMPORT_INVOICES_PKG.g_inv_sysdate          ;
		   lines_tab(k).REQUEST_ID                     := AP_IMPORT_INVOICES_PKG.g_conc_request_id                   ;
		   lines_tab(k).ATTRIBUTE_CATEGORY             := tab_lines_table(j).ATTRIBUTE_CATEGORY            ;
		   lines_tab(k).ATTRIBUTE1                     := tab_lines_table(j).ATTRIBUTE1                    ;
		   lines_tab(k).ATTRIBUTE2                     := tab_lines_table(j).ATTRIBUTE2                    ;
		   lines_tab(k).ATTRIBUTE3                     := tab_lines_table(j).ATTRIBUTE3                    ;
		   lines_tab(k).ATTRIBUTE4                     := tab_lines_table(j).ATTRIBUTE4                    ;
		   lines_tab(k).ATTRIBUTE5                     := tab_lines_table(j).ATTRIBUTE5                    ;
		   lines_tab(k).ATTRIBUTE6                     := tab_lines_table(j).ATTRIBUTE6                    ;
		   lines_tab(k).ATTRIBUTE7                     := tab_lines_table(j).ATTRIBUTE7                    ;
		   lines_tab(k).ATTRIBUTE8                     := tab_lines_table(j).ATTRIBUTE8                    ;
		   lines_tab(k).ATTRIBUTE9                     := tab_lines_table(j).ATTRIBUTE9                    ;
		   lines_tab(k).ATTRIBUTE10                    := tab_lines_table(j).ATTRIBUTE10                   ;
		   lines_tab(k).ATTRIBUTE11                    := tab_lines_table(j).ATTRIBUTE11                   ;
		   lines_tab(k).ATTRIBUTE12                    := tab_lines_table(j).ATTRIBUTE12                   ;
		   lines_tab(k).ATTRIBUTE13                    := tab_lines_table(j).ATTRIBUTE13                   ;
		   lines_tab(k).ATTRIBUTE14                    := tab_lines_table(j).ATTRIBUTE14                   ;
		   lines_tab(k).ATTRIBUTE15                    := tab_lines_table(j).ATTRIBUTE15                   ;
		   lines_tab(k).GLOBAL_ATTRIBUTE_CATEGORY      := tab_lines_table(j).GLOBAL_ATTRIBUTE_CATEGORY     ;
		   lines_tab(k).GLOBAL_ATTRIBUTE1              := tab_lines_table(j).GLOBAL_ATTRIBUTE1             ;
		   lines_tab(k).GLOBAL_ATTRIBUTE2              := tab_lines_table(j).GLOBAL_ATTRIBUTE2             ;
		   lines_tab(k).GLOBAL_ATTRIBUTE3              := tab_lines_table(j).GLOBAL_ATTRIBUTE3             ;
		   lines_tab(k).GLOBAL_ATTRIBUTE4              := tab_lines_table(j).GLOBAL_ATTRIBUTE4             ;
		   lines_tab(k).GLOBAL_ATTRIBUTE5              := tab_lines_table(j).GLOBAL_ATTRIBUTE5             ;
		   lines_tab(k).GLOBAL_ATTRIBUTE6              := tab_lines_table(j).GLOBAL_ATTRIBUTE6             ;
		   lines_tab(k).GLOBAL_ATTRIBUTE7              := tab_lines_table(j).GLOBAL_ATTRIBUTE7             ;
		   lines_tab(k).GLOBAL_ATTRIBUTE8              := tab_lines_table(j).GLOBAL_ATTRIBUTE8             ;
		   lines_tab(k).GLOBAL_ATTRIBUTE9              := tab_lines_table(j).GLOBAL_ATTRIBUTE9             ;
		   lines_tab(k).GLOBAL_ATTRIBUTE10             := tab_lines_table(j).GLOBAL_ATTRIBUTE10            ;
		   lines_tab(k).GLOBAL_ATTRIBUTE11             := tab_lines_table(j).GLOBAL_ATTRIBUTE11            ;
		   lines_tab(k).GLOBAL_ATTRIBUTE12             := tab_lines_table(j).GLOBAL_ATTRIBUTE12            ;
		   lines_tab(k).GLOBAL_ATTRIBUTE13             := tab_lines_table(j).GLOBAL_ATTRIBUTE13            ;
		   lines_tab(k).GLOBAL_ATTRIBUTE14             := tab_lines_table(j).GLOBAL_ATTRIBUTE14            ;
		   lines_tab(k).GLOBAL_ATTRIBUTE15             := tab_lines_table(j).GLOBAL_ATTRIBUTE15            ;
		   lines_tab(k).GLOBAL_ATTRIBUTE16             := tab_lines_table(j).GLOBAL_ATTRIBUTE16            ;
		   lines_tab(k).GLOBAL_ATTRIBUTE17             := tab_lines_table(j).GLOBAL_ATTRIBUTE17            ;
		   lines_tab(k).GLOBAL_ATTRIBUTE18             := tab_lines_table(j).GLOBAL_ATTRIBUTE18            ;
		   lines_tab(k).GLOBAL_ATTRIBUTE19             := tab_lines_table(j).GLOBAL_ATTRIBUTE19            ;
		   lines_tab(k).GLOBAL_ATTRIBUTE20             := tab_lines_table(j).GLOBAL_ATTRIBUTE20            ;
		   lines_tab(k).LINE_SELECTED_FOR_APPL_FLAG    := NULL           ;
		   lines_tab(k).PREPAY_APPL_REQUEST_ID         := NULL           ;
		   lines_tab(k).APPLICATION_ID                 := tab_lines_table(j).APPLICATION_ID                ;
		   lines_tab(k).PRODUCT_TABLE                  := tab_lines_table(j).PRODUCT_TABLE                 ;
		   lines_tab(k).REFERENCE_KEY1                 := tab_lines_table(j).REFERENCE_KEY1                ;
		   lines_tab(k).REFERENCE_KEY2                 := tab_lines_table(j).REFERENCE_KEY2                ;
		   lines_tab(k).REFERENCE_KEY3                 := tab_lines_table(j).REFERENCE_KEY3                ;
		   lines_tab(k).REFERENCE_KEY4                 := tab_lines_table(j).REFERENCE_KEY4                ;
		   lines_tab(k).REFERENCE_KEY5                 := tab_lines_table(j).REFERENCE_KEY5                ;
		   lines_tab(k).PURCHASING_CATEGORY_ID         := tab_lines_table(j).PURCHASING_CATEGORY_ID        ;
		   lines_tab(k).COST_FACTOR_ID                 := tab_lines_table(j).COST_FACTOR_ID                ;
		   lines_tab(k).CONTROL_AMOUNT                 := tab_lines_table(j).CONTROL_AMOUNT                ;
		   lines_tab(k).ASSESSABLE_VALUE               := tab_lines_table(j).ASSESSABLE_VALUE              ;
		   lines_tab(k).TOTAL_REC_TAX_AMOUNT           := NULL           ;
		   lines_tab(k).TOTAL_NREC_TAX_AMOUNT          := NULL           ;
		   lines_tab(k).TOTAL_REC_TAX_AMT_FUNCL_CURR   := NULL           ;
		   lines_tab(k).TOTAL_NREC_TAX_AMT_FUNCL_CURR  := NULL           ;

		    /* Bug#20195661
		      lines_tab(k).INCLUDED_TAX_AMOUNT            := NULL           ; */

		      IF( NVL(tab_lines_table(j).amount_includes_tax_flag,'N') in ('Y','A'))THEN
		         lines_tab(k).INCLUDED_TAX_AMOUNT            := 0;
		      ELSE
		         lines_tab(k).INCLUDED_TAX_AMOUNT            := NULL;
		      END IF;
		      --End 20195661

		   lines_tab(k).PRIMARY_INTENDED_USE           := tab_lines_table(j).PRIMARY_INTENDED_USE          ;
		   lines_tab(k).TAX_ALREADY_CALCULATED_FLAG    := NULL           ;
		   lines_tab(k).SHIP_TO_LOCATION_ID            := tab_lines_table(j).SHIP_TO_LOCATION_ID           ;
		   lines_tab(k).PRODUCT_TYPE                   := tab_lines_table(j).PRODUCT_TYPE                  ;
		   lines_tab(k).PRODUCT_CATEGORY               := tab_lines_table(j).PRODUCT_CATEGORY              ;
		   lines_tab(k).PRODUCT_FISC_CLASSIFICATION    := tab_lines_table(j).PRODUCT_FISC_CLASSIFICATION   ;
		   lines_tab(k).USER_DEFINED_FISC_CLASS        := tab_lines_table(j).USER_DEFINED_FISC_CLASS       ;
		   lines_tab(k).TRX_BUSINESS_CATEGORY          := tab_lines_table(j).TRX_BUSINESS_CATEGORY         ;
		   lines_tab(k).SUMMARY_TAX_LINE_ID            := NULL           ;
		   lines_tab(k).TAX_REGIME_CODE                := tab_lines_table(j).TAX_REGIME_CODE               ;
		   lines_tab(k).TAX                            := tab_lines_table(j).TAX                           ;
		   lines_tab(k).TAX_JURISDICTION_CODE          := tab_lines_table(j).TAX_JURISDICTION_CODE         ;
		   lines_tab(k).TAX_STATUS_CODE                := tab_lines_table(j).TAX_STATUS_CODE               ;
		   lines_tab(k).TAX_RATE_ID                    := tab_lines_table(j).TAX_RATE_ID                   ;
		   lines_tab(k).TAX_RATE_CODE                  := tab_lines_table(j).TAX_RATE_CODE                 ;
		   lines_tab(k).TAX_RATE                       := tab_lines_table(j).TAX_RATE                      ;
		   lines_tab(k).TAX_CODE_ID                    := NULL           ;
		   lines_tab(k).HISTORICAL_FLAG                := NULL           ;
		   lines_tab(k).TAX_CLASSIFICATION_CODE        := tab_lines_table(j).TAX_CLASSIFICATION_CODE       ;
		   lines_tab(k).SOURCE_APPLICATION_ID          := tab_lines_table(j).SOURCE_APPLICATION_ID         ;
		   lines_tab(k).SOURCE_EVENT_CLASS_CODE        := tab_lines_table(j).SOURCE_EVENT_CLASS_CODE       ;
		   lines_tab(k).SOURCE_ENTITY_CODE             := tab_lines_table(j).SOURCE_ENTITY_CODE            ;
		   lines_tab(k).SOURCE_TRX_ID                  := tab_lines_table(j).SOURCE_TRX_ID                 ;
		   lines_tab(k).SOURCE_LINE_ID                 := tab_lines_table(j).SOURCE_LINE_ID                ;
		   lines_tab(k).SOURCE_TRX_LEVEL_TYPE          := tab_lines_table(j).SOURCE_TRX_LEVEL_TYPE         ;
		   lines_tab(k).RETAINED_AMOUNT                := tab_lines_table(j).RETAINED_AMOUNT               ;
		   lines_tab(k).RETAINED_AMOUNT_REMAINING      := (-tab_lines_table(j).RETAINED_AMOUNT )    ;
		   lines_tab(k).RETAINED_INVOICE_ID            := NULL           ;
		   lines_tab(k).RETAINED_LINE_NUMBER           := NULL           ;
		   lines_tab(k).LINE_SELECTED_FOR_RELEASE_FLAG := NULL           ;
		   lines_tab(k).LINE_OWNER_ROLE                := NULL           ;
		   lines_tab(k).DISPUTABLE_FLAG                := NULL           ;
		   lines_tab(k).RCV_SHIPMENT_LINE_ID           := tab_lines_table(j).RCV_SHIPMENT_LINE_ID          ;
		   lines_tab(k).AIL_INVOICE_ID                 := NULL           ;
		   lines_tab(k).AIL_DISTRIBUTION_LINE_NUMBER   := NULL           ;
		   lines_tab(k).AIL_INVOICE_ID2                := NULL           ;
		   lines_tab(k).AIL_DISTRIBUTION_LINE_NUMBER2  := NULL           ;
		   lines_tab(k).AIL_INVOICE_ID3                := NULL           ;
		   lines_tab(k).AIL_DISTRIBUTION_LINE_NUMBER3  := NULL           ;
		   lines_tab(k).AIL_INVOICE_ID4                := NULL           ;
                   lines_tab(k).PAY_AWT_GROUP_ID               := tab_lines_table(j).PAY_AWT_GROUP_ID              ;

              /* Bug 23202633 : Rollback the codefix done for Bug 20645584 */

              debug_info := '(Import_invoice 13.5) Assign Lines Collection,Lines Loop 2 end';
               IF (AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y') THEN
                   AP_IMPORT_UTILITIES_PKG.Print(
                   AP_IMPORT_INVOICES_PKG.g_debug_switch, debug_info);
               END IF;

		   k := k+1;




  IF (l_temp_line_status = 'N') THEN
       l_current_invoice_status := l_temp_line_status;
  END IF;

  EXCEPTION
  WHEN OTHERS THEN
    IF (AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y') then
     AP_IMPORT_UTILITIES_PKG.Print(AP_IMPORT_INVOICES_PKG.g_debug_switch,
                                   debug_info);
    END IF;

    IF (SQLCODE < 0) then
      IF (AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y') then
       AP_IMPORT_UTILITIES_PKG.Print(AP_IMPORT_INVOICES_PKG.g_debug_switch,
                                     SQLERRM);
      END IF;
    END IF;

    l_current_invoice_status := 'N';

  END;
  /*End - bug 18740778 */
  END IF;
  END LOOP;

   /*Start - bug 18740778 */
   IF (AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y') then
        AP_IMPORT_UTILITIES_PKG.Print(AP_IMPORT_INVOICES_PKG.g_debug_switch,
          'Before Call to sequential numbering------------------> l_current_invoice_status = '|| l_current_invoice_status);
   END IF;


     IF  l_current_invoice_status = 'N' THEN
     l_invoice_status := 'N';
     END IF;
       /*End - bug 18740778 */

         IF p_skip_validation = 'Y' then
            SAVEPOINT BEFORE_INVOICE_INSERT;
         END IF;/* bug 20553505 */

         savepoint start_import_invoice; /* bug 20553505 */


    	   /* Bug 21627585 Start */
	   IF AP_IMPORT_INVOICES_PKG.g_source <> 'PPA' THEN
		if AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y' then
                AP_IMPORT_UTILITIES_PKG.Print(AP_IMPORT_INVOICES_PKG.g_debug_switch, 'Check Prepayment Info at invoice import'||
	                     current_calling_sequence);
                end if;

		IF (AP_IMPORT_VALIDATION_PKG.v_check_prepay_info(
                  l_invoice_rec,                                       -- IN OUT
                  l_get_info_rec.p_base_currency_code,                 -- IN
                  l_prepay_period_name,                                -- IN OUT
		  l_prepay_invoice_id,             		       -- OUT
		  l_prepay_case_name,				       -- OUT
                  p_conc_request_id,                                   -- IN
                  l_default_last_updated_by,                           -- IN
                  l_default_last_update_login,                         -- IN
                  p_current_invoice_status   => l_invoice_status,      -- IN OUT
                  p_calling_sequence         => current_calling_sequence)
                  <> TRUE ) THEN
			IF (AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y') then
                AP_IMPORT_UTILITIES_PKG.Print(AP_IMPORT_INVOICES_PKG.g_debug_switch,
                  'v_check_prepay_info<-' ||current_calling_sequence);
            END IF;
				Raise import_invoice_failure;
	    END IF; -- v-check-prepay
	   END IF;  --source <> PPA
	   /* Bug 21627585 End */

        --BUG 21627585 starts
        l_invoice_rec.PREPAY_PERIOD_NAME := l_prepay_period_name;
        l_invoice_rec.PREPAY_INV_ID := l_prepay_invoice_id;
        l_invoice_rec.PREPAY_CASE_NAME := l_prepay_case_name;
        --bug 21627585 ends


         IF (l_invoice_status = 'Y') THEN
            ------------------------------------
            -- Step 14
            -- Call Sequential Numbering Routine
            ------------------------------------
            debug_info := '(Import_invoice 14) Get Doc Sequence';
            IF AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y' THEN
                AP_IMPORT_UTILITIES_PKG.Print(
                  AP_IMPORT_INVOICES_PKG.g_debug_switch,debug_info);
            END IF;

            AP_IMPORT_UTILITIES_PKG.Print(
              AP_IMPORT_INVOICES_PKG.g_debug_switch, 'SOBID is :'||l_invoice_rec.set_of_books_id);

            IF (AP_IMPORT_UTILITIES_PKG.get_doc_sequence (
                l_invoice_rec,                       -- IN OUT
                /*l_inv_doc_cat_override,            -- IN
                l_set_of_books_id,                   -- IN
                l_sequence_numbering,                -- IN  */ --bug 15862708
                NVL(AP_IMPORT_INVOICES_PKG.tab_get_info_rec(l_invoice_rec.org_id).p_inv_doc_cat_override,'N'), -- IN
                AP_IMPORT_INVOICES_PKG.tab_get_info_rec(l_invoice_rec.org_id).p_set_of_books_id,               -- IN
                AP_IMPORT_INVOICES_PKG.tab_get_info_rec(l_invoice_rec.org_id).p_sequence_numbering,            -- IN
                l_default_last_updated_by,           -- IN
                l_default_last_update_login,         -- IN
                l_seqval,                            -- OUT NOCOPY
                l_dbseqnm,                           -- OUT NOCOPY
                l_dbseqid,                           -- OUT NOCOPY
                l_invoice_status,                    -- OUT NOCOPY
                current_calling_sequence)<> TRUE) THEN

              IF AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y'  THEN
                AP_IMPORT_UTILITIES_PKG.Print(
                  AP_IMPORT_INVOICES_PKG.g_debug_switch,
                    'get_doc_sequence<-'||current_calling_sequence);
              END IF;
              Raise import_invoice_failure;
            END IF;

            -- show output values (only IF debug_switch = 'Y')

            IF AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y' THEN
               AP_IMPORT_UTILITIES_PKG.Print(
                 AP_IMPORT_INVOICES_PKG.g_debug_switch,
                    '------------------> l_invoice_status = '|| l_invoice_status
                    ||' l_seqval =  '||to_char(l_seqval)
                    ||' l_dbseqnm = '||l_dbseqnm
                    ||' l_dbseqid = '||to_char(l_dbseqid));
            END IF;
          END IF;  -- Invoice Status = 'Y'before get_doc_sequence

          ---------------------------------------------------------------
          -- Step 15 Process invoice AND lines IF l_invoice_status is 'Y'
          --          or skip these steps
          ----------------------------------------------------------------
          IF (l_invoice_status = 'Y') THEN

            -----------------------------------------------------
            -- Step 15.1a
            -- Get some required fields for creating invoices
            --  most of them are from po_vendor_sites
            -----------------------------------------------------
            debug_info := '(Import_invoice 15.1a) Call get_invoice_info';
            IF AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y' THEN
              AP_IMPORT_UTILITIES_PKG.Print(
                AP_IMPORT_INVOICES_PKG.g_debug_switch,debug_info);
            END IF;

            IF (AP_IMPORT_UTILITIES_PKG.get_invoice_info(
                    l_invoice_rec,               --  IN OUT NOCOPY
                    l_default_last_updated_by,   --  IN
                    l_default_last_update_login, --  IN
                    l_pay_curr_invoice_amount,   --  OUT NOCOPY
                    l_payment_priority,          --  OUT NOCOPY
                    l_invoice_amount_limit,      --  OUT NOCOPY
                    l_hold_future_payments_flag, --  OUT NOCOPY
                    l_supplier_hold_reason,      --  OUT NOCOPY
                    l_exclude_freight_from_disc, --  OUT NOCOPY /* bug 4931755 */
                    current_calling_sequence ) <> TRUE) THEN
              IF AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y' THEN
                AP_IMPORT_UTILITIES_PKG.Print(
                  AP_IMPORT_INVOICES_PKG.g_debug_switch,
                    'get_invoice_info<-'||current_calling_sequence);
              END IF;
              Raise import_invoice_failure;

            END IF;

            -- show output values (only IF debug_switch = 'Y')

            IF AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y'  THEN
              AP_IMPORT_UTILITIES_PKG.Print(AP_IMPORT_INVOICES_PKG.g_debug_switch,
               '------------------> l_pay_curr_invoice_amount  = '
              ||to_char(l_pay_curr_invoice_amount)
              ||' l_payment_priority  = '         ||to_char(l_payment_priority)
              ||' l_invoice_amount_limit  = '     ||to_char(l_invoice_amount_limit)
              ||' l_hold_future_payments_flag  = '||l_hold_future_payments_flag
              ||' l_supplier_hold_reason  = '     ||l_supplier_hold_reason );
            END IF;



              -- add additional checks for Bug 13552761 Project
              -- The function v_execute_general_check performs additional validation if
              -- skip_validation = Y .

          IF p_skip_validation = 'Y' THEN
             debug_info := '(Import_invoice 15.1.1) Execute General Checks:'
||p_skip_validation;
            IF AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y' THEN
                AP_IMPORT_UTILITIES_PKG.Print(
                  AP_IMPORT_INVOICES_PKG.g_debug_switch,debug_info);
            END IF;

            IF (AP_IMPORT_VALIDATION_PKG.v_execute_general_checks(
                l_invoice_rec ,
                l_default_last_updated_by,
                l_default_last_update_login,
                l_invoice_amount_limit,
                l_hold_future_payments_flag ,
                p_skip_validation,
                l_invoice_status ,
                current_calling_sequence) <> TRUE) THEN

              IF AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y'  THEN
                AP_IMPORT_UTILITIES_PKG.Print(
                  AP_IMPORT_INVOICES_PKG.g_debug_switch,
                    'v_execute_general_checks<-'||current_calling_sequence);
              END IF;
              l_invoice_status := 'N';
              Raise import_invoice_failure;
            END IF;
         END IF;   --p_skip_validation


-- Bug 7588730: Start: Uncommenting the code which is required to initiliaze GDF for JG.
-- Bug 4014019: Commenting the call to jg_globe_flex_val due to build issues.

            -----------------------------------------------------
            -- Step 15.1b
            -- Update global_context_code with the right
            -- value corresponding to flexfield JG_AP_INVOICES
            -----------------------------------------------------
            debug_info := '(Import_invoice 15.1b) Update global context code';
            IF AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y' THEN
              AP_IMPORT_UTILITIES_PKG.Print(
                AP_IMPORT_INVOICES_PKG.g_debug_switch,debug_info);
            END IF;

            -- > IN   global context code in interface table
            -- > OUT NOCOPY  global context code in base table


    IF ( jg_globe_flex_val.reassign_context_code(
                    l_invoice_rec.global_attribute_category) <> TRUE) THEN
              --Bug8876668
		jg_globe_flex_val.reject_invalid_context_code(
		        'APXIIMPT',
		        AP_IMPORT_INVOICES_PKG.g_invoices_table,
                l_invoice_rec.invoice_id,
                l_default_last_updated_by,
                l_default_last_update_login,
		        l_invoice_rec.global_attribute_category,
		        l_reject_status_code,
                current_calling_sequence);

		   IF (l_reject_status_code <>  'Y') THEN
		    IF AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y' THEN
				AP_IMPORT_UTILITIES_PKG.Print(
	                        AP_IMPORT_INVOICES_PKG.g_debug_switch,
		                'reassign_context_code<-'||current_calling_sequence);
		    END IF;
        Raise import_invoice_failure;
		   END IF;
		 --End of Bug8876668
     END IF;

-- Bug 7588730: End: Uncommenting the code which is required to initiliaze GDF for JG.

            ----------------------------------------------------------
            -- Step 15.2
            -- Insert record INTO ap_invoices
            ----------------------------------------------------------

            --bug13552761, savepoint to rollback to if
            -- create distribution or create_event fails
            /* IF p_skip_validation = 'Y' then
                 SAVEPOINT BEFORE_INVOICE_INSERT;
             END IF;*/ /* commented - bug 20553505*/



            debug_info := '(Import_invoice 15.2) Insert record INTO ap_invoices';
            IF AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y' THEN
              AP_IMPORT_UTILITIES_PKG.Print(
                AP_IMPORT_INVOICES_PKG.g_debug_switch, debug_info);
            END IF;

	    --savepoint start_import_invoice;              --bug19424845, created save point -- commented - bug 20553505 moved before the call to get_doc_sequence

            -- Payment Request: Added p_needs_invoice_approval for payment requests
            IF (AP_IMPORT_UTILITIES_PKG.insert_ap_invoices(
                    l_invoice_rec,                 --  IN OUT
                    l_base_invoice_id,             --  OUT NOCOPY
                    --l_set_of_books_id,           --  IN  --bug 15862708
                    AP_IMPORT_INVOICES_PKG.tab_get_info_rec(l_invoice_rec.org_id).p_set_of_books_id,  --  IN
                    l_dbseqid,                   --  IN
                    l_seqval,                    --  IN
                    l_batch_id,                  --  IN
                    l_pay_curr_invoice_amount,   --  IN
                    --l_approval_workflow_flag,  --  IN  --bug 15862708
                    AP_IMPORT_INVOICES_PKG.tab_get_info_rec(l_invoice_rec.org_id).p_approval_workflow_flag, --  IN
                    p_needs_invoice_approval,
		            /*l_add_days_settlement_date,   --  IN --bug 4930111
                    l_disc_is_inv_less_tax_flag,  --    IN --bug 4931755    */ --bug 15862708
		            AP_IMPORT_INVOICES_PKG.tab_get_info_rec(l_invoice_rec.org_id).p_add_days_settlement_date,   --  IN --bug 4930111
                    AP_IMPORT_INVOICES_PKG.tab_get_info_rec(l_invoice_rec.org_id).p_disc_is_inv_less_tax_flag,  --  IN --bug 4931755
                    l_exclude_freight_from_disc,  --  IN --bug 4931755
                    current_calling_sequence) <> TRUE) THEN
              IF AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y' THEN
                AP_IMPORT_UTILITIES_PKG.Print(
                  AP_IMPORT_INVOICES_PKG.g_debug_switch,
                    '<-'||current_calling_sequence);
              END IF;

              Raise import_invoice_failure;
            END IF;

            -- Set counter for created invoices
            l_valid_invoices_count := l_valid_invoices_count +1;
            l_invoices_created := l_invoices_created +1;     --bug 14530013
            l_total_invoice_amount := l_total_invoice_amount +
                          NVL(l_invoice_rec.no_xrate_base_amount,
                              l_invoice_rec.invoice_amount);
            l_actual_invoice_total := l_actual_invoice_total +
                          l_invoice_rec.invoice_amount;

            g_invoice_id := l_base_invoice_id;

            IF AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y'  THEN
              AP_IMPORT_UTILITIES_PKG.Print(
                AP_IMPORT_INVOICES_PKG.g_debug_switch,
                  '------------------> l_base_invoice_id = '
                  || to_char(l_base_invoice_id)
                  ||' l_valid_invoices_count = '||to_char(l_valid_invoices_count));
            END IF;

            ---------------------------------------------------------------
            -- Step 15.3: Call AP_CREATE_PAY_SCHEDS_PKG.AP_Create_From_Terms
            -- Insert payment schedules FROM term
            --Bug 22284972 Only create payment schedules here if there is
            --prepayment application
            ---------------------------------------------------------------

            --Bug 22284972 Added IF condition
            --Only create payment schedules if prepayment is to be applied.
            /*Bug27279191 - Bug26978455 - Modified IF condition and added below query
              to verify if prepayment matched to complex PO with advances exists
              Need to consider such cases for correct payment_status_flag */
            SELECT count(1)
              INTO l_complex_prep
              FROM ap_invoices_interface xai
                 , ap_invoice_lines_interface xail
                 , po_distributions_all pod
             WHERE xai.invoice_id = l_invoice_rec.invoice_id
               AND xai.invoice_type_lookup_code <> 'PREPAYMENT'
               AND xail.invoice_id = xai.invoice_id
               AND xail.line_type_lookup_code = 'ITEM'
               AND xail.po_header_id IS NOT NULL
               AND pod.po_header_id = xail.po_header_id
               AND pod.distribution_type = 'PREPAYMENT' ;

            IF( (l_invoice_rec.prepay_num IS NOT NULL) OR (l_invoice_rec.prepay_apply_amount IS NOT NULL) OR (l_complex_prep <> 0))  THEN /* Bug 24652227 */ /*Bug27279191 - Bug26978455*/

                debug_info := '(Import_invoice 15.3) Create Payment Schedules';
                IF AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y' THEN
                AP_IMPORT_UTILITIES_PKG.Print(
                    AP_IMPORT_INVOICES_PKG.g_debug_switch, debug_info);
                END IF;

                AP_CREATE_PAY_SCHEDS_PKG.Create_payment_schedules(
                   p_invoice_id               =>l_base_invoice_id,
                   p_terms_id                 =>l_invoice_rec.terms_id,
                   p_last_updated_by          =>l_invoice_rec.last_updated_by,
                   p_created_by               =>l_invoice_rec.created_by,
                   p_payment_priority         =>l_payment_priority,
                   p_batch_id                 =>l_batch_id,
                   p_terms_date               =>l_invoice_rec.terms_date,
                   p_invoice_amount           =>l_invoice_rec.invoice_amount,
                   p_pay_curr_invoice_amount  =>l_pay_curr_invoice_amount,
                   p_payment_cross_rate       =>l_invoice_rec.payment_cross_rate,
                   p_amount_for_discount      =>l_invoice_rec.amount_applicable_to_discount,
                   p_payment_method           =>l_invoice_rec.payment_method_code,
                   p_invoice_currency         =>l_invoice_rec.invoice_currency_code,
                   p_payment_currency         =>l_invoice_rec.payment_currency_code,
                   p_calling_sequence         =>current_calling_sequence);

            END IF;


            -------------------------------------------------------------
            -- Step 15.4: Insert holds for this invoice.
            --  There are 2 holds FROM supplier site AND 1 hold FROM input
            --  parameter.
            -------------------------------------------------------------
            debug_info := '(Import_invoice 15.4) Insert holds for this invoice';
            IF AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y' THEN
              AP_IMPORT_UTILITIES_PKG.Print(
                AP_IMPORT_INVOICES_PKG.g_debug_switch,debug_info);
            END IF;

            IF (AP_IMPORT_UTILITIES_PKG.insert_holds(
                    l_base_invoice_id,
                    p_hold_code,
                    p_hold_reason,
                    l_hold_future_payments_flag,
                    l_supplier_hold_reason,
                    l_invoice_amount_limit,
                    /*bug fix:3022381 Added the NVL condition*/
                    nvl(l_invoice_rec.no_xrate_base_amount,   -- Bug 4692091. Added ap_round_currency
		            ap_utilities_pkg.ap_round_currency(
                         l_invoice_rec.invoice_amount*nvl(l_invoice_rec.exchange_rate,1),
                    l_invoice_rec.invoice_currency_code)),
                    l_invoice_rec.last_updated_by,
                    current_calling_sequence ) <> TRUE) THEN

              IF AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y' THEN
                AP_IMPORT_UTILITIES_PKG.Print(
                  AP_IMPORT_INVOICES_PKG.g_debug_switch,'<-'||
                  current_calling_sequence);
              END IF;
              Raise import_invoice_failure;
            END IF;

            --------------------------------------------------------------
            -- Step 15.5:
            -- Create invoice lines
            --------------------------------------------------------------
            debug_info := '(Import_invoice 15.5) Create invoice lines';
            IF AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y' THEN
              AP_IMPORT_UTILITIES_PKG.Print(
                AP_IMPORT_INVOICES_PKG.g_debug_switch,debug_info);
            END IF;


            AP_IMPORT_UTILITIES_PKG.Print(
              AP_IMPORT_INVOICES_PKG.g_debug_switch, 'SOBID is :'||l_invoice_rec.set_of_books_id);

            debug_info := '(Import_invoice 15.5) Create invoice lines '||lines_tab.count;
            IF AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y' THEN
              AP_IMPORT_UTILITIES_PKG.Print(
                AP_IMPORT_INVOICES_PKG.g_debug_switch,debug_info);
            END IF;

            IF (AP_IMPORT_UTILITIES_PKG.create_lines(
                    l_batch_id,
                    l_base_invoice_id,
                    lines_tab,    --bug 15862708
                    /*l_base_currency_code,
                    l_set_of_books_id,
                    l_approval_workflow_flag,  */  --bug 15862708
                    AP_IMPORT_INVOICES_PKG.tab_get_info_rec(l_invoice_rec.org_id).p_base_currency_code,
                    AP_IMPORT_INVOICES_PKG.tab_get_info_rec(l_invoice_rec.org_id).p_set_of_books_id,
                    AP_IMPORT_INVOICES_PKG.tab_get_info_rec(l_invoice_rec.org_id).p_approval_workflow_flag,
		    l_invoice_rec.tax_only_flag,
		    l_invoice_rec.tax_only_rcv_matched_flag,
                    l_default_last_updated_by,
                    l_default_last_update_login,
                    current_calling_sequence,
                    l_errcode /*Added for Bug 23202633*/ ) <> TRUE) THEN

              IF AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y' THEN
                AP_IMPORT_UTILITIES_PKG.Print(
                  AP_IMPORT_INVOICES_PKG.g_debug_switch,
                    'create_lines<-'||current_calling_sequence);
                 --Raise import_invoice_failure;				--bug19424845, commented, because raise should be outside this IF condition
              END IF;

	      --bug19424845, added below code
	      rollback to savepoint start_import_invoice;

           --Bug 23202633
	      IF (AP_IMPORT_UTILITIES_PKG.insert_rejections
                		( AP_IMPORT_INVOICES_PKG.g_invoices_table
                                , l_invoice_rec.invoice_id
                                , NVL(l_errcode, 'UNEXPECTED IMPORT ERROR')
                                , l_default_last_updated_by
                                , l_default_last_update_login
                                , current_calling_sequence) <>  TRUE) THEN

    			IF (AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y') THEN
       			AP_IMPORT_UTILITIES_PKG.Print(
               		AP_IMPORT_INVOICES_PKG.g_debug_switch,
               		'insert_rejections<- '||current_calling_sequence);
      			END IF;

       		Raise import_invoice_failure;
       	      END IF; --Insert rejections

         /*Bug30186918 - start*/
         IF (AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y') THEN
             AP_IMPORT_UTILITIES_PKG.Print(AP_IMPORT_INVOICES_PKG.g_debug_switch,'After line rejection');
         END IF;
         l_valid_invoices_count := l_valid_invoices_count - 1 ;
         l_actual_invoice_total := l_actual_invoice_total - l_invoice_rec.invoice_amount ;
         /*Bug30186918 - end*/
    	 Raise import_invoice_failure;
        END IF;

            --------------------------------------------------------------
            -- Step 15.6:
            -- Execute the Argentine/Colombian defaulting procedure
            --------------------------------------------------------------
            debug_info := '(Import_invoice 15.6) Execute the '||
                          'Argentine/Colombian defaulting procedure';
            IF AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y' THEN
              AP_IMPORT_UTILITIES_PKG.Print(
                AP_IMPORT_INVOICES_PKG.g_debug_switch,debug_info);
            END IF;

	    --Bugfix:4674229
            DECLARE
              l_awt_success   Varchar2(1000);
            BEGIN
              AP_EXTENDED_WITHHOLDING_PKG.Ap_Ext_Withholding_Default(
                   P_Invoice_Id => l_base_invoice_id,
		           P_Inv_Line_Num => NULL,
		           P_Inv_Dist_Id  => NULL,
		           P_calling_module => 'IMPORT',
		           P_Parent_Dist_Id => NULL,
                   P_Awt_Success => l_awt_success);
              IF (l_awt_success <> 'SUCCESS') THEN
                IF AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y' THEN
                  AP_IMPORT_UTILITIES_PKG.Print(
                    AP_IMPORT_INVOICES_PKG.g_debug_switch,
                    'ap_ext_withholding_default<-'||current_calling_sequence);
                END IF;
                Raise import_invoice_failure;
              END IF;
            END;

         --------------------------------------------------------------
            -- Step 15.6.b:
            -- Create Distributions and accounting event
            -- ONLY if skip validation is Y
            -- Added for bug 13552761
            --------------------------------------------------------------
             IF p_skip_validation = 'Y' then
             debug_info := '(Import_invoice 15.6.b.1)Generate invoice'||
'distributions';

                /*Bug27211509 start*/
            IF AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y' THEN
              AP_IMPORT_UTILITIES_PKG.Print(
                AP_IMPORT_INVOICES_PKG.g_debug_switch,debug_info);
            END IF;

                SELECT COUNT(*)
                  INTO l_count
                  FROM ap_invoice_lines_interface
                 WHERE invoice_id = l_invoice_rec.invoice_id
                   AND DISTRIBUTION_SET_ID IS NULL
                   AND DISTRIBUTION_SET_NAME IS NULL ;

                IF (l_count = 0) THEN

                    debug_info := 'Dist set provided';
                    IF AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y' THEN
                    AP_IMPORT_UTILITIES_PKG.Print(
                        AP_IMPORT_INVOICES_PKG.g_debug_switch,debug_info);
                    END IF;

                 IF AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y' THEN
                     AP_IMPORT_UTILITIES_PKG.Print(
                        AP_IMPORT_INVOICES_PKG.g_debug_switch,
                           'create_distributions<-'||current_calling_sequence);
                 END IF;


                 IF (AP_IMPORT_UTILITIES_PKG.create_distributions(
                                          lines_tab,
                                          l_default_last_updated_by,
                                          l_default_last_update_login,
                                          current_calling_sequence,
                                          l_errcode /*Bug30186918*/) <> TRUE)
                      THEN

                        rollback to BEFORE_INVOICE_INSERT;
                        /*Bug30186918 - start - adding rejection on dist insert failure*/
                        IF (AP_IMPORT_UTILITIES_PKG.insert_rejections(
                                  AP_IMPORT_INVOICES_PKG.g_invoices_table
                                , l_invoice_rec.invoice_id
                                , NVL(l_errcode, 'UNEXPECTED IMPORT ERROR')
                                , l_default_last_updated_by
                                , l_default_last_update_login
                                , current_calling_sequence) <>  TRUE) THEN

                            IF (AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y') THEN

                               AP_IMPORT_UTILITIES_PKG.Print(
                                                AP_IMPORT_INVOICES_PKG.g_debug_switch,
                                                'insert_rejections<- '||current_calling_sequence);
                            END IF;

                            Raise import_invoice_failure;

                        END IF; --Insert rejections
                        IF (AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y') THEN
                            AP_IMPORT_UTILITIES_PKG.Print(AP_IMPORT_INVOICES_PKG.g_debug_switch,'After Dist Rejection from create_distributions');
                        END IF;
                        l_valid_invoices_count := l_valid_invoices_count - 1 ;
                        l_actual_invoice_total := l_actual_invoice_total - l_invoice_rec.invoice_amount ;
                        /*Bug30186918 - end*/
                        Raise import_invoice_failure;
               	 END IF;

                 -- validate the distributions created
                 Update ap_invoice_distributions
                 set match_status_flag = 'A'
                 where invoice_id = l_base_invoice_id;

                ELSE --l_count = 0

                    debug_info := 'Dist CCID provided';
                    IF AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y' THEN
                    AP_IMPORT_UTILITIES_PKG.Print(
                        AP_IMPORT_INVOICES_PKG.g_debug_switch,debug_info);
                    END IF;

                    IF AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y' THEN
                        AP_IMPORT_UTILITIES_PKG.Print(
                            AP_IMPORT_INVOICES_PKG.g_debug_switch,
                            'create_dist_from_line<-'||current_calling_sequence);
                    END IF;


                    IF (AP_IMPORT_UTILITIES_PKG.create_dist_from_line(
                                            lines_tab,
                                            l_default_last_updated_by,
                                            l_default_last_update_login,
                                            current_calling_sequence,
                                            l_errcode /*Bug30186918*/) <> TRUE)
                        THEN

                        rollback to BEFORE_INVOICE_INSERT;
                        /*Bug30186918 - start - adding rejection on dist insert failure*/
                        IF (AP_IMPORT_UTILITIES_PKG.insert_rejections(
                                  AP_IMPORT_INVOICES_PKG.g_invoices_table
                                , l_invoice_rec.invoice_id
                                , NVL(l_errcode, 'UNEXPECTED IMPORT ERROR')
                                , l_default_last_updated_by
                                , l_default_last_update_login
                                , current_calling_sequence) <>  TRUE) THEN

                            IF (AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y') THEN

                               AP_IMPORT_UTILITIES_PKG.Print(
                                                AP_IMPORT_INVOICES_PKG.g_debug_switch,
                                                'insert_rejections<- '||current_calling_sequence);
                            END IF;

                            Raise import_invoice_failure;

                        END IF; --Insert rejections
                        IF (AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y') THEN
                            AP_IMPORT_UTILITIES_PKG.Print(AP_IMPORT_INVOICES_PKG.g_debug_switch,'After Dist Rejection from create_dist_from_line');
                        END IF;
                        l_valid_invoices_count := l_valid_invoices_count - 1 ;
                        l_actual_invoice_total := l_actual_invoice_total - l_invoice_rec.invoice_amount ;
                        /*Bug30186918 - end*/
                        Raise import_invoice_failure;
                    END IF;

                    -- validate the distributions created
                    Update ap_invoice_distributions
                    set match_status_flag = 'A'
                    where invoice_id = l_base_invoice_id;


                END IF ; /*Bug27211509 end*/


             debug_info := '(Import_invoice 15.6.b.2)Generate accounting events';
                 IF AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y' THEN
                     AP_IMPORT_UTILITIES_PKG.Print(
                        AP_IMPORT_INVOICES_PKG.g_debug_switch,
                           'AP_Accounting_Events_Pkg.Create_Events<-'||current_calling_sequence);
                 END IF;

                 BEGIN
                     AP_Accounting_Events_Pkg.Create_Events
                             (p_event_type => 'INVOICES',
                              p_doc_type => 'INVOICES',
                              p_doc_id => l_base_invoice_id,
                              p_accounting_date => NULL,
                              p_accounting_event_id => l_accounting_event_id,
                              p_checkrun_name => NULL,
                              p_calling_sequence => current_calling_sequence);
                 EXCEPTION
                    WHEN OTHERS THEN
                     IF (SQLCODE < 0) THEN
                       IF (AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y') THEN
                         AP_IMPORT_UTILITIES_PKG.Print(
                            AP_IMPORT_INVOICES_PKG.g_debug_switch, SQLERRM);
                       END IF;
                     END IF;

                     -- Reset match status flag on distributions created.
                     -- To ensure invoice is validated again to create event
                     Update ap_invoice_distributions
                     set match_status_flag = null
                     where invoice_id = l_base_invoice_id;

                     rollback to BEFORE_INVOICE_INSERT;
                     Raise import_invoice_failure;

                 END;

             END IF;    --skip_validation


             --End of additions for bug13552761

            --------------------------------------------------------------
            -- Step 15.7:
            -- If the user intention is to import TAX, eTax will be call to
            -- import the lines previous to any prepayment application.
            -- If the user intention is calculate and there is a prepayment
            -- application tax will be calculated during the prepayment
            -- application for the whole invoice.   If there is no prepayment
            -- application, eTax will be called to calculate.
            --------------------------------------------------------------
            --bug 13552761, if p_skip_validation = Y, then we do not want to
            --call any of tax calls.

         IF p_skip_validation = 'N' THEN

             debug_info := '(Import_invoice 15.7) Call import before any prepayment '||
                          'application if the user intention is to import TAX';

            IF AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y' THEN
              AP_IMPORT_UTILITIES_PKG.Print(
                AP_IMPORT_INVOICES_PKG.g_debug_switch,debug_info);
            END IF;


            IF ( l_invoice_rec.calc_tax_during_import_flag = 'N') THEN
              --------------------------------------------------------------
              -- Step 15.7a. Call import document with tax.
              -- If it is a tax only invoice and has a receipt matched tax
              -- line, call calculate instead of import and call determine
              -- recovery right after because tax-only lines had been created
              --------------------------------------------------------------
              debug_info := '(Import_invoice 15.7a) User intention is to import TAX';

              IF AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y' THEN
                AP_IMPORT_UTILITIES_PKG.Print(
                  AP_IMPORT_INVOICES_PKG.g_debug_switch,debug_info);
              END IF;

              IF ( NVL(l_invoice_rec.tax_only_rcv_matched_flag, 'N') = 'Y') THEN
                -----------------------------------------------------------------
                -- Step 15.7b.  Invoice is tax only and is matched to receipt
                -- call to  calculate tax is required
                -----------------------------------------------------------------

                debug_info := '(Import_invoice 15.7b) Invoice is tax only and is matched to receipt '||
                              'so calculate shoould be called instead of import';

                IF AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y' THEN
                  AP_IMPORT_UTILITIES_PKG.Print(
                    AP_IMPORT_INVOICES_PKG.g_debug_switch,debug_info);
                END IF;

                IF NOT (ap_etax_pkg.calling_etax(
                        p_invoice_id             => l_base_invoice_id,
                        p_calling_mode           => 'CALCULATE IMPORT',
                        p_override_status        => NULL,
                        p_line_number_to_delete  => NULL,
                        P_Interface_Invoice_Id   => l_invoice_rec.invoice_id,
                        p_all_error_messages     => 'Y',
                        p_error_code             => l_error_code,
                        p_calling_sequence       => current_calling_sequence)) THEN

                  -- If the call to calculate fails,  the import process will
                  -- fail.  In this case the invoice cannot be imported since
                  -- user is trying to import tax lines
                  IF AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y'  THEN
                    AP_IMPORT_UTILITIES_PKG.Print(
                      AP_IMPORT_INVOICES_PKG.g_debug_switch,
                      'ap_etax_pkg.calling_etax(CALCULATE IMPORT)<-'||current_calling_sequence);

                  END IF;

                  -- If the API fails because the call to the eTax service fails
                  -- the following code will get the messages from the message
                  -- stack

                  IF (l_error_code IS NOT NULL) THEN
                    -- Print the error returned from the service even if the debug
                    -- mode is off
                    AP_IMPORT_UTILITIES_PKG.Print('Y', l_error_code);

                  ELSE
                    -- If the l_error_code is null is because the service returned
                    -- more than one error.  The calling module will need to get
                    -- them from the message stack
                    LOOP
                      l_error_code := FND_MSG_PUB.Get;
                      IF l_error_code IS NULL THEN
                        EXIT;
                      ELSE
                        AP_IMPORT_UTILITIES_PKG.Print('Y', l_error_code);
                      END IF;
                    END LOOP;
                  END IF;  -- if l_error_code is not null
                  --RAISE import_invoice_failure; bug 15862708
                  RAISE calculate_tax_failure;
                END IF;

              ELSE -- tax_only_rcv_matched_flag is N.  We will call import tax service
                --------------------------------------------------------------
                -- Step 15.7c. For any other case call import document with tax.
                -- In this case could be necesary to populate a pseudo trx line
                -- in the global temp tables to pass to eTax the additional
                -- info in the tax line. This is handled in the population of
                -- the temp tables in the validation API since we are using the
                -- same information provided at that time.
                --------------------------------------------------------------

                IF (NVL(l_invoice_rec.tax_only_flag, 'N') = 'Y') THEN -- tax_only_flag is Y.

                  debug_info := '(Import_invoice 15.7c) Invoice is tax only '||
                                'but not matched to receipt so call IMPORT TAX';

                  IF AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y' THEN
                    AP_IMPORT_UTILITIES_PKG.Print(
                      AP_IMPORT_INVOICES_PKG.g_debug_switch,debug_info);
                  END IF;

                  IF NOT (ap_etax_pkg.calling_etax(
                          p_invoice_id             => l_base_invoice_id,
                          p_calling_mode           => 'IMPORT INTERFACE',
                          p_override_status        => NULL,
                          p_line_number_to_delete  => NULL,
                          P_Interface_Invoice_Id   => l_invoice_rec.invoice_id,
                          p_all_error_messages     => 'Y',
                          p_error_code             => l_error_code,
                          p_calling_sequence       => current_calling_sequence)) THEN

                    -- If the import of tax fails, the import process will fail.
                    IF AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y'  THEN
                      AP_IMPORT_UTILITIES_PKG.Print(
                        AP_IMPORT_INVOICES_PKG.g_debug_switch,
                        'ap_etax_pkg.calling_etax(IMPORT INTERFACE)<-'||current_calling_sequence);

                    END IF;

                    -- If the API fails because the call to the eTax service fails
                    -- the following code will get the messages from the message
                    -- stack

                    IF (l_error_code IS NOT NULL) THEN
                      -- Print the error returned from the service even if the debug
                      -- mode is off
                      AP_IMPORT_UTILITIES_PKG.Print('Y', l_error_code);

                    ELSE
                      -- If the l_error_code is null is because the service returned
                      -- more than one error.  The calling module will need to get
                      -- them from the message stack
                      LOOP
                        l_error_code := FND_MSG_PUB.Get;
                        IF l_error_code IS NULL THEN
                          EXIT;
                        ELSE
                          AP_IMPORT_UTILITIES_PKG.Print('Y', l_error_code);
                        END IF;
                      END LOOP;
                    END IF;  -- if l_error_code is not null
                  --RAISE import_invoice_failure; --bug 15862708
                  RAISE calculate_tax_failure;
                  END IF;  -- end of call to IMPORT INTERFACE
                END IF; -- End of tax_only_flag
              END IF;  -- End of if for tax_only_rcv_matched_flag

              --------------------------------------------------------------------
              -- Step 15.7d. Call determine_recovery if the invoice is tax-only.
              --------------------------------------------------------------------

              IF (NVL(l_invoice_rec.tax_only_flag, 'N') = 'Y') THEN
                debug_info := '(Import_invoice 15.7d) Invoice is tax only so we will '||
                              'call determine_recovery';

                IF AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y' THEN
                  AP_IMPORT_UTILITIES_PKG.Print(
                    AP_IMPORT_INVOICES_PKG.g_debug_switch,debug_info);
                END IF;

                IF NOT (ap_etax_pkg.calling_etax(
                        p_invoice_id             => l_base_invoice_id,
                        p_calling_mode           => 'DISTRIBUTE IMPORT',
                        p_override_status        => NULL,
                        p_line_number_to_delete  => NULL,
                        P_Interface_Invoice_Id   => l_invoice_rec.invoice_id,
                        p_all_error_messages     => 'Y',
                        p_error_code             => l_error_code,
                        p_calling_sequence       => current_calling_sequence)) THEN

                  -- If the call to determine recovery fails,  the import process
                  -- will fail.  In this case the invoice cannot be imported since
                  -- user is trying to import tax lines
                  IF AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y'  THEN
                    AP_IMPORT_UTILITIES_PKG.Print(
                      AP_IMPORT_INVOICES_PKG.g_debug_switch,
                      'ap_etax_pkg.calling_etax(DISTRIBUTE IMPORT)<-'||current_calling_sequence);

                  END IF;

                  -- If the API fails because the call to the eTax service fails
                  -- the following code will get the messages from the message
                  -- stack

                  IF (l_error_code IS NOT NULL) THEN
                    -- Print the error returned from the service even if the debug
                    -- mode is off
                    AP_IMPORT_UTILITIES_PKG.Print('Y', l_error_code);

                  ELSE
                    -- If the l_error_code is null is because the service returned
                    -- more than one error.  The calling module will need to get
                    -- them from the message stack
                    LOOP
                      l_error_code := FND_MSG_PUB.Get;
                       IF l_error_code IS NULL THEN
                        EXIT;
                      ELSE
                        AP_IMPORT_UTILITIES_PKG.Print('Y', l_error_code);
                      END IF;
                    END LOOP;
                  END IF;  -- if l_error_code is not null
                  --RAISE import_invoice_failure; --bug 15862708
                  RAISE calculate_tax_failure;

                END IF;
              END IF; -- call distribute if tax-only invoice

              -- bug 10158760: start
              ------------------------------------------------------------------------
              -- Step 15.7e. Call import document with tax if the invoice is tax line.
              ------------------------------------------------------------------------
              -- if the invoice has tax line we need to call
              -- ZX_API_PUB.IMPORT_DOCUMENT_WITH_TAX (thru' 'CALCULATE')
		IF (NVL(l_invoice_rec.tax_only_flag, 'N') = 'N' AND
		    NVL(l_invoice_rec.tax_only_rcv_matched_flag, 'N') = 'N' AND
		    -- AP_IMPORT_INVOICES_PKG.g_inv_has_tax_line = 'Y' --bug 15862708
		    l_invoice_rec.inv_has_tax_line = 'Y'
		    ) THEN

		    debug_info := '(Import_invoice 15.7e) Invoice is tax line '||
						'call IMPORT INTERFACE';

                  IF AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y' THEN
                    AP_IMPORT_UTILITIES_PKG.Print(
                      AP_IMPORT_INVOICES_PKG.g_debug_switch,debug_info);
                  END IF;

                  IF NOT (ap_etax_pkg.calling_etax(
                          p_invoice_id             => l_base_invoice_id,
                          p_calling_mode           => 'CALCULATE',
                          p_override_status        => NULL,
                          p_line_number_to_delete  => NULL,
                          P_Interface_Invoice_Id   => l_invoice_rec.invoice_id,
                          p_all_error_messages     => 'Y',
                          p_error_code             => l_error_code,
                          p_calling_sequence       => current_calling_sequence)) THEN

                  l_invoices_created := l_invoices_created - 1;/* bug 20553505 */
                  rollback to savepoint start_import_invoice; /* bug 20553505 */

                    -- If the import of tax fails, the import process will fail.
                    IF AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y'  THEN
                      AP_IMPORT_UTILITIES_PKG.Print(
                        AP_IMPORT_INVOICES_PKG.g_debug_switch,
                        'ap_etax_pkg.calling_etax(IMPORT INTERFACE)<-'||current_calling_sequence);

                    END IF;

                    -- If the API fails because the call to the eTax service fails
                    -- the following code will get the messages from the message
                    -- stack

                    IF (l_error_code IS NOT NULL) THEN
                      -- Print the error returned from the service even if the debug
                      -- mode is off
                      AP_IMPORT_UTILITIES_PKG.Print('Y', l_error_code);
                    ELSE
                      -- If the l_error_code is null is because the service returned
                      -- more than one error.  The calling module will need to get
                      -- them from the message stack
                      LOOP
                        l_error_code := FND_MSG_PUB.Get;
                        IF l_error_code IS NULL THEN
                          EXIT;
                        ELSE
		          AP_IMPORT_UTILITIES_PKG.Print('Y', l_error_code);
                        END IF;
                      END LOOP;
                    END IF;  -- if l_error_code is not null
  		     /*start - bug 20553505 */
		        IF (AP_IMPORT_UTILITIES_PKG.insert_rejections
			   (AP_IMPORT_INVOICES_PKG.g_invoices_table,
			   l_invoice_rec.invoice_id,
			   'UNEXPECTED TAX ERROR',
			   l_default_last_updated_by,
			   l_default_last_update_login,
			   current_calling_sequence) <>  TRUE) THEN

			    IF (AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y') THEN
				AP_IMPORT_UTILITIES_PKG.Print(
					AP_IMPORT_INVOICES_PKG.g_debug_switch,
					'insert_rejections<- '||current_calling_sequence);
			     END IF;

			  Raise import_invoice_failure;
			  END IF;
                        /*End - bug 20553505 */
                  RAISE import_invoice_failure; --bug 15862708 --uncommented as part of the bug 20553505
                  --RAISE calculate_tax_failure; --commented bug 20553505
                  END IF;  -- end of call to IMPORT INTERFACE
              END IF; -- end of IF AP_IMPORT_INVOICES_PKG.g_inv_has_tax_line = 'Y'
              -- bug 10158760: end

            END IF; -- calc_tax_during_import_flag is N.  User expects import TAX
                    -- to be called

            --------------------------------------------------------------
            -- Step 15.8:
            -- If the invoice does not have prepayment applications, call
            -- calculate tax if the user intention was to calculate.  The case
            -- where the user wants to import was handle previously.
            -- Also verify that the invoice is not AWT or INTEREST previous to
            -- calling etax to calculate.
            --------------------------------------------------------------

            debug_info := '(Import_invoice 15.8) Call calculate or the prepayment '||
                          'application';

            IF AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y' THEN
              AP_IMPORT_UTILITIES_PKG.Print(
                AP_IMPORT_INVOICES_PKG.g_debug_switch,debug_info);
            END IF;

            IF  ( l_invoice_rec.prepay_num IS NULL AND
                  l_invoice_rec.prepay_line_num IS NULL AND
                  l_invoice_rec.prepay_apply_amount IS NULL )THEN

              IF ( l_invoice_rec.invoice_type_lookup_code
                   NOT IN ('AWT', 'INTEREST')) THEN

                IF ( l_invoice_rec.calc_tax_during_import_flag = 'Y') THEN
                  --------------------------------------------------------------
                  -- Step 15.8a: calc_tax_during_import_flag = Y.  User intention is
                  -- calculate. To minimize the calls to the eTax service, we will exclude
                  -- calling tax for invoices that will have any prepayment application.
                  -- Tax calculation will be done during the prepayment application
                  -- for those invoices.
                  -- Call calculate tax.
                  -- The big difference between this call here and the one done
                  -- during the prepayment application is the source of the data.
                  -- Here we will use the pl/sql tables populated during validation
                  -- in the prepayment case, the API will select the lines from the
                  -- ap_invoice_lines_all table
                  --------------------------------------------------------------
                   debug_info := '(Import_invoice 15.8a) calc_tax_during_import_flag = Y, Call calculate tax';

                  IF AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y' THEN
                    AP_IMPORT_UTILITIES_PKG.Print(
                      AP_IMPORT_INVOICES_PKG.g_debug_switch,debug_info);
                  END IF;

                  IF NOT (ap_etax_pkg.calling_etax(
                            p_invoice_id              => l_base_invoice_id,
                            p_calling_mode            => 'CALCULATE IMPORT',
                            p_override_status         => NULL,
                            p_line_number_to_delete   => NULL,
                            P_Interface_Invoice_Id    => l_invoice_rec.invoice_id,
                            p_all_error_messages      => 'Y',
                            p_error_code              => l_error_code,
                            p_calling_sequence        => current_calling_sequence)) THEN

                    -- If the calculation of tax fails the invoice will be imported
                    -- anyway, and the error(s) will be included in the log file.
                    -- Tax can be later be calculated from the invoice workbench or
                    -- during the validation of the invoice.

                    IF AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y'  THEN
                      AP_IMPORT_UTILITIES_PKG.Print(
                        AP_IMPORT_INVOICES_PKG.g_debug_switch,
                        'ap_etax_pkg.calling_etax(CALCULATE IMPORT)<-'||current_calling_sequence);

                    END IF;

                    -- If the API fails because the call to the eTax service fails
                    -- the following code will get the messages from the message
                    -- stack

                    IF (l_error_code IS NOT NULL) THEN
                      -- Print the error returned from the service even if the debug
                      -- mode is off
                      AP_IMPORT_UTILITIES_PKG.Print('Y', l_error_code);

                    ELSE
                      -- If the l_error_code is null is because the service returned
                      -- more than one error.  The calling module will need to get
                      -- them from the message stack
                      LOOP
                        l_error_code := FND_MSG_PUB.Get;

                        IF l_error_code IS NULL THEN
                          EXIT;
                        ELSE
                          AP_IMPORT_UTILITIES_PKG.Print('Y', l_error_code);
                        END IF;
                      END LOOP;
                    END IF;  -- if l_error_code is not null
                  END IF; -- end call to ap_etax_pkg.calling_etax
                END IF;  -- if for the calc_tax_during_import_flag
              END IF; -- invoice is not AWT or INTEREST.  There is no tax
                      -- calculation for invoices of this type

            ELSE  -- if invoice has prepayment applications tax will be called in
                  -- the prepay application package.
           /* Bug 9668395 Added If Condition to Reject Prepayment Application on Credit/Debit*/
	   IF (l_invoice_rec.invoice_type_lookup_code
		NOT IN ('CREDIT','DEBIT')) THEN

              --------------------------------------------------------------
              -- Step 15.8b:
              -- Apply Prepayment(s) to invoice.
              -- Fix using invoice record
              --------------------------------------------------------------
              debug_info := '(Import_invoice 15.8b) Apply Prepayment(s) to invoice.';

              IF AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y' THEN
                AP_IMPORT_UTILITIES_PKG.Print(
                  AP_IMPORT_INVOICES_PKG.g_debug_switch,debug_info);
              END IF;


	      SELECT sum(nvl(amount_remaining,0))
	      INTO l_inv_amount_unpaid
	      FROM ap_payment_schedules
	      WHERE invoice_id = l_base_invoice_id;

	      IF (nvl(l_inv_amount_unpaid,0) < l_invoice_rec.prepay_apply_amount) THEN
	         l_amount_to_apply := l_inv_amount_unpaid;
              ELSE
                 l_amount_to_apply := l_invoice_rec.prepay_apply_amount;
	      END IF;
--bug 16092065 added to pass prepay columns instead of local variables to collection
-- variables
              -- Prepayments project - 11ix
              AP_PREPAY_PKG.APPLY_PREPAY_IMPORT(
                           p_prepay_invoice_id  => l_invoice_rec.PREPAY_INV_ID,
			   p_prepay_num		=> l_invoice_rec.prepay_num,
			   p_prepay_line_num    => l_invoice_rec.prepay_line_num,
			   p_prepay_apply_amount => l_amount_to_apply,
			   p_prepay_case_name   => l_invoice_rec.PREPAY_CASE_NAME,
			   p_import_invoice_id  => l_invoice_rec.invoice_id,
			   p_request_id		=> p_conc_request_id,
                           p_invoice_id         => l_base_invoice_id,
                           p_vendor_id          => l_invoice_rec.vendor_id,
                           p_prepay_gl_date     => l_invoice_rec.prepay_gl_date,
                           p_prepay_period_name => l_invoice_rec.PREPAY_PERIOD_NAME,
                           p_prepay_included    => l_invoice_rec.invoice_includes_prepay_flag,
                           p_user_id		=> l_default_last_updated_by,
                           p_last_update_login  => l_default_last_update_login,
                           p_calling_sequence   => current_calling_sequence,
                           p_prepay_appl_log    => l_prepay_appl_log);
              /*Commented below code for fix 17529953*/
	     /*ELSE
		  IF (AP_IMPORT_UTILITIES_PKG.insert_rejections
			(AP_IMPORT_INVOICES_PKG.g_invoices_table,
			  l_invoice_rec.invoice_id,
			  'AP_INV_CANNOT_APPLY_CRDR_IMPRT',
			  l_default_last_updated_by,
			  l_default_last_update_login,
			  current_calling_sequence) <>  TRUE) THEN

			IF (AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y') THEN

			  AP_IMPORT_UTILITIES_PKG.Print(
			  AP_IMPORT_INVOICES_PKG.g_debug_switch,
			  'insert_rejections<- '||current_calling_sequence);
			 END IF;

			  Raise import_invoice_failure;
		  END IF; --Insert rejections
		   l_invoice_status := 'N'; */

	    END IF;

            END IF;


        END IF;   --p_skip_validation before 15.7 bug13552761
           --------------------------------------------------------------
            -- Step 15.9:
            -- Update the invoice amount if flag add_tax_to_inv_amt_flag is
            -- set
            --------------------------------------------------------------
            debug_info := '(Import_invoice 15.9) Update the invoice amount '||
                          'if flag add_tax_to_inv_amt_flag is set with the '||
                          'total of the exclusive tax lines created for the '||
                          'invoice';

            IF AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y' THEN
              AP_IMPORT_UTILITIES_PKG.Print(
                AP_IMPORT_INVOICES_PKG.g_debug_switch,debug_info);
            END IF;

            IF (NVL(l_invoice_rec.add_tax_to_inv_amt_flag, 'N') = 'Y') THEN

	       SELECT ai.invoice_amount,
		      (SELECT NVL(SUM(NVL(ail.amount, 0)), 0)
                       FROM   ap_invoice_lines_all ail
                       WHERE  ail.invoice_id = l_base_invoice_id
                       AND    ail.line_type_lookup_code = 'TAX'
		                   --bug 12727643 start
                        and    (ail.PREPAY_INVOICE_ID is null or
                        (ail.PREPAY_INVOICE_ID is not null
			          and ail.INVOICE_INCLUDES_PREPAY_FLAG='Y' ))
                          --bug 12727643 ends
	             )
                 INTO l_inv_hdr_amount, l_exclusive_tax_amount
 		   FROM ap_invoices_all ai
		   WHERE ai.invoice_id = l_base_invoice_id;

               --Bug 8513242 Added code to add tax amount to the control amount of the batch created.
               l_actual_invoice_total := l_actual_invoice_total + l_exclusive_tax_amount;
               --End Bug 8513242

               l_payment_status_flag := AP_INVOICES_UTILITY_PKG.get_payment_status (l_base_invoice_id);

                --Bug 22284972 Only adjust payment schedules if prepayment is applied, since
                --they would have been created before. Otherwise don't adjust, as they will be created
                --later
                IF ( ( l_invoice_rec.prepay_num IS NOT NULL) OR (l_invoice_rec.prepay_apply_amount IS NOT NULL) ) THEN     /*Bug 24652227 */

/*Bug27279191 Start*/
                    debug_info := 'Within 15.9 - Prepayment present, adjusting payment schedule ';
                    IF (AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y') THEN
                    AP_IMPORT_UTILITIES_PKG.Print(
                        AP_IMPORT_INVOICES_PKG.g_debug_switch,debug_info);
                    END IF;
/*Bug27279191 End*/


                    AP_PAYMENT_SCHEDULES_PKG.adjust_pay_schedule(
                                       X_invoice_id         => l_base_invoice_id,
                                       X_invoice_amount     => l_inv_hdr_amount + l_exclusive_tax_amount ,
                                       X_payment_status_flag        => l_payment_status_flag,
                                       X_invoice_type_lookup_code   => l_invoice_rec.invoice_type_lookup_code,
                                       X_last_updated_by        => l_default_last_updated_by,
                                       X_message1           => l_message1,
                                       X_message2           => l_message2,
                                       X_reset_match_status     => l_reset_match_status,
                                       X_liability_adjusted_flag    => l_liability_adjusted_flag,
                                       X_calling_sequence       => 'APXIIMPT',
                                       X_calling_mode           => 'APXIIMPT',
                                       X_revalidate_ps      => l_revalidate_ps);

                END IF;

            /*Bug27279191 Start - If complex PO has tax then payment and a matched prepayment, then schedule should be adjusted */
                SELECT COUNT(1)
                  INTO l_complex_prep_tax
                  FROM ap_invoices_interface xai
                     , ap_invoice_lines_interface xail
                     , po_distributions_all pod
                 WHERE xai.invoice_id = l_invoice_rec.invoice_id
                   AND xai.invoice_type_lookup_code <> 'PREPAYMENT'
                   AND xail.invoice_id = xai.invoice_id
                   AND xail.line_type_lookup_code = 'ITEM'
                   AND xail.po_header_id IS NOT NULL
                   AND pod.po_header_id = xail.po_header_id
                   AND pod.distribution_type = 'PREPAYMENT'
                   AND (pod.recoverable_tax <> 0
                        OR pod.nonrecoverable_tax <> 0 ) ;

                    debug_info := 'Within 15.9 - l_complex_prep_tax : '||l_complex_prep_tax||' ; '||'l_payment_status_flag : '||l_payment_status_flag;
                    IF (AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y') THEN
                    AP_IMPORT_UTILITIES_PKG.Print(
                        AP_IMPORT_INVOICES_PKG.g_debug_switch,debug_info);
                    END IF;

                /*Bug27279191 Start - check values in payment schedules */
                DECLARE
                l_gross_amount_loc      AP_PAYMENT_SCHEDULES.gross_amount%TYPE ;
                l_amount_remaining_loc  AP_PAYMENT_SCHEDULES.amount_remaining%TYPE ;
                l_pmt_status_f_loc      AP_PAYMENT_SCHEDULES.payment_status_flag%TYPE ;
                BEGIN

                    debug_info := '15.9 - Check values in Payment Schedules';
                    IF (AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y') THEN
                    AP_IMPORT_UTILITIES_PKG.Print(
                        AP_IMPORT_INVOICES_PKG.g_debug_switch,debug_info);
                    END IF;

                    SELECT gross_amount, amount_remaining, payment_status_flag
                      INTO l_gross_amount_loc, l_amount_remaining_loc, l_pmt_status_f_loc
                      FROM ap_payment_schedules
                     WHERE invoice_id = l_base_invoice_id ;

                    debug_info := 'l_gross_amount_loc :'||l_gross_amount_loc||' ; '||'l_amount_remaining_loc : '||l_amount_remaining_loc||' ; '||
                                    'l_pmt_status_f_loc : '||l_pmt_status_f_loc||' ; ';
                    IF (AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y') THEN
                    AP_IMPORT_UTILITIES_PKG.Print(
                        AP_IMPORT_INVOICES_PKG.g_debug_switch,debug_info);
                    END IF;

                EXCEPTION
                    WHEN NO_DATA_FOUND THEN
                        debug_info := 'Exception NO DATA FOUND :'||SQLERRM||' ; '||SQLCODE;
                        IF (AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y') THEN
                        AP_IMPORT_UTILITIES_PKG.Print(
                            AP_IMPORT_INVOICES_PKG.g_debug_switch,debug_info);
                        END IF;
                    WHEN OTHERS THEN
                        debug_info := 'Exception OTHERS :'||SQLERRM||' ; '||SQLCODE;
                        IF (AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y') THEN
                        AP_IMPORT_UTILITIES_PKG.Print(
                            AP_IMPORT_INVOICES_PKG.g_debug_switch,debug_info);
                        END IF;
                END ;
                /*Bug27279191 End*/


                /*Bug29504978 Start -
                Payment schedules should be adjusted in case of prepayment matched to complex PO but no tax coming from PO
                Rather prepay invoice has tax calculated as per tax classification code*/
                SELECT COUNT(1)
                  INTO l_complx_prep_tax_notpo
                  FROM ap_invoices_interface xai
                     , ap_invoice_lines_interface xail
                     , ap_invoices_all pre_ai
                     , ap_invoice_lines_all pre_ail
                 WHERE xai.invoice_id = l_invoice_rec.invoice_id
                   AND xai.invoice_type_lookup_code = 'STANDARD'
                   AND xail.invoice_id = xai.invoice_id
                   AND xail.line_type_lookup_code = 'ITEM'
                   AND xail.po_header_id IS NOT NULL
                   AND pre_ail.po_header_id = xail.po_header_id
                   AND pre_ai.invoice_id = pre_ail.invoice_id
                   AND pre_ai.invoice_type_lookup_code = 'PREPAYMENT'
                   AND pre_ai.cancelled_date IS NULL
                   AND EXISTS ( SELECT 1 /*prepayment matched to complex PO with tax but not from PO*/
                                  FROM ap_invoice_lines_all preail
                                 WHERE preail.invoice_id = pre_ai.invoice_id
                                   AND preail.line_type_lookup_code = 'TAX'
                                   AND preail.po_header_id IS NULL) ;

                debug_info := 'Within 15.9 - l_complx_prep_tax_notpo : '||l_complx_prep_tax_notpo||' ; '||'l_payment_status_flag : '||l_payment_status_flag;
                IF (AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y') THEN
                AP_IMPORT_UTILITIES_PKG.Print(
                    AP_IMPORT_INVOICES_PKG.g_debug_switch,debug_info);
                END IF;
                /*Bug29504978 End */


                /*Bug29504978 - Modified IF condition to include case of prepayment which is matched to complex PO,
                but prepayment has tax from TCC and not from PO
                IF (l_complex_prep_tax <> 0 AND l_payment_status_flag <> 'Y') THEN --Before Bug29504978 */
                IF ( ( l_complex_prep_tax <> 0 OR l_complx_prep_tax_notpo <> 0 ) AND l_payment_status_flag <> 'Y') THEN
                /*checking payment status flag since payment schedules are correctly generated when Work Order is splitted
                i.e. when more than 1 invoices matched to same complex PO are imported instead of 1*/

                    debug_info := '(Import_invoices - complex PO prepayment present with tax from PO, adjusting payment schedule)';
                    IF (AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y') THEN
                    AP_IMPORT_UTILITIES_PKG.Print(
                        AP_IMPORT_INVOICES_PKG.g_debug_switch,debug_info);
                    END IF;

                    l_payment_status_flag := 'N';

                    debug_info := 'X_invoice_id :'||l_base_invoice_id||' ; '||'X_invoice_amount : '||l_inv_hdr_amount||'+'||l_exclusive_tax_amount||' ; '||
                                  'X_payment_status_flag :'||l_payment_status_flag||' ; ';
                    IF (AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y') THEN
                    AP_IMPORT_UTILITIES_PKG.Print(
                        AP_IMPORT_INVOICES_PKG.g_debug_switch,debug_info);
                    END IF;

                    AP_PAYMENT_SCHEDULES_PKG.adjust_pay_schedule(
                                       X_invoice_id         => l_base_invoice_id,
                                       X_invoice_amount     => l_inv_hdr_amount + l_exclusive_tax_amount ,
                                       X_payment_status_flag        => l_payment_status_flag,
                                       X_invoice_type_lookup_code   => l_invoice_rec.invoice_type_lookup_code,
                                       X_last_updated_by        => l_default_last_updated_by,
                                       X_message1           => l_message1,
                                       X_message2           => l_message2,
                                       X_reset_match_status     => l_reset_match_status,
                                       X_liability_adjusted_flag    => l_liability_adjusted_flag,
                                       X_calling_sequence       => 'APXIIMPT',
                                       X_calling_mode           => 'APXIIMPT',
                                       X_revalidate_ps      => l_revalidate_ps);


                END IF ;

                debug_info := 'After adjusting payment schedules - 15.9';
                IF (AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y') THEN
                AP_IMPORT_UTILITIES_PKG.Print(
                    AP_IMPORT_INVOICES_PKG.g_debug_switch,debug_info);
                END IF;

            /*Bug27279191 End*/


                --  Bug 7282839 start
                -- Calculate the tax amount in base currency
                l_base_exclusive_tax_amount := 0;
                IF (AP_IMPORT_INVOICES_PKG.tab_get_info_rec(l_invoice_rec.org_id).p_base_currency_code <> l_invoice_rec.invoice_currency_code) THEN

                  -- Retreive the exchange rate for the invoice from record
                  IF ( l_invoice_rec.exchange_rate IS NOT NULL) THEN
                    l_exchange_rate := l_invoice_rec.exchange_rate;
                  ELSE
                    -- Retreive exchange rate from ap_invoices_all for the invoice
                    select exchange_rate into l_exchange_rate
                    from ap_invoices_all
                    where invoice_id=l_base_invoice_id;
                  END IF;

                  IF ( l_exchange_rate IS NOT NULL
                         AND AP_IMPORT_INVOICES_PKG.tab_get_info_rec(l_invoice_rec.org_id).p_base_currency_code IS NOT NULL ) THEN
                    l_base_exclusive_tax_amount :=AP_UTILITIES_PKG.AP_ROUND_CURRENCY(
                                                 l_exclusive_tax_amount * l_exchange_rate,
                                                 AP_IMPORT_INVOICES_PKG.tab_get_info_rec(l_invoice_rec.org_id).p_base_currency_code);
                  END IF;
                END IF;

                UPDATE ap_invoices_all ai
                   SET ai.invoice_amount = ai.invoice_amount + l_exclusive_tax_amount,
                       ai.amount_applicable_to_discount = ai.amount_applicable_to_discount + l_exclusive_tax_amount,
                       ai.base_amount=ai.base_amount+l_base_exclusive_tax_amount
                 WHERE ai.invoice_id = l_base_invoice_id;

                 -- Bug 7282839 end

	       IF ( l_invoice_rec.payment_cross_rate is NOT NULL) THEN

		     UPDATE ap_invoices_all ai
                     SET ai.pay_curr_invoice_amount = ai.pay_curr_invoice_amount +
							      gl_currency_api.convert_amount(
							          	ai.invoice_currency_code,
							          	ai.payment_currency_code,
							          	ai.payment_cross_rate_date,
							          	ai.payment_cross_rate_type,
							          	l_exclusive_tax_amount)
		     WHERE ai.invoice_id = l_base_invoice_id;

	       END IF;

            /*Bug27279191 start*/

            DECLARE
            l_inv_amount_loc        ap_invoices_all.invoice_amount%type ;
            l_amount_paid_loc       ap_invoices_all.amount_paid%type ;
            l_inv_pmt_status_f_loc  ap_invoices_all.payment_status_flag%type ;
            l_gross_amount_loc      ap_payment_schedules.gross_amount%TYPE;
            l_amount_remaining_loc  ap_payment_schedules.amount_remaining%TYPE;
            l_pay_pmt_status_f_loc  ap_payment_schedules.payment_status_flag%TYPE;
            BEGIN
                debug_info := '(checking values in ap_invoices_all )';
                IF (AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y') THEN
                AP_IMPORT_UTILITIES_PKG.Print(
                    AP_IMPORT_INVOICES_PKG.g_debug_switch,debug_info);
                END IF;

                SELECT invoice_amount, amount_paid, payment_status_flag
                  INTO l_inv_amount_loc, l_amount_paid_loc, l_inv_pmt_status_f_loc
                  FROM ap_invoices_all
                 WHERE invoice_id = l_base_invoice_id ;

                debug_info := 'l_inv_amount_loc : '||l_inv_amount_loc||' ; '||'l_amount_paid_loc : '||l_amount_paid_loc||' ; '||'l_inv_pmt_status_f_loc : '||l_inv_pmt_status_f_loc;
                IF (AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y') THEN
                AP_IMPORT_UTILITIES_PKG.Print(
                    AP_IMPORT_INVOICES_PKG.g_debug_switch,debug_info);
                END IF;

                SELECT gross_amount, amount_remaining, payment_status_flag
                  INTO l_gross_amount_loc, l_amount_remaining_loc, l_pay_pmt_status_f_loc
                  FROM ap_payment_schedules
                 WHERE invoice_id = l_base_invoice_id ;

                debug_info := 'l_gross_amount_loc : '||l_gross_amount_loc||' ; '||'l_amount_remaining_loc : '||l_amount_remaining_loc||' ; '||
                                'l_pay_pmt_status_f_loc : '||l_pay_pmt_status_f_loc;
                IF (AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y') THEN
                AP_IMPORT_UTILITIES_PKG.Print(
                    AP_IMPORT_INVOICES_PKG.g_debug_switch,debug_info);
                END IF;

                IF (l_amount_remaining_loc = 0 AND l_pay_pmt_status_f_loc = 'Y' AND l_inv_amount_loc <> l_gross_amount_loc ) THEN

                debug_info := 'Incorrect Gross amount on payment schedules, hence updating it';
                IF (AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y') THEN
                AP_IMPORT_UTILITIES_PKG.Print(
                    AP_IMPORT_INVOICES_PKG.g_debug_switch,debug_info);
                END IF;

                    UPDATE ap_payment_schedules
                       SET gross_amount = l_inv_amount_loc
                         , inv_curr_gross_amount = l_inv_amount_loc
                     WHERE invoice_id = l_base_invoice_id ;

                END IF ;

            EXCEPTION
                WHEN OTHERS THEN
                debug_info := 'Exception : '||SQLERRM||' ; '||SQLCODE;
                IF (AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y') THEN
                AP_IMPORT_UTILITIES_PKG.Print(
                    AP_IMPORT_INVOICES_PKG.g_debug_switch,debug_info);
                END IF;
            END ;

            /*Bug29504978 - Modified IF condition to include case of prepayment which is matched to complex PO,
            but prepayment has tax from TCC and not from PO
            IF (l_complex_prep_tax <> 0) THEN --Before Bug29504978*/
            IF ( l_complex_prep_tax <> 0 OR l_complx_prep_tax_notpo <> 0 ) THEN


                /*If prepayment with tax from complex PO is applied then after adjusting payment schedules
                  payment_status_flag on invoice also needs to be updated */
                DECLARE
                    l_upd_pmt_flag  VARCHAR2(1) := 'N' ;
                BEGIN

                    SELECT 'Y'
                    INTO l_upd_pmt_flag
                    FROM ap_invoices_all ai
                    WHERE ai.invoice_id = l_base_invoice_id
                    AND ai.invoice_amount = ai.amount_paid
                    AND ai.payment_status_flag <> 'Y'
                    AND 0 = (SELECT sum(NVL(aps.amount_remaining,0))
                                FROM ap_payment_schedules aps
                                WHERE aps.invoice_id = ai.invoice_id ) ;

                    IF (l_upd_pmt_flag = 'Y') THEN

                        debug_info := '(Import_invoices - complex PO prepayment - update payment status flag on std invoice )';
                        IF (AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y') THEN
                        AP_IMPORT_UTILITIES_PKG.Print(
                            AP_IMPORT_INVOICES_PKG.g_debug_switch,debug_info);
                        END IF;

                        UPDATE ap_invoices_all ai
                        SET ai.payment_status_flag = 'Y'
                        WHERE ai.invoice_id = l_base_invoice_id ;

                    END IF ;

                    EXCEPTION
                        WHEN NO_DATA_FOUND THEN
                            l_upd_pmt_flag := 'N' ;
                            debug_info := 'Not updating payment status flag on invoice header';
                            IF (AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y') THEN
                            AP_IMPORT_UTILITIES_PKG.Print(
                                AP_IMPORT_INVOICES_PKG.g_debug_switch,debug_info);
                            END IF;
                        WHEN OTHERS THEN
                        debug_info := 'Exception : '||SQLERRM||' ; '||SQLCODE;
                        IF (AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y') THEN
                        AP_IMPORT_UTILITIES_PKG.Print(
                            AP_IMPORT_INVOICES_PKG.g_debug_switch,debug_info);
                        END IF;
                END ;

            END IF ;
            /*Bug27279191 end*/

        END IF;

            --------------------------------------------------------------
             -- Step 15.9a  Bug 22284972
             -- Insert payment schedules from terms after invoice amount has been updated
             -- if prepayment is not present
             --------------------------------------------------------------

            IF(l_invoice_rec.prepay_num IS NULL AND
                l_invoice_rec.prepay_line_num IS NULL AND
                l_invoice_rec.prepay_apply_amount IS NULL AND
                l_complex_prep = 0 ) THEN    /*Bug27279191 - Bug26978455*/

              debug_info := '(Import_invoice 15.9a) Insert payment schedules '||
                            'from terms after invoice amount has been updated';

              IF AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y' THEN
                AP_IMPORT_UTILITIES_PKG.Print(AP_IMPORT_INVOICES_PKG.g_debug_switch,debug_info);
              END IF;

              SELECT  ai.invoice_amount,
                      (SELECT NVL(SUM(NVL(ail.amount, 0)), 0)
                             FROM   ap_invoice_lines_all ail
                             WHERE  ail.invoice_id = l_base_invoice_id
                             AND    ail.line_type_lookup_code = 'TAX'
                             --bug 12727643 start
                              and    (ail.PREPAY_INVOICE_ID is null or
                              (ail.PREPAY_INVOICE_ID is not null
                      and ail.INVOICE_INCLUDES_PREPAY_FLAG='Y' ))
                                --bug 12727643 ends
                      ),
                      ai.amount_applicable_to_discount,
                      ai.pay_curr_invoice_amount
              INTO    l_invoice_rec.invoice_amount,
                      l_exclusive_tax_amount,
                      l_invoice_rec.amount_applicable_to_discount,
                      l_pay_curr_invoice_amount
              FROM    ap_invoices_all ai
              WHERE   ai.invoice_id = l_base_invoice_id;

              IF(NVL(l_invoice_rec.add_tax_to_inv_amt_flag, 'N') = 'Y') THEN
                IF NVL(l_get_info_rec.p_disc_is_inv_less_tax_flag,'N') = 'Y' THEN
                  l_invoice_rec.amount_applicable_to_discount :=  l_invoice_rec.amount_applicable_to_discount - l_exclusive_tax_amount;
                ELSE
                  --Do nothing
                  NULL;
                END IF;
              ELSE
                IF NVL(l_get_info_rec.p_disc_is_inv_less_tax_flag,'N') = 'Y' THEN
                  --Do nothing
                  NULL;
                ELSE
                  l_invoice_rec.amount_applicable_to_discount :=  l_invoice_rec.amount_applicable_to_discount;
                        /*Bug27955129 - removed + l_exclusive_tax_amount -
                          Here add_tax_to_inv_amt_flag = N and disc_is_inv_less_tax_flag = N hence no tax should be included in discount amount*/
                END IF;
              END IF;

              AP_CREATE_PAY_SCHEDS_PKG.AP_Create_From_Terms(
                p_invoice_id               =>l_base_invoice_id,
                p_terms_id                 =>l_invoice_rec.terms_id,
                p_last_updated_by          =>l_invoice_rec.last_updated_by,
                p_created_by               =>l_invoice_rec.created_by,
                p_payment_priority         =>l_payment_priority,
                p_batch_id                 =>l_batch_id,
                p_terms_date               =>l_invoice_rec.terms_date,
                p_invoice_amount           =>l_invoice_rec.invoice_amount,
                p_pay_curr_invoice_amount  =>l_pay_curr_invoice_amount,
                p_payment_cross_rate       =>l_invoice_rec.payment_cross_rate,
                p_amount_for_discount      =>l_invoice_rec.amount_applicable_to_discount,
                p_payment_method           =>l_invoice_rec.payment_method_code,
                p_invoice_currency         =>l_invoice_rec.invoice_currency_code,
                p_payment_currency         =>l_invoice_rec.payment_currency_code,
                p_calling_sequence         =>current_calling_sequence);

            END IF;

            --------------------------------------------------------------
            -- Step 15.10:
            -- Delete the contents of the l_invoice_lines_tab Lines Table
            --------------------------------------------------------------
            debug_info := '(Import_invoice 15.10) Delete the contents of '||
                          'the l_invoice_lines_tab Lines Table';

            IF AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y' THEN
              AP_IMPORT_UTILITIES_PKG.Print(
                AP_IMPORT_INVOICES_PKG.g_debug_switch,debug_info);
            END IF;

            --l_invoice_lines_tab.DELETE;

            --------------------------------------------------------------
            -- Step 15.11:
            -- Delete the contents of the eTax global temporary tables
            --------------------------------------------------------------
            debug_info := '(Import_invoice 15.11) Delete the contents of '||
                          'the eTax global temp tables';

            IF AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y' THEN
              AP_IMPORT_UTILITIES_PKG.Print(
                AP_IMPORT_INVOICES_PKG.g_debug_switch,debug_info);
            END IF;
           /* --commented for bug 16656238
            BEGIN DELETE zx_trx_headers_gt;
            EXCEPTION WHEN NO_DATA_FOUND THEN null;
            END;

            BEGIN DELETE zx_transaction_lines_gt;
            EXCEPTION WHEN NO_DATA_FOUND THEN null;
            END;

            BEGIN DELETE zx_import_tax_lines_gt;
            EXCEPTION WHEN NO_DATA_FOUND THEN null;
            END;

            BEGIN DELETE zx_trx_tax_link_gt;
            EXCEPTION WHEN NO_DATA_FOUND THEN null;
            END;
            */

          END IF;   -- Invoice Status = 'Y' before call to get_invoice_info

      ----------------------------------------------------------------
      --  Step 16. Retropricing.
      ----------------------------------------------------------------
      ELSE

          debug_info := '(Import Invoice 16) Import_Retroprice_Adjustments';
          IF (AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y') THEN
            AP_IMPORT_UTILITIES_PKG.Print(
              AP_IMPORT_INVOICES_PKG.g_debug_switch,debug_info);
          END IF;
          --
          IF  (AP_RETRO_PRICING_PKG.Import_Retroprice_Adjustments(
                   l_invoice_rec,                   --  IN p_instr_header_rec
                   AP_IMPORT_INVOICES_PKG.tab_get_info_rec(nvl(p_org_id,l_invoice_rec.org_id)).p_base_currency_code,            --  IN
                   AP_IMPORT_INVOICES_PKG.tab_get_info_rec(nvl(p_org_id,l_invoice_rec.org_id)).p_multi_currency_flag,           --  IN
                   AP_IMPORT_INVOICES_PKG.tab_get_info_rec(nvl(p_org_id,l_invoice_rec.org_id)).p_set_of_books_id,               --  IN
                   AP_IMPORT_INVOICES_PKG.tab_get_info_rec(nvl(p_org_id,l_invoice_rec.org_id)).p_default_exchange_rate_type,    --  IN
                   AP_IMPORT_INVOICES_PKG.tab_get_info_rec(nvl(p_org_id,l_invoice_rec.org_id)).p_make_rate_mandatory_flag,      --  IN
                   l_invoice_rec.gl_date,           --  IN
                   AP_IMPORT_INVOICES_PKG.tab_get_info_rec(nvl(p_org_id,l_invoice_rec.org_id)).p_gl_date_from_receipt_flag,     --  IN
                   l_invoice_rec.positive_price_tolerance,      --  IN
                   AP_IMPORT_INVOICES_PKG.tab_get_info_rec(nvl(p_org_id,l_invoice_rec.org_id)).p_pa_installed,                  --  IN
                   l_invoice_rec.qty_tolerance,                 --  IN
                   l_invoice_rec.max_qty_ord_tolerance,         --  IN
                   AP_IMPORT_INVOICES_PKG.tab_get_info_rec(nvl(p_org_id,l_invoice_rec.org_id)).p_base_min_acct_unit,            --  IN
                   AP_IMPORT_INVOICES_PKG.tab_get_info_rec(nvl(p_org_id,l_invoice_rec.org_id)).p_base_precision,                --  IN
                   AP_IMPORT_INVOICES_PKG.tab_get_info_rec(nvl(p_org_id,l_invoice_rec.org_id)).p_chart_of_accounts_id,          --  IN
                   AP_IMPORT_INVOICES_PKG.tab_get_info_rec(nvl(p_org_id,l_invoice_rec.org_id)).p_freight_code_combination_id,   --  IN
                   AP_IMPORT_INVOICES_PKG.tab_get_info_rec(nvl(p_org_id,l_invoice_rec.org_id)).p_purch_encumbrance_flag,        --  IN
                   AP_IMPORT_INVOICES_PKG.tab_get_info_rec(nvl(p_org_id,l_invoice_rec.org_id)).p_calc_user_xrate,               --  IN
                   l_default_last_updated_by,       --  IN
                   l_default_last_update_login,     --  IN
                   l_invoice_status,                --     OUT instr_status_flag
                   l_valid_invoices_count,          --     OUT p_invoices_count
                   l_total_invoice_amount,         --     OUT p_invoices_total
                   current_calling_sequence)  <> TRUE) THEN
                 --
                 IF (AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y') THEN
                       AP_IMPORT_UTILITIES_PKG.Print(
                         AP_IMPORT_INVOICES_PKG.g_debug_switch,
                         'Import_Retroprice_Adjustments<-'||current_calling_sequence);
                 END IF;
                 Raise import_invoice_failure;
                 --
          END IF;


          --
          --     NOTE : The logic based on l_actual_invoice_total doesn't make sense.
          --     l_total_invoices_amount -- is the out parameter for import_invoices
          --     l_actual_invoice_total  -- is used in
          --     AP_IMPORT_UTILITIES_PKG.Insert_ap_batches  and
          --     AP_IMPORT_UTILITIES_PKG.Update_ap_batches.
          --     Ideally they shud be the same.
          l_actual_invoice_total := l_total_invoice_amount;
		  l_invoices_created := l_valid_invoices_count;      --bug 14530013
          --
          IF (AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y') THEN
              AP_IMPORT_UTILITIES_PKG.Print(
              AP_IMPORT_INVOICES_PKG.g_debug_switch,
              '------------------> l_instruction_id = '
              || to_char(l_invoice_rec.invoice_id));
          END IF;
        --
      END IF; --Retropricing
                --veramach bug 7121842 start
     EXCEPTION
     WHEN import_invoice_failure THEN
       l_invoice_status := 'N';

     WHEN calculate_tax_failure THEN  --bug 15862708
        l_invoice_status := 'Y';
     END;
                --veramach bug 7121842 end
      -------------------------------------------------
      -- Step 17
      -- Change temporary status in ap_invoice_interface
      -------------------------------------------------
      BEGIN--veramach bug 7121842
      IF (l_invoice_status = 'N') THEN
        -----------------------------------------------------
        -- Step 17.1. Change the invoice status to 'REJECTING'
        -----------------------------------------------------
        debug_info := '(Import_invoice 17.1) Change the invoice status to '||
                      'REJECTING';
        IF AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y' THEN
          AP_IMPORT_UTILITIES_PKG.Print(
            AP_IMPORT_INVOICES_PKG.g_debug_switch,debug_info);
        END IF;

        IF (AP_IMPORT_UTILITIES_PKG.change_invoice_status(
                'REJECTING',
                l_invoice_rec.invoice_id,
                current_calling_sequence) <> TRUE) THEN
          IF AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y' THEN
              AP_IMPORT_UTILITIES_PKG.Print(
              AP_IMPORT_INVOICES_PKG.g_debug_switch,
              'change_invoice_status<-'||current_calling_sequence);
          END IF;
          Raise import_invoice_failure;
        END IF;
      ELSE
        ------------------------------------------------------
        -- Step 17.2 Change the invoice status to 'PROCESSING'
        ------------------------------------------------------
        debug_info := '(Import_invoice 17.2) Change the invoice status to '||
                      'PROCESSING';
        IF AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y' THEN
          AP_IMPORT_UTILITIES_PKG.Print(
            AP_IMPORT_INVOICES_PKG.g_debug_switch,debug_info);
        END IF;

        IF (AP_IMPORT_UTILITIES_PKG.change_invoice_status(
                'PROCESSING',
                l_invoice_rec.invoice_id,
                current_calling_sequence) <> TRUE) THEN
          IF AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y' THEN
            AP_IMPORT_UTILITIES_PKG.Print(
              AP_IMPORT_INVOICES_PKG.g_debug_switch,
              'change_invoice_status<-'||current_calling_sequence);
          END IF;
          Raise import_invoice_failure;
        END IF;
      END IF;
      --veramach bug 7121842 start
      EXCEPTION
      WHEN import_invoice_failure THEN
           NULL;
      END;
      --veramach bug 7121842 end
      l_old_org_id := nvl(l_invoice_rec.org_id, nvl(p_org_id, NULL));

     ELSE
            debug_info := '(Import_invoice 17.1) Change the status to '||
                      'REJECTING for invoice rejected by validate_default_import '
		   || l_invoice_rec.invoice_id;

        IF AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y' THEN
          AP_IMPORT_UTILITIES_PKG.Print(
            AP_IMPORT_INVOICES_PKG.g_debug_switch,debug_info);
        END IF;

        IF (AP_IMPORT_UTILITIES_PKG.change_invoice_status(
                'REJECTING',
                l_invoice_rec.invoice_id,
                current_calling_sequence) <> TRUE) THEN
          IF AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y' THEN
            AP_IMPORT_UTILITIES_PKG.Print(
              AP_IMPORT_INVOICES_PKG.g_debug_switch,
              'change_invoice_status<-'||current_calling_sequence);
          END IF;
          Raise import_invoice_failure;
        END IF;
    END IF;
            /*Bug30523386 - START
            -- Included the below code for JL team. It checks if
            -- Brazilian Bank collection feature is turned on :
            -- If so, a hold should be created in Payment Schedules so that user cannot
            -- pay it manually
            -- Also, Verifying if Brazilian Bank Collection feature is enabled,
            -- only then call JL code to place the hold */
            DECLARE
            jlap_x_enable_bank_col1 AP_SYSTEM_PARAMETERS_ALL.GLOBAL_ATTRIBUTE1%TYPE ;
            jlap_x_enable_assoc     AP_INVOICES_ALL.GLOBAL_ATTRIBUTE1%TYPE ;
            l_association_method    Varchar2(25) ;
            l_bank_collection_id    jl_br_ap_collection_docs.bank_collection_id%Type ;
            l_associate_flag        Varchar2(1);
            l_errcode1              NUMBER ;
            l_global_attribute11    AP_PAYMENT_SCHEDULES.GLOBAL_ATTRIBUTE11%TYPE ;
            BEGIN

                debug_info := 'checking for JL Brazilian Bank Collection Feature';
                IF AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y' THEN
                AP_IMPORT_UTILITIES_PKG.Print(
                    AP_IMPORT_INVOICES_PKG.g_debug_switch,debug_info);
                END IF;

                SELECT global_attribute1
                INTO jlap_x_enable_bank_col1
                FROM ap_system_parameters_all
                WHERE org_id = l_invoice_rec.org_id ;
                    debug_info := 'Value of jlap_x_enable_bank_col1 ' || jlap_x_enable_bank_col1;
                    IF AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y' THEN
                    AP_IMPORT_UTILITIES_PKG.Print(
                        AP_IMPORT_INVOICES_PKG.g_debug_switch,debug_info);
                    END IF;

                SELECT global_attribute1
                INTO   jlap_x_enable_assoc
                FROM 	ap_invoices_all
                WHERE invoice_id = l_base_invoice_id;
                    debug_info := 'Value of jlap_x_enable_assoc ' || jlap_x_enable_assoc;
                    IF AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y' THEN
                    AP_IMPORT_UTILITIES_PKG.Print(
                        AP_IMPORT_INVOICES_PKG.g_debug_switch,debug_info);
                    END IF;

                IF (NVL(jlap_x_enable_bank_col1,'N') = 'N' OR NVL(jlap_x_enable_assoc,'N') = 'N') THEN

                    debug_info := 'Do not execute JL Code.' ;
                    IF AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y' THEN
                    AP_IMPORT_UTILITIES_PKG.Print(
                        AP_IMPORT_INVOICES_PKG.g_debug_switch,debug_info);
                    END IF;

                ELSE

                    debug_info := 'Executing JL Code.' ;
                    IF AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y' THEN
                    AP_IMPORT_UTILITIES_PKG.Print(
                        AP_IMPORT_INVOICES_PKG.g_debug_switch,debug_info);
                    END IF;

                    IF (l_invoice_rec.invoice_type_lookup_code = 'STANDARD') THEN

                        debug_info := 'Standard invoice id... Executing Loop' ;
                        IF AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y' THEN
                        AP_IMPORT_UTILITIES_PKG.Print(
                            AP_IMPORT_INVOICES_PKG.g_debug_switch,debug_info);
                        END IF;

                        FOR i IN (SELECT * FROM ap_payment_schedules WHERE invoice_id = l_base_invoice_id)
                        LOOP

                            SELECT global_attribute11
                            INTO l_global_attribute11
                            FROM ap_payment_schedules
                            WHERE invoice_id = i.invoice_id
                            AND payment_num = i.payment_num ;

                            IF (l_global_attribute11 IS NULL) THEN

                                debug_info := 'Global_attribute11 is NULL in payment schedules.' ;
                                IF AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y' THEN
                                AP_IMPORT_UTILITIES_PKG.Print(
                                    AP_IMPORT_INVOICES_PKG.g_debug_switch,debug_info);
                                END IF;

                                -- Get Association Method from ap_system_parameters
                                JL_ZZ_AP_LIBRARY_1_PKG.get_association_method(l_association_method, 1, l_errcode1);

                                debug_info := 'Call JL code for association.' ;
                                IF AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y' THEN
                                AP_IMPORT_UTILITIES_PKG.Print(
                                    AP_IMPORT_INVOICES_PKG.g_debug_switch,debug_info);
                                END IF;

                                JL_BR_AP_ASSOCIATE_COLLECTION.JL_BR_AP_ASSOCIATE_TRADE_NOTE (
                                                            invoice_id_e            => i.invoice_id ,
                                                            payment_num_e           => i.payment_num,
                                                            association_method_e    => l_association_method,
                                                            bank_collection_id_s    => l_bank_collection_id,
                                                            associate_flag_s        => l_associate_flag);

                                IF (NVL(l_associate_flag,'N') = 'Y') THEN

                                    debug_info := 'Associate bank collection id with pay sched. ' ;
                                    IF AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y' THEN
                                    AP_IMPORT_UTILITIES_PKG.Print(
                                        AP_IMPORT_INVOICES_PKG.g_debug_switch,debug_info);
                                    END IF;

                                    UPDATE ap_payment_schedules
                                    SET global_attribute11 = to_char(l_bank_collection_id)
                                    WHERE invoice_id = i.invoice_id
                                    AND payment_num = i.payment_num ;
                                END IF ;
                            END IF ;
                        END LOOP ;
                    END IF ;
                END IF ;

            EXCEPTION
            WHEN NO_DATA_FOUND THEN
                debug_info := 'No data found exception. ' ;
                    IF AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y' THEN
                    AP_IMPORT_UTILITIES_PKG.Print(
                        AP_IMPORT_INVOICES_PKG.g_debug_switch,debug_info);
                    END IF;
                WHEN OTHERS THEN
                debug_info := 'Exception' || SQLCODE || ' ; ' || SQLERRM ;
                    IF AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y' THEN
                    AP_IMPORT_UTILITIES_PKG.Print(
                        AP_IMPORT_INVOICES_PKG.g_debug_switch,debug_info);
                    END IF;
            END ;
            /*Bug30523386 - END */

    IF LINES_TAB.count>0 THEN
      LINES_TAB.delete;
    END IF;
/* bug 18740778 */

EXCEPTION
  WHEN OTHERS THEN
    IF (AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y') then
     AP_IMPORT_UTILITIES_PKG.Print(AP_IMPORT_INVOICES_PKG.g_debug_switch,
                                   debug_info);
    END IF;

    IF (SQLCODE < 0) then
      IF (AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y') then
       AP_IMPORT_UTILITIES_PKG.Print(AP_IMPORT_INVOICES_PKG.g_debug_switch,
                                     SQLERRM);
      END IF;
    END IF;

    l_current_invoice_status := 'N';

END;
/* bug 18740778 */
END LOOP;   -- invoice LOOP
END IF;

     debug_info := '(Import_invoice -->Execution completed for second loop:'
         ||to_char(sysdate,'YY-MON-DD HH24:MI:SS');

      IF AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y' THEN
        AP_IMPORT_UTILITIES_PKG.Print(
        AP_IMPORT_INVOICES_PKG.g_debug_switch,debug_info);
      END IF;

    debug_info := '(Import_invoice) CLOSE import_invoices';
    IF AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y' THEN
      AP_IMPORT_UTILITIES_PKG.Print(
        AP_IMPORT_INVOICES_PKG.g_debug_switch,debug_info);
    END IF;
--bug 15862708
    -- Bug 4145391
/*    IF (p_group_id IS NULL) THEN
        CLOSE import_invoices;
    ELSE
        CLOSE import_invoices_group;
    END IF;
*/
    ---------------------------------------------------------------------
    -- Step18
    -- Create batch IF batch_control is on AND has invoices created.
    -- Create batch only the first time, in subsequent commit cycles
    -- do not try to create the batch again.
    ---------------------------------------------------------------------
    debug_info := '(Import_invoice 18a) Get/Initialize batch name';
    IF AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y' THEN
      AP_IMPORT_UTILITIES_PKG.Print(
        AP_IMPORT_INVOICES_PKG.g_debug_switch,debug_info);
    END IF;

  BEGIN--veramach bug 7121842
    IF (p_batch_name IS NULL AND
        l_batch_name IS NULL AND
        NVL(l_batch_control_flag, 'N') = 'Y' AND
        l_valid_invoices_count > 0) THEN
      IF ( AP_IMPORT_UTILITIES_PKG.get_auto_batch_name(
                  p_source,
                  l_batch_name,
                  current_calling_sequence) <> TRUE ) THEN
        Raise import_invoice_failure;
      END IF;

    ELSIF (p_batch_name IS NOT NULL AND
           l_batch_name IS NULL     AND
           NVL(l_batch_control_flag, 'N') = 'Y' AND
           l_valid_invoices_count > 0) THEN
      l_batch_name := p_batch_name;
    END IF;

    IF (NVL(l_batch_control_flag,'N') = 'Y' AND
     (l_batch_id is NOT NULL)         AND
    (l_batch_name IS NOT NULL)        AND
        (l_batch_exists_flag = 'N')   AND
        (l_valid_invoices_count >0 )  AND
        (l_batch_type = 'NEW BATCH')) THEN

      debug_info := '(Import_invoice 18b) Create ap_batches';
      IF AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y' THEN
        AP_IMPORT_UTILITIES_PKG.Print(
          AP_IMPORT_INVOICES_PKG.g_debug_switch,debug_info);
      END IF;

      IF (AP_IMPORT_UTILITIES_PKG.Insert_ap_batches(
            l_batch_id,
            l_batch_name,
            --l_invoice_rec.invoice_currency_code,
            l_inv_curr_code, --bug 16384844
            --l_invoice_rec.payment_currency_code,
            l_pay_curr_code, --bug 16384844
            l_valid_invoices_count,-- bug1721820
            l_actual_invoice_total,-- bug1721820
            l_default_last_updated_by,
            current_calling_sequence) <> TRUE) THEN
        IF AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y' THEN
          AP_IMPORT_UTILITIES_PKG.Print(
            AP_IMPORT_INVOICES_PKG.g_debug_switch,
              'Insert_ap_batches<-'||current_calling_sequence);

        END IF;
        Raise import_invoice_failure;
      END IF;

      debug_info := '(Import_invoice 18c) Set batch exists flag to Y';
      IF AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y' THEN
        AP_IMPORT_UTILITIES_PKG.Print(
          AP_IMPORT_INVOICES_PKG.g_debug_switch,debug_info);
      END IF;

      l_batch_exists_flag := 'Y';

    ELSIF (NVL(l_batch_control_flag,'N') = 'Y' AND  --bug 15862708  /*bug 19892526, uncommented this condition which was commented as part of bug 15862708 fix*/
           --(NVL(AP_IMPORT_INVOICES_PKG.tab_get_info_rec(nvl(p_org_id,l_invoice_rec.org_id)).p_batch_control_flag,'N') = 'Y' AND       /*bug 19892526, commented this condition */
           (l_batch_id is NOT NULL)            AND
           (l_batch_name is NOT NULL)          AND
           ((l_batch_exists_flag = 'Y')        OR
            (l_batch_type = 'OLD BATCH'))      AND
           (l_valid_invoices_count >0 ))       THEN

      debug_info := '(Import_invoice 18d) Create ap_batches';
      IF AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y' THEN
        AP_IMPORT_UTILITIES_PKG.Print(
          AP_IMPORT_INVOICES_PKG.g_debug_switch,debug_info);
      END IF;

      IF (AP_IMPORT_UTILITIES_PKG.Update_Ap_Batches(
              l_batch_id,
              p_batch_name,
              l_valid_invoices_count,
              l_actual_invoice_total,
              l_default_last_updated_by,
              current_calling_sequence) <> TRUE) THEN
        IF AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y' THEN
          AP_IMPORT_UTILITIES_PKG.Print(
            AP_IMPORT_INVOICES_PKG.g_debug_switch,
              'Update_Ap_Batches<-'||current_calling_sequence);
        END IF;
        Raise import_invoice_failure;
      END IF;

      debug_info := '(Import_invoice 18e) Set batch exists flag to Y';
      IF AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y' THEN
        AP_IMPORT_UTILITIES_PKG.Print(
          AP_IMPORT_INVOICES_PKG.g_debug_switch,debug_info);
      END IF;

      l_batch_exists_flag := 'Y';
    ELSE
      debug_info := '(Import_invoice 18f) Do Not create batch';
      IF AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y' THEN
        AP_IMPORT_UTILITIES_PKG.Print(
          AP_IMPORT_INVOICES_PKG.g_debug_switch,debug_info);
      END IF;
    END IF;

    -----------------------------------------------------------
    -- Step 19
    -- For each commit cycle, do a commit.
    -----------------------------------------------------------
    debug_info := '(Import_invoice 19) COMMIT to the database';
    IF AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y' THEN
      AP_IMPORT_UTILITIES_PKG.Print(
        AP_IMPORT_INVOICES_PKG.g_debug_switch,debug_info);
    END IF;

    IF NVL(p_commit,'Y') = 'Y' THEN
       COMMIT;
    END IF;

    -----------------------------------------------------
    -- Step 20 Check IF there's still any record left
    --
    -----------------------------------------------------
    debug_info := '(Import_purge 20) Check IF there is still any record left';
    IF AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y' THEN
      AP_IMPORT_UTILITIES_PKG.Print(
        AP_IMPORT_INVOICES_PKG.g_debug_switch,debug_info);
    END IF;

    IF l_total_count > l_invoices_fetched THEN
      l_continue_flag := 'Y';
    ELSE
      l_continue_flag := 'N';
    END IF;

	--Bug13616489 - added debug stmt
    debug_info := '(Import_invoice 20a) l_invoices_fetched:'||l_invoices_fetched;
    IF (AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y') THEN
	  AP_IMPORT_UTILITIES_PKG.Print(
		AP_IMPORT_INVOICES_PKG.g_debug_switch,debug_info);
    END IF;

    --Bug13616489 - added debug stmt
    debug_info := '(Import_Invoices 20b) l_total_count:'||l_total_count;
    IF (AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y') THEN
	AP_IMPORT_UTILITIES_PKG.Print(
		AP_IMPORT_INVOICES_PKG.g_debug_switch,debug_info);
    END IF;

    IF AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y' THEN
      AP_IMPORT_UTILITIES_PKG.Print(
        AP_IMPORT_INVOICES_PKG.g_debug_switch,
          '------------------> l_continue_flag = '|| l_continue_flag);
    END IF;
  --veramach bug 7121842 start
  EXCEPTION
    WHEN import_invoice_failure THEN
      IF l_total_count > l_invoices_fetched THEN  --Bug8587808 Start
        l_continue_flag := 'Y';
       ELSE
        l_continue_flag := 'N';
       END IF; --Bug8587808 End
	   --Bug13616489 - added debug stmt
       debug_info := '(Import_Invoices ****EXCEPTION) l_continue_flag:'||l_continue_flag;
       IF (AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y') THEN
		  AP_IMPORT_UTILITIES_PKG.Print(
			AP_IMPORT_INVOICES_PKG.g_debug_switch,debug_info);
       END IF;
  END;
  --veramach bug 7121842 end

  END LOOP;  -- invoice group LOOP

    debug_info := '(Import_invoice -->Execute outer while loop end:'
         ||to_char(sysdate,'YY-MON-DD HH24:MI:SS');

    IF (AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y') THEN
      AP_IMPORT_UTILITIES_PKG.Print(
        AP_IMPORT_INVOICES_PKG.g_debug_switch,debug_info);
    END IF;

  ----------------------------------------------------------------------
  -- Step 21
  -- Update temporary status in ap_invoices_interface for all invoices
  --        FROM 'PROCESSING' to 'PROCESSED' AND,
  --             'REJECTING' to 'REJECTED'
  ----------------------------------------------------------------------

  debug_info := '(Import_invoice 21) Update temporary status';
    IF AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y' THEN
     AP_IMPORT_UTILITIES_PKG.Print(
     AP_IMPORT_INVOICES_PKG.g_debug_switch,debug_info);
    END IF;
  BEGIN--veramach bug 7121842
   IF (AP_IMPORT_UTILITIES_PKG.Update_temp_invoice_status(
                p_source,
                p_group_id,
                current_calling_sequence) <> TRUE) THEN
    IF AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y' THEN
      AP_IMPORT_UTILITIES_PKG.Print(
        AP_IMPORT_INVOICES_PKG.g_debug_switch,
          'Update_temp_invoice_statu<-'||current_calling_sequence);
    END IF;
    Raise import_invoice_failure;
  END IF;
  --veramach bug 7121842 start
  EXCEPTION
    WHEN import_invoice_failure THEN
    NULL;
  END;
  --veramach bug 7121842 end
   /* p_invoices_created      := nvl(l_valid_invoices_count,0);  */ --bug 14530013
  p_invoices_created      := nvl(l_invoices_created,0); --bug 14530013
  p_invoices_fetched      := l_invoices_fetched;
  p_total_invoice_amount  := l_total_invoice_amount; -- for bug 989221

  debug_info := '(Import_invoice 22) Return No of invoices fetched '||
                'during process ,p_invoices_fetched'||l_invoices_fetched;
  IF AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y' THEN
      AP_IMPORT_UTILITIES_PKG.Print(
      AP_IMPORT_INVOICES_PKG.g_debug_switch,debug_info);
  END IF;


  debug_info := 'Now Block to Raise the Business event to pass the Concurrent request_id'
               ||AP_IMPORT_INVOICES_PKG.g_conc_request_id;
  IF AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y' THEN
    AP_IMPORT_UTILITIES_PKG.Print(
      AP_IMPORT_INVOICES_PKG.g_debug_switch,debug_info);
  END IF;

--7567527 PL/SQL Block for Enhancement to raise Business events after invoices are imported
 BEGIN


  l_parameter_list := wf_parameter_list_t( wf_parameter_t('REQUEST_ID',
					                   to_char(AP_IMPORT_INVOICES_PKG.g_conc_request_id)
							   )
					     );


 --bug 7636400
 /*
 SELECT	to_char(ap_invoice_import_wfevent_s.nextval)
 INTO	l_event_key
 FROM 	dual;
 */

 SELECT to_char(AP_INV_IMPORT_EVENT_S.nextval)
 INTO   l_event_key
 FROM   dual;

 wf_event.raise( p_event_name => l_event_name,
		p_event_key  => l_event_key,
		p_parameters => l_parameter_list);

 debug_info := 'After raising workflow event : '
		        || 'event_name = ' || l_event_name
		        || ' event_key = ' || l_event_key ;
 IF AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y' THEN
    AP_IMPORT_UTILITIES_PKG.Print(
      AP_IMPORT_INVOICES_PKG.g_debug_switch,debug_info);
 END IF;

 EXCEPTION

  WHEN OTHERS THEN
   debug_info := 'Error Was Raised in raising event';
 IF AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y' THEN
    AP_IMPORT_UTILITIES_PKG.Print(
      AP_IMPORT_INVOICES_PKG.g_debug_switch,debug_info);
 END IF;
	       WF_CORE.CONTEXT('AP_IMPORT_INVOICES_PKG', 'IMPORT_INVOICES', l_event_name,
                                	                  l_event_key);
		RAISE;
 END;
debug_info := 'Returned True';
  IF AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y' THEN
    AP_IMPORT_UTILITIES_PKG.Print(
      AP_IMPORT_INVOICES_PKG.g_debug_switch,debug_info);
  END IF;
RETURN (TRUE);
EXCEPTION
  WHEN OTHERS THEN
    IF (SQLCODE < 0) THEN
      IF AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y' THEN
        AP_IMPORT_UTILITIES_PKG.Print(
          AP_IMPORT_INVOICES_PKG.g_debug_switch,SQLERRM);
      END IF;
    END IF;

    IF (SQLCODE = -54) THEN
      IF AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y' THEN
        AP_IMPORT_UTILITIES_PKG.Print(AP_IMPORT_INVOICES_PKG.g_debug_switch,
          '(Import_invoice:EXCEPTION) The invoices to be SELECTed by this ' ||
          'process are locked');
      END IF;
    END IF;

    IF import_invoices%isOPEN THEN   --bug 25231889
      CLOSE import_invoices;
    ELSIF import_invoices_int%ISOPEN THEN
      CLOSE import_invoices_int;
    ELSIF import_invoices_group%ISOPEN THEN
      CLOSE import_invoices_group;
    END IF;

    RETURN (FALSE);

END Import_INVOICES;


--===============================================================
-- Main functions: Import_purge
--
--===============================================================
FUNCTION IMPORT_PURGE(
         p_source                IN  VARCHAR2,
         p_group_id              IN  VARCHAR2,
         p_org_id                IN  NUMBER,
         p_commit_cycles         IN  NUMBER,
         p_calling_sequence      IN  VARCHAR2)
RETURN BOOLEAN IS

  -- Bug 4145391. Modified the select for the cursor to improve performance.
  -- Removed the p_group_id where clause and added it to the cursor
  -- purge_invoices_group
  CURSOR  purge_invoices IS
  SELECT  invoice_id
    FROM  ap_invoices_interface
   WHERE  source = p_source
     AND  status = 'PROCESSED'
     AND  ((p_commit_cycles IS NULL) OR
          (ROWNUM <= p_commit_cycles))
     AND  ((org_id IS NOT NULL and  p_org_id IS NOT NULL and
           org_id  = p_org_id)
         OR (p_org_id IS NULL and  org_id is NOT NULL and
            (mo_global.check_access(org_id)= 'Y'))
         OR (p_org_id IS NOT NULL and  org_id IS NULL)
         OR (p_org_id IS NULL and  org_id IS NULL))
  ORDER BY vendor_id,
           vendor_num,
           vendor_name,
           vendor_site_id,
           vendor_site_code,
           invoice_num;

  CURSOR  purge_invoices_group IS
  SELECT  invoice_id
    FROM  ap_invoices_interface
   WHERE  source = p_source
     AND  group_id = p_group_id
     AND  status = 'PROCESSED'
     AND  ((p_commit_cycles IS NULL) OR
          (ROWNUM <= p_commit_cycles))
     AND  ((org_id IS NOT NULL and  p_org_id IS NOT NULL and
           org_id  = p_org_id)
         OR (p_org_id IS NULL and  org_id is NOT NULL and
            (mo_global.check_access(org_id)= 'Y'))
         OR (p_org_id IS NOT NULL and  org_id IS NULL)
         OR (p_org_id IS NULL and  org_id IS NULL))
  ORDER BY vendor_id,
           vendor_num,
           vendor_name,
           vendor_site_id,
           vendor_site_code,
           invoice_num;

  l_continue_flag           VARCHAR2(1) := 'Y';
  l_invoice_id              NUMBER;
  import_purge_failure      EXCEPTION;
  current_calling_sequence  VARCHAR2(2000);
  debug_info                VARCHAR2(500);  /* Bug 4166583 */
  l_total_count             NUMBER := 0;
  l_counter                 NUMBER := 0;
  l_attachments_count       NUMBER;


BEGIN
  -- Update the calling sequence

  current_calling_sequence := 'Import_purge<- '||p_calling_sequence;

  debug_info := '(Import_purge ) Deleting records in interface tables...';

  IF AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y' THEN
    AP_IMPORT_UTILITIES_PKG.Print(
      AP_IMPORT_INVOICES_PKG.g_debug_switch,debug_info);
  END IF;

  -- Outside while loop for commit cycle

  IF p_group_id IS NULL THEN
     BEGIN
       SELECT  count(*)
         INTO  l_total_count
         FROM  ap_invoices_interface
        WHERE  source = p_source
          AND  status = 'PROCESSED'
          AND  (   (org_id   IS NOT NULL AND
                    p_org_id IS NOT NULL AND
                    org_id   = p_org_id)
                OR (p_org_id IS NULL AND
                    org_id is NOT NULL and
                   (mo_global.check_access(org_id)= 'Y'))
                OR (p_org_id IS NOT NULL and  org_id IS NULL)
                OR (p_org_id IS NULL and  org_id IS NULL));
     EXCEPTION
       WHEN NO_DATA_FOUND THEN
         l_continue_flag := 'N';
     END;
  ELSE
     BEGIN
       SELECT  count(*)
         INTO  l_total_count
         FROM  ap_invoices_interface
        WHERE  source = p_source
          AND  group_id = p_group_id
          AND  status = 'PROCESSED'
          AND  (   (org_id   IS NOT NULL AND
                    p_org_id IS NOT NULL AND
                    org_id   = p_org_id)
                OR (p_org_id IS NULL AND
                    org_id is NOT NULL and
                   (mo_global.check_access(org_id)= 'Y'))
                OR (p_org_id IS NOT NULL and  org_id IS NULL)
                OR (p_org_id IS NULL and  org_id IS NULL));
     EXCEPTION
       WHEN NO_DATA_FOUND THEN
         l_continue_flag := 'N';
     END;
  END IF;

  WHILE (l_continue_flag = 'Y') LOOP

    ---------------------------------------------------------------
    -- Step 1, Open cursor
    ---------------------------------------------------------------

    debug_info := '(Import_purge 1) Open purge_invoices cursor';
    IF AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y' THEN
      AP_IMPORT_UTILITIES_PKG.Print(
        AP_IMPORT_INVOICES_PKG.g_debug_switch,debug_info);
    END IF;

    -- Bug 4145391. To improve the performance of the import program coding two
    -- different cursors based on the parameter p_group_id
    IF (p_group_id IS NULL) THEN
        OPEN purge_invoices;
    ELSE
        OPEN purge_invoices_group;
    END IF;


    LOOP
    -- Invoice loop

    ---------------------------------------------------------------
    -- Step 2, Fetch invoice interface record into local variables
    --
    ----------------------------------------------------------------
    debug_info := '(Import_puege 2) Fetch purge_invoices';
    IF AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y' THEN
      AP_IMPORT_UTILITIES_PKG.Print(
        AP_IMPORT_INVOICES_PKG.g_debug_switch,debug_info);
    END IF;

    -- Bug 4145391
    IF (p_group_id IS NULL) THEN
        FETCH purge_invoices INTO l_invoice_id;
        EXIT WHEN purge_invoices%NOTFOUND OR
                  purge_invoices%NOTFOUND IS NULL;
    ELSE
        FETCH purge_invoices_group INTO l_invoice_id;
        EXIT WHEN purge_invoices_group%NOTFOUND OR
                  purge_invoices_group%NOTFOUND IS NULL;
    END IF;

    --
    -- show output values (only if debug_switch = 'Y')
    --
    debug_info := '---------> l_invoice_id = '|| to_char(l_invoice_id);
    IF AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y' THEN
      AP_IMPORT_UTILITIES_PKG.Print(
        AP_IMPORT_INVOICES_PKG.g_debug_switch,debug_info);
    END IF;

    ------------------------------------------------------------------------
    -- Step 3, Delete records for ap_invoice_lines_interface
    --         Multiple lines
    ------------------------------------------------------------------------
    debug_info := '(Import_purge 3) Delete records in ' ||
                  'ap_invoice_lines_interface...';
    IF AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y' THEN
      AP_IMPORT_UTILITIES_PKG.Print(
        AP_IMPORT_INVOICES_PKG.g_debug_switch,debug_info);
    END IF;

    DELETE FROM AP_INVOICE_LINES_INTERFACE
    WHERE invoice_id = l_invoice_id;

    ------------------------------------------------------------------------
    -- Step 4, Delete records for ap_invoices_interface
    --         Only one line
    ------------------------------------------------------------------------
    -- also delete attachments if any
    debug_info := '(Import_purge 4.1) Delete attachments if any...';
    IF AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y' THEN
      AP_IMPORT_UTILITIES_PKG.Print(
        AP_IMPORT_INVOICES_PKG.g_debug_switch,debug_info);
    END IF;

    --  delete attachments for the invoice
    debug_info := '(Import_purge 4.2) before delete attachments: '||
        'source = ' || p_source || ', invoice_id = ' || l_invoice_id;
    IF AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y' THEN
      AP_IMPORT_UTILITIES_PKG.Print(
        AP_IMPORT_INVOICES_PKG.g_debug_switch,debug_info);
    END IF;

    -- not necessary to restrict to souce
    l_attachments_count := delete_attachments(l_invoice_id);
    debug_info := '(Import_purge 4.2) delete attachments done: '||
                l_attachments_count;
    IF AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y' THEN
      AP_IMPORT_UTILITIES_PKG.Print(
        AP_IMPORT_INVOICES_PKG.g_debug_switch,debug_info);
    END IF;

    -- delete the invoice_interface record now
    debug_info := '(Import_purge 4) Delete records in ' ||
                  'ap_invoices_interface...';
    IF AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y' THEN
      AP_IMPORT_UTILITIES_PKG.Print(
        AP_IMPORT_INVOICES_PKG.g_debug_switch,debug_info);
    END IF;

    DELETE FROM AP_INVOICES_INTERFACE
    WHERE invoice_id = l_invoice_id
      AND (   (org_id    IS NOT NULL AND
               p_org_id  IS NOT NULL AND
               org_id    = p_org_id)
           OR (p_org_id  IS NULL AND
               org_id is NOT NULL AND
               (mo_global.check_access(org_id)= 'Y'))
           OR (p_org_id  IS NOT NULL AND
               org_id    IS NULL)
           OR (p_org_id  IS NULL AND
               org_id    IS NULL));

    l_counter := l_counter + 1;

    END LOOP;  -- invoice loop

    debug_info := '(Import_purge ) Close purge_invoices cursor';
    IF AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y' THEN
      AP_IMPORT_UTILITIES_PKG.Print(
        AP_IMPORT_INVOICES_PKG.g_debug_switch,debug_info);
    END IF;

    -- Bug 4145391
    IF (p_group_id IS NULL) THEN
        CLOSE purge_invoices;
    ELSE
        CLOSE purge_invoices_group;
    END IF;

    -----------------------------------------------------
    -- Step 5,  COMMIT for each commit cycle
    -----------------------------------------------------
    debug_info := '(Import_purge 5) Commit to the database';
    IF AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y' THEN
      AP_IMPORT_UTILITIES_PKG.Print(
        AP_IMPORT_INVOICES_PKG.g_debug_switch,debug_info);
    END IF;
    COMMIT;

    -----------------------------------------------------
    -- Step 6, Check if there's still any record left
    -----------------------------------------------------
    debug_info := '(Import_purge 6) Check if there is still any record left';
    IF AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y' THEN
      AP_IMPORT_UTILITIES_PKG.Print(
        AP_IMPORT_INVOICES_PKG.g_debug_switch,debug_info);
    END IF;

    If l_total_count > l_counter THEN
      l_continue_flag := 'Y';
    Else
      l_continue_flag := 'N';
    End If;

    debug_info := '---------> l_continue_flag = '|| l_continue_flag;
    IF AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y' THEN
      AP_IMPORT_UTILITIES_PKG.Print(
        AP_IMPORT_INVOICES_PKG.g_debug_switch,debug_info);
    END IF;
  END LOOP; -- Outside commit cycle loop
  RETURN (TRUE);

EXCEPTION
  WHEN OTHERS THEN

    IF AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y' THEN
      AP_IMPORT_UTILITIES_PKG.Print(
        AP_IMPORT_INVOICES_PKG.g_debug_switch,debug_info);
    END IF;

    IF (SQLCODE < 0) then
      IF AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y' THEN
        AP_IMPORT_UTILITIES_PKG.Print(
          AP_IMPORT_INVOICES_PKG.g_debug_switch,SQLERRM);
      END IF;
    END IF;

    IF (purge_invoices%ISOPEN) THEN
      CLOSE purge_invoices;
    ELSIF (purge_invoices_group%ISOPEN) THEN
      CLOSE purge_invoices_group;
    END IF;

    RETURN (FALSE);
END IMPORT_PURGE;

--===============================================================
-- Private functions: xml_import_purge
--
--===============================================================
FUNCTION XML_IMPORT_PURGE(
             p_group_id              IN  VARCHAR2,
             p_calling_sequence      IN  VARCHAR2) RETURN BOOLEAN IS

  TYPE headerlist IS TABLE OF ap_invoices_interface.invoice_id%TYPE;

  h_list                          HEADERLIST;
  current_calling_sequence        VARCHAR2(2000);
  debug_info                      VARCHAR2(500); /* Bug 4166583 */

BEGIN

  -- update calling_sequence
  current_calling_sequence := 'xml_import_purge<--'||p_calling_sequence;

  debug_info := '(XML Import Purge 1) before getting list of invoice_id';
  IF AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y' THEN
    AP_IMPORT_UTILITIES_PKG.Print(
      AP_IMPORT_INVOICES_PKG.g_debug_switch,debug_info);
  END IF;

  -- get all XML invoices with supplier rejections

  -- Bug 4145391. To improve the performance of the import program coding two
  -- different select stmts based on the parameter p_group_id
  IF (p_group_id IS NULL) THEN
      SELECT h.invoice_id BULK COLLECT
        INTO h_list
        FROM ap_invoices_interface h,
             ap_invoice_lines_interface l,
             ap_interface_rejections r
       WHERE DECODE(r.parent_table, 'AP_INVOICES_INTERFACE',
                    h.invoice_id,
                    'AP_INVOICE_LINES_INTERFACE', l.invoice_line_id)
                                           = r.parent_id
         AND h.invoice_id                  = l.invoice_id
         AND nvl(r.notify_vendor_flag,'N') = 'Y'
         AND h.status                      = 'REJECTED'
         AND h.source                      = 'XML GATEWAY'
         AND nvl(h.ORG_ID,
                 to_number(nvl(decode(SUBSTR(USERENV('CLIENT_INFO'),1,1),
                      ' ',NULL,SUBSTR(USERENV('CLIENT_INFO'),1,10)), '-99')) )
             =   to_number(nvl(decode(SUBSTR(USERENV('CLIENT_INFO'),1,1),
                      ' ',NULL,SUBSTR(USERENV('CLIENT_INFO'),1,10)), '-99'))
      GROUP BY h.invoice_id;
  ELSE
      SELECT h.invoice_id BULK COLLECT
        INTO h_list
        FROM ap_invoices_interface h,
             ap_invoice_lines_interface l,
             ap_interface_rejections r
       WHERE DECODE(r.parent_table, 'AP_INVOICES_INTERFACE',
                    h.invoice_id,
                    'AP_INVOICE_LINES_INTERFACE', l.invoice_line_id)
                                           = r.parent_id
         AND h.invoice_id                  = l.invoice_id
         AND nvl(r.notify_vendor_flag,'N') = 'Y'
         AND h.status                      = 'REJECTED'
         AND h.source                      = 'XML GATEWAY'
         AND h.group_id                    = p_group_id
         AND nvl(h.ORG_ID,
                 to_number(nvl(decode(SUBSTR(USERENV('CLIENT_INFO'),1,1),
                      ' ',NULL,SUBSTR(USERENV('CLIENT_INFO'),1,10)), '-99')) )
             =   to_number(nvl(decode(SUBSTR(USERENV('CLIENT_INFO'),1,1),
                      ' ',NULL,SUBSTR(USERENV('CLIENT_INFO'),1,10)), '-99'))
      GROUP BY h.invoice_id;
  END IF;


  debug_info := '(XML Import Purge 1.1) number of invoices to delete: '
                || nvl(h_list.count,0);
  IF AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y' THEN
    AP_IMPORT_UTILITIES_PKG.Print(
      AP_IMPORT_INVOICES_PKG.g_debug_switch,debug_info);
  END IF;

  debug_info := '(XML Import Purge 2) before deleting header rejections';
  IF AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y' THEN
    AP_IMPORT_UTILITIES_PKG.Print(
      AP_IMPORT_INVOICES_PKG.g_debug_switch,debug_info);
  END IF;

  FORALL i IN nvl(h_list.FIRST,0) .. nvl(h_list.LAST,-1)
    DELETE FROM ap_interface_rejections r
    WHERE r.parent_id = h_list(i)
    AND   r.parent_table = 'AP_INVOICES_INTERFACE';

  debug_info := '(XML Import Purge 3) before deleting line rejections';
  IF AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y' THEN
    AP_IMPORT_UTILITIES_PKG.Print(
      AP_IMPORT_INVOICES_PKG.g_debug_switch,debug_info);
  END IF;

  FORALL i IN nvl(h_list.FIRST,0) .. nvl(h_list.LAST,-1)
    DELETE FROM ap_interface_rejections r
    WHERE r.parent_id IN (SELECT l.invoice_line_id
                          FROM   ap_invoice_lines_interface l
                          WHERE  l.invoice_id  = h_list(i) )
    AND   r.parent_table = 'AP_INVOICE_LINES_INTERFACE';

  debug_info := '(XML Import Purge 4) before deleting header interface';
  IF AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y' THEN
    AP_IMPORT_UTILITIES_PKG.Print(
      AP_IMPORT_INVOICES_PKG.g_debug_switch,debug_info);
  END IF;

  -- Delete from ap_invoice_lines_interface table
  FORALL i IN nvl(h_list.FIRST,0) .. nvl(h_list.LAST,-1)
    DELETE FROM ap_invoice_lines_interface l
    WHERE  l.invoice_id = h_list(i);

  debug_info       := '(XML Import Purge 5) before deleting line interface';
  IF AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y' THEN
    AP_IMPORT_UTILITIES_PKG.Print(
      AP_IMPORT_INVOICES_PKG.g_debug_switch,debug_info);
  END IF;

  -- Delete from ap_invoices_interface table
  FORALL i IN nvl(h_list.FIRST,0) .. nvl(h_list.LAST,-1)
    DELETE FROM ap_invoices_interface h
    WHERE  h.invoice_id = h_list(i);

  debug_info := '(XML Import Purge 6) COMMIT';
  IF AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y' THEN
    AP_IMPORT_UTILITIES_PKG.Print(
      AP_IMPORT_INVOICES_PKG.g_debug_switch,debug_info);
  END IF;

  COMMIT;

  RETURN(TRUE);

EXCEPTION
  WHEN OTHERS THEN

    debug_info := 'Failed after ' || debug_info;
    IF AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y' THEN
      AP_IMPORT_UTILITIES_PKG.Print(
        AP_IMPORT_INVOICES_PKG.g_debug_switch,debug_info);
    END IF;
    RETURN(false);

END xml_import_purge;


PROCEDURE SUBMIT_PAYMENT_REQUEST(
    p_api_version             IN          VARCHAR2 DEFAULT '1.0',
    p_invoice_interface_id    IN          NUMBER,
    p_budget_control          IN          VARCHAR2 DEFAULT 'Y',
    p_needs_invoice_approval  IN          VARCHAR2 DEFAULT 'N',
    p_invoice_id              OUT NOCOPY  NUMBER,
    x_return_status           OUT NOCOPY  VARCHAR2,
    x_msg_count               OUT NOCOPY  NUMBER,
    x_msg_data                OUT NOCOPY  VARCHAR2,
    x_rejection_list          OUT NOCOPY  rejection_tab_type,
    p_calling_sequence        IN          VARCHAR2,
    p_commit                  IN          VARCHAR2 DEFAULT 'Y',
    p_batch_name              IN          VARCHAR2 DEFAULT NULL, --Bug 8361660
    p_conc_request_id         IN          NUMBER   DEFAULT NULL  --Bug 8492591
) IS


  l_batch_error_flag              VARCHAR2(1);
  l_invoices_fetched              NUMBER;
  l_invoices_created              NUMBER;
  l_total_invoice_amount          NUMBER;
  l_print_batch                   VARCHAR2(1);

  payment_request_failure         EXCEPTION;
  current_calling_sequence        VARCHAR2(2000);
  debug_info                      VARCHAR2(500);

  l_invoice_id                    NUMBER;
  l_source                        VARCHAR2(80);
  l_holds_count                   NUMBER;
  l_approval_status               VARCHAR2(30);
  l_funds_return_code             VARCHAR2(30);
  l_debug_switch                  VARCHAR2(1); --bug 15862708

  CURSOR c_rejections IS
  SELECT parent_table,
         parent_id,
         reject_lookup_code
  FROM   ap_interface_rejections
  WHERE  parent_table = 'AP_INVOICES_INTERFACE'
  AND    parent_id = p_invoice_interface_id
  UNION
  SELECT parent_table,
         parent_id,
         reject_lookup_code
  FROM   ap_interface_rejections
  WHERE  parent_table = 'AP_INVOICE_LINES_INTERFACE'
  AND    parent_id IN (SELECT invoice_line_id
                       FROM   ap_invoice_lines_interface
                       WHERE  invoice_id = p_invoice_interface_id);

BEGIN

  -- Update the calling sequence and initialize variables
  current_calling_sequence := 'Submit_Payment_Request<- '||p_calling_sequence;

    IF (G_LEVEL_STATEMENT >= G_CURRENT_RUNTIME_LEVEL) THEN
      l_debug_switch  := 'Y';
    END IF;


  -- Give error message if the interface invoice id is not provided
  IF p_invoice_interface_id IS NULL THEN

     IF (AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y') THEN
         AP_IMPORT_UTILITIES_PKG.Print(
               AP_IMPORT_INVOICES_PKG.g_debug_switch,
                'No invoice_id<- '||current_calling_sequence);
     END IF;

     FND_MESSAGE.Set_Name('SQLAP', 'AP_IMP_NO_INVOICE_ID');
     x_msg_data := FND_MESSAGE.Get;

     x_return_status := 'F';
     return;

  ELSE

     SELECT source
     INTO   l_source
     FROM   ap_invoices_interface
     WHERE  invoice_id = p_invoice_interface_id;


     IF (AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y') THEN
         AP_IMPORT_UTILITIES_PKG.Print(
               AP_IMPORT_INVOICES_PKG.g_debug_switch,
                'Calling Import_Invoices<- '||current_calling_sequence);
     END IF;

     -- Calling the import invoices routine to import the payment request
     -- invoices
     IF (IMPORT_INVOICES(
            p_batch_name,  --p_batch_name Bug 8361660
            NULL,  --p_gl_date
            NULL,  --p_hold_code
            NULL,  --p_hold_reason
            NULL,     --p_commit_cycles
            l_source,  --p_source
            NULL,  --p_group_id
            p_conc_request_id, --Bug 8492591
            l_debug_switch,   --p_debug_switch
            NULL,  --p_org_id,
            l_batch_error_flag,
            l_invoices_fetched,
            l_invoices_created,
            l_total_invoice_amount,
            l_print_batch,
            current_calling_sequence,
            p_invoice_interface_id,
            p_needs_invoice_approval,
            p_commit) <> TRUE) THEN

          IF (AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y') THEN
              AP_IMPORT_UTILITIES_PKG.Print(
                   AP_IMPORT_INVOICES_PKG.g_debug_switch,
                    'Error during import<- '||current_calling_sequence);
          END IF;

          Raise payment_request_failure;
     END IF; -- Import Invoices


     -- If no invoices are created then get the list of rejections and
     -- send rejections to the calling routine
     IF l_invoices_created = 0 THEN

        IF (AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y') THEN
            AP_IMPORT_UTILITIES_PKG.Print(
                 AP_IMPORT_INVOICES_PKG.g_debug_switch,
                  'No invoices created<- '||current_calling_sequence);
        END IF;

        x_return_status := 'R';

        OPEN c_rejections;
        FETCH c_rejections BULK COLLECT INTO x_rejection_list;
        CLOSE c_rejections;

     ELSE
        x_return_status := 'S';

     END IF;


     IF g_invoice_id IS NOT NULL THEN

        l_invoice_id := g_invoice_id;
        p_invoice_id := g_invoice_id;

        IF (AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y') THEN
            AP_IMPORT_UTILITIES_PKG.Print(
                 AP_IMPORT_INVOICES_PKG.g_debug_switch,
                  'Calling invoice validation<- '||current_calling_sequence);
        END IF;


        -- Calling the approve routine to validate the invoices that are
        -- imported
        ap_approval_pkg.approve
                 ('',  -- p_run_option
                  '',  -- p_invoice_batch_id
                  '',  -- p_begin_invoice_date
                  '',  -- p_end_invoice_date
                  '',  -- p_vendor_id
                  '',  -- p_pay_group
                  l_invoice_id,
                  '',  -- p_entered_by
                  '',  -- p_set_of_books_id
                  '',  -- p_trace_option
                  '',  -- p_conc_flag
                  l_holds_count,
                  l_approval_status,
                  l_funds_return_code,
                  'PAYMENT REQUEST',
                  current_calling_sequence,
                  l_debug_switch,
                  p_budget_control,
                  p_commit);

        x_return_status := 'S';

        IF (AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y') THEN
            AP_IMPORT_UTILITIES_PKG.Print(
                 AP_IMPORT_INVOICES_PKG.g_debug_switch,
                  'Validation complete<- '||current_calling_sequence);
        END IF;

     END IF;

  END IF;

  g_invoice_id := null;

EXCEPTION
  WHEN no_data_found THEN
     FND_MESSAGE.Set_Name('SQLAP', 'AP_IMP_NO_INVOICE_ID');
     x_msg_data := FND_MESSAGE.Get;
     x_return_status := 'F';

  WHEN OTHERS THEN
    IF (SQLCODE < 0) THEN
      IF AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y' THEN
         AP_IMPORT_UTILITIES_PKG.Print(
          AP_IMPORT_INVOICES_PKG.g_debug_switch,SQLERRM);
      END IF;
      x_msg_data := SQLERRM;
      x_return_status := 'F';
    END IF;

END SUBMIT_PAYMENT_REQUEST;

FUNCTION get_info_1 (
          p_org_id                         IN         NUMBER,
          p_gl_date                        IN OUT NOCOPY DATE,
          p_calling_sequence               IN        VARCHAR2,
          p_source                         IN         VARCHAR2, --bug 5382889. LE TimeZone
          p_invoice_date                   IN         DATE,     -- bug 5382889. LE TimeZone
          p_goods_received_date            IN         DATE,     -- bug 5382889. LE TimeZone
          p_get_info_rec                   OUT NOCOPY AP_IMPORT_INVOICES_PKG.get_info_rec
        )
RETURN BOOLEAN
IS

  l_status                   VARCHAR2(10);
  l_industry                 VARCHAR2(10);
  get_info_failure           EXCEPTION;
  current_calling_sequence   VARCHAR2(2000);
  debug_info                 VARCHAR2(500);
  l_ext_precision            NUMBER(2);
  --bug 15862708
  l_base_currency_code       ap_system_parameters_all.base_currency_code%TYPE;
  l_set_of_books_id          ap_system_parameters_all.set_of_books_id%TYPE;




  l_inv_gl_date                DATE;   --Bug 5382889. LE Timezone
  l_rts_txn_le_date            DATE;   --Bug 5382889. LE Timezone
  l_inv_le_date                DATE;   --Bug 5382889. LE Timezone
  l_sys_le_date                DATE;   --Bug 5382889. LE Timezone

  l_asset_book_count           NUMBER;
  --tab_get_info_rec  AP_IMPORT_INVOICES_PKG.table_get_info_rec; --bug 15862708

             p_set_of_books_id                ap_system_parameters_all.set_of_books_id%TYPE;
             p_multi_currency_flag            ap_system_parameters_all.multi_currency_flag%TYPE;
             p_make_rate_mandatory_flag       ap_system_parameters_all.make_rate_mandatory_flag%TYPE;
             p_default_exchange_rate_type     ap_system_parameters_all.default_exchange_rate_type%TYPE;
             p_base_currency_code             ap_system_parameters_all.base_currency_code%TYPE;
             p_batch_control_flag             varchar2(2);
             p_invoice_currency_code          ap_system_parameters_all.invoice_currency_code%TYPE;
             p_base_min_acct_unit             number;
             p_base_precision                 number;
             p_sequence_numbering             varchar2(30);
             p_awt_include_tax_amt            ap_system_parameters_all.awt_include_tax_amt%TYPE;
             pp_gl_date                        date;
             p_transfer_desc_flex_flag        ap_system_parameters_all.transfer_desc_flex_flag%TYPE;
             p_gl_date_from_receipt_flag      ap_system_parameters_all.gl_date_from_receipt_flag%TYPE;
             p_purch_encumbrance_flag         financials_system_params_all.purch_encumbrance_flag%TYPE;
   	         p_retainage_ccid		          financials_system_params_all.retainage_code_combination_id%TYPE;
             P_pa_installed                   varchar2(2);
             p_chart_of_accounts_id           gl_sets_of_books.chart_of_accounts_id%type;
             p_inv_doc_cat_override           ap_system_parameters_all.inv_doc_category_override%TYPE;
             p_calc_user_xrate                ap_system_parameters_all.calc_user_xrate%TYPE;
             p_approval_workflow_flag         ap_system_parameters_all.approval_workflow_flag%TYPE;
             p_freight_code_combination_id    ap_system_parameters_all.freight_code_combination_id%TYPE;
   	         p_allow_interest_invoices	      ap_system_parameters_all.auto_calculate_interest_flag%TYPE;
   	         p_add_days_settlement_date       ap_system_parameters_all.add_days_settlement_date%TYPE;
             p_disc_is_inv_less_tax_flag      ap_system_parameters_all.disc_is_inv_less_tax_flag%TYPE;
             p_asset_book_type                varchar2(100);

BEGIN
  -- Update the calling sequence

  current_calling_sequence :=
    'AP_Import_Utilities_Pkg.Get_info<-'||P_calling_sequence;

if  tab_get_info_rec.exists(p_org_id) then
/*
     --p_org_id                          :=    tab_get_info_rec(p_org_id).p_org_id                      ;
     p_set_of_books_id                 :=    tab_get_info_rec(p_org_id).p_set_of_books_id             ;
     p_multi_currency_flag             :=    tab_get_info_rec(p_org_id).p_multi_currency_flag         ;
     p_make_rate_mandatory_flag        :=    tab_get_info_rec(p_org_id).p_make_rate_mandatory_flag    ;
     p_default_exchange_rate_type      :=    tab_get_info_rec(p_org_id).p_default_exchange_rate_type  ;
     p_base_currency_code              :=    tab_get_info_rec(p_org_id).p_base_currency_code          ;
     p_batch_control_flag              :=    tab_get_info_rec(p_org_id).p_batch_control_flag          ;
     p_invoice_currency_code           :=    tab_get_info_rec(p_org_id).p_invoice_currency_code       ;
     p_base_min_acct_unit              :=    tab_get_info_rec(p_org_id).p_base_min_acct_unit          ;
     p_base_precision                  :=    tab_get_info_rec(p_org_id).p_base_precision              ;
     p_sequence_numbering              :=    tab_get_info_rec(p_org_id).p_sequence_numbering          ;
     p_awt_include_tax_amt             :=    tab_get_info_rec(p_org_id).p_awt_include_tax_amt         ;
     p_gl_date                         :=    tab_get_info_rec(p_org_id).p_gl_date                     ;
     p_trnasfer_desc_flex_flag         :=    tab_get_info_rec(p_org_id).p_trnasfer_desc_flex_flag     ;
     p_gl_date_from_receipt_flag       :=    tab_get_info_rec(p_org_id).p_gl_date_from_receipt_flag   ;
     p_purch_encumbrance_flag          :=    tab_get_info_rec(p_org_id).p_purch_encumbrance_flag      ;
     p_retainage_ccid		           :=    tab_get_info_rec(p_org_id).p_retainage_ccid		      ;
     P_pa_installed                    :=    tab_get_info_rec(p_org_id).P_pa_installed                ;
     p_chart_of_accounts_id            :=    tab_get_info_rec(p_org_id).p_chart_of_accounts_id        ;
     p_inv_doc_cat_override            :=    tab_get_info_rec(p_org_id).p_inv_doc_cat_override        ;
     p_calc_user_xrate                 :=    tab_get_info_rec(p_org_id).p_calc_user_xrate             ;
     --p_calling_sequence                :=    tab_get_info_rec(p_org_id).p_calling_sequence            ;
     p_approval_workflow_flag          :=    tab_get_info_rec(p_org_id).p_approval_workflow_flag      ;
     p_freight_code_combination_id     :=    tab_get_info_rec(p_org_id).p_freight_code_combination_id ;
     p_allow_interest_invoices	       :=    tab_get_info_rec(p_org_id).p_allow_interest_invoices	  ;
     p_add_days_settlement_date        :=    tab_get_info_rec(p_org_id).p_add_days_settlement_date    ;
     p_disc_is_inv_less_tax_flag       :=    tab_get_info_rec(p_org_id).p_disc_is_inv_less_tax_flag   ;
     p_asset_book_type                 :=    tab_get_info_rec(p_org_id).p_asset_book_type             ;
     */
     p_get_info_rec :=tab_get_info_rec(p_org_id);

else

  debug_info := '(Get_info 1) Read from ap_system_parameters';
  IF (AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y') THEN
     AP_IMPORT_UTILITIES_PKG.Print(AP_IMPORT_INVOICES_PKG.g_debug_switch,debug_info);
  END IF;

begin
  SELECT
          set_of_books_id,
          multi_currency_flag,
          make_rate_mandatory_flag,
          default_exchange_rate_type,
          base_currency_code,
          aps.invoice_currency_code,
          awt_include_tax_amt,
       -- ussgl_transaction_code, - Bug 4277744
          transfer_desc_flex_flag,
          gl_date_from_receipt_flag,
          inv_doc_category_override,
          NVL(calc_user_xrate, 'N'),
          NVL(approval_workflow_flag,'N'),
          freight_code_combination_id ,
	  /*we need to get the value of allow_interest_invoices
	  from system_parameters versus product setup, since the value
	  in the product setup is only for defaulting into suppliers,
	  whereas the value in asp decides whether we create INT invoices
	  or not*/
	  asp.auto_calculate_interest_flag,
	  --bugfix:4930111
	  asp.add_days_settlement_date,
          NVL(asp.disc_is_inv_less_tax_flag, 'N') /* bug 4931755 */
     INTO
       p_set_of_books_id,
       p_multi_currency_flag,
       p_make_rate_mandatory_flag,
       p_default_exchange_rate_type,
       p_base_currency_code,
       p_invoice_currency_code,
       p_awt_include_tax_amt,
        --Bug 4277744
       p_transfer_desc_flex_flag,
       p_gl_date_from_receipt_flag,
       p_inv_doc_cat_override,
       p_calc_user_xrate,
       p_approval_workflow_flag,
       p_freight_code_combination_id,
	    p_allow_interest_invoices,
	    p_add_days_settlement_date,
       p_disc_is_inv_less_tax_flag
    FROM  ap_system_parameters_all asp,
          ap_product_setup aps
   WHERE  asp.org_id = p_org_id;
   exception
   when others then
   null;
   end;

   l_base_currency_code:=p_base_currency_code ;
   l_set_of_books_id := p_set_of_books_id  ;

  debug_info := '(Get_info 2) Get Batch Control Profile Option';
  IF (AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y') THEN
     AP_IMPORT_UTILITIES_PKG.Print(AP_IMPORT_INVOICES_PKG.g_debug_switch,debug_info);
  END IF;

  BEGIN
    FND_PROFILE.GET('AP_USE_INV_BATCH_CONTROLS',p_batch_control_flag); /* bug 18111953 */

  EXCEPTION
    WHEN OTHERS THEN
    p_batch_control_flag := 'N';
  END ;

  debug_info := '(Get_info 3) Get encumbrance option';
  IF (AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y') THEN
     AP_IMPORT_UTILITIES_PKG.Print(AP_IMPORT_INVOICES_PKG.g_debug_switch,debug_info);
  END IF;

  SELECT  purch_encumbrance_flag, retainage_code_combination_id
    INTO  p_purch_encumbrance_flag,
          p_retainage_ccid
    FROM  financials_system_params_all
   WHERE  org_id = p_org_id;

  debug_info := '(Get_info 4) Get minimum_accountable_unit';
  IF (AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y') then
    AP_IMPORT_UTILITIES_PKG.Print(AP_IMPORT_INVOICES_PKG.g_debug_switch,debug_info);
  END IF;

  FND_CURRENCY.GET_INFO(
          l_base_currency_code  ,
          p_base_precision ,
          l_ext_precision ,
          p_base_min_acct_unit);

  debug_info := '(Get_info 5) Get p_sequence_numbering';
  IF (AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y') THEN
    AP_IMPORT_UTILITIES_PKG.Print(AP_IMPORT_INVOICES_PKG.g_debug_switch,debug_info);
  END IF;

  p_sequence_numbering := FND_PROFILE.VALUE('UNIQUE:SEQ_NUMBERS');


  debug_info := '(Get_info 6) Get gl_date based on report parameters';
  IF (AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y') THEN
     AP_IMPORT_UTILITIES_PKG.Print(AP_IMPORT_INVOICES_PKG.g_debug_switch,debug_info);
  END IF;

  -- Bug 5645581. Gl_date will calculated at the Import_Invoices
  -- Procedure in the Main Package
  /*IF p_source = 'ERS' THEN     -- bug 5382889, LE TimeZone

    debug_info := 'Determine gl_date from ERS invoice';

    IF (AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y') THEN
      Print(AP_IMPORT_INVOICES_PKG.g_debug_switch, debug_info);
    END IF;

    l_rts_txn_le_date :=  INV_LE_TIMEZONE_PUB.Get_Le_Day_For_Ou(
                          p_trxn_date    => nvl(p_goods_received_date, p_invoice_date)
                         ,p_ou_id        => p_org_id);

    l_inv_le_date :=  INV_LE_TIMEZONE_PUB.Get_Le_Day_For_Ou(
                          p_trxn_date    => p_invoice_date
                         ,p_ou_id        => p_org_id);

    l_sys_le_date :=  INV_LE_TIMEZONE_PUB.Get_Le_Day_For_Ou(
                          p_trxn_date    => sysdate
                         ,p_ou_id        => p_org_id);


      -- The gl_date id determined from the flag gl_date_from_receipt_flag
      -- If the flag = 'I' -- take Invoice_date
      --             = 'S' -- take System date
      --             = 'N' -- take nvl(receipt_date, invoice_date)
      --             = 'Y' -- take nvl(receipt_date, sysdate)
      -- Note here that the Invoice date is no longer the same as the receipt_date,
      -- i.e. the RETURN tranasaction_date , so case I and N are no longer the same

    debug_info := 'Determine invoice gl_date from LE Timezone API ';
    IF (AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y') THEN
      Print(AP_IMPORT_INVOICES_PKG.g_debug_switch, debug_info);
    END IF;

    If (p_gl_date_from_receipt_flag = 'I') Then
        l_inv_gl_date := l_inv_le_date;
    Elsif (p_gl_date_from_receipt_flag = 'N') Then
        l_inv_gl_date := nvl(l_rts_txn_le_date, l_inv_le_date);
    Elsif (p_gl_date_from_receipt_flag = 'S') Then
        l_inv_gl_date := l_sys_le_date;
    Elsif (p_gl_date_from_receipt_flag = 'Y') then
        l_inv_gl_date := nvl(l_rts_txn_le_date, l_sys_le_date);
    End if;

    p_gl_date  := l_inv_gl_date;

  ELSE
    IF (p_gl_date IS NULL) THEN
      IF (p_gl_date_from_receipt_flag IN ('S','Y')) THEN
        debug_info := '(Get_info 6a) GL Date is Sysdate';
        IF (AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y') THEN
          AP_IMPORT_UTILITIES_PKG.Print(AP_IMPORT_INVOICES_PKG.g_debug_switch,debug_info);
        END IF;

        p_gl_date := sysdate;

      ELSE
        debug_info := '(Get_info 6b) GL Date should be Invoice Date';
        IF (AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y') THEN
          AP_IMPORT_UTILITIES_PKG.Print(AP_IMPORT_INVOICES_PKG.g_debug_switch,debug_info);
        END IF;
      END IF;
    END IF;
  END IF;

  p_gl_date := trunc(p_gl_date); */
  debug_info := '(Get_info 7) Check if PA is installed';
  IF (AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y') THEN
    AP_IMPORT_UTILITIES_PKG.Print(AP_IMPORT_INVOICES_PKG.g_debug_switch,debug_info);
  END IF;

  IF (FND_INSTALLATION.GET(275, 275, l_status, l_industry)) THEN
    IF (l_status <> 'I') THEN
      P_PA_INSTALLED := 'N';
    ELSE
      P_PA_INSTALLED := 'Y';
      AP_IMPORT_INVOICES_PKG.g_pa_allows_overrides :=
         NVL(FND_PROFILE.VALUE('PA_ALLOW_FLEXBUILDER_OVERRIDES'), 'N');
    END IF;
  ELSE
    RAISE get_info_failure;
  END IF;

  IF (AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y') THEN
    AP_IMPORT_UTILITIES_PKG.Print(AP_IMPORT_INVOICES_PKG.g_debug_switch,
        '------------------> l_status = '|| l_status
        ||' l_industry  = '   ||l_industry
        ||' p_pa_installed = '||p_pa_installed);  --bug 18465967. changed tab_get_info_rec(p_org_id).p_pa_installed to p_pa_installed
  END IF;

  debug_info := '(Get_info 8) Get chart_of_accounts_id from p_set_of_books_id';
  IF (AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y') THEN
    AP_IMPORT_UTILITIES_PKG.Print(AP_IMPORT_INVOICES_PKG.g_debug_switch,debug_info);
  END IF;

  SELECT chart_of_accounts_id
    INTO p_chart_of_accounts_id
    FROM gl_sets_of_books
   WHERE set_of_books_id = l_set_of_books_id;


  -- Bug 5448579
 /* debug_info := '(Get_info 9) Get Asset Book Type Code';
  IF (AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y') THEN
    AP_IMPORT_UTILITIES_PKG.Print(AP_IMPORT_INVOICES_PKG.g_debug_switch,debug_info);
  END IF;
  BEGIN
    SELECT count(*)
    INTO l_asset_book_count
    FROM fa_book_controls bc
    WHERE bc.book_class = 'CORPORATE'
    AND bc.set_of_books_id = p_set_of_books_id
    AND bc.date_ineffective IS NULL;

    IF (l_asset_book_count = 1) THEN
      SELECT bc.book_type_code
      INTO p_asset_book_type
      FROM fa_book_controls bc
      WHERE  bc.book_class = 'CORPORATE'   --bug6847888
      AND bc.set_of_books_id = p_set_of_books_id
      AND bc.date_ineffective IS NULL;

    ELSE
      p_asset_book_type := NULL;
    END IF;

  EXCEPTION
      -- No need to error handle if FA information not available.
      WHEN no_data_found THEN
        NULL;
      WHEN OTHERS THEN
        NULL;
  END;*/ --bug 7584682

 p_asset_book_type := NULL; --bug 7584682
 --bug 15862708

tab_get_info_rec(p_org_id).p_set_of_books_id        	 := p_set_of_books_id            ;
tab_get_info_rec(p_org_id).p_multi_currency_flag         := p_multi_currency_flag        ;
tab_get_info_rec(p_org_id).p_make_rate_mandatory_flag    := p_make_rate_mandatory_flag   ;
tab_get_info_rec(p_org_id).p_default_exchange_rate_type  := p_default_exchange_rate_type ;
tab_get_info_rec(p_org_id).p_base_currency_code          := p_base_currency_code         ;
tab_get_info_rec(p_org_id).p_batch_control_flag          := p_batch_control_flag         ;
tab_get_info_rec(p_org_id).p_invoice_currency_code       := p_invoice_currency_code      ;
tab_get_info_rec(p_org_id).p_base_min_acct_unit          := p_base_min_acct_unit         ;
tab_get_info_rec(p_org_id).p_base_precision              := p_base_precision             ;
tab_get_info_rec(p_org_id).p_sequence_numbering          := p_sequence_numbering         ;
tab_get_info_rec(p_org_id).p_awt_include_tax_amt         := p_awt_include_tax_amt        ;
tab_get_info_rec(p_org_id).p_gl_date                     := p_gl_date                    ;
tab_get_info_rec(p_org_id).p_transfer_desc_flex_flag     := p_transfer_desc_flex_flag    ;
tab_get_info_rec(p_org_id).p_gl_date_from_receipt_flag   := p_gl_date_from_receipt_flag  ;
tab_get_info_rec(p_org_id).p_purch_encumbrance_flag      := p_purch_encumbrance_flag     ;
tab_get_info_rec(p_org_id).p_retainage_ccid		 := p_retainage_ccid		 ;
tab_get_info_rec(p_org_id).P_pa_installed                := P_pa_installed               ;
tab_get_info_rec(p_org_id).p_chart_of_accounts_id        := p_chart_of_accounts_id       ;
tab_get_info_rec(p_org_id).p_inv_doc_cat_override        := p_inv_doc_cat_override       ;
tab_get_info_rec(p_org_id).p_calc_user_xrate             := p_calc_user_xrate            ;
tab_get_info_rec(p_org_id).p_approval_workflow_flag      := p_approval_workflow_flag     ;
tab_get_info_rec(p_org_id).p_freight_code_combination_id := p_freight_code_combination_id;
tab_get_info_rec(p_org_id).p_allow_interest_invoices	 := p_allow_interest_invoices	  ;
tab_get_info_rec(p_org_id).p_add_days_settlement_date    := p_add_days_settlement_date   ;
tab_get_info_rec(p_org_id).p_disc_is_inv_less_tax_flag   := p_disc_is_inv_less_tax_flag  ;
tab_get_info_rec(p_org_id).p_asset_book_type             := p_asset_book_type            ;
--tab_get_info_rec(p_org_id).p_batch_control_flag          := 'Y'; /* bug 18111953 */



  debug_info := '(Get_info 9) Get system tolerances';
  IF (AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y') THEN
    AP_IMPORT_UTILITIES_PKG.Print(AP_IMPORT_INVOICES_PKG.g_debug_switch,debug_info);
  END IF;

     p_get_info_rec := tab_get_info_rec(p_org_id);

END IF;

  RETURN (TRUE);


EXCEPTION
 WHEN OTHERS then
   IF (AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y') THEN
     AP_IMPORT_UTILITIES_PKG.Print(AP_IMPORT_INVOICES_PKG.g_debug_switch,debug_info);
   END IF;

   IF (SQLCODE < 0) then
     IF (AP_IMPORT_INVOICES_PKG.g_debug_switch = 'Y') THEN
       AP_IMPORT_UTILITIES_PKG.Print(AP_IMPORT_INVOICES_PKG.g_debug_switch,SQLERRM);
     END IF;
   END IF;

   RETURN (FALSE);

END get_info_1;

END AP_IMPORT_INVOICES_PKG;

