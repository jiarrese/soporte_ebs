REM $Header: ap_incorrect_posted_flag_fix.sql 120.0.12010000.5 2014/09/30 23:16:15 vinaik noship $
REM +=======================================================================+
REM |    Copyright (c) 2001, 2014 Oracle Corporation, Redwood Shores, CA, USA     |
REM |                         All rights reserved.                          |
REM +=======================================================================+
REM | FILENAME                                                              |
REM |     ap_incorrect_posted_flag_fix.sql                                  |
REM |                                                                       |
REM | DESCRIPTION                                                           |
REM |     The fix script will update the posted_flag for all the accounted  |
REM |  transactions which has incorrect posted_flag value. This script fixes|
REM |  all the transactions picked by the AP_TEMP_DATA_INV_DRV_9288086 and  |
REM |  AP_TEMP_DATA_PAY_DRV_9288086 created in the selection script.        |
REM |  This script will update the posted_flag status from 'N' to 'Y'       |
REM |  for the transactions whose corresponding events have the             |
REM |  process_status_code as 'P'                                           |
REM |                                                                       |
REM | HISTORY                                                               |
REM |    20-JAN-2010 ssontine Initial Version                               |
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
PROMPT P_User_Name:
PROMPT ============
PROMPT A valid application user name.
PROMPT ________________________________________________________

DECLARE

  l_bkp_table_exists            NUMBER;
  l_status                      NUMBER;
  l_count                       NUMBER;
  l_bug_no                      VARCHAR2(100) := '9288086';
  l_undo_flag                   VARCHAR2(1) :='N';
  l_cash_basis_acctng           VARCHAR2(1) :='N';
  l_rowcount                    NUMBER;
  l_select_list                 LONG;
  l_table_name                  ALL_TABLES.TABLE_NAME%TYPE;
  l_debug_info                  FND_LOG_MESSAGES.MESSAGE_TEXT%TYPE;
  l_error_log                   FND_LOG_MESSAGES.MESSAGE_TEXT%TYPE;
  l_message                     FND_LOG_MESSAGES.MESSAGE_TEXT%TYPE;
  l_bkp_tab                     ALL_TABLES.TABLE_NAME%TYPE;
  l_bkp_tab1                    ALL_TABLES.TABLE_NAME%TYPE;
  l_bkp_tab2                    ALL_TABLES.TABLE_NAME%TYPE;  
  l_bkp_tab3                    ALL_TABLES.TABLE_NAME%TYPE;   
  l_bkp_tab4                    ALL_TABLES.TABLE_NAME%TYPE;  
  l_driver_tab                  ALL_TABLES.TABLE_NAME%TYPE;
  l_driver_tab1                 ALL_TABLES.TABLE_NAME%TYPE;  
  l_where_clause                LONG;
  l_col_list                    LONG;
  l_sql_stmt                    LONG;
  l_file_location               v$parameter.value%TYPE;
  l_instance_name               VARCHAR2(100);
  l_host_name                   VARCHAR2(100);
  l_calling_sequence            FND_LOG_MESSAGES.MESSAGE_TEXT%TYPE :=
                                'ap_incorrect_posted_flag_fix.sql';
  l_email_flag                  BOOLEAN DEFAULT FALSE;
  l_email_id                    VARCHAR2(255) := '&Email_id';
  l_date                        VARCHAR2(100);
  l_user_id                     fnd_user.user_id%TYPE;
  invalid_params                EXCEPTION;  

