REM $Header: ap_inc_payment_schedules_sel.sql 120.0.12010000.9 2016/05/24 18:39:58 anacastr noship $
REM +===========================================================================+
REM |    Copyright (c) 2001, 2016 Oracle Corporation, Redwood Shores, CA, USA         |
REM |                         All rights reserved.                              |
REM +===========================================================================+
REM | FILENAME                                                                  |
REM | ap_inc_pay_schedules_sel.sql                                              |
REM |                                                                           |
REM | DESCRIPTION                                                               |
REM | This script will select all the invoices which have incorrect data in     |
REM | payment schedules, that is if amount_remaining/payment_status_flag is     |
REM | wrong or NULL.It also selects invoices which have incorrect amount_paid / |
REM | payment_status_flag in invoice headers.                                   |
REM | Overpaid invoices will also be considered and those invoices will be      |
REM | inserted into a temp table ap_overpaid_invs_17942317 which will lateron    |
REM | be correct by the user.                                                   |
REM |                                                                           |
REM | EXECUTE COMMAND LINE                                                      |
REM | sqlplus <login>/<password>@<database> @ap_inc_pay_schedules_sel.sql       |
REM |                                                                           |
REM | BUG 17942317                                                               |
REM |                                                                           |
REM | HISTORY                                                                   |
REM | Created by SERABELL                                                       |
REM | Changes made for bug 10360292 by DAWASTHI                                 |
REM +===========================================================================+
REM dbdrv: none

PROMPT ________________________________________________________
PROMPT
PROMPT Following are the parameters that would be asked for
PROMPT by the script, along with their meanings:
PROMPT
PROMPT Org_ID : Provide the org_id for which you want to correct the data.
PROMPT
PROMPT Email Id : The script has an optional parameter for Email ID, if the 
PROMPT user wants to receive the log file through mail. 
PROMPT
PROMPT Enter value for start_date in (DD-MON-YYYY) format (Eg 01-JAN-2008)
PROMPT Enter value for end_date in (DD-MON-YYYY) format (Eg 31-DEC-2008)
PROMPT ________________________________________________________

SET SERVEROUTPUT ON SIZE 1000000
SET VERIFY OFF
WHENEVER SQLERROR EXIT FAILURE ROLLBACK;
WHENEVER OSERROR EXIT FAILURE ROLLBACK;

DECLARE
  l_count               NUMBER;
  l_file_location       v$parameter.value%TYPE;   
  l_message             VARCHAR2(500);
  l_org_id              NUMBER := &&l_org_id;
  l_instance_name       VARCHAR2(100);
  l_host_name           VARCHAR2(100);  
  l_email_id VARCHAR2(255) := '&Email_id';
  l_email_flag          BOOLEAN DEFAULT FALSE;

