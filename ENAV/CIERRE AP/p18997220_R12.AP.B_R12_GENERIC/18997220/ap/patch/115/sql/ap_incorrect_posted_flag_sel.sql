REM $Header: ap_incorrect_posted_flag_sel.sql 120.0.12010000.5 2014/09/30 22:58:56 vinaik noship $$
REM +=======================================================================+
REM |    Copyright (c) 2001, 2014 Oracle Corporation, Redwood Shores, CA, USA     |
REM |                         All rights reserved.                          |
REM +=======================================================================+
REM | FILENAME                                                              |
REM |     ap_incorrect_posted_flag_sel.sql                                  |
REM |                                                                       |
REM | DESCRIPTION                                                           |
REM |   This script identifies all the transactions that are accounted      |
REM | perfectly but the corresponding posted_flags in the AP tables are not |
REM | updated to the correct value. This is the reason why these            |
REM | transactions appear in period close report and from the front end as  |
REM | unaccounted.                                                          |
REM |                                                                       |
REM | HISTORY                                                               |
REM |    20-JAN-2010 ssontine Initial Version                               |
REM |    30-JAN-2012 kpasikan handled accrual_posted_flag corruptions       |
REM +=======================================================================+
REM dbdrv:none

SET VERIFY OFF;
WHENEVER SQLERROR EXIT FAILURE ROLLBACK;
WHENEVER OSERROR EXIT FAILURE ROLLBACK;
SET SERVEROUT ON;

PROMPT ________________________________________________________
PROMPT
PROMPT Following are the parameters that would be asked for
PROMPT by the script, along with their meanings:
PROMPT
PROMPT Email_id:
PROMPT ========
PROMPT A valid email id to get log output files in email.
PROMPT This is an optional features, to make use of this feature please 
PROMPT Follow the Metalink Note 1582550.1 and pass valid email id. 
PROMPT
PROMPT This feature can be ignored by not passing email id 
PROMPT (just by pressing enter key).
PROMPT
PROMPT ________________________________________________________

DECLARE

  l_dummy               NUMBER;
  l_bug_no              VARCHAR2(100) := '9288086';
  l_driver_tab          ALL_TABLES.TABLE_NAME%TYPE;
  l_driver_tab1         ALL_TABLES.TABLE_NAME%TYPE;  
  l_debug_info          FND_LOG_MESSAGES.MESSAGE_TEXT%TYPE;
  l_error_log           FND_LOG_MESSAGES.MESSAGE_TEXT%TYPE;
  l_message             FND_LOG_MESSAGES.MESSAGE_TEXT%TYPE;
  l_select_list         LONG;
  l_table_name          ALL_TABLES.TABLE_NAME%TYPE;
  l_where_clause        LONG;
  l_sql_stmt            LONG;
  l_file_location       v$parameter.value%TYPE;
  l_count               NUMBER; 
  l_count1              NUMBER;   
  l_instance_name       VARCHAR2(100);
  l_host_name           VARCHAR2(100);
  l_calling_sequence    FND_LOG_MESSAGES.MESSAGE_TEXT%TYPE := 
                        'ap_incorrect_posted_flag_sel.sql';
  l_email_flag          BOOLEAN DEFAULT FALSE;
  l_email_id            VARCHAR2(255) := '&Email_id';
  l_date                VARCHAR2(100);