BEGIN

  ---------------------------------------------------------------------
  -- STEP 1: Set the log and output files
  ---------------------------------------------------------------------
  l_message := 'Set log and out files';
  AP_Acctg_Data_Fix_PKG.Open_Log_Out_Files
       (l_bug_no||'-fix', l_file_location);
  AP_Acctg_Data_Fix_PKG.Print('<html><body>');
  
  -----------------------------------------------------------------------------
  --               Printing instance details
  -----------------------------------------------------------------------------

  BEGIN
    l_date := to_char(sysdate,'DD-MON-YYYY HH24:MI:SS');
    
    SELECT instance_name, host_name
      INTO l_instance_name, l_host_name
      FROM v$instance;
    AP_Acctg_Data_Fix_PKG.Print('Fix script executed on instance '||
       l_instance_name||' host_name '||l_host_name||' on '|| l_date);
  EXCEPTION
  WHEN OTHERS THEN
    AP_Acctg_Data_Fix_PKG.Print('While querying instance name');
    l_message := 'Exception :: '||SQLERRM||'';
    AP_Acctg_Data_Fix_PKG.Print(l_message);  
  END;
  
  ---------------------------------------
  -- Getting user id to update who columns
  ----------------------------------------------
  BEGIN
      SELECT user_id
      INTO   l_user_id
      FROM   fnd_user
      WHERE  user_name = Upper('&&P_User_Name');

  EXCEPTION
      WHEN no_data_found THEN
        l_message := 'Invalid User name/Responsibility Name entered';
        dbms_output.Put_line(l_message);

        RAISE invalid_params;
  END;

  ---------------------------------------------------------------------
  -- STEP 2: Creating backup tables
  ---------------------------------------------------------------------
  l_driver_tab  := 'AP_TEMP_DATA_INV_DRV_'||l_bug_no;
  l_driver_tab1 := 'AP_TEMP_DATA_PAY_DRV_'||l_bug_no;  
  l_bkp_tab     := 'INVOICE_PAYMENTS_'||l_bug_no;

  AP_ACCTG_DATA_FIX_PKG.get_cols('AP_INVOICE_PAYMENTS_ALL', 'AP', l_col_list);

  l_debug_info := 'Backing up Data';
  l_where_clause := 
         ' WHERE accounting_event_id IN '||
         '       (SELECT event_id '||
         '          FROM '||l_driver_tab1||
         '         WHERE process_flag = ''Y'' '||
         '       )';

  AP_ACCTG_DATA_FIX_PKG.BACKUP_DATA
        (p_source_table      => 'AP_INVOICE_PAYMENTS_ALL',
         p_destination_table => l_bkp_tab,
         p_select_list       => l_col_list,
         p_where_clause      => l_where_clause,
         P_calling_sequence  => l_calling_sequence);

  l_bkp_tab1    := 'PAYMENT_HISTORY_'||l_bug_no;

  AP_ACCTG_DATA_FIX_PKG.get_cols('AP_PAYMENT_HISTORY_ALL', 'AP', l_col_list);

  l_debug_info := 'Backing up Data';
  l_where_clause := 
         ' WHERE accounting_event_id IN '||
         '       (SELECT event_id '||
         '          FROM '||l_driver_tab1||
         '         WHERE process_flag = ''Y'' '||
         '       )';

  AP_ACCTG_DATA_FIX_PKG.BACKUP_DATA
        (p_source_table      => 'AP_PAYMENT_HISTORY_ALL',
         p_destination_table => l_bkp_tab1,
         p_select_list       => l_col_list,
         p_where_clause      => l_where_clause,
         P_calling_sequence  => l_calling_sequence);

  l_bkp_tab2    := 'INVOICE_DISTS_'||l_bug_no;

  AP_ACCTG_DATA_FIX_PKG.get_cols('AP_INVOICE_DISTRIBUTIONS_ALL', 'AP', l_col_list);

  l_debug_info := 'Backing up Data';
  l_where_clause := 
         ' WHERE accounting_event_id IN '||
         '       (SELECT event_id '||
         '          FROM '||l_driver_tab||
         '         WHERE process_flag = ''Y'' '||
         '       )';

  AP_ACCTG_DATA_FIX_PKG.BACKUP_DATA
        (p_source_table      => 'AP_INVOICE_DISTRIBUTIONS_ALL',
         p_destination_table => l_bkp_tab2,
         p_select_list       => l_col_list,
         p_where_clause      => l_where_clause,
         P_calling_sequence  => l_calling_sequence);

  l_bkp_tab3    := 'PREPAY_HISTORY_'||l_bug_no;

  AP_ACCTG_DATA_FIX_PKG.get_cols('AP_PREPAY_HISTORY_ALL', 'AP', l_col_list);

  l_debug_info := 'Backing up Data';
  l_where_clause := 
         ' WHERE accounting_event_id IN '||
         '       (SELECT event_id '||
         '          FROM '||l_driver_tab||
         '         WHERE process_flag = ''Y'' '||
         '       )';

  AP_ACCTG_DATA_FIX_PKG.BACKUP_DATA
        (p_source_table      => 'AP_PREPAY_HISTORY_ALL',
         p_destination_table => l_bkp_tab3,
         p_select_list       => l_col_list,
         p_where_clause      => l_where_clause,
         P_calling_sequence  => l_calling_sequence);         
         
  l_bkp_tab4    := 'SELF_ASSESSED_DIST_'||l_bug_no;

  AP_ACCTG_DATA_FIX_PKG.get_cols('AP_SELF_ASSESSED_TAX_DIST_ALL', 'AP', l_col_list);

  l_debug_info := 'Backing up Data';
  l_where_clause := 
         ' WHERE accounting_event_id IN '||
         '       (SELECT event_id '||
         '          FROM '||l_driver_tab||
         '         WHERE process_flag = ''Y'' '||
         '       )';

  AP_ACCTG_DATA_FIX_PKG.BACKUP_DATA
        (p_source_table      => 'AP_SELF_ASSESSED_TAX_DIST_ALL',
         p_destination_table => l_bkp_tab4,
         p_select_list       => l_col_list,
         p_where_clause      => l_where_clause,
         P_calling_sequence  => l_calling_sequence);         

 COMMIT;
  
  ------------------------------------------------------------------------
  -- STEP 3: Start the process to correct the affect transactions
  ------------------------------------------------------------------------
  l_debug_info := 'Before correcting the posted flags';
  FOR i IN (SELECT DISTINCT ledger_id 
              FROM AP_TEMP_DATA_INV_DRV_9288086
			 WHERE process_flag = 'Y'
            UNION
	    SELECT DISTINCT ledger_id 
              FROM AP_TEMP_DATA_PAY_DRV_9288086
			 WHERE process_flag = 'Y'
			) LOOP

    BEGIN
      l_debug_info := 'Checking if the ledger''s accounting is Cash basis';
      SELECT sla_ledger_cash_basis_flag
        INTO l_cash_basis_acctng
        FROM gl_ledgers
       WHERE ledger_id = i.ledger_id;
    EXCEPTION
    WHEN NO_DATA_FOUND THEN
      l_error_log := 'Wrong ledger_id: '||i.ledger_id||' '||l_debug_info;
      AP_ACCTG_DATA_FIX_PKG.Print(l_error_log);

    WHEN OTHERS THEN 
      IF SQLCODE <> -20001 THEN
        l_error_log := ' Encountered an Unhandled Exception, '||SQLCODE||'-'||SQLERRM||
                       ' in '||l_calling_sequence||' while performing '||l_debug_info;
        AP_ACCTG_DATA_FIX_PKG.Print(l_error_log);
      END IF;
      DBMS_OUTPUT.put_line(l_file_location||' is the log file created');
      AP_ACCTG_DATA_FIX_PKG.Close_Log_Out_Files;
    END;

    --Updating the posted_flag for the cash basis accounting
    IF l_cash_basis_acctng = 'Y' THEN
      l_debug_info := 'Ledger has Cash basis accounting setup ';
    
      BEGIN
        l_debug_info := 'Updating ap_invoice_distributions_all';
        
        UPDATE ap_invoice_distributions_all aid
           SET posted_flag      = 'Y',
               cash_posted_flag =
                   (SELECT AP_SLA_PROCESSING_PKG.Derive_Cash_Posted_Flag 
                           (aip.accounting_event_id,
                            aid.invoice_distribution_id, 
                            aid.amount,
                            'datafix')
                      FROM ap_invoice_payments_all aip,
                           ap_payment_history_all aph
                     WHERE aip.invoice_id       =aid.invoice_id
                       AND aip.check_id         =aph.check_id
                       AND aph.transaction_type ='PAYMENT CREATED'
                       AND aip.org_id           =aid.org_id
                       AND rownum               = 1),
               last_updated_by = l_user_id,
               last_update_date = SYSDATE,
               last_update_login = (-1) * l_bug_no
         WHERE (invoice_distribution_id,'ap_invoice_distributions_all', set_of_books_id) 
            IN (SELECT trx_id,trx_table,ledger_id 
                      FROM AP_TEMP_DATA_INV_DRV_9288086
                     WHERE ledger_id        = i.ledger_id
                       AND process_flag     = 'Y');  
             
        l_message := 'Updated '||SQL%ROWCOUNT||' records in '||' ap_invoice_distributions_all'||
                 ' for the ledger_id: '||i.ledger_id;
        AP_ACCTG_DATA_FIX_PKG.Print(l_message);
      
      EXCEPTION
      WHEN OTHERS THEN 
        IF SQLCODE <> -20001 THEN
          l_error_log := ' Encountered an Unhandled Exception, '||SQLCODE||'-'||SQLERRM||
                         ' in '||l_calling_sequence||' while performing '||l_debug_info;
          AP_ACCTG_DATA_FIX_PKG.Print(l_error_log);
        END IF;
        DBMS_OUTPUT.put_line(l_file_location||' is the log file created');
        AP_ACCTG_DATA_FIX_PKG.Close_Log_Out_Files;
      END;
      
      BEGIN
        l_debug_info := 'Updating ap_self_assessed_tax_dist_all';
        
        UPDATE ap_self_assessed_tax_dist_all astd
           SET posted_flag    = 'Y',
               cash_posted_flag =
                   (SELECT AP_SLA_PROCESSING_PKG.Derive_Cash_Posted_Flag 
                           (aip.accounting_event_id,
                            astd.invoice_distribution_id, 
                            astd.amount,
                            'datafix')
                      FROM ap_invoice_payments_all aip,
                           ap_payment_history_all aph
                     WHERE aip.invoice_id       =astd.invoice_id
                       AND aip.check_id         =aph.check_id
                       AND aph.transaction_type ='PAYMENT CREATED'
                       AND aip.org_id           =astd.org_id
                       AND rownum               = 1),
               last_updated_by = l_user_id,
               last_update_date = SYSDATE,
               last_update_login = (-1) * l_bug_no
         WHERE (invoice_distribution_id,'ap_self_assessed_tax_dist_all', set_of_books_id) 
            IN (SELECT trx_id,trx_table,ledger_id 
                      FROM AP_TEMP_DATA_INV_DRV_9288086
                     WHERE ledger_id        = i.ledger_id
                       AND process_flag     = 'Y');  
             
        l_message := 'Updated '||SQL%ROWCOUNT||' records in '||' ap_self_assessed_tax_dist_all'||
                 ' for the ledger_id: '||i.ledger_id;
        AP_ACCTG_DATA_FIX_PKG.Print(l_message);
      
      EXCEPTION
      WHEN OTHERS THEN 
        IF SQLCODE <> -20001 THEN
          l_error_log := ' Encountered an Unhandled Exception, '||SQLCODE||'-'||SQLERRM||
                         ' in '||l_calling_sequence||' while performing '||l_debug_info;
          AP_ACCTG_DATA_FIX_PKG.Print(l_error_log);
        END IF;
        DBMS_OUTPUT.put_line(l_file_location||' is the log file created');
        AP_ACCTG_DATA_FIX_PKG.Close_Log_Out_Files;
      END;
      
      BEGIN
        l_debug_info := 'Updating ap_prepay_history_all';
        
        UPDATE ap_prepay_history_all aph
           SET posted_flag       ='Y',
               last_updated_by   = l_user_id,
               last_update_date  = SYSDATE,
               last_update_login = (-1) * l_bug_no
         WHERE (prepay_history_id,'ap_prepay_history_all') 
            IN (SELECT trx_id,trx_table 
                  FROM AP_TEMP_DATA_INV_DRV_9288086
                 WHERE ledger_id        = i.ledger_id
                   AND process_flag     = 'Y');   
             
        l_message := 'Updated '||SQL%ROWCOUNT||' records in '||' ap_prepay_history_all'||
                   ' for the ledger_id: '||i.ledger_id;
        AP_ACCTG_DATA_FIX_PKG.Print(l_message);
   
      EXCEPTION
      WHEN OTHERS THEN 
        IF SQLCODE <> -20001 THEN
          l_error_log := ' Encountered an Unhandled Exception, '||SQLCODE||'-'||SQLERRM||
                         ' in '||l_calling_sequence||' while performing '||l_debug_info;
          AP_ACCTG_DATA_FIX_PKG.Print(l_error_log);
        END IF;
        DBMS_OUTPUT.put_line(l_file_location||' is the log file created');
        AP_ACCTG_DATA_FIX_PKG.Close_Log_Out_Files;
      END;
      
      BEGIN
        l_debug_info := 'Updating ap_invoice_payments_all';
        
        UPDATE ap_invoice_payments_all aip
           SET posted_flag        ='Y',
               cash_posted_flag   ='Y',
               last_updated_by    = l_user_id,
               last_update_date   = SYSDATE,
               last_update_login = (-1) * l_bug_no
         WHERE (invoice_payment_id,'ap_invoice_payments_all', set_of_books_id) 
            IN (SELECT trx_id,trx_table,ledger_id 
                     FROM AP_TEMP_DATA_PAY_DRV_9288086
                  WHERE ledger_id        = i.ledger_id
                    AND process_flag     = 'Y');   
             
        l_message := 'Updated '||SQL%ROWCOUNT||' records in '||' ap_invoice_payments_all'||
                   ' for the ledger_id: '||i.ledger_id;
        AP_ACCTG_DATA_FIX_PKG.Print(l_message);
   
      EXCEPTION
      WHEN OTHERS THEN 
        IF SQLCODE <> -20001 THEN
          l_error_log := ' Encountered an Unhandled Exception, '||SQLCODE||'-'||SQLERRM||
                         ' in '||l_calling_sequence||' while performing '||l_debug_info;
          AP_ACCTG_DATA_FIX_PKG.Print(l_error_log);
        END IF;
        DBMS_OUTPUT.put_line(l_file_location||' is the log file created');
        AP_ACCTG_DATA_FIX_PKG.Close_Log_Out_Files;
      END;
   
      BEGIN
        l_debug_info := 'Updating ap_payments_history_all';
        
        UPDATE ap_payment_history_all
           SET Posted_Flag       ='Y',
               last_updated_by   = l_user_id,
               last_update_date  = SYSDATE,
               last_update_login = (-1) * l_bug_no
         WHERE (payment_history_id,'ap_payment_history_all') 
            IN (SELECT trx_id,trx_table 
                     FROM AP_TEMP_DATA_PAY_DRV_9288086
                    WHERE ledger_id        = i.ledger_id
                      AND process_flag     = 'Y');   
             
        l_message := 'Updated '||SQL%ROWCOUNT||' records in '||' ap_payment_history_all'||
                     ' for the ledger_id: '||i.ledger_id;
        AP_ACCTG_DATA_FIX_PKG.Print(l_message);
    
      EXCEPTION
      WHEN OTHERS THEN 
        IF SQLCODE <> -20001 THEN
          l_error_log := ' Encountered an Unhandled Exception, '||SQLCODE||'-'||SQLERRM||
                         ' in '||l_calling_sequence||' while performing '||l_debug_info;
          AP_ACCTG_DATA_FIX_PKG.Print(l_error_log);
        END IF;
        DBMS_OUTPUT.put_line(l_file_location||' is the log file created');
        AP_ACCTG_DATA_FIX_PKG.Close_Log_Out_Files;
      END;    

    ELSE -- Accrual accounting
      l_debug_info := 'Ledger has Accrual basis accounting setup ';
      BEGIN
        l_debug_info := 'Updating ap_invoice_distributions_all';
        
        UPDATE ap_invoice_distributions_all aid
           SET posted_flag         = 'Y',
               accrual_posted_flag = 'Y',
               last_updated_by     = l_user_id,
               last_update_date    = SYSDATE,
               last_update_login   = (-1) * l_bug_no
         WHERE (invoice_distribution_id,'ap_invoice_distributions_all', set_of_books_id) 
                IN (SELECT trx_id,trx_table,ledger_id 
                      FROM AP_TEMP_DATA_INV_DRV_9288086
                     WHERE ledger_id        = i.ledger_id
                       AND process_flag     = 'Y');  
             
        l_message := 'Updated '||SQL%ROWCOUNT||' records in '||' ap_invoice_distributions_all'||
                 ' for the ledger_id: '||i.ledger_id;
        AP_ACCTG_DATA_FIX_PKG.Print(l_message);
      
      EXCEPTION
      WHEN OTHERS THEN 
        IF SQLCODE <> -20001 THEN
          l_error_log := ' Encountered an Unhandled Exception, '||SQLCODE||'-'||SQLERRM||
                         ' in '||l_calling_sequence||' while performing '||l_debug_info;
          AP_ACCTG_DATA_FIX_PKG.Print(l_error_log);
        END IF;
        DBMS_OUTPUT.put_line(l_file_location||' is the log file created');
        AP_ACCTG_DATA_FIX_PKG.Close_Log_Out_Files;
      END;

      BEGIN
        l_debug_info := 'Updating ap_self_assessed_tax_dist_all';
        
        UPDATE ap_self_assessed_tax_dist_all astd
           SET posted_flag         = 'Y',
               accrual_posted_flag = 'Y',
               last_updated_by     = l_user_id,
               last_update_date    = SYSDATE,
               last_update_login   = (-1) * l_bug_no
         WHERE (invoice_distribution_id,'ap_self_assessed_tax_dist_all', set_of_books_id) 
                IN (SELECT trx_id,trx_table,ledger_id 
                      FROM AP_TEMP_DATA_INV_DRV_9288086
                     WHERE ledger_id        = i.ledger_id
                       AND process_flag     = 'Y');  
             
        l_message := 'Updated '||SQL%ROWCOUNT||' records in '||' ap_self_assessed_tax_dist_all'||
                 ' for the ledger_id: '||i.ledger_id;
        AP_ACCTG_DATA_FIX_PKG.Print(l_message);
      
      EXCEPTION
      WHEN OTHERS THEN 
        IF SQLCODE <> -20001 THEN
          l_error_log := ' Encountered an Unhandled Exception, '||SQLCODE||'-'||SQLERRM||
                         ' in '||l_calling_sequence||' while performing '||l_debug_info;
          AP_ACCTG_DATA_FIX_PKG.Print(l_error_log);
        END IF;
        DBMS_OUTPUT.put_line(l_file_location||' is the log file created');
        AP_ACCTG_DATA_FIX_PKG.Close_Log_Out_Files;
      END;
      
      BEGIN
        l_debug_info := 'Updating ap_prepay_history_all';
        
        UPDATE ap_prepay_history_all aph
           SET posted_flag          ='Y',
               last_updated_by      = l_user_id,
               last_update_date     = SYSDATE,
               last_update_login    = (-1) * l_bug_no
         WHERE (prepay_history_id,'ap_prepay_history_all') 
            IN (SELECT trx_id,trx_table 
                  FROM AP_TEMP_DATA_INV_DRV_9288086
                 WHERE ledger_id        = i.ledger_id
                   AND process_flag     = 'Y');   
             
        l_message := 'Updated '||SQL%ROWCOUNT||' records in '||' ap_prepay_history_all'||
                     ' for the ledger_id: '||i.ledger_id;
        AP_ACCTG_DATA_FIX_PKG.Print(l_message);
   
      EXCEPTION
      WHEN OTHERS THEN 
        IF SQLCODE <> -20001 THEN
          l_error_log := ' Encountered an Unhandled Exception, '||SQLCODE||'-'||SQLERRM||
                         ' in '||l_calling_sequence||' while performing '||l_debug_info;
          AP_ACCTG_DATA_FIX_PKG.Print(l_error_log);
        END IF;
        DBMS_OUTPUT.put_line(l_file_location||' is the log file created');
        AP_ACCTG_DATA_FIX_PKG.Close_Log_Out_Files;
      END;
      
      BEGIN
        l_debug_info := 'Updating ap_invoice_payments_all';
        
        UPDATE ap_invoice_payments_all aip
           SET posted_flag              ='Y',
               accrual_posted_flag      ='Y',
               last_updated_by          = l_user_id,
               last_update_date         = SYSDATE,
               last_update_login        = (-1) * l_bug_no
         WHERE (invoice_payment_id,'ap_invoice_payments_all', set_of_books_id) 
            IN (SELECT trx_id,trx_table,ledger_id 
                     FROM AP_TEMP_DATA_PAY_DRV_9288086
                  WHERE ledger_id        = i.ledger_id
                    AND process_flag     = 'Y');   
             
        l_message := 'Updated '||SQL%ROWCOUNT||' records in '||' ap_invoice_payments_all'||
                   ' for the ledger_id: '||i.ledger_id;
        AP_ACCTG_DATA_FIX_PKG.Print(l_message);
   
      EXCEPTION
      WHEN OTHERS THEN 
        IF SQLCODE <> -20001 THEN
          l_error_log := ' Encountered an Unhandled Exception, '||SQLCODE||'-'||SQLERRM||
                         ' in '||l_calling_sequence||' while performing '||l_debug_info;
          AP_ACCTG_DATA_FIX_PKG.Print(l_error_log);
        END IF;
        DBMS_OUTPUT.put_line(l_file_location||' is the log file created');
        AP_ACCTG_DATA_FIX_PKG.Close_Log_Out_Files;
      END;
   
      BEGIN
        l_debug_info := 'Updating ap_payments_history_all';
        
        UPDATE ap_payment_history_all
           SET Posted_Flag        ='Y',
               last_updated_by    = l_user_id,
               last_update_date   = SYSDATE,
               last_update_login  = (-1) * l_bug_no
         WHERE (payment_history_id,'ap_payment_history_all') 
            IN (SELECT trx_id,trx_table 
                     FROM AP_TEMP_DATA_PAY_DRV_9288086
                    WHERE ledger_id        = i.ledger_id
                      AND process_flag     = 'Y');   
             
        l_message := 'Updated '||SQL%ROWCOUNT||' records in '||' ap_payment_history_all'||
                     ' for the ledger_id: '||i.ledger_id;
        AP_ACCTG_DATA_FIX_PKG.Print(l_message);
    
      EXCEPTION
      WHEN OTHERS THEN 
        IF SQLCODE <> -20001 THEN
          l_error_log := ' Encountered an Unhandled Exception, '||SQLCODE||'-'||SQLERRM||
                         ' in '||l_calling_sequence||' while performing '||l_debug_info;
          AP_ACCTG_DATA_FIX_PKG.Print(l_error_log);
        END IF;
        DBMS_OUTPUT.put_line(l_file_location||' is the log file created');
        AP_ACCTG_DATA_FIX_PKG.Close_Log_Out_Files;
      END;  
    END IF;
    
    l_debug_info := 'Before updating the AP_TEMP_DATA_PAY_DRV_9288086 table';
    --Check if the correction is successful and then update the process_flag of the driver table
    UPDATE AP_TEMP_DATA_PAY_DRV_9288086 drv
       SET process_flag = 'D'
     WHERE ledger_id = i.ledger_id
       AND process_flag = 'Y';

    l_debug_info := 'Before updating the AP_TEMP_DATA_INV_DRV_9288086 table';
    --Check if the correction is successful and then update the process_flag of the driver table
    UPDATE AP_TEMP_DATA_INV_DRV_9288086 drv
       SET process_flag = 'D'
     WHERE ledger_id = i.ledger_id
       AND process_flag = 'Y';
	   
    l_debug_info := 'After updating the driver tables';

    COMMIT;
      
  END LOOP;              
    
  l_debug_info := 'After correcting the posted flags';
  
  ---------------------------------------------------------------------
  -- STEP 4: Inform user about backup table names
  ---------------------------------------------------------------------
  AP_ACCTG_DATA_FIX_PKG.Print('_______________________________________'||
                              '_______________________________________');

  l_message := l_bkp_tab ||' for affected invoice payment '||
               'records <p>';
  AP_ACCTG_DATA_FIX_PKG.Print(l_message);

  l_message := l_bkp_tab1 ||' for affected payment '||
               'history records <p>';
  AP_ACCTG_DATA_FIX_PKG.Print(l_message);
  
  l_message := l_bkp_tab2 ||' for affected invoice '||
               'distribution records <p>';
  AP_ACCTG_DATA_FIX_PKG.Print(l_message);

  l_message := l_bkp_tab3 ||' for affected prepay '||
               'history records <p>';
  AP_ACCTG_DATA_FIX_PKG.Print(l_message);

  l_message := l_bkp_tab4 ||' for affected self assessed '||
               'tax distribution records <p>';
  AP_ACCTG_DATA_FIX_PKG.Print(l_message);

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