BEGIN
	AP_Acctg_Data_Fix_PKG.Open_Log_Out_Files(17942317||'-diag',l_file_location);
	AP_Acctg_Data_Fix_PKG.Print('<html><body>');
	
  -----------------------------------------------------------------------------
  --               Printing instance details
  -----------------------------------------------------------------------------

  BEGIN
    SELECT instance_name, host_name
      INTO l_instance_name, l_host_name
      FROM v$instance;
    AP_Acctg_Data_Fix_PKG.Print('Selection script executed on instance '||
       l_instance_name||' host_name '||l_host_name||' on '||sysdate);
  EXCEPTION
  WHEN OTHERS THEN
    AP_Acctg_Data_Fix_PKG.Print('While querying instance name');
    l_message := 'Exception :: '||SQLERRM||'';
    AP_Acctg_Data_Fix_PKG.Print(l_message);
  END;

  ------------------------------------------------------------------	
  
	---------------------------------------------------------------------------
	-- Step 1: Drop the temporary tables if already exists
	---------------------------------------------------------------------------
	AP_Acctg_Data_Fix_PKG.Print('Dropping the Driver table if exists <p>');
  
	BEGIN
		EXECUTE IMMEDIATE
		'DROP TABLE ap_temp_data_driver_17942317';
	EXCEPTION
		WHEN OTHERS THEN
		l_message := 'Driver table ap_temp_data_driver_17942317 does not exists';
		FND_File.Put_Line(fnd_file.output,l_message);
	END; 

	AP_Acctg_Data_Fix_PKG.Print('Dropping the Temp table if exists <p>');

	BEGIN
		EXECUTE IMMEDIATE
		'DROP TABLE ap_overpaid_invs_17942317';
	EXCEPTION
		WHEN OTHERS THEN
		l_message := 'Temp table ap_overpaid_invs_17942317 does not exists';
		FND_File.Put_Line(fnd_file.output,l_message);
	END; 

	--------------------------------------------------------------------------
	-- Step 2: create backup tables and driver tables
	--------------------------------------------------------------------------
 
	BEGIN
		EXECUTE IMMEDIATE
		'CREATE TABLE ap_temp_data_driver_17942317 AS        
		SELECT invoice_id
			,invoice_num
			,org_id
			,description Reason
			,''Y'' process_flag
		FROM ap_invoices
		WHERE 1=2';
	EXCEPTION
		WHEN OTHERS THEN
		l_message := 'EXCEPTION :: '||SQLERRM ||
                  ' in creating ap_temp_data_driver_17942317';
		FND_File.Put_Line(fnd_file.output,l_message);
		dbms_output.put_line(l_message||sqlerrm);
	END;	

	BEGIN
		EXECUTE IMMEDIATE
		'CREATE TABLE ap_overpaid_invs_17942317 AS        
	        SELECT ai.invoice_id
			  ,ai.invoice_num
			,ai.invoice_amount
			,aps.amount_remaining
			,aps.amount_remaining "ACTUAL_AMOUNT_TOPAY"
			,ai.amount_paid 
			,ai.amount_paid "EXCESS_AMOUNT_PAID"
			,as1.vendor_name
			,ass1.vendor_site_code
			,ai.vendor_id 
			,ai.vendor_site_id
			,ai.org_id
			,''Y'' process_flag
		FROM ap_invoices ai,ap_payment_schedules aps,
			ap_suppliers as1,ap_supplier_sites_all ass1
		WHERE ai.invoice_id=aps.invoice_id
		AND ai.vendor_id=as1.vendor_id
		AND ai.vendor_site_id=ass1.vendor_site_id
		AND 1=2';
	EXCEPTION
		WHEN OTHERS THEN
		l_message := 'EXCEPTION :: '||SQLERRM ||
                  ' in creating ap_overpaid_invs_17942317';
		FND_File.Put_Line(fnd_file.output,l_message);
		dbms_output.put_line(l_message||sqlerrm);
	END;

	BEGIN
		MO_GLOBAL.SET_POLICY_CONTEXT('S',&&l_org_id);

		--Table ap_temp_data_driver_17942317 will have the data of all invoices with incorrect payment scedules/amount paid in it.
		--&&l_org_id will be provided by customers for the org they want to run
		--This condition for org_id has been put in place as part of performance.

		EXECUTE IMMEDIATE
	        'INSERT INTO ap_temp_data_driver_17942317 
			--------------------------------------------------------------------------
			-- 1: Invoices where Amount paid is incorrect.
			--------------------------------------------------------------------------
			SELECT distinct ap.invoice_id,
					ap.invoice_num,
					ap.org_id,
					ap.Reason,
					''Y'' process_flag
			FROM 
				(SELECT ''Incorrect Amt Paid'' Reason
						,ai.invoice_id
						,ai.invoice_num
          					,ai.org_id
						,ai.invoice_amount
						,ai.amount_paid
						,(SELECT AP_UTILITIES_PKG.ap_round_currency(SUM(aid.amount) *
							NVL(ai.payment_cross_rate,1),ai.payment_currency_code)
                 				  FROM ap_invoice_distributions aid,ap_invoice_lines ail
						  WHERE ail.invoice_id=ai.invoice_id
						  AND aid.invoice_id=ai.invoice_id
						  AND ail.line_number = aid.invoice_line_number  
						  AND aid.prepay_distribution_id is not null
	 					  AND nvl(ail.invoice_includes_prepay_flag,''N'')<>''Y''
                				) prepay_amt
						,(SELECT SUM(aip.amount)
						FROM ap_invoice_payments aip
						WHERE aip.invoice_id =ai.invoice_id
						) pay_amt
				  FROM ap_invoices ai
			          WHERE ai.org_id = &&l_org_id
			          AND ai.cancelled_date IS NULL
				  AND ai.validation_request_id is NULL
				  AND ai.invoice_date between to_date(''&&start_date'',''DD-MON-YYYY'') and to_date(''&&end_date'',''DD-MON-YYYY'')
				 ) ap
			WHERE (nvl(ap.pay_amt,0)- nvl(ap.prepay_amt,0)) <> nvl(ap.amount_paid,0)
			
			UNION 
			--------------------------------------------------------------------------
			-- 2: Invoices where amount remaining is incorrect
			--------------------------------------------------------------------------
			SELECT ap.invoice_id,
				ap.invoice_num,
				ap.org_id,
				ap.Reason,
				''Y'' process_flag
			FROM 
				(SELECT ''Incorrect Amt Remaining'' Reason
						,ai.invoice_id
						,ai.invoice_num
						,ai.org_id
						,ai.invoice_amount
						,ai.amount_paid
						,nvl(ai.discount_amount_taken,0) disc_amt
						,nvl(ai.payment_cross_rate,1) payment_cross_rate
						,(SELECT AP_UTILITIES_PKG.ap_round_currency(SUM(ail.amount) *
							NVL(ai.payment_cross_rate,1),ai.payment_currency_code)
						  FROM ap_invoice_lines ail
						  WHERE ail.invoice_id=ai.invoice_id
             					  AND ail.line_type_lookup_code =''AWT''
             					) awt_amt
						,(SELECT AP_UTILITIES_PKG.ap_round_currency(SUM(ail.retained_amount) *
						    NVL(ai.payment_cross_rate,1),ai.payment_currency_code)
						  FROM ap_invoice_lines ail
						  WHERE ail.invoice_id=ai.invoice_id
                  				  AND nvl(ai.net_of_retainage_flag,''N'')<>''Y''
             					) retained_amt
						,(SELECT AP_UTILITIES_PKG.ap_round_currency(SUM(aid.amount) *
				 		    NVL(ai.payment_cross_rate,1),ai.payment_currency_code)
						  FROM ap_invoice_distributions aid,ap_invoice_lines ail
						  WHERE ail.invoice_id=ai.invoice_id
						  AND aid.invoice_id=ai.invoice_id
						  AND ail.line_number = aid.invoice_line_number  
						  AND aid.prepay_distribution_id is not null
						  AND nvl(ail.invoice_includes_prepay_flag,''N'')<>''Y''
						) prepay_amt
						,(SELECT SUM(aip.amount)
						  FROM ap_invoice_payments aip
  						  WHERE aip.invoice_id =ai.invoice_id
						) pay_amt
						,(SELECT SUM(amount_remaining)
		            		          FROM ap_payment_schedules aps
						  WHERE aps.invoice_id=ai.invoice_id
						) amount_remain
				FROM ap_invoices ai
				WHERE ai.org_id = &&l_org_id
			        AND ai.cancelled_date IS NULL
				AND ai.validation_request_id is NULL
   				AND ai.invoice_date between to_date(''&&start_date'',''DD-MON-YYYY'') and to_date(''&&end_date'',''DD-MON-YYYY'')
				 ) ap
			WHERE (((ap.invoice_amount*ap.payment_cross_rate) - disc_amt + nvl(ap.awt_amt,0) + nvl(ap.retained_amt,0))
				-(nvl(ap.pay_amt,0)-nvl(ap.prepay_amt,0))) <> nvl(ap.amount_remain,0)
		 
			UNION
			--------------------------------------------------------------------------
			-- 3: Invoices where amount remaining is NULL
			--------------------------------------------------------------------------
			SELECT distinct ap.invoice_id,
					ai.invoice_num,
					ap.org_id,
					''Null Amt Remaining'' Reason,
					''Y'' process_flag
			FROM ap_payment_schedules ap,ap_invoices ai 
			WHERE ap.amount_remaining IS NULL
			AND ap.invoice_id = ai.invoice_id
			AND ap.org_id = &&l_org_id
			AND ap.checkrun_id IS NULL
			AND ai.invoice_date between to_date(''&&start_date'',''DD-MON-YYYY'') and to_date(''&&end_date'',''DD-MON-YYYY'')
	        
			UNION
			--------------------------------------------------------------------------
			--Below are different cases where payment_status_flag is incorrect
			-- 4: Invoice fully paid , but payment_status_flag not ''Y'' (either in invoice header or payment schedules)
			--------------------------------------------------------------------------
			SELECT ap.invoice_id,
				ap.invoice_num,
				ap.org_id,
				ap.Reason,
				''Y'' process_flag
			FROM 
				(SELECT ''Fully paid but Payment_status_flag not Y'' Reason
						,ai.invoice_id
						,ai.invoice_num
						,ai.org_id
						,ai.invoice_amount
						,ai.amount_paid
						,(SELECT AP_UTILITIES_PKG.ap_round_currency(SUM(aid.amount) *
						    NVL(ai.payment_cross_rate,1),ai.payment_currency_code)
            					  FROM ap_invoice_distributions aid,ap_invoice_lines ail
						  WHERE ail.invoice_id = ai.invoice_id
            					  AND aid.invoice_id = ai.invoice_id
						  AND ail.line_number = aid.invoice_line_number  
						  AND aid.prepay_distribution_id is not null
						  AND nvl(ail.invoice_includes_prepay_flag,''N'')<>''Y''
						) prepay_amt
						,(SELECT SUM(aip.amount)
						  FROM ap_invoice_payments aip
            					  WHERE aip.invoice_id = ai.invoice_id
						 ) pay_amt
						,(SELECT SUM(aps.amount_remaining)
						  FROM ap_payment_schedules aps
            					  WHERE aps.invoice_id = ai.invoice_id
						) amount_remain
				 FROM ap_invoices ai,ap_payment_schedules aps1
				 WHERE ai.org_id = &&l_org_id
				 AND aps1.invoice_id = ai.invoice_id
				 AND (ai.payment_status_flag <> ''Y'' OR aps1.payment_status_flag <>''Y'')
				 AND ai.cancelled_date IS NULL
				 AND ai.validation_request_id IS NULL
 				 AND aps1.checkrun_id IS NULL
				 AND ai.invoice_date between to_date(''&&start_date'',''DD-MON-YYYY'') and to_date(''&&end_date'',''DD-MON-YYYY'')
				) ap
			WHERE (nvl(ap.pay_amt,0) - nvl(ap.prepay_amt,0)) = nvl(ap.amount_paid,0)
			AND ap.amount_paid <> 0
 			AND ap.amount_remain = 0
		 
			UNION
			--------------------------------------------------------------------------
			-- 5: Invoice not paid , but payment_status_flag in ''P'' or ''Y'' (either in invoice header or payment schedules)
			--------------------------------------------------------------------------
			SELECT ap.invoice_id,
				ap.invoice_num,
				ap.org_id,
				ap.Reason,
				''Y'' process_flag
			FROM 
				(SELECT ''Inv unpaid but Payment_status_flag not N'' Reason
						,ai.invoice_id
						,ai.invoice_num
						,ai.org_id
						,ai.invoice_amount
						,ai.amount_paid
				 FROM ap_invoices ai,ap_payment_schedules aps
				 WHERE ai.org_id = &&l_org_id
		  		 AND ai.invoice_id = aps.invoice_id
        			 AND (nvl(ai.payment_status_flag,''N'') <> ''N'' OR nvl(aps.payment_status_flag,''N'') <> ''N'')
				 AND ai.cancelled_date IS NULL
				 -- AND ai.invoice_amount <> 0
         AND aps.amount_remaining <> 0 -- Bug 23338547
				 AND ai.validation_request_id IS NULL
				 AND aps.checkrun_id IS NULL
				 AND ai.invoice_date between to_date(''&&start_date'',''DD-MON-YYYY'') and to_date(''&&end_date'',''DD-MON-YYYY'')
				) ap
			WHERE nvl(ap.amount_paid,0) = 0
		 
			UNION
			--------------------------------------------------------------------------
			-- 6: Invoice having payment_status_flag as NULL
			--------------------------------------------------------------------------
			SELECT distinct ap.invoice_id,
					ai.invoice_num,
					ap.org_id,
					''Null Payment status flag'' Reason,
					''Y'' process_flag
			FROM ap_payment_schedules ap ,ap_invoices ai
			WHERE (ap.payment_status_flag IS NULL OR ai.payment_status_flag is NULL)
			AND ai.org_id = &&l_org_id
			AND ai.validation_request_id is NULL
 			AND ap.invoice_id = ai.invoice_id
			AND ap.checkrun_id IS NULL
			AND ai.invoice_date between to_date(''&&start_date'',''DD-MON-YYYY'') and to_date(''&&end_date'',''DD-MON-YYYY'')
		 
			UNION
			--------------------------------------------------------------------------
			-- 7: Invoice partially paid , but payment_status_flag in ''N'' or ''Y'' (on invoice header)
			--------------------------------------------------------------------------
			SELECT ap.invoice_id,
				ap.invoice_num,
				ap.org_id,
				ap.Reason,
				''Y'' process_flag
			FROM 
			      (SELECT ''Wrong pay status flag for partial paid invoices'' Reason
						,ai.invoice_id
						,ai.invoice_num
						,ai.org_id
						,ai.invoice_amount
						,ai.amount_paid
						,nvl(ai.discount_amount_taken,0) disc_amt
						,(SELECT AP_UTILITIES_PKG.ap_round_currency(SUM(aid.amount) *
    			      			   NVL(ai.payment_cross_rate,1),ai.payment_currency_code)
						  FROM ap_invoice_distributions aid, ap_invoice_lines ail
            					  WHERE ail.invoice_id = ai.invoice_id
						  AND aid.invoice_id = ai.invoice_id
						  AND ail.line_number = aid.invoice_line_number  
            					  AND aid.prepay_distribution_id is not null
						  AND nvl(ail.invoice_includes_prepay_flag,''N'') <>''Y''
						 ) prepay_amt
						,(SELECT SUM(aip.amount)
						  FROM ap_invoice_payments aip
            					  WHERE aip.invoice_id = ai.invoice_id
						 ) pay_amt
						,(SELECT SUM(aps.amount_remaining)
						  FROM ap_payment_schedules aps
            					  WHERE aps.invoice_id = ai.invoice_id
						 ) amount_remain
			       FROM ap_invoices ai
	      		       WHERE ai.org_id = &&l_org_id
	      		       AND ai.cancelled_date IS NULL
      			       AND ai.validation_request_id is NULL
		               AND ai.payment_status_flag in (''N'',''Y'')
	                       AND ai.invoice_date between to_date(''&&start_date'',''DD-MON-YYYY'') and to_date(''&&end_date'',''DD-MON-YYYY'')
			      ) ap
			WHERE nvl(ap.amount_remain,0) <> 0
			AND nvl(ap.amount_paid,0) <> 0
			AND (nvl(ap.prepay_amt,0) <> 0 OR nvl(ap.pay_amt,0) <> 0)
		 
			UNION
			--------------------------------------------------------------------------
			-- 8: Invoice partially paid , but payment_status_flag in ''N'' or ''Y'' (on payment schedules)
			--------------------------------------------------------------------------
			SELECT ap.invoice_id,
				ap.invoice_num,
				ap.org_id,
				ap.Reason,
				''Y'' process_flag
			FROM 
				(SELECT ''Incorrect pay status flag for partial paid invoices'' Reason
						,aps.invoice_id
						,ai.invoice_num
						,aps.org_id
						,aps.payment_num
						,aps.amount_remaining
						,aps.gross_amount
					 	,aps.payment_status_flag
						,(SELECT AP_UTILITIES_PKG.ap_round_currency(SUM(aid.amount) *
						   NVL(ai.payment_cross_rate,1), ai.payment_currency_code)
						  FROM ap_invoice_distributions aid
            					  WHERE aid.invoice_id = ai.invoice_id
						  AND aid.line_type_lookup_code = ''AWT''
						  AND aid.awt_invoice_payment_id IS NULL
						 ) inv_awt_amt
						,(SELECT SUM(aps.gross_amount)
						  FROM ap_payment_schedules aps
						  WHERE aps.invoice_id = ai.invoice_id
						 ) tot_gross_amt
				 FROM  ap_payment_schedules aps,
					ap_invoices ai
				 WHERE  aps.org_id = &&l_org_id
				 AND  ai.invoice_id = aps.invoice_id
				 -- AND  ai.invoice_amount <> 0
         AND  aps.amount_remaining <> 0 -- Bug 23338547
				 AND  ai.cancelled_date IS NULL
				 AND  ai.validation_request_id is NULL
				 AND  aps.checkrun_id IS NULL
				 AND  nvl(ai.historical_flag,''N'') <> ''Y''
				 AND ai.invoice_date between to_date(''&&start_date'',''DD-MON-YYYY'') and to_date(''&&end_date'',''DD-MON-YYYY'')
				) ap
			WHERE ap.gross_amount <> 0
			AND ap.tot_gross_amt <> 0
			AND ap.payment_status_flag <> decode(nvl(ap.amount_remaining,0), 0, ''Y'',
								(ap.gross_amount+(nvl(ap.inv_awt_amt,0)*nvl(ap.gross_amount,0)/nvl(ap.tot_gross_amt,1))), ''N'', ''P'')
												
			UNION
			--------------------------------------------------------------------------
			-- 9: Invoices cancelled ,but still having amount_remaining <>0
			--------------------------------------------------------------------------
			SELECT 	ai.invoice_id,
				ai.invoice_num,
				ai.org_id,
				''Inc Amt Remn,paid for cancelled invs'' Reason,
				''Y'' process_flag
			FROM ap_invoices ai
			WHERE ai.cancelled_date IS NOT NULL
			AND (nvl(ai.amount_paid,0) <> 0 
				OR exists (SELECT 1 
					FROM ap_payment_schedules aps
					WHERE aps.invoice_id = ai.invoice_id
					AND amount_remaining <> 0))
			AND ai.org_id = &&l_org_id
			AND ai.invoice_date between to_date(''&&start_date'',''DD-MON-YYYY'') and to_date(''&&end_date'',''DD-MON-YYYY'')
			AND ai.validation_request_id is NULL
			UNION
			--------------------------------------------------------------------------
			-- 10: Invoices having wrong Gross Amount with One Payment Schedule
			--------------------------------------------------------------------------
			SELECT 	ai.invoice_id,
				ai.invoice_num,
				ai.org_id,
				''Incorrect Gross Amount on Schedule'' Reason,
				''Y'' process_flag
			FROM ap_invoices ai
			WHERE ((ai.PAY_CURR_INVOICE_AMOUNT <> ap_utilities_pkg.ap_round_currency((ai.invoice_amount - (
			  CASE
				WHEN NVL(ai.net_of_retainage_flag, ''N'') = ''N''
				THEN NVL(ABS(AP_INVOICES_UTILITY_PKG.get_retained_total(ai.invoice_id, ai.org_id)),0)
				ELSE 0
			  END))* ai.payment_cross_rate, ai.payment_currency_code))
			OR (ai.PAY_CURR_INVOICE_AMOUNT <>
			  (SELECT SUM(aps.gross_amount)
			  FROM ap_payment_schedules_all aps
			  WHERE aps.invoice_id = ai.invoice_id
			  )))
			AND ai.historical_flag IS NULL
			AND EXISTS
			  (SELECT 1
			  FROM ap_payment_schedules_all aps
			  WHERE aps.invoice_id         = ai.invoice_id
			  HAVING COUNT(aps.invoice_id) = 1
			  )
			AND ai.org_id = &&l_org_id
			AND ai.cancelled_date IS NULL
		    AND ai.validation_request_id is NULL
		    AND ai.invoice_date between to_date(''&&start_date'',''DD-MON-YYYY'') and to_date(''&&end_date'',''DD-MON-YYYY'')';
  
	EXCEPTION
		WHEN OTHERS THEN
		l_message := 'EXCEPTION :: '||SQLERRM ||' while inserting in ap_temp_data_driver_17942317';
		FND_File.Put_Line(fnd_file.output,l_message);
		dbms_output.put_line(l_message||sqlerrm);
	END;

	-------------------------------------------------------------------------------------------
	-- Step 3: Deleting some of the invoices from driver table which should not be considered 
	-------------------------------------------------------------------------------------------

	BEGIN

	--All the above cases may pick up overpaid invoices with its own case.
	--In addition to it, following case of overpayment was found due to an issue in iby_code+localization
	--This will select overpaid invoices ,but the fix to be done on these invoices will be different
	--Undo needs to be done,if accounted.Hence all these specific case of invoices will be removed,if any from above selected invoices.

		EXECUTE IMMEDIATE
		'DELETE FROM ap_temp_data_driver_17942317
		WHERE invoice_id in (SELECT distinct aip.invoice_id
				 FROM iby_payments_all p
					,(SELECT dp.payment_id, sum(dp.payment_amount) sum_amount
						  ,sum(dp.PAYMENT_CURR_DISCOUNT_TAKEN) sum_discount
						  ,sum(dp.amount_withheld) sum_withholdings
					  FROM iby_docs_payable_all dp
                 		          WHERE dp.document_status = ''PAYMENT_CREATED''
					  GROUP BY dp.payment_id
					 ) pay_doc
					,ap_checks c
					,ap_invoice_payments aip
				 WHERE p.payments_complete_flag = ''Y''
				 AND p.payment_id = pay_doc.payment_id
				 AND p.payment_amount <> pay_doc.sum_amount
				 AND c.check_id = aip.check_id
				 AND c.payment_id = p.payment_id
				 AND c.void_date is null
				 AND p.org_id = &&l_org_id)
				 AND Reason <> ''Incorrect Gross Amount on Schedule''';
	EXCEPTION
		WHEN OTHERS THEN
		l_message := 'EXCEPTION :: '||SQLERRM ||' while deleting data1 from ap_temp_data_driver_17942317';
		FND_File.Put_Line(fnd_file.output,l_message);
		dbms_output.put_line(l_message||sqlerrm);
	END;

	BEGIN
	
	--If any invoice exists without any payment schedules, then those invoices will not be considered
	-- as part of this fix.Hence these invoices will be deselected.

		EXECUTE IMMEDIATE
		'DELETE FROM ap_temp_data_driver_17942317 atd
		 WHERE atd.invoice_id in (SELECT distinct atd1.invoice_id 
					 FROM ap_temp_data_driver_17942317 atd1)
		AND NOT EXISTS (SELECT 1 
				 FROM ap_payment_schedules aps 
				 WHERE aps.invoice_id=atd.invoice_id)';
       
	EXCEPTION
		WHEN OTHERS THEN
		l_message := 'EXCEPTION :: '||SQLERRM ||' while deleting data2 from ap_temp_data_driver_17942317';
		FND_File.Put_Line(fnd_file.output,l_message);
		dbms_output.put_line(l_message||sqlerrm);
	END;

	
	BEGIN
	
	--Some of the invoices which are in Selected for payment status also get captured in above queries.
	--Hence we delete all those invoices from the selection script, so that the fix script doesnt execute on them.
	--The reason why it is being handled separately instead of adding the checkrun_id condition using ap_payment_schedules
	--in few of above queries is to improve the performance.

		EXECUTE IMMEDIATE
		'DELETE FROM ap_temp_data_driver_17942317
		 WHERE invoice_id in (SELECT aps.invoice_id 
				  FROM ap_payment_schedules aps,
					ap_temp_data_driver_17942317 atd
			          WHERE aps.invoice_id = atd.invoice_id 
				  AND aps.checkrun_id IS NOT NULL)';
 
	EXCEPTION
		WHEN OTHERS THEN
		l_message := 'EXCEPTION :: '||SQLERRM ||' while deleting data3 from ap_temp_data_driver_17942317';
		FND_File.Put_Line(fnd_file.output,l_message);
		dbms_output.put_line(l_message||sqlerrm);
	END;

	------------------------------------------------------------------
	-- Step 4: Report all the affected transactions in Log file 
	------------------------------------------------------------------

	BEGIN
		EXECUTE IMMEDIATE  
		'SELECT COUNT(*) FROM ap_temp_data_driver_17942317' INTO l_count;
	EXCEPTION
		WHEN OTHERS THEN
        l_message := 'EXCEPTION :: '||SQLERRM ||' in counting data from ap_temp_data_driver_17942317';
        FND_File.Put_Line(fnd_file.output,l_message);
		dbms_output.put_line(l_message||sqlerrm);
	END; 
	
	l_message := 'Parameters passed to the script are';
	AP_Acctg_Data_Fix_PKG.Print(l_message);
	FND_File.Put_Line(fnd_file.output,l_message);
	l_message :=  '_______________________________________';
	AP_Acctg_Data_Fix_PKG.Print(l_message);
	FND_File.Put_Line(fnd_file.output,l_message);
	l_message := 'Org Id :'||l_org_id;
	AP_Acctg_Data_Fix_PKG.Print(l_message);
	FND_File.Put_Line(fnd_file.output,l_message);
	l_message := 'Start Date :'||to_char('&&start_date');
	AP_Acctg_Data_Fix_PKG.Print(l_message);
	FND_File.Put_Line(fnd_file.output,l_message);
	l_message := 'End Date :'||to_char('&&end_date');
	AP_Acctg_Data_Fix_PKG.Print(l_message);
	FND_File.Put_Line(fnd_file.output,l_message);
	l_message :=  '_______________________________________';
	AP_Acctg_Data_Fix_PKG.Print(l_message);
	FND_File.Put_Line(fnd_file.output,l_message);
	
	l_message := 'l_count from the driver table :'||l_count;
	FND_File.Put_Line(fnd_file.output,l_message);
	
	IF (l_count > 0) THEN 
		AP_Acctg_Data_Fix_PKG.Print('++++ Details of Invoices having incorrect pay schedules data ++++');
            
		BEGIN
    			AP_Acctg_Data_Fix_PKG.Print_html_table                           
			('INVOICE_ID,INVOICE_NUM,ORG_ID,REASON,PROCESS_FLAG',
			'ap_temp_data_driver_17942317',
			NULL,
			'ap_incorrect_pay_schedules_sel.sql');    
                                 
		EXCEPTION                                                          
			WHEN OTHERS THEN
			l_message := 'EXCEPTION :: '||SQLERRM ||'in call to AP_Acctg_Data_Fix_PKG.Print_html_table '||
												'during printing data from ap_temp_data_driver_17942317';
			dbms_output.put_line(l_message||sqlerrm);
			FND_File.Put_Line(fnd_file.output,l_message);
	    END;
	ELSE
		l_message :=  'No invoices with issue in its payment exists for the given date range and org';
		AP_Acctg_Data_Fix_PKG.Print(l_message);
		FND_File.Put_Line(fnd_file.output,l_message);
	END IF;

	---------------------------------------------------------------------
	-- Step 5: User need to follow the next steps to fix the issue
	---------------------------------------------------------------------

	l_message :=  '_______________________________________'||
					'_______________________________________';
	AP_Acctg_Data_Fix_PKG.Print(l_message);
	l_message :=  'Following are the next steps to be followed '||
                'to fix the issue, if any';
	AP_Acctg_Data_Fix_PKG.Print(l_message);
  
	l_message :=  'Data to be corrected can be checked in '||
					'ap_temp_data_driver_17942317';
	AP_Acctg_Data_Fix_PKG.Print(l_message);

	l_message :=  '1. To fix the identified transactions run '||
					'ap_incorrect_pay_schedules_fix.sql'||
	          ' 	which is present in '||'$AP_TOP/patch/115/sql.';
	AP_Acctg_Data_Fix_PKG.Print(l_message);

	l_message :=  '2. If data is not corrected contact'||
                ' Oracle Support and supply files'||
                ' 17942317-diag-HH24:MI:SS.html, 17942317-diag.out, 17942317-fix-HH24:MI:SS.html and 17942317-fix.out.';

	AP_Acctg_Data_Fix_PKG.Print(l_message);
	
	  ap_acctg_data_fix_pkg.Print('<< GDF VERSION : 120.0.12000000.8 >>');

	AP_Acctg_Data_Fix_PKG.Print('</body></html>');
	AP_Acctg_Data_Fix_PKG.Close_Log_Out_Files;
	
	     -- sending log files as email
   IF (l_email_id IS NOT NULL) THEN
     l_email_flag := AP_Acctg_Data_Fix_PKG.send_mail_clob_impl(l_email_id,l_file_location);
   END IF;
   IF (l_email_flag) THEN
     dbms_output.put_line ('Email Sent');
   ELSE
     dbms_output.put_line ('Email Sending Failed');  
   END IF;

	dbms_output.put_line('--------------------------------------------------'||
                         '-----------------------------');
	dbms_output.put_line(l_file_location||' is the log file created');
	dbms_output.put_line('--------------------------------------------------'||
                          '-----------------------------');

EXCEPTION

	WHEN OTHERS THEN
      dbms_output.put_line(l_message||sqlerrm);
      l_message := 'after '||l_message||'';
      AP_Acctg_Data_Fix_PKG.Print(l_message);

      l_message := 'Exception :: '||SQLERRM||'';
      AP_Acctg_Data_Fix_PKG.Print(l_message);

      APP_EXCEPTION.RAISE_EXCEPTION;

END;
/
COMMIT;
EXIT;
