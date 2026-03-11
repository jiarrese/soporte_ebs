REM $Header: ap_inc_payment_schedules_fix.sql 120.0.12010000.15 2014/08/08 09:04:00 npendeka noship $
REM +===========================================================================+
REM |    Copyright (c) 2001, 2014 Oracle Corporation, Redwood Shores, CA, USA         |
REM |                         All rights reserved.                              |
REM +===========================================================================+
REM | FILENAME                                                                  |
REM | ap_inc_pay_schedules_fix.sql                                              |
REM |                                                                           |
REM | DESCRIPTION                                                               |
REM | This script will correct the selected invoices data i.e, amount_paid ,    |
REM | amount_remaining, payment_status_flags, gross amount of invoices.         |
REM | Overpaid invoices will be listed out in the temp table                    |
REM | ap_overpaid_invs_17942317 which needs business users action lateron to     |
REM | correct such data.                                                        |
REM |                                                                           |
REM | EXECUTE COMMAND LINE                                                      |
REM | sqlplus <login>/<password>@<database> @ap_inc_pay_schedules_fix.sql       |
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
PROMPT P_User_Name:
PROMPT ============
PROMPT A valid application user name.
PROMPT
PROMPT P_Responsibility_Name:
PROMPT ======================
PROMPT A valid responsibility associated to the user
PROMPT entered in case sensitive letters.
PROMPT
PROMPT Email_id:
PROMPT ============
PROMPT Optional : Pass Valid Email ID to get Log Files of this 
PROMPT GDF by E-mail.
PROMPT ________________________________________________________

SET SERVEROUTPUT ON
SET VERIFY OFF
WHENEVER SQLERROR EXIT FAILURE ROLLBACK;
WHENEVER OSERROR EXIT FAILURE ROLLBACK;
DECLARE
	l_count			NUMBER;
	l_file_location		v$parameter.value%TYPE;   
	l_message		       VARCHAR2(500);
	l_count1		       NUMBER;
	l_count2		       NUMBER;
	l_actual_amount_topay	NUMBER;
	l_amount_paid  		NUMBER;
	l_actual_amt_rem	       NUMBER;
	l_amount_remaining	       NUMBER;
	l_invoice_amount 	       NUMBER;
	l_awt_amount		       NUMBER;
	l_inv_awt_amt 		NUMBER;
	l_discount_amount	       NUMBER;
	l_prepay_amount		NUMBER;
	l_gross_amount		NUMBER;
	l_excess_paid 		NUMBER;
	l_retained_amount	       NUMBER;
	l_checkrun_id 		NUMBER;
	l_pay_num 		       NUMBER;
	l_inv_col_str		       VARCHAR2(10000);
	l_ps_col_str		       VARCHAR2(10000);
	l_bkp_table_excp	       EXCEPTION;
       l_instance_name            VARCHAR2(100);
       l_host_name                VARCHAR2(100);  	
       l_email_id                 VARCHAR2(255) := '&Email_id';
       l_email_flag               BOOLEAN DEFAULT FALSE;
       l_user_id                  fnd_user.user_id%TYPE;
       l_resp_id                  fnd_responsibility_tl.responsibility_id%TYPE;
       l_application_id           fnd_responsibility_tl.application_id%TYPE;
       invalid_params             EXCEPTION;  
       l_bug_no                   VARCHAR2(100) := '17942317';	
       l_count_undo               Number;
       L_DRIVER_TABLE             VARCHAR2(1000);
       L_CALLING_SEQUENCE         varchar2(100):='ap_inc_pay_schedules_fix.sql';

BEGIN
   
	AP_Acctg_Data_Fix_PKG.Open_Log_Out_Files(17942317||'-fix',l_file_location);
	AP_Acctg_Data_Fix_PKG.Print('<html><body>');
	
  -----------------------------------------------------------------------------
  --               Printing instance details
  -----------------------------------------------------------------------------

  BEGIN
    SELECT instance_name, host_name
      INTO l_instance_name, l_host_name
      FROM v$instance;
    AP_Acctg_Data_Fix_PKG.Print('Fix script executed on instance '||
       l_instance_name||' host_name '||l_host_name||' on '||sysdate);
  EXCEPTION
  WHEN OTHERS THEN
    AP_Acctg_Data_Fix_PKG.Print('While querying instance name');
    l_message := 'Exception :: '||SQLERRM||'';
    AP_Acctg_Data_Fix_PKG.Print(l_message);
  END;
  
  	BEGIN
      SELECT user_id
      INTO   l_user_id
      FROM   fnd_user
      WHERE  user_name = Upper('&&P_User_Name');

      SELECT responsibility_id,
             application_id
      INTO   l_resp_id, l_application_id
      FROM   fnd_responsibility_tl
      WHERE  responsibility_name = '&&P_Responsibility_Name'
             AND ROWNUM = 1;