BEGIN

  l_debug_info := 'Before Opening the files for Logging and Output ';
  AP_Acctg_Data_Fix_PKG.Open_Log_Out_Files
         (l_bug_no||'-diag',l_file_location);
  AP_Acctg_Data_Fix_PKG.Print('<html><body>');

  -----------------------------------------------------------------------------
  --               Printing instance details
  -----------------------------------------------------------------------------

  BEGIN
    l_date := to_char(sysdate,'DD-MON-YYYY HH24:MI:SS');
    
    SELECT instance_name, host_name
      INTO l_instance_name, l_host_name
      FROM v$instance;
    AP_Acctg_Data_Fix_PKG.Print('Selection script executed on instance '||
       l_instance_name||' host_name '||l_host_name||' on '|| l_date);
  EXCEPTION
  WHEN OTHERS THEN
    AP_Acctg_Data_Fix_PKG.Print('While querying instance name');
    l_message := 'Exception :: '||SQLERRM||'';
    AP_Acctg_Data_Fix_PKG.Print(l_message);  
  END;

  ------------------------------------------------------------------

  --------------------------------------------------------------------------
  -- Step 1: Drop the temporary tables if already exists
  --------------------------------------------------------------------------

  l_driver_tab  := 'AP_TEMP_DATA_INV_DRV_'||l_bug_no;
  l_driver_tab1 := 'AP_TEMP_DATA_PAY_DRV_'||l_bug_no;  
  BEGIN
     l_sql_stmt :=
          ' DROP TABLE '||l_driver_tab;
    EXECUTE IMMEDIATE l_sql_stmt;
  EXCEPTION
    WHEN OTHERS THEN
      AP_Acctg_Data_Fix_PKG.Print('Could not delete driver table '|| 
                                  l_driver_tab||' ->'||sqlerrm );
  END;

  BEGIN
     l_sql_stmt :=
          ' DROP TABLE '||l_driver_tab1;
    EXECUTE IMMEDIATE l_sql_stmt;
  EXCEPTION
    WHEN OTHERS THEN
      AP_Acctg_Data_Fix_PKG.Print('Could not delete driver table '|| 
                                  l_driver_tab1||' ->'||sqlerrm );
  END;
  
  --------------------------------------------------------------------------
  -- Step 2: create driver tables
  --------------------------------------------------------------------------
  l_debug_info := 'Before Creating the table '||l_driver_tab;
 
  l_sql_stmt :=
          ' CREATE TABLE '||l_driver_tab||
          '   AS '||
          ' SELECT ai.invoice_id                      ,'||
          '        ai.invoice_num                     ,'||
          '        aid.invoice_line_number            ,'||
          '        aid.distribution_line_number       ,'||
	  '        ''ap_invoice_distributions_all'' trx_table,'||
	  '        aid.invoice_distribution_id trx_id,'||
          '        aid.posted_flag,'||
	  '        aid.accrual_posted_flag            ,'||
	  '        aid.cash_posted_flag               ,'||
          '        xe.event_id                        ,'||
          '        aid.org_id                         ,'||
          '        aid.set_of_books_id ledger_id      ,'||
          '        ''Y'' PROCESS_FLAG'||
          '   FROM ap_invoice_distributions_all aid,'||
          '        ap_invoices_all ai              ,'||
          '        xla_events xe,'||
          '        gl_ledgers gl' ||
          '  WHERE (aid.posted_flag        = ''N'' OR '||
          '          (aid.accrual_posted_flag = ''N'' '|| 
          '           AND NVL(gl.sla_ledger_cash_basis_flag, ''N'') <> ''Y'') '|| 
          '        )' ||
          '    AND ai.set_of_books_id = gl.ledger_id '||
          '    AND xe.process_status_code = ''P'''||
          '    AND xe.event_status_code   IN (''N'',''P'')'||		  
          '    AND ai.invoice_id          = aid.invoice_id'||
          '    AND xe.event_id            = aid.accounting_event_id'||
          '    AND xe.application_id      = 200'||
          '  UNION'||
          ' SELECT ai.invoice_id                       ,'||
          '        ai.invoice_num                      ,'||
          '        astd.invoice_line_number            ,'||
          '        astd.distribution_line_number       ,'||
	  '        ''ap_self_assessed_tax_dist_all'' trx_table,'||
	  '        astd.invoice_distribution_id trx_id,'||
          '        astd.posted_flag,'||
	  '        astd.accrual_posted_flag            ,'||
	  '        astd.cash_posted_flag               ,'||
          '        xe.event_id                         ,'||
          '        astd.org_id                         ,'||
          '        astd.set_of_books_id ledger_id      ,'||
          '        ''Y'' PROCESS_FLAG'||
          '   FROM ap_self_assessed_tax_dist_all astd,'||
          '        ap_invoices_all ai                ,'||
          '        xla_events xe,'||
          '        gl_ledgers gl' ||
          '  WHERE (astd.posted_flag        = ''N'' OR '||
          '          (astd.accrual_posted_flag = ''N'' '|| 
          '           AND NVL(gl.sla_ledger_cash_basis_flag, ''N'') <> ''Y'') '|| 
          '        )' ||
          '    AND ai.set_of_books_id = gl.ledger_id '||
          '    AND xe.process_status_code = ''P'''||
          '    AND xe.event_status_code   IN (''N'',''P'')'||		  
          '    AND ai.invoice_id          = astd.invoice_id'||
          '    AND xe.event_id            = astd.accounting_event_id'||
          '    AND xe.application_id      = 200 '||
          ' UNION'||
          ' SELECT aph.prepay_invoice_id invoice_id,'||
          '        ai.invoice_num                  ,'||
          '        aph.prepay_line_num             ,'||
          '        NULL                            ,'||
	  '        ''ap_prepay_history_all'' trx_table,'||
	  '        aph.prepay_history_id trx_id   ,'||
          '        aph.posted_flag ,'||
	  '        null                            ,'||
	  '        null                            ,'||
          '        xe.event_id                     ,'||
          '        aph.org_id                      ,'||
          '        xte.ledger_id ledger_id         ,'||
          '        ''Y'' PROCESS_FLAG'||
          '   FROM ap_prepay_history_all aph       ,'||
          '        ap_invoices_all ai              ,'||
          '        xla_transaction_entities_upg xte,'||
          '        xla_events xe'||
          '  WHERE posted_flag           = ''N'''||
          '    AND process_status_code   = ''P'''||
          '    AND xe.event_status_code   IN (''N'',''P'')'||		  
          '    AND ai.invoice_id         = aph.prepay_invoice_id'||
          '    AND xte.security_id_int_1 = aph.org_id'||
          '    AND xe.event_id           = aph.accounting_event_id'||
          '    AND xe.entity_id          = xte.entity_id'||
          '    AND xe.application_id     = xte.application_id'||
          '    AND xte.application_id    = 200';          
          
  EXECUTE IMMEDIATE l_sql_stmt;       

  l_debug_info := 'Before Creating the table '||l_driver_tab1;
 
  l_sql_stmt :=
          ' CREATE TABLE '||l_driver_tab1||
          '   AS '||
          ' SELECT ac.check_id              ,'||
          '        ac.check_number          ,'||   
          '        ''ap_invoice_payments_all'' trx_table,'||
	  '        aip.invoice_payment_id trx_id,'||
          '        aip.posted_flag,' ||
	  '        aip.accrual_posted_flag  ,'||
	  '        aip.cash_posted_flag     ,'||
          '        xe.event_id              ,'||
          '        ac.org_id                ,'||
          '        xte.ledger_id ledger_id  ,'||
          '        ''Y'' PROCESS_FLAG'||
          '   FROM ap_invoice_payments_all aip,'||
          '        ap_checks_all ac,'||
          '        xla_transaction_entities_upg xte,'||
          '        xla_events xe,'||
          '        gl_ledgers gl' ||
          '  WHERE (aip.posted_flag        = ''N'' OR '||
          '          (aip.accrual_posted_flag = ''N'' '|| 
          '           AND NVL(gl.sla_ledger_cash_basis_flag, ''N'') <> ''Y'') '|| 
          '        )' ||
          '    AND aip.set_of_books_id = gl.ledger_id '||
          '    AND xe.process_status_code= ''P'''||
          '    AND xe.event_status_code   IN (''N'',''P'')'||		  
          '    AND ac.check_id           = aip.check_id'||          
          '    AND xe.event_id           = aip.accounting_event_id'||
          '    AND xte.security_id_int_1 = ac.org_id'||
          '    AND xe.entity_id          = xte.entity_id'||
          '    AND xe.application_id     = xte.application_id'||
          '    AND xe.application_id     = 200'||          
          ' UNION'||
          ' SELECT ac.check_id              ,'||
          '        ac.check_number          ,'||    
	  '        ''ap_payment_history_all'' trx_table,'||
	  '        aph.payment_history_id trx_id   ,'||
          '        aph.posted_flag, '||
	  '        null                            ,'||
	  '        null                            ,'||
          '        xe.event_id              ,'||
          '        ac.org_id                ,'||
          '        xte.ledger_id ledger_id  ,'||
          '        ''Y'' PROCESS_FLAG'||
          '   FROM ap_payment_history_all aph,'||
          '        xla_transaction_entities_upg xte,'||
          '        ap_checks_all ac,'||
          '        xla_events xe'||
          '  WHERE aph.posted_flag        = ''N'''||
          '    AND xe.process_status_code = ''P'''||
          '    AND xe.event_status_code   IN (''N'',''P'')'||		  
          '    AND xte.security_id_int_1  = aph.org_id'||
          '    AND xe.event_id            = aph.accounting_event_id'||
          '    AND ac.check_id            = aph.check_id'||          
          '    AND xe.entity_id           = xte.entity_id'||
          '    AND xe.application_id      = xte.application_id'||
          '    AND xte.application_id     = 200';                  
          
  EXECUTE IMMEDIATE l_sql_stmt;      

  ------------------------------------------------------------------
  -- Step 3: Report all the affected transactions in Log file 
  ---------------------------------------------------------------------
  Begin
    l_debug_info := 'Counting the records of the table '||l_driver_tab;
    Execute Immediate  
        'SELECT COUNT(*) from AP_TEMP_DATA_INV_DRV_9288086' into l_count;
        
    l_debug_info := 'Before Creating the table '||l_driver_tab1;
    Execute Immediate  
        'SELECT COUNT(*) from AP_TEMP_DATA_PAY_DRV_9288086' into l_count1;
        
  EXCEPTION
    WHEN OTHERS THEN
          l_message := 'Exception in selecting count from '|| 
               l_driver_tab||' for selecting affected records'||
               SQLERRM ;
          AP_ACCTG_DATA_FIX_PKG.Print(l_message);
  END; 

  IF (l_count > 0) THEN    

    l_debug_info := 'Prompting the invoices ';
    l_message := ' Following invoices would be corrected as a part of '||
                 ' the Data Fix ';
    AP_ACCTG_DATA_FIX_PKG.Print(l_message);
    l_message :=  '_______________________________________'||
                  '_______________________________________';
    AP_ACCTG_DATA_FIX_PKG.Print(l_message);

    l_debug_info := 'Constructing the select columns ';
 
    l_select_list :=
           'INVOICE_ID,'||
           'INVOICE_NUM,'||
           'INVOICE_LINE_NUMBER,'||
           'DISTRIBUTION_LINE_NUMBER,'||
	   'TRX_TABLE,'||
	   'TRX_ID,'||
           'POSTED_FLAG,'||
	   'ACCRUAL_POSTED_FLAG,'||
	   'CASH_POSTED_FLAG,'||
           'EVENT_ID,'||
           'ORG_ID,'||
           'LEDGER_ID'
         ;

    l_debug_info := 'Getting the table name ';
    l_table_name := l_driver_tab;

    l_debug_info := 'Constructing the where clause ';

    l_where_clause :=
           'ORDER BY ORG_ID, LEDGER_ID, INVOICE_ID, INVOICE_LINE_NUMBER,'||
           ' DISTRIBUTION_LINE_NUMBER, EVENT_ID';

    l_debug_info := 'Before calling the Print HTML';
    AP_ACCTG_DATA_FIX_PKG.Print_html_table
      (p_select_list       => l_select_list,
       p_table_in          => l_table_name,
       p_where_in          => l_where_clause,
       P_calling_sequence  => l_calling_sequence);
       
  ELSE 
    l_message := 'No Data to be corrected';
    AP_Acctg_Data_Fix_PKG.Print(l_message);
  END IF;

  IF (l_count1 > 0) THEN    

    l_debug_info := 'Prompting the payments ';
    l_message := ' Following payments would be corrected as a part of '||
                 ' the Data Fix ';
    AP_ACCTG_DATA_FIX_PKG.Print(l_message);
    l_message :=  '_______________________________________'||
                  '_______________________________________';
    AP_ACCTG_DATA_FIX_PKG.Print(l_message);

    l_debug_info := 'Constructing the select columns ';
 
    l_select_list :=
           'CHECK_ID,'||
           'CHECK_NUMBER,'||    
	   'TRX_TABLE,'||
	   'TRX_ID,'||
           'POSTED_FLAG,'||
	   'ACCRUAL_POSTED_FLAG,'||
	   'CASH_POSTED_FLAG,'||
           'EVENT_ID,'||
           'ORG_ID,'||
           'LEDGER_ID'
         ;

    l_debug_info := 'Getting the table name ';
    l_table_name := l_driver_tab1;

    l_debug_info := 'Constructing the where clause ';

    l_where_clause :=
           'ORDER BY ORG_ID, LEDGER_ID, CHECK_ID, EVENT_ID';

    l_debug_info := 'Before calling the Print HTML';
    AP_ACCTG_DATA_FIX_PKG.Print_html_table
      (p_select_list       => l_select_list,
       p_table_in          => l_table_name,
       p_where_in          => l_where_clause,
       P_calling_sequence  => l_calling_sequence);
       
  ELSE 
    l_message := 'No Data to be corrected';
    AP_Acctg_Data_Fix_PKG.Print(l_message);
  END IF;


  ---------------------------------------------------------------------
  -- Step 4: User need to follow the  next  to fix the issue
  ---------------------------------------------------------------------

  l_message :=  '_______________________________________'||
                '_______________________________________';
  AP_Acctg_Data_Fix_PKG.Print(l_message);
  l_message :=  'Following are the next steps to be followed '||
                'to fix the issue, if any';
  AP_Acctg_Data_Fix_PKG.Print(l_message);
  
  l_message :=  '1. If you don''t want any transaction'||
                ' to be fixed then update process_flag in tables <p>'||
                ' -> AP_TEMP_DATA_INV_DRV_9288086 and AP_TEMP_DATA_PAY_DRV_9288086'||
                ' to N for those transactions. <p>'
        ;
  AP_Acctg_Data_Fix_PKG.Print(l_message);
  
  l_message :=  '2. To fix the identified transactions run'||
                ' ap_incorrect_posted_flag_fix.sql which is present'||
                ' in $AP_TOP/patch/115/sql';
  AP_Acctg_Data_Fix_PKG.Print(l_message);

  l_message :=  '3. If data is not corrected contact'||
                ' Oracle Support and supply files'||
                ' 9288086-diag-HH24:MI:SS.html and'||
                ' 9288086-fix-HH24:MI:SS.html';

  AP_Acctg_Data_Fix_PKG.Print(l_message);

  AP_Acctg_Data_Fix_PKG.Print('</body></html>');
  AP_Acctg_Data_Fix_PKG.Close_Log_Out_Files;
  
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
    IF SQLCODE <> -20001 THEN
      l_error_log := ' Encountered an Unhandled Exception, '||SQLCODE||'-'||SQLERRM||
                     ' in '||l_calling_sequence||' while performing '||l_debug_info;
      DBMS_OUTPUT.put_line(l_error_log);
      AP_ACCTG_DATA_FIX_PKG.Print(l_error_log);
    END IF;
    DBMS_OUTPUT.put_line(l_file_location||' is the log file created');
    AP_Acctg_Data_Fix_PKG.Print('</body></html>');
    AP_ACCTG_DATA_FIX_PKG.Close_Log_Out_Files;
    
  IF (l_email_id IS NOT NULL) THEN
     l_email_flag := AP_Acctg_Data_Fix_PKG.send_mail_clob_impl(l_email_id,l_file_location);
  END IF;
  
  IF (l_email_flag) THEN
     dbms_output.put_line ('Email Sent');
  ELSE
     dbms_output.put_line ('Email Sending Failed');  
  END IF;

END;
/
COMMIT;
EXIT;