--      fnd_global.Apps_initialize(l_user_id, l_resp_id, 200);

        BEGIN
            mo_global.set_policy_context ('S', 1727);
            fnd_global.apps_initialize(6545,56345,7004);  -- AR   
        END;
--      mo_global.Init('SQLAP');
  EXCEPTION
      WHEN no_data_found THEN
        l_message := 'Invalid User name/Responsibility Name entered';

        dbms_output.Put_line(l_message);

        l_message := 'Exiting ...';

        dbms_output.Put_line(l_message);

        RAISE invalid_params;
  END;

  ------------------------------------------------------------------	
  
	-------------------------------
	-- Step 1: Taking Backup     
	-------------------------------       
	BEGIN	
		l_message := 'Taking backup';
		FND_File.Put_Line(fnd_file.output,l_message);
		AP_Acctg_Data_Fix_PKG.get_cols('AP_INVOICES_ALL', 'AP', l_inv_col_str);                                  
		AP_Acctg_Data_Fix_PKG.Backup_data('AP_INVOICES_ALL',
     			                          'AP_INVOICES_17942317_BKP',
				                  l_inv_col_str,
					         'where invoice_id in (select distinct invoice_id from ap_temp_data_driver_17942317 where process_flag=''Y'')',
						 'ap_incorrect_pay_schedules_fix.sql'
						  );  
                                             
		AP_Acctg_Data_Fix_PKG.get_cols('AP_PAYMENT_SCHEDULES_ALL', 'AP', l_ps_col_str);                                                                
		AP_Acctg_Data_Fix_PKG.Backup_data('AP_PAYMENT_SCHEDULES_ALL',
						'AP_PAY_SCH_17942317_BKP',
						l_ps_col_str,
						'where invoice_id in (select distinct invoice_id from ap_temp_data_driver_17942317 where process_flag=''Y'')',
						'ap_incorrect_pay_schedules_fix.sql'
						);
                                      
		COMMIT;
	EXCEPTION
		WHEN OTHERS THEN
			l_message := 'Exception :: '|| SQLERRM ||
			' while backing up AP_INVOICES_17942317_BKP and AP_PAY_SCH_17942317_BKP';
			FND_File.Put_Line(fnd_file.output,l_message);
			RAISE l_bkp_table_excp;
	END;

	-------------------------------
	-- Step 2: Fixing the data
	------------------------------- 

	BEGIN
		l_message := 'Taking count of distinct invoices in the driver table';
		FND_File.Put_Line(fnd_file.output,l_message);
		EXECUTE IMMEDIATE  
		'SELECT COUNT(distinct(invoice_id)) FROM ap_temp_data_driver_17942317 WHERE process_flag=''Y''' into l_count1;
	EXCEPTION
		WHEN OTHERS THEN
		l_message := 'EXCEPTION :: '||SQLERRM ||
                         ' in counting data from ap_temp_data_driver_17942317';
		FND_File.Put_Line(fnd_file.output,l_message);
	
	END; 

	IF(l_count1 > 0) THEN	

	BEGIN
  --19294844 Start
  ------------------------------------------------------------------
  --------------UNDO PAYMENT ACCOUNTING
  ------------------------------------------------------
   BEGIN
    EXECUTE Immediate 'DROP TABLE ap_undo_checks';
  EXCEPTION
  WHEN OTHERS THEN
    l_message :='Could not drop ap_undo_checks' ||sqlerrm;
    FND_File.Put_Line(fnd_file.output,l_message);
    AP_Acctg_Data_Fix_PKG.Print(l_message);
  END;
  
  BEGIN
               EXECUTE Immediate 'CREATE TABLE ap_undo_checks                                                  
            (                                                   
            CHECK_ID                 NUMBER(15),                           
            EVENT_ID                 NUMBER(15),                        
            PROPOSED_UNDO_DATE       DATE,                                                   
            PROCESS_FLAG             VARCHAR2(1) DEFAULT ''Y''                                                                                                        
            
            )                      
            ';
  EXCEPTION
  WHEN OTHERS THEN
    l_message := 'Driver table ap_undo_checks could not be created.' ||sqlerrm;
    FND_File.Put_Line(fnd_file.output,l_message);
    AP_Acctg_Data_Fix_PKG.Print(l_message);
  END;
  
  BEGIN
    EXECUTE Immediate
       ' 
  INSERT INTO ap_undo_checks                          
                      (                            
                      CHECK_ID,   
                      EVENT_ID ,
                      PROPOSED_UNDO_DATE,                             
                      PROCESS_FLAG                            
                       )                          
                       (                           
                    Select 
                    distinct ac.check_id, 
                    aph.ACCOUNTING_EVENT_ID,
                    to_date( ''&Undo_GL_Date'', ''DD-MON-YYYY'' ) proposed_undo_date ,                                  
                    ''Y'' Process_flag 
                    FROM ap_invoice_payments aip, 
                    ap_checks ac  ,
                    ap_temp_data_driver_17942317  drv , 
                    ap_payment_history aph                         
                    WHERE drv.Reason in (''Incorrect Gross Amount on Schedule'')
                          and drv.invoice_id     = aip.invoice_id 
                          and aip.check_id = ac.check_id
                          and aph.check_id=ac.check_id
                          and drv.process_flag=''Y''
                          and aip.posted_flag=''Y'' 
                          and aph.posted_flag=''Y''
                          and ac.void_date is null
                          and ac.status_lookup_code not in (''VOIDED'')
                          and aip.reversal_inv_pmt_id is null
                          and aph.HISTORICAL_FLAG is null
                                                   
                            )                          
   ' ;
    
  EXCEPTION
  WHEN OTHERS THEN
    l_message := 'Exception in inserting records into '|| 'ap_undo_checks'||SQLERRM;
    FND_File.Put_Line(fnd_file.output,l_message);
    AP_Acctg_Data_Fix_PKG.Print(l_message);
  END;
  
  
  
    BEGIN
      Execute Immediate'Select count(*) from ap_undo_checks' into l_count_undo; --Bug 19380682
      AP_Acctg_Data_Fix_PKG.Print('count of ap_undo_checks'||l_count_undo);     --Bug 19380682
  EXCEPTION
    WHEN OTHERS THEN
    AP_Acctg_Data_Fix_PKG.Print('Exception While count records in ap_undo_checks ');
    l_message := 'Exception :: '||SQLERRM||'';
    AP_Acctg_Data_Fix_PKG.Print(l_message);
  END;
   
 if(l_count_undo>0) then
  BEGIN
    l_driver_table:='ap_undo_checks';
    AP_Acctg_Data_Fix_PKG.Print('******* Summary of Checks that need to be undo accounted *******');
    AP_Acctg_Data_Fix_PKG.Print_html_table ('CHECK_ID,EVENT_ID,PROPOSED_UNDO_DATE,PROCESS_FLAG' , 'ap_undo_checks', NULL, 'ap_inc_pay_schedules_fix.sql' );
    l_message := 'After undo_checks table print:: ';
    AP_Acctg_Data_Fix_PKG.Print(l_message);
    AP_ACCTG_DATA_FIX_PKG.undo_acctg_entries (p_bug_no => l_bug_no, p_driver_table => l_driver_table,p_mode => 'UNDO_DEL_ADJ', p_calling_sequence => l_calling_sequence );
   
  EXCEPTION
  WHEN OTHERS THEN
    AP_Acctg_Data_Fix_PKG.Print('Exception While undo accounting');
    l_message := 'Exception :: '||SQLERRM||'';
    AP_Acctg_Data_Fix_PKG.Print(l_message);
  END;
 end if;
 
 
  BEGIN
    EXECUTE Immediate
    ' 
     update ap_temp_data_driver_17942317 Set process_flag=''E'' where
     invoice_id in (Select distinct aip.invoice_id 
                             from ap_invoice_payments aip,
                                  ap_undo_checks undo_drv 
                             where undo_drv.check_id=aip.check_id
                                   and undo_drv.process_flag<>''D'')
     
   ' ;
   if(Sql%rowcount >0) then 
		AP_Acctg_Data_Fix_PKG.Print('Temp table rows updated with process_flag E are:'||sql%rowcount);
		commit;
   else
    if(l_count_undo>0) then
	    AP_Acctg_Data_Fix_PKG.Print('Undo account is successful for all checks populated in ap_undo_checks');
   end if;
   end if;
   
  EXCEPTION
    WHEN OTHERS THEN
    l_message := 'Exception in updating process_flag in  '|| 'ap_temp_data_driver_17942317 using ap_undo_checks'||SQLERRM;
   AP_Acctg_Data_Fix_PKG.Print(l_message);
  END;
  
  
   ------------------------------------------------------------19294844 End
  
  
		--------------------------------------------------------------
		-- Correcting Incorrect Gross Amount on Payment Schedules First
		--------------------------------------------------------------   
   		FOR i in (SELECT distinct ai.* 
			  FROM ap_invoices_all ai, 
				ap_temp_data_driver_17942317 atd
		          WHERE ai.invoice_id = atd.invoice_id
 	      	          AND ai.org_id = atd.org_id 
			  AND atd.process_flag='Y'
			  AND Reason = 'Incorrect Gross Amount on Schedule') 		
		LOOP
		
			UPDATE ap_invoices_all ai
			SET ai.PAY_CURR_INVOICE_AMOUNT = ap_utilities_pkg.ap_round_currency((ai.invoice_amount - (
			  CASE
				WHEN NVL(ai.net_of_retainage_flag, 'N') = 'N'
				THEN NVL(ABS(AP_INVOICES_UTILITY_PKG.get_retained_total(ai.invoice_id, ai.org_id)),0)
				ELSE 0
			  END))              * ai.payment_cross_rate, ai.payment_currency_code),
			  last_updated_by = l_user_id,
			  last_update_date = SYSDATE,
			  last_update_login = (-1) * l_bug_no
			WHERE ai.invoice_id = i.invoice_id;
			
			UPDATE ap_payment_schedules_all aps
			SET
			  (
				aps.gross_amount,
				aps.inv_curr_gross_amount
			  )
			  =
			  (SELECT ai.PAY_CURR_INVOICE_AMOUNT t1,
				ai.INVOICE_AMOUNT t2
			  FROM ap_invoices_all ai
			  WHERE ai.invoice_id = aps.invoice_id
			  ),
			  last_updated_by = l_user_id,
			  last_update_date = SYSDATE,
			  last_update_login = (-1) * l_bug_no
			WHERE aps.invoice_id = i.invoice_id;
			
			UPDATE ap_temp_data_driver_17942317
				SET process_flag = 'D'
				WHERE process_flag = 'Y'
				AND invoice_id = i.invoice_id
				AND Reason = 'Incorrect Gross Amount on Schedule';
	
		END LOOP;
		
		l_message := 'Executing COMMIT after correcting gross amount on payment schedule';
		FND_File.Put_Line(fnd_file.output,l_message);
		COMMIT;
	
   		FOR i in (SELECT distinct ai.* 
			  FROM ap_invoices_all ai, 
				ap_temp_data_driver_17942317 atd
		          WHERE ai.invoice_id = atd.invoice_id
 	      	          AND ai.org_id = atd.org_id 
			  AND atd.process_flag='Y'
			  AND Reason <> 'Incorrect Gross Amount on Schedule') 
		LOOP
			l_message := 'Setting Org context';
			FND_File.Put_Line(fnd_file.output,l_message);

			MO_GLOBAL.SET_POLICY_CONTEXT('S',i.org_id);
	
			SELECT distinct nvl(aps.checkrun_id,-99)
			INTO l_checkrun_id
 			FROM ap_payment_schedules aps
			WHERE aps.invoice_id=i.invoice_id;
	
			l_message := 'Invoice_id :'||i.invoice_id||' has checkrun_id :'||l_checkrun_id;
			FND_File.Put_Line(fnd_file.output,l_message);
			IF (i.validation_request_id IS NULL and l_checkrun_id < 0) THEN
	
	 			SELECT nvl(SUM(amount),0)
				INTO l_amount_paid
				FROM ap_invoice_payments
				WHERE invoice_id = i.invoice_id;
   				
				l_message := 'Amount paid in AIP is :'||l_amount_paid;
				FND_File.Put_Line(fnd_file.output,l_message);

				SELECT AP_UTILITIES_PKG.ap_round_currency(sum(aid.amount) *
      	      				i.payment_cross_rate,i.payment_currency_code)
	     			INTO l_prepay_amount
				FROM ap_invoice_distributions aid, 
					ap_invoice_lines ail
 				WHERE aid.prepay_distribution_id is not null
				AND aid.invoice_id = ail.invoice_id
				AND aid.invoice_line_number = ail.line_number  --Bug 10211159
 				AND aid.invoice_id = i.invoice_id
 				AND nvl(ail.invoice_includes_prepay_flag,'N') <> 'Y';
	
				l_message := 'Prepay amount applied is :'||l_prepay_amount;
				FND_File.Put_Line(fnd_file.output,l_message);

	    			SELECT AP_UTILITIES_PKG.ap_round_currency(sum(amount) *
      	    				i.payment_cross_rate,i.payment_currency_code)
				INTO l_awt_amount
	      			FROM ap_invoice_distributions
				WHERE line_type_lookup_code = 'AWT'
      				AND invoice_id = i.invoice_id;

				l_message := 'AWT amount is :'||l_awt_amount;
				FND_File.Put_Line(fnd_file.output,l_message);

	   			SELECT AP_UTILITIES_PKG.ap_round_currency(sum(amount) *
      	    	      			i.payment_cross_rate,i.payment_currency_code)
				INTO l_inv_awt_amt
      				FROM ap_invoice_distributions
				WHERE line_type_lookup_code = 'AWT'
      				AND awt_invoice_payment_id IS NULL
      				AND invoice_id = i.invoice_id;
				
				l_message := 'Invoice validation time AWT amount is :'||l_inv_awt_amt;
				FND_File.Put_Line(fnd_file.output,l_message);	

	    			SELECT AP_UTILITIES_PKG.ap_round_currency(sum(ail.retained_amount) *
      	         			i.payment_cross_rate,i.payment_currency_code)
	      			INTO l_retained_amount
	      			FROM ap_invoice_lines ail
				WHERE ail.invoice_id = i.invoice_id
      				AND nvl(i.net_of_retainage_flag,'N') <> 'Y';

				l_message := 'Retained amount is :'||l_retained_amount;
				FND_File.Put_Line(fnd_file.output,l_message);

				SELECT AP_UTILITIES_PKG.ap_round_currency(ai.invoice_amount *
      					i.payment_cross_rate,i.payment_currency_code),
					AP_UTILITIES_PKG.ap_round_currency(ai.discount_amount_taken *
	      					i.payment_cross_rate,i.payment_currency_code)
				INTO l_invoice_amount, l_discount_amount
      				FROM ap_invoices ai
				WHERE ai.invoice_id = i.invoice_id;
    		
				l_message := 'Invoice amount is :'||l_invoice_amount||' and discount amount is :'||l_discount_amount;
				FND_File.Put_Line(fnd_file.output,l_message);

				l_amount_paid := l_amount_paid - nvl(l_prepay_amount,0);
				l_actual_amount_topay := l_invoice_amount - nvl(l_discount_amount,0)+ nvl(l_awt_amount,0)+ nvl(l_retained_amount,0);
		
				SELECT SUM(amount_remaining)
				INTO l_amount_remaining
	      			FROM ap_payment_schedules
				WHERE invoice_id = i.invoice_id;
				
				l_message := 'Amount remaining in aps for invoice_id :'||i.invoice_id||' is :'||l_amount_remaining;
				FND_File.Put_Line(fnd_file.output,l_message);
	
				-------------------------------------
				--AMOUNT PAID WILL BE CORRECTED HERE
				-------------------------------------
				l_message := 'Actual amount to be paid is :'||l_actual_amount_topay;
				FND_File.Put_Line(fnd_file.output,l_message);
				l_message := 'Actual amount paid should be :'||l_amount_paid;
				FND_File.Put_Line(fnd_file.output,l_message);

				IF (nvl(i.amount_paid,0) <> l_amount_paid) THEN
					--Correct the amount paid	
					
					l_message := 'Correcting amount paid for invoice_id :'||i.invoice_id;
					FND_File.Put_Line(fnd_file.output,l_message);
					
					UPDATE ap_invoices 
					SET amount_paid = l_amount_paid,
					    last_updated_by = l_user_id,
						last_update_date = SYSDATE,
						last_update_login = (-1) * l_bug_no
					WHERE invoice_id = i.invoice_id;     	
				END IF;
	
				-------------------------------------
				/* FOR OVERPAID INVOICES */
				-------------------------------------
				
	    			IF (ABS(l_amount_paid) > ABS(l_actual_amount_topay)) THEN --Bug10211159
      	                       		l_excess_paid := ABS(l_amount_paid) - ABS(l_actual_amount_topay);  --Bug10211159
					dbms_output.put_line(i.invoice_id||' is overpaid by amount :'||l_excess_paid);

					l_message := i.invoice_id||' is overpaid by amount'||l_excess_paid;
					FND_File.Put_Line(fnd_file.output,l_message);

					INSERT INTO ap_overpaid_invs_17942317
                                        (invoice_id,
                                         invoice_num,
                                         invoice_amount,
                                         amount_remaining,
                                         actual_amount_topay,
                                         amount_paid,
                                         excess_amount_paid,
                                         vendor_name,
                                         vendor_site_code,
                                         vendor_id,
                                         vendor_site_id,
                                         org_id,
                                         process_flag)
					VALUES (i.invoice_id,
                                          i.invoice_num,
                                          i.invoice_amount,
                                          l_amount_remaining,
                                          l_actual_amount_topay,
                                          l_amount_paid,
                                          l_excess_paid, --excess amount paid
                                          (select vendor_name from ap_suppliers where vendor_id = i.vendor_id), --vendor_name
                                          (select vendor_site_code from ap_supplier_sites where vendor_site_id = i.vendor_site_id), --vendor_site_name
                                          i.vendor_id,
                                          i.vendor_site_id,
                                          i.org_id,
                                          'Y');
	
					UPDATE ap_payment_schedules
      					SET amount_remaining = 0,
					    payment_status_flag = 'Y',
					    last_updated_by = l_user_id,
						last_update_date = SYSDATE,
						last_update_login = (-1) * l_bug_no
					WHERE invoice_id = i.invoice_id;
	
					UPDATE ap_invoices
            				SET payment_status_flag = 'Y',
							last_updated_by = l_user_id,
							last_update_date = SYSDATE,
							last_update_login = (-1) * l_bug_no
					WHERE invoice_id = i.invoice_id;
	
					COMMIT;         
	
      					--SKIP THE CODE BELOW AND GO FOR NEXT INVOICE
            				GOTO next_invoice;
				END IF;
	
  				--END OF AMOUNT PAID CORRECTION
		
				------------------------------------------
				--AMOUNT REMAINING WILL BE CORRECTED NEXT
   				------------------------------------------
				l_actual_amt_rem := l_actual_amount_topay - l_amount_paid;
				l_message := 'Actual amount remaining should be :'||l_actual_amt_rem;
				FND_File.Put_Line(fnd_file.output,l_message);

				IF ((l_amount_remaining IS NULL) OR (l_amount_remaining <> l_actual_amt_rem)) THEN
				/* Commented and Added for bug 10418500
					l_amount_paid := l_amount_paid + nvl(l_discount_amount,0) - nvl(l_awt_amount,0) - nvl(l_retained_amount,0);
				*/  
					l_amount_paid := l_amount_paid + nvl(l_discount_amount,0) - nvl(l_awt_amount,0);
				
		     			FOR l_ps_rec in (select gross_amount, payment_num, rowid
            	  					from ap_payment_schedules
                  					where invoice_id = i.invoice_id 
                        				order by due_date asc) 
					LOOP
	
						l_gross_amount := AP_UTILITIES_PKG.ap_round_currency(l_ps_rec.gross_amount, i.payment_currency_code);
				
						l_amount_remaining := l_gross_amount;
						
						l_message := 'Gross amount for payment num :'||l_ps_rec.payment_num||' is :'||l_gross_amount;
						FND_File.Put_Line(fnd_file.output,l_message);
						l_message := 'Amount paid for payment num :'||l_ps_rec.payment_num||' is :'||l_amount_paid;
						FND_File.Put_Line(fnd_file.output,l_message);

						IF abs(l_amount_remaining) < abs(l_amount_paid) THEN -- bug 3134430
							l_amount_paid := l_amount_paid - l_amount_remaining;
							l_amount_remaining := 0;
						ELSE
							l_amount_remaining := l_amount_remaining - l_amount_paid;
							l_amount_paid := 0;
						END IF;
	
						UPDATE ap_payment_schedules 
						SET amount_remaining = l_amount_remaining,
					    last_updated_by = l_user_id,
						last_update_date = SYSDATE,
						last_update_login = (-1) * l_bug_no
						WHERE rowid = l_ps_rec.rowid
						AND invoice_id = i.invoice_id;

					END LOOP; --l_ps_rec
					l_message := 'Executing COMMIT after correcting amount remaining';
					FND_File.Put_Line(fnd_file.output,l_message);
					COMMIT;
				END IF;
				--<END OF AMOUNT REMAINING CORRECTION>
    	
				----------------------------------------------
				-- PAYMENT STATUS FLAG WILL BE CORRECTED HERE
				----------------------------------------------
				--Following will update the payment_status_flag of cancelled invoices/zero dollar invoices to 'N'(in unpaid invoices).
	  			--Then cancelled invoices will not be selected in fully paid invoices section again.
				--In fully paid invoices, we take care of zero dollar invoices again.

          			SELECT SUM(gross_amount),MAX(payment_num)
				INTO l_gross_amount, l_pay_num
	      			FROM ap_payment_schedules
	     			WHERE invoice_id = i.invoice_id;

				l_message := 'In block for correcting payment status flag gross_amount for payment_num :'||l_pay_num||' is :'||l_gross_amount;
				FND_File.Put_Line(fnd_file.output,l_message);

				IF(l_gross_amount = 0) THEN
					l_gross_amount := 1;
				END IF;

         			-- first make it partially paid
				UPDATE ap_payment_schedules
				SET payment_status_flag = 'P',
					    last_updated_by = l_user_id,
						last_update_date = SYSDATE,
						last_update_login = (-1) * l_bug_no
				WHERE invoice_id = i.invoice_id;
   			
				FOR j in 1..l_pay_num
				LOOP

	    				l_message := 'Updating payment status flag for invoice_id :'||i.invoice_id||' payment num :'||j;
					FND_File.Put_Line(fnd_file.output,l_message);
					-- unpaid invoices 
	      				UPDATE ap_payment_schedules aps
					SET aps.payment_status_flag = 'N',
					    last_updated_by = l_user_id,
						last_update_date = SYSDATE,
						last_update_login = (-1) * l_bug_no
					WHERE (aps.amount_remaining - (nvl(l_inv_awt_amt,0) * (nvl(aps.gross_amount,0)/nvl(l_gross_amount,1)))) = aps.gross_amount
					AND aps.invoice_id = i.invoice_id
					AND aps.payment_num = j;

					-- Fully paid invoices
					UPDATE ap_payment_schedules aps
					SET aps.payment_status_flag='Y',
					    last_updated_by = l_user_id,
						last_update_date = SYSDATE,
						last_update_login = (-1) * l_bug_no
					/* Bug 10279090 Modified  WHERE clause 
  					WHERE ((aps.amount_remaining = 0 and i.invoice_amount <> 0) */
					WHERE aps.amount_remaining = 0
					AND (i.invoice_amount <> 0
						OR
						(i.invoice_amount = 0 and i.amount_paid = 0
					/* Bug 10279090 Moved EXISTS inside braces for avoiding precendence between AND and OR */
					AND (EXISTS (SELECT 1 
						     FROM ap_invoice_payments aip
						     WHERE aip.invoice_id = aps.invoice_id
						     AND aps.payment_num = aip.payment_num
						     AND nvl(aip.reversal_flag,'N') = 'N')
					OR EXISTS (SELECT 1 
						   FROM ap_invoice_distributions aid
						   WHERE aid.invoice_id = aps.invoice_id
						   AND aid.line_type_lookup_code = 'PREPAY'
						   AND nvl(aid.reversal_flag,'N') = 'N'))))
					AND i.cancelled_date IS NULL
					AND aps.invoice_id = i.invoice_id
					AND aps.payment_num = j;
          			END LOOP;		
		   
	    			-- first make it partially paid
	  			UPDATE ap_invoices 
      				SET  payment_status_flag = 'P',
					    last_updated_by = l_user_id,
						last_update_date = SYSDATE,
						last_update_login = (-1) * l_bug_no
				WHERE invoice_id = i.invoice_id;
           
    				-- unpaid invoices
				UPDATE ap_invoices 
				SET  payment_status_flag = 'N',
					    last_updated_by = l_user_id,
						last_update_date = SYSDATE,
						last_update_login = (-1) * l_bug_no
				WHERE invoice_id = i.invoice_id
      				AND NOT EXISTS (SELECT '1' 
						FROM ap_payment_schedules
                  	   			WHERE invoice_id = i.invoice_id
                        			AND payment_status_flag in ('Y', 'P'));	
								  
          			-- Fully paid invoices
 				UPDATE ap_invoices 
      				SET payment_status_flag = 'Y',
					    last_updated_by = l_user_id,
						last_update_date = SYSDATE,
						last_update_login = (-1) * l_bug_no
				WHERE invoice_id = i.invoice_id
      				AND NOT EXISTS (SELECT '2' 
						FROM ap_payment_schedules
                  				WHERE invoice_id = i.invoice_id
						AND payment_status_flag in ('N', 'P'));
	
				----------------------------------------------
				-- END OF PAYMENT STATUS FLAG CORRECTION	  	
	   			----------------------------------------------
				dbms_output.put_line('Data corrected for invoice_id : '|| i.invoice_id);
				l_message := 'Data corrected for invoice_id : '|| i.invoice_id;
				AP_Acctg_Data_Fix_PKG.Print(l_message);
   
				UPDATE ap_temp_data_driver_17942317
				SET process_flag = 'D'
				WHERE process_flag = 'Y'
				AND invoice_id = i.invoice_id;

				<<next_invoice>>
           			NULL;

				COMMIT;
				l_message := 'COMMIT executed after updating payment status flag ';
				FND_File.Put_Line(fnd_file.output,l_message);
			END IF;
		END LOOP;
	
		COMMIT;
		l_message := 'COMMIT executed after correcting the invoices';
		FND_File.Put_Line(fnd_file.output,l_message);
      
	EXCEPTION 
		WHEN OTHERS THEN
		l_message := 'EXCEPTION :: '||SQLERRM ||
                             ' in correcting the invoice.';
                FND_File.Put_Line(fnd_file.output,l_message);
	END;
    
	EXECUTE IMMEDIATE  
         'SELECT COUNT(distinct(invoice_id)) FROM ap_temp_data_driver_17942317 WHERE process_flag = ''D''' into l_count;

        l_message := 'Total number of transactions corrected -- '||to_char(l_count);
        AP_Acctg_Data_Fix_PKG.Print(l_message);
		 
        AP_Acctg_Data_Fix_PKG.Print('_______________________________________'||
                                    '_______________________________________');
        l_message := 'Following are the backup tables created for records ever affected by this GDF patch <p>';
        AP_Acctg_Data_Fix_PKG.Print(l_message);
        l_message := 'AP_INVOICES_17942317_BKP and AP_PAY_SCH_17942317_BKP';
        AP_Acctg_Data_Fix_PKG.Print(l_message);

        l_message :=  '_______________________________________'||
                      '_______________________________________';
        AP_Acctg_Data_Fix_PKG.Print(l_message);
	
	ELSE
        l_message :=  '_______________________________________'||
                       '_______________________________________';
        AP_Acctg_Data_Fix_PKG.Print(l_message);
        l_message :=  'No Data to be corrected  ';
        AP_Acctg_Data_Fix_PKG.Print(l_message);
        l_message :=  '_______________________________________'||
                      '_______________________________________';
        AP_Acctg_Data_Fix_PKG.Print(l_message);
	
	END IF;

	----------------------------------------------
	-- Step 3: Checking out for overpaid invoices
	----------------------------------------------

	BEGIN
		EXECUTE IMMEDIATE  
		'SELECT COUNT(distinct(invoice_id)) FROM ap_overpaid_invs_17942317 WHERE process_flag = ''Y''' into l_count2;
		l_message := 'Total number of overpaid invoices listed is -- '|| to_char(l_count2);
		AP_Acctg_Data_Fix_PKG.Print(l_message);
           
		IF(l_count2 > 0) THEN	
        		AP_Acctg_Data_Fix_PKG.Print('++++ Details of Invoices which are overpaid ++++');
            
			BEGIN
    				AP_Acctg_Data_Fix_PKG.Print_html_table                           
				('INVOICE_ID,INVOICE_NUM,INVOICE_AMOUNT,AMOUNT_REMAINING,ACTUAL_AMOUNT_TOPAY,AMOUNT_PAID,'||
				 'EXCESS_AMOUNT_PAID,VENDOR_NAME,VENDOR_SITE_CODE,VENDOR_ID,VENDOR_SITE_ID,ORG_ID,PROCESS_FLAG',
				 'ap_overpaid_invs_17942317',
				 NULL,
				 'ap_incorrect_pay_schedules_fix.sql');    
                                 
			EXCEPTION                                                          
				WHEN OTHERS THEN
				l_message := 'EXCEPTION :: '||SQLERRM ||'in call to AP_Acctg_Data_Fix_PKG.Print_html_table '||
							'during printing data from ap_overpaid_invs_17942317';
				dbms_output.put_line(l_message||sqlerrm);
				FND_File.Put_Line(fnd_file.output,l_message);
	    
			END;
			
			AP_Acctg_Data_Fix_PKG.Print('_______________________________________'||
              	                            '_______________________________________');
			l_message := 'Please log an SR to correct these overpaid invoices <p>';
			AP_Acctg_Data_Fix_PKG.Print(l_message);
              
			l_message :=  '_______________________________________'||
     		                    '_______________________________________';
			AP_Acctg_Data_Fix_PKG.Print(l_message);
		ELSE
			l_message :=  '_______________________________________'||
				        '_______________________________________';
			AP_Acctg_Data_Fix_PKG.Print(l_message);
			l_message :=  'No Data to be corrected  ';
			AP_Acctg_Data_Fix_PKG.Print(l_message);
			l_message :=  '_______________________________________'||
				        '_______________________________________';
			AP_Acctg_Data_Fix_PKG.Print(l_message);
	
		END IF;
	EXCEPTION
		WHEN OTHERS THEN
		l_message := 'EXCEPTION :: '||SQLERRM ||
                         ' while checking data from ap_overpaid_invs_17942317';
		FND_File.Put_Line(fnd_file.output,l_message);
	
	END; 

	  ap_acctg_data_fix_pkg.Print('<< GDF VERSION : 120.0.12000000.11>>');
	  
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
