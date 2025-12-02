-- AR_DFS.1.start. 
-- AR_DFS_ACTION.1: Enter Header information and documentation for your script.
--                  Replace the values in [ ].
-- /* $Header: AR_DFS_CREATE_MISSING_EVENTS.sql 120.5  corrected as per new framework as per AR_DFS_TRX_STAMP_CREATE_EV.sql

 
--------------------------------------------------------------------------------------------------------------------------------
-- File Name: AR_DFS_CREATE_MISSING_EVENTS.sql
--                                   							          
-- Issue: Event id  is missing for the documents like Receipt, Transaction, Adjustment
--                
-- Fix: Call the XLA engine and stamp the correct event id. 
-- 
-- Assumption: Data belong to R12 and not upgraded case. 
--
-- Usage Directions:
-- Supply the following when prompted:
--
-- 1) p_org_id (REQUIRED) - Enter the Org ID
-- 2) p_user_id (REQUIRED) - Enter User ID
-- 3) p_resp_id (REQUIRED) - Enter Responsibility ID
-- 4) p_debug_mode (OPTIONAL) - Enter Y or N (default is N)
-- 5) p_email_id (OPTIONAL) - Enter Email address	
-- 6) p_run_mode (REQUIRED) - Enter Run Mode: SEL or FIX
-- 7) p_gl_date_start - For SEL mode: Enter Start GL Date 
-- 8) p_gl_date_end - For SEL mode: Enter High GL Date 
-- 9) p_fix_type - Enter the Fix Type: "RCT" For Receipt , "TRX" For Invoice or Credit memo , "BR" for Bills Rec, "ADJ" for Adjustment - "Mandatory"
-- 10) p_seq_no - For FIX Mode: Enter Sequence Number to identify the rows you want to fix.
--
-- History:
-- 05/19/2021 ABHIKUKU  - Implemented the template version 14 to the 36 version of script AR_DFS_CREATE_MISSING_EVENTS.sql
-- 31-may-2021 ABHIKUKU - Completed the changes for the adj , Commented the code for BR because its test cases is not known till now, we can enable once we see customer case. 
--17 Feb 2022 ABHIKUKU - upgraded the framework code. It IS NOT BUILT for BR. 
-- 22 Feb 2022 ABHIKUKU-- enabled the code for BR, Khaled is going to test. 
-- 18 Mar 2022 ABHIKUKU -- Changed the doc type in impact table 
							--doc_type = 'BILL_RECEIVABLES'  for BR 
							--doc_type = 'MISC_RECEIPT'  for Misc receipts. 
							-- doc_type = 'ADJUSTMENT' for adjustments. 
							
-- 19 Apr 2022 ABHIKUKU -- fixed the code for BR, MISC RECEIPT 		
-- 21 Apr 2022 ABHIKUKU -- fixed the code for BR - it was populating adjustment id in place of trh id. 
-- 20 Feb 2024 ADCHOWDH -- Added condition for CM to include unposted application with processed event id
-- 21 Oct 2024 BRAJANI -- Added conditions in all select cursors 
---21 Mar 2025 BRAJANI -- Added conditions in cursor crh_missing_event_rows AND nvl (crh.postable_flag ,'Y') = 'Y'
--------------------------------------------------------------------------------------------------------------------------------
-- AR_DFS.1.end. 

SET SERVEROUTPUT ON SIZE 1000000;
SET ECHO OFF 
SET VERIFY OFF
SET DEFINE "~"
SET ESCAPE ON


-- AR_DFS.2.start.
-- The following are Parameters REQUIRED by all AR_DFS scripts.
ACCEPT p_user_id          NUMBER PROMPT 'Enter User Id (Required): '
ACCEPT p_resp_id          NUMBER PROMPT 'Enter Responsibility Id (Required): '

---AR_DFS_ACTION.2. If your script/fix does not need ORG_ID, Delete the following line.
ACCEPT p_org_id           NUMBER PROMPT 'Enter Org Id : '

-- The following are Parameters REQUIRED by all AR_DFS scripts.
ACCEPT p_debug_mode       DEFAULT 'N' CHAR PROMPT 'Enter Debug Mode Y/N (Optional): '
ACCEPT p_email_id         CHAR PROMPT 'Enter Email id (Required) e.g. first.last@company.com: '
ACCEPT p_run_mode         CHAR PROMPT 'Enter Run Mode (Required) FIX or SEL: '
-- AR_DFS.2.end.

-- AR_DFS.3.start.
-- AR_DFS_ACTION.3. Define here the parameters specific to your script.
--                  The following till AR_DFS.3.end. are examples. 
--                  Delete what you do not need, add what you need.

 
ACCEPT p_gl_date_start    DATE FORMAT 'DD-MM-YYYY' DEFAULT '01-01-1900' PROMPT 'If Run Mode = SEL, Mandatory enter start GL Date DD-MON-YYYY:'
ACCEPT p_gl_date_end      DATE FORMAT 'DD-MM-YYYY' DEFAULT '01-01-1900' PROMPT 'If Run Mode = SEL, Mandatory enter end GL Date DD-MON-YYYY:'
ACCEPT p_fix_type         CHAR PROMPT 'Enter Fix Type: "RCT" For Receipt, "TRX" For Transaction, "BR" for Bills Rec, "ADJ" for Adjustment'

-- AR_DFS.3.end.

-- AR_DFS.4.start.
-- Do not edit/delete till AR_DFS.4.end: The following Parameter is REQUIRED by all AR_DFS scripts.
ACCEPT p_seq_no           NUMBER PROMPT 'If Run Mode = FIX, Enter Sequence Number, otherwise leave null: '
-- AR_DFS.4.end.

-- AR_DFS.5.start.
-- Do not edit/delete till AR_DFS.5.end: Create Impact table to store data identified by the GDF as having issues
DECLARE
    l_create_impact_table   VARCHAR2(3000);
    l_index    VARCHAR2(3000);
BEGIN

   begin 
      l_create_impact_table := 'create table ar_dfs_impact (ID number, doc_id number,doc_line_id number, doc_type varchar2(500)
	                          , tab_name varchar2(500), script_name varchar2(1000), process_flag varchar2(20)
							  , seq_no number, CREATED_BY number, script_version varchar2(500), creation_date TIMESTAMP (2) 
                              , last_update_date date ,last_updated_by number ,upd_seq_no number, org_id number  
							  , event_id number, event_date date, posting_control_id number, event_status_code varchar2(1)
							  , process_status_code varchar2(1), gl_transfer_status_code varchar2(30) )';
    EXECUTE IMMEDIATE l_create_impact_table;

   EXCEPTION
   WHEN OTHERS THEN
      IF sqlcode = -955 THEN
   	     NULL;   
      END IF;
   END;

   l_index := ' CREATE INDEX AR_DFS_IMPACT_INDEX1 ON AR_DFS_IMPACT (org_id, doc_id, script_name, tab_name, doc_type, doc_line_id, process_flag)' ;
   EXECUTE IMMEDIATE l_index;

EXCEPTION
WHEN OTHERS THEN
   IF sqlcode = -955 THEN
      NULL;   
   END IF;
END;
/
-- AR_DFS.5.end.

DECLARE

-- AR_DFS.6.start. 
-- AR_DFS_ACTION.4. Note the comments in the next lines, you have to replace the [bracket values] and do the actions required
   l_global_script_name       VARCHAR2(1000) := 'AR_DFS_CREATE_MISSING_EVENTS' ;   -- replace with the name of your script AR_DFS_...
   l_script_version           VARCHAR2(500) := '120.42' ;            -- replace this with the version of your script, start from 120.1 
   l_required_org_id_validation VARCHAR2(100) := 'Y';                 -- replace this with N if your script does not require ORG_ID validation
-- AR_DFS.6.end.

-- AR_DFS.7.start.
-- Do not edit/delete lines till AR_DFS.7.end: Mandatory variables

-- AR_DFS_ACTION.5. Depending on whether you need ORG_ID or not make edits as follows:
-- if you DO NOT need ORG_ID as parameter, Then uncomment below decalaration  :
--    l_org_id                  NUMBER := -3333;
-- if you DO NOT need ORG_ID as parameter, Then comment below decalaration 
	l_org_id                  NUMBER :=  nvl('~p_org_id'||'',-3333);  

	l_user_id                 NUMBER := '~p_user_id'||'';  
	l_resp_id                 NUMBER := '~p_resp_id'||'';  
	l_run_mode                VARCHAR2(3) := UPPER('~p_run_mode');
	l_email_id                VARCHAR2(1000) := '~p_email_id'||'';
	l_seq_no                  NUMBER := '~p_seq_no'||'';  
	
    l_max_record_fixed        NUMBER := 1000;
    l_exception               VARCHAR2(4000);
 
	l_email_flag              BOOLEAN DEFAULT FALSE; 
	l_debug_info              FND_LOG_MESSAGES.MESSAGE_TEXT%TYPE; 
    l_start_log               NUMBER;
    l_end_log                 NUMBER; 
    l_process_flag            VARCHAR2(1) :=  'Y';
	l_global_debug            VARCHAR2(1);
	l_read_only_mode          VARCHAR2(1) := upper('Y'||'');  
	l_fhandle                 utl_file.file_type;
    l_out_file                VARCHAR2(2000);
   	l_file_name               VARCHAR2(2000);
    l_log_file                VARCHAR2(300);
	l_enable_utl_log          VARCHAR2(500) := null; 
    l_valid_resp_id           BOOLEAN := FALSE; 
	l_valid_user_id           BOOLEAN := FALSE;
    l_impact_record_flag      number := 0;
	l_val_org_id              BOOLEAN := FALSE;
	l_backup_ident            VARCHAR2(1000) := '123456'||''; -- do NOT change this value, this is a hard-coded value
    l_correct_org_id          number ; 
	l_exception_msg_low       VARCHAR2(3500) ;
	l_exception_msg_high      VARCHAR2(3500) ;
	l_exception_msg_fix       VARCHAR2(3500) ;
	l_common_exception        VARCHAR2(3500) ;
    l_valid_org_id            VARCHAR2(3500)  := null ;
    common_exception          EXCEPTION;	
-- AR_DFS.7.end.

-- AR_DFS.8.start.
-- AR_DFS_ACTION.6: OPTIONAL, you can set the default value to Y if you want debugging always enabled.
	l_debug_mode              VARCHAR2(1) := nvl(upper('~p_debug_mode'), 'N'); 
-- AR_DFS.8.end.
    
-- AR_DFS.9.start.
-- AR_DFS_ACTION.7: Assign any additional parameters to local variables. 
--                  The following till AR_DFS.9.end. are examples. 
--                  Delete what you do not need, add what you need.
--                   
	l_start_gl_date                DATE           := to_date('~p_gl_date_start'||'','DD-MM-YYYY');
	l_end_gl_date                  DATE           := to_date('~p_gl_date_end'||'','DD-MM-YYYY');
	l_fix_type                     VARCHAR2(1000) := UPPER('~p_fix_type'||'') ;	
	l_xla_ev_rec              arp_xla_events.xla_events_type;	
	
	
-- AR_DFS.9.end.

-- AR_DFS.10.start.
-- AR_DFS_ACTION.8: Define your driving cursor to find the data issues. 
--                  The following till AR_DFS.10.end is an example.
--                  Replace it with your own cursor(s), and remember to use in your cursor condition the parameters you asked for.

   CURSOR ra_missing_event_rows IS
	SELECT  DISTINCT
			ra.receivable_application_id receivable_application_id
		   ,ra.cash_receipt_id cash_receipt_id
		   ,ra.event_id
	FROM    ar_receivable_applications ra
	WHERE   ra.cash_receipt_id IS NOT NULL
	AND     nvl (ra.postable ,'Y') = 'Y'
	AND     ra.posting_control_id = - 3
	AND     ra.gl_date BETWEEN l_start_gl_date AND  l_end_gl_date
	AND     ra.event_id IS NULL
	AND     ra.application_type = 'CASH'
	UNION  All 
	SELECT   DISTINCT
			ra.receivable_application_id receivable_application_id
		   ,ra.cash_receipt_id cash_receipt_id
		   ,ra.event_id
	FROM    ar_receivable_applications ra
	WHERE    ra.cash_receipt_id IS NOT NULL
	AND     nvl (ra.postable ,'Y') = 'Y'
	AND     ra.posting_control_id = - 3
	AND     ra.gl_date BETWEEN l_start_gl_date AND  l_end_gl_date
	AND     ra.event_id IS not NULL
	AND     ra.application_type = 'CASH' 
	AND     NOT EXISTS
				(
				SELECT  1
				FROM    xla_events xe
				WHERE   xe.application_id = 222
				AND     xe.event_id = ra.event_id
				AND     xe.event_status_code <> 'P'
				);
 


-- Std Receipt CRH

    CURSOR crh_missing_event_rows IS
	SELECT  DISTINCT
			crh.cash_receipt_history_id cash_receipt_history_id
		   ,crh.cash_receipt_id cash_receipt_id
		   ,crh.event_id
	FROM    ar_cash_receipt_history crh
	WHERE   crh.posting_control_id = - 3
	AND     nvl (crh.postable_flag ,'Y') = 'Y'
	AND     crh.gl_date BETWEEN l_start_gl_date  AND l_end_gl_date
	AND     crh.event_id IS NULL
	UNION
	SELECT  DISTINCT
			crh.cash_receipt_history_id cash_receipt_history_id
		   ,crh.cash_receipt_id cash_receipt_id
		   ,crh.event_id
	FROM    ar_cash_receipt_history crh
	WHERE   crh.posting_control_id = - 3
	AND     nvl (crh.postable_flag ,'Y') = 'Y'
	AND     crh.gl_date BETWEEN l_start_gl_date AND l_end_gl_date
	AND     crh.event_id IS NOT NULL
	AND     NOT EXISTS
				(
				SELECT  1
				FROM    xla_events xe
				WHERE   xe.application_id = 222
				AND     xe.event_id = crh.event_id
				AND     xe.event_status_code <> 'P'
				);


-- MISC REC   

    CURSOR misc_missing_event_rows IS
	SELECT  DISTINCT
			mcd.misc_cash_distribution_id
		   ,mcd.cash_receipt_id cash_receipt_id
		   ,mcd.event_id
	FROM    ar_misc_cash_distributions mcd
	WHERE   mcd.posting_control_id = - 3
	AND     mcd.gl_date BETWEEN l_start_gl_date
						AND     l_end_gl_date
	AND     mcd.event_id IS NULL
	UNION ALL
	SELECT  DISTINCT
			mcd.misc_cash_distribution_id
		   ,mcd.cash_receipt_id cash_receipt_id
		   ,mcd.event_id
	FROM    ar_misc_cash_distributions mcd
	WHERE   mcd.posting_control_id = - 3
	AND     mcd.gl_date BETWEEN l_start_gl_date
						AND     l_end_gl_date
	AND     mcd.event_id IS NOT NULL
	AND     NOT EXISTS
				(
				SELECT  1
				FROM    xla_events xe
				WHERE   xe.application_id = 222
				AND     xe.event_id = mcd.event_id
				AND     xe.event_status_code <> 'P'
				);

-- TRX INV

    CURSOR gld_missing_event_rows IS
	SELECT  DISTINCT
			ct.customer_trx_id customer_trx_id
		   ,gld.cust_trx_line_gl_dist_id
		   ,gld.event_id
	FROM    ra_cust_trx_line_gl_dist gld
		   ,ra_customer_trx ct
	WHERE   ct.customer_trx_id = gld.customer_trx_id
	AND     gld.gl_date BETWEEN l_start_gl_date  AND  l_end_gl_date
	AND     gld.posting_control_id = - 3
	AND     gld.account_set_flag = 'N'
	AND     gld.event_id IS NULL
	UNION ALL
	SELECT  DISTINCT
			ct.customer_trx_id customer_trx_id
		   ,gld.cust_trx_line_gl_dist_id
		   ,gld.event_id
	FROM    ra_cust_trx_line_gl_dist gld
		   ,ra_customer_trx ct
	WHERE   ct.customer_trx_id = gld.customer_trx_id
	AND     gld.gl_date BETWEEN l_start_gl_date AND l_end_gl_date
	AND     gld.posting_control_id = - 3
	AND     gld.account_set_flag = 'N'
	AND     gld.event_id IS NOT NULL
	AND     NOT EXISTS
				(
				SELECT  1
				FROM    xla_events xe
				WHERE   xe.application_id = 222
				AND     xe.event_id = gld.event_id
				AND     xe.event_status_code <> 'P'
				) ;

-- TRX CM 

    CURSOR cm_ra_missing_event_rows IS
	SELECT  ra.receivable_application_id
		 ,ct.customer_trx_id
		 ,ct.trx_number
		 ,ra.event_id
	FROM    ar_receivable_applications ra
		 ,ra_customer_trx ct
	WHERE   ra.gl_date BETWEEN l_start_gl_date   AND     l_end_gl_date
	AND     nvl (ra.postable ,'Y') = 'Y'
	AND     ra.application_type = 'CM'
	AND     ra.posting_control_id = - 3
	AND     ra.event_id IS NULL
	AND     ra.customer_trx_id = ct.customer_trx_id
	UNION ALL
	SELECT  ra.receivable_application_id
		 ,ct.customer_trx_id
		 ,ct.trx_number
		 ,ra.event_id
	FROM    ar_receivable_applications ra
		 ,ra_customer_trx ct
	WHERE   ra.gl_date BETWEEN l_start_gl_date  AND     l_end_gl_date
	AND     nvl (ra.postable ,'Y') = 'Y'
	AND     ra.application_type = 'CM'
	AND     ra.posting_control_id = - 3
	AND     ra.event_id IS NOT NULL
	AND     ra.customer_trx_id = ct.customer_trx_id
	AND     NOT EXISTS
			  (
			  SELECT  1
			  FROM    xla_events xe
			  WHERE   xe.application_id = 222
			  AND     xe.event_id = ra.event_id
			  AND     xe.event_status_code <> 'P'
			  ) ;
 

--  BR 
 

    CURSOR br_missing_event_rows IS
	SELECT  trh.transaction_history_id
	   ,customer_trx_id
	   ,trh.event_id
	FROM    ar_transaction_history trh
	WHERE   nvl (trh.postable_flag
			,'N') = 'Y'
	AND     trh.posting_control_id = - 3
	AND     trh.gl_date BETWEEN l_start_gl_date   AND   l_end_gl_date
	AND     trh.event_id IS NULL
	UNION
	SELECT  transaction_history_id
	   ,customer_trx_id
	   ,trh.event_id
	FROM    ar_transaction_history trh
	WHERE   nvl (trh.postable_flag
			,'N') = 'Y'
	AND     trh.posting_control_id = - 3
	AND     trh.gl_date BETWEEN l_start_gl_date AND  l_end_gl_date
	AND     trh.event_id IS NOT NULL
	AND     NOT EXISTS
			(
			SELECT  1
			FROM    xla_events xe
			WHERE   xe.application_id = 222
			AND     xe.event_id = trh.event_id
			AND     xe.event_status_code <> 'P'
			) ; 
			
 

--  ADJ 

    CURSOR adj_missing_event_rows IS
	SELECT  adj.adjustment_id
		   ,customer_trx_id
		   ,adj.event_id
	FROM    ar_adjustments adj
	WHERE   adj.gl_date BETWEEN l_start_gl_date AND l_end_gl_date
	AND     adj.posting_control_id = - 3
	AND     nvl (adj.postable ,'N') = 'Y'
	AND     adj.event_id IS NULL
	UNION
	SELECT  adj.adjustment_id
		   ,customer_trx_id
		   ,adj.event_id
	FROM    ar_adjustments adj
	WHERE   adj.gl_date BETWEEN l_start_gl_date AND l_end_gl_date
	AND     adj.posting_control_id = - 3
	AND     nvl (adj.postable ,'N') = 'Y'
	AND     adj.event_id IS NOT NULL
	AND     NOT EXISTS
				(
				SELECT  1
				FROM    xla_events xe
				WHERE   xe.application_id = 222
				AND     xe.event_id = adj.event_id
				AND     xe.event_status_code <> 'P'
				) ;
-- AR_DFS.10.end.

-- AR_DFS.11.start.
-- Do not edit/delete till AR_DFS.11.end.: This cursor will pick up the rows user wants to fix.
Cursor cr_fixed(p_seq_no number, p_tab_name varchar2 , p_doc_type varchar2 , p_org_id number ) is 
select * from ar_dfs_impact 
where seq_no = p_seq_no 
and tab_name = p_tab_name 
and doc_type = p_doc_type 
and process_flag = 'Y' 
and org_id = p_org_id 
and script_name = l_global_script_name  ;
-- AR_DFS.11.end.		 


-----------------------------------------------------------------------------------------------------------------------------------------------
-- AR_DFS.12.start.
-- IMPORTANT: DO NOT EDIT/DELETE ANY LINES TILL AR_DFS.12.end: 
-- THE NEXT 1k+ LINES OF CODE DEFINE THE AR DFS FRAMEWORK UTILITY PROCEDURES AND FUNCTIONS NECESSARY FOR THE SCRIPT TO WORK.

-- print debug messages to DBMS_OUTPUT
PROCEDURE debug(s varchar2) is 
begin
  if l_global_debug = 'Y' then 
     dbms_output.put_line(s);
     arp_standard.debug(s);
  end if;
end;
 
-- function to retrieve the max sequence value used for FND_LOG_MESSAGES logging 
function log_seq_max(seqname varchar) return number is 
l_max_seq number := 0;
l_str varchar2(3000);
begin
   debug('log_seq_max(+)');
   
   EXECUTE IMMEDIATE  'select '||seqname||' .nextval from dual'  into l_max_seq ;   
   
   debug('Debug sequence: '||l_max_seq);
   debug('log_seq_max(-)');
   
   return l_max_seq;
exception
when others then
   debug('Exception in procedure log_seq_max '||sqlcode||' - '||Sqlerrm);
end log_seq_max;

-- create AR_DFS_EXCEPTION table to store errors/exceptions when running DFS
PROCEDURE exception_table is
l_create_excp_table varchar2(3000);
begin
   debug('exception_table(+)');
   l_create_excp_table := 'create table ar_dfs_exception (id number, tab_name varchar2(500), script_name varchar2(100), error_msg varchar2(4000), creation_date TIMESTAMP(2))';
 
   EXECUTE IMMEDIATE l_create_excp_table;
   
   debug('exception_table(-)');
   
exception
when others then
  if sqlcode = -955 THEN
     null;
  else
     debug('Exception in procedure exception_table '||sqlcode||' - '||Sqlerrm);
     raise;
  end if;
end exception_table;

-- create AR_DFS_DEBUG_SEQ sequence used for debug messages stored in AR_DFS_EXCEPTION table
PROCEDURE exception_seq is
l_create_debug_seq varchar2(3000);
var1  varchar2(3000);
begin
   debug('exception_seq(+)');
   
   l_create_debug_seq := 'create sequence ar_dfs_debug_Seq start with 1 increment by 1 nocache ';
   EXECUTE IMMEDIATE l_create_debug_seq;
   
   debug('exception_seq(-)');
	
exception
when others then
   if sqlcode = -955 THEN
      null;
   else
      debug('Exception in procedure exception_seq '||sqlcode||' - '||Sqlerrm);
      raise;
   end if;
end exception_seq;

-- insert messages into AR_DFS_EXCEPTION table
PROCEDURE debug_p(p_tab_name varchar2, 
                  p_script_name varchar2, 
                  p_error_msg varchar2) as
pragma autonomous_transaction;
l_str varchar2(3000);
begin
     
   l_str := 'insert into ar_dfs_exception (id, tab_name, script_name, error_msg, creation_date) ' ||
            'values (ar_dfs_debug_Seq.nextval,'''|| p_tab_name||''' ,'''|| p_script_name||''','''||p_error_msg||''' ,'''||to_char(sysdate,'dd/mon/rrrr HH:MI:SS')||''')';
   debug(p_error_msg); 
   
   EXECUTE IMMEDIATE l_str;
   commit;
    
exception
when others then
   debug('Exception in procedure debug_p '||sqlcode||' - '||Sqlerrm);
end debug_p;

-- print HTML messages to log file  
PROCEDURE print(p_fhandle in utl_file.file_type, 
                p_msg in varchar2) as
l_fhandle utl_file.file_type;
begin 
   l_fhandle := p_fhandle; 

   if (l_enable_utl_log is not null ) then 
      utl_file.put_line(l_fhandle,p_msg);
      utl_file.put(l_fhandle,'<br>' );
   end if; 
   
exception
when others then
   debug_p(p_tab_name => 'Procedure print', p_script_name => l_global_script_name, p_error_msg => 'Exception ' 
																					  || sqlcode
																					  || ' --  '
																					  || sqlerrm); 
end print; 

PROCEDURE print_t(p_fhandle in utl_file.file_type, 
                  p_msg in varchar2) as
l_fhandle utl_file.file_type;
begin 
   l_fhandle := p_fhandle; 

   if (l_enable_utl_log is not null ) then 
      utl_file.put_line(l_fhandle,p_msg);
      --  utl_file.put(l_fhandle,'<br>' );

   end if; 
   
exception
when others then
   debug_p(p_tab_name => 'Procedure print_t', p_script_name => l_global_script_name, p_error_msg => 'Exception ' 
																					  || sqlcode
																					  || ' --  '
																					  || sqlerrm); 
end print_t; 

-- print_spaces to help format debug messages
function print_spaces(n in number) return varchar2 is
l_return_string varchar2(100);
begin
   select substr('                                                   ',1,n)
   into   l_return_string
   from   dual;

   return(l_return_string);
   
exception
when others then
   
   debug_p(p_tab_name => 'Procedure print_spaces', p_script_name => l_global_script_name, p_error_msg => 'Exception ' 
																					  || sqlcode
																					  || ' --  '
																					  || sqlerrm); 
end print_spaces;

-- open log files in file system
PROCEDURE log_files(p_fhandle IN OUT utl_file.file_type,
                    p_file_name varchar2, 
                    p_seq number,
                    p_out_file OUT VARCHAR2) as
fhandle    utl_file.file_type;
l_location VARCHAR2(100);
L_OUT_FILE VARCHAR2(2000);
begin 

   debug('log_files(+)');
   debug(' log_files starts  p_file_name'||p_file_name||' p_seq'||p_seq);

   SELECT  decode (instr (value
                          ,',')
                   ,0
                   ,value
                   ,substr (value
                           ,1
                           ,instr (value
                                  ,',') - 1))  into l_location 
    
   FROM    v$parameter
   WHERE   name = 'utl_file_dir';

   L_OUT_FILE :=  p_file_name||'_'||p_seq||'.html';
   P_OUT_FILE  := l_location||'/'||L_OUT_FILE;
  
   debug('P_OUT_FILE '||P_OUT_FILE);

   fhandle := utl_file.fopen(
                l_location     
               ,L_OUT_FILE 
               ,'w' 
               ,32767   );

   p_fhandle := fhandle;
   l_enable_utl_log := L_OUT_FILE;  -- enabling utl log 
   
   debug(' log_files starts  L_OUT_FILE'||L_OUT_FILE );
   
   debug('log_files(-)'); 
exception
when others then
   
   debug_p(p_tab_name => 'Procedure log_files', p_script_name => l_global_script_name, p_error_msg => 'Exception ' 
																					  || sqlcode
																					  || ' --  '
																					  || sqlerrm); 
end log_files; 

-- close log files in the file system, after all messages have been written to it
PROCEDURE close_log_file (p_fhandle in utl_file.file_type) as
fhandle  utl_file.file_type;
begin 

   debug('close_log_file(+)');

   fhandle := p_fhandle;

   if (l_enable_utl_log is not null) then 
      --  utl_file.fflush(fhandle);
	  
	  
      utl_file.fclose(fhandle);
      l_enable_utl_log := null; 
   end if; 
   debug('close_log_file(-)');
exception
when others then
   
   debug_p(p_tab_name => 'Procedure close_log_file', p_script_name => l_global_script_name, p_error_msg => 'Exception ' 
																					  || sqlcode
																					  || ' --  '
																					  || sqlerrm); 

end close_log_file; 

-- send log file generated as an email attachment  
FUNCTION send_mail_clob_impl
    (v_recipient     IN varchar2,
     v_file_location IN varchar2,
     v_file in varchar2) RETURN boolean IS
vinhandle_read utl_file.file_type;
v_dir_name varchar2(255);
v_file_name varchar2(255);
vnewline varchar2(32767);
vmessage varchar2(32767);
blneof boolean;
v_attachment clob;
v_offset number;
v_amount number;
v_smtp_connection utl_smtp.connection;
v_smtp_host varchar2(100) DEFAULT 'localhost';
v_smtp_port number DEFAULT 25;
v_sender varchar2(100) DEFAULT 'do_not_reply@oracle.com';
v_cc varchar2(100);
v_subject varchar2(255);
v_body varchar2(255);
l_procedure_name CONSTANT varchar2(30) DEFAULT 'send_mail_clob_impl';
l_debug_info varchar2(4000);
BEGIN
   debug('send_mail_clob_impl(+)');

   debug ('v_dir_name Before '
          || v_dir_name);

   debug ('v_file_name Before'
          || v_file_name);
  
   dbms_output.put_line ('Script Log created : '||v_file_location);  

   v_dir_name := substr (v_file_location
                         ,1
                         ,(instr (v_file_location
                                ,'/'
                                ,- 1) - 1));

   v_file_name := substr (v_file_location
                          ,(instr (v_file_location
                                 ,'/'
                                 ,- 1) + 1));

   debug ('v_dir_name after   '
           || v_dir_name);

   debug ('v_file_name after  '
           || v_file_name);

   v_subject := 'GDF Log File'
                 || '	'
                 || v_file_name;

   v_body := 'Attached is the log file generated by AR GDF. <br><br>
              Regards, <br>
	   	      Oracle Support';

   debug ('v_subject  '
           || v_subject);

   debug ('v_body  '
           || v_body);

   utl_file.fcopy (v_dir_name
                   ,v_file_name
                   ,v_dir_name
                   ,'gdftemp.html');
   debug ('after fcopy   ');
    
   vinhandle_read := utl_file.fopen (v_dir_name
                                     ,'gdftemp.html'
                                     ,'r'
                                     ,32767);

   debug ('After vInHandle_read  ');

   BEGIN
      LOOP
         utl_file.get_line (vinhandle_read
                          ,vnewline);

         vnewline := vnewline
                    || fnd_global.local_chr (10);

         v_attachment := v_attachment
                        || vnewline;
      END LOOP;

      debug ('After vInHandle_read loop ');
   EXCEPTION
      WHEN no_data_found THEN
         utl_file.fclose (vinhandle_read);
      WHEN others THEN
         l_debug_info := 'An error was encountered - '
                        || sqlcode
                        || ' -ERROR- '
                        || sqlerrm;
   END;

   v_smtp_connection := utl_smtp.open_connection (v_smtp_host
                                                  ,v_smtp_port);

   debug ('After v_smtp_connection ');

   utl_smtp.helo (v_smtp_connection
                  ,v_smtp_host);

   debug ('After utl_smtp.helo ');

   utl_smtp.mail (v_smtp_connection
                  ,v_sender);

   debug ('After utl_smtp.mail ');

   utl_smtp.rcpt (v_smtp_connection
                  ,v_recipient);

   debug ('After utl_smtp.rcpt ');

   utl_smtp.open_data (v_smtp_connection);

   debug ('After utl_smtp.open_data ');

   utl_smtp.write_data (v_smtp_connection
                        ,'Date: '
                         || to_char (sysdate
                                    ,'DD-MON-YYYY	HH24:MI:SS')
                         || utl_tcp.crlf);

   utl_smtp.write_data (v_smtp_connection
                        ,'From: '
                         || v_sender
                         || utl_tcp.crlf);

   utl_smtp.write_data (v_smtp_connection
                        ,'Subject:	'
                         || v_subject
                         || utl_tcp.crlf);

   utl_smtp.write_data (v_smtp_connection
                        ,'To: '
                         || v_recipient
                         || utl_tcp.crlf);

   utl_smtp.write_data (v_smtp_connection
                        ,'Cc: '
                         || v_cc
                         || utl_tcp.crlf);

   utl_smtp.write_data (v_smtp_connection
                        ,'MIME-Version: 1.0'
                         || utl_tcp.crlf);

   utl_smtp.write_data (v_smtp_connection
                        ,'Content-Type: multipart/mixed;'
                         || utl_tcp.crlf);

   utl_smtp.write_data (v_smtp_connection
                        ,'	boundary="-----SECBOUND"'
                         || utl_tcp.crlf);

   utl_smtp.write_data (v_smtp_connection
                        ,utl_tcp.crlf);

   utl_smtp.write_data (v_smtp_connection
                        ,'-------SECBOUND'
                         || utl_tcp.crlf);

   utl_smtp.write_data (v_smtp_connection
                        ,'Content-Type: text/html;'
                         || utl_tcp.crlf);

   utl_smtp.write_data (v_smtp_connection
                        ,'Content-Transfer_Encoding: 8bit'
                         || utl_tcp.crlf);

   utl_smtp.write_data (v_smtp_connection
                        ,utl_tcp.crlf);

   utl_smtp.write_data (v_smtp_connection
                        ,v_body
                         || utl_tcp.crlf);

   utl_smtp.write_data (v_smtp_connection
                        ,'-------SECBOUND'
                         || utl_tcp.crlf);

   utl_smtp.write_data (v_smtp_connection
                        ,'Content-Type: text/html;'
                         || utl_tcp.crlf);

   utl_smtp.write_data (v_smtp_connection
                        ,'	name='||v_file
                         || utl_tcp.crlf);

   utl_smtp.write_data (v_smtp_connection
                        ,'Content-Transfer_Encoding: 8bit'
                         || utl_tcp.crlf);

   utl_smtp.write_data (v_smtp_connection
                        ,'Content-Disposition: attachment;'
                         || utl_tcp.crlf);

   utl_smtp.write_data (v_smtp_connection
                        ,'	filename='||v_file
                         || utl_tcp.crlf);

   utl_smtp.write_data (v_smtp_connection
                        ,utl_tcp.crlf);

   debug ('Before writing data from clob');

   BEGIN
      v_offset := 1;

      v_amount := 1900;

      WHILE v_offset < dbms_lob.getlength (v_attachment) LOOP
         utl_smtp.write_data (v_smtp_connection
                            ,dbms_lob.substr (v_attachment
                                             ,v_amount
                                             ,v_offset));

         v_offset := v_offset + v_amount;

         v_amount := least (1900
                          ,dbms_lob.getlength (v_attachment) - v_amount);
      END LOOP;

      vnewline := utl_tcp.crlf
                  || utl_tcp.crlf
                  || '-------SECBOUND--';

      utl_smtp.close_data (v_smtp_connection);

      utl_smtp.quit (v_smtp_connection);

      dbms_lob.freetemporary (v_attachment);

      debug ('end send_mail_clob_impl');
   END;

   debug('send_mail_clob_impl(-)');
   RETURN TRUE;
   
EXCEPTION
WHEN utl_smtp.invalid_operation THEN
   l_debug_info := 'Invalid Operation in Mail attempt using UTL_SMTP.';

   debug_p(p_tab_name    => 'Function send_mail_clob_impl'
           ,p_script_name => l_global_script_name
           ,p_error_msg   => l_debug_info);

   RETURN FALSE;
WHEN utl_smtp.transient_error THEN
   l_debug_info := 'Temporary e-mail issue - try again';
   RETURN FALSE;
   
WHEN utl_smtp.permanent_error THEN
   l_debug_info := 'Permanent Error Encountered.';

   debug_p(p_tab_name    => 'Function send_mail_clob_impl'
           ,p_script_name => l_global_script_name
           ,p_error_msg   => l_debug_info);

   RETURN FALSE;
   
WHEN others THEN
   l_debug_info := 'An error was encountered - '
                      || sqlcode
                      || ' -ERROR- '
                      || sqlerrm;

   debug_p(p_tab_name    => 'Function send_mail_clob_impl'
           ,p_script_name => l_global_script_name
           ,p_error_msg   => l_debug_info);

   RETURN FALSE;
END send_mail_clob_impl;
 
-- create AR_DFS_IMPACT_SEQ, used to uniquely identify rows in AR_DFS_IMPACT table
PROCEDURE impact_seq is
l_create_impact_seq varchar2(3000);
var1 varchar2(3000);
begin

   debug('impact_seq(+)');
 
   l_create_impact_seq := 'create sequence ar_dfs_impact_Seq start with 1 increment by 1 nocache';
 
   EXECUTE IMMEDIATE l_create_impact_seq;
   
   debug('impact_seq(-)');
	
exception
when others then
   if sqlcode = -955 THEN
      null;
   else
      debug_p(p_tab_name => 'Procedure impact_seq', p_script_name => l_global_script_name, p_error_msg => 'Exception ' 
                                                                                              || sqlcode
                                                                                              || ' --  '
                                                                                              || sqlerrm);

      raise;
   end if;
end impact_seq;

-- insert records with data issue into AR_DFS_IMPACT table
-- insert records with data issue into AR_DFS_IMPACT table
PROCEDURE impact_p(p_doc_id number,
                   p_doc_type varchar2, 
                   p_tab_name varchar2, 
                   p_script_name varchar2, 
                   p_process_flag varchar2 default 'Y',
                   p_seq_no number,
                   p_doc_line_id number,
                   p_event_id number  default null,
                   p_event_date date  default null,
                   p_event_status_code varchar2  default null,
                   p_process_status_code varchar2  default null,
                   p_posting_control_id varchar2  default null,
                   p_org_id number,
                   p_user_id number,
                   p_script_version varchar2 ) as 
pragma autonomous_transaction;
	   
l_str varchar2(3000);
begin
  debug('impact_p(+)');
   l_str := 'insert into ar_dfs_impact  (ID, doc_id, doc_type, tab_name, script_name, process_flag, seq_no, doc_line_id, created_by, script_version, creation_date, org_id, event_id, event_date, event_status_code, process_status_code, posting_control_id)'||
' values(ar_dfs_impact_Seq.nextval,'|| p_doc_id||' ,'''|| p_doc_type||''','''||p_tab_name||''','''||p_script_name||''' ,'''||p_process_flag||''','||p_seq_no||','||p_doc_line_id||','||p_user_id||',' ||l_script_version||','''||to_char(sysdate,'DD/MON/RRRR HH:MI:SS')||''','||p_org_id||','||nvl(p_event_id,0)||','''||to_char(p_event_date,'DD/MON/RRRR')||''','''||p_event_status_code||''','''||p_process_status_code||''','''||p_posting_control_id||''')';

   if l_read_only_mode = 'Y' then 
     -- debug(l_str);
      EXECUTE IMMEDIATE l_str;
      commit;
   end if;
   
   debug('impact_p(-)'); 
exception
when others then
   
   debug_p(p_tab_name => 'Procedure impact_p', p_script_name => l_global_script_name, p_error_msg => 'Exception ' 
																					  || sqlcode
																					  || ' --  '
																					  || sqlerrm); 

   raise;																					  
end impact_p;


-- get the columns of a specified table, which is needed to build the backup tables
PROCEDURE get_columns(ret_str out NOCOPY varchar2,
                      p_backup_ident number, 
                      p_tab_dest_str varchar2) is
TYPE sqlCurTyp IS REF	CURSOR;
cur      sqlCurTyp;
stmt_str VARCHAR2(32767);
col_name varchar2(100);
 
l_message	         varchar2(2000);
l_tab_name           VARCHAR2(2000);
l_edition_view_cnt   NUMBER;
l_patch_level        VARCHAR2(100);
L_destination_table  VARCHAR2(3000);

begin
   debug('get_columns(+)');
   L_destination_table   :=  upper('temp_'||p_tab_dest_str||'_bkp'||p_backup_ident);
   stmt_str := 'select column_name from ALL_TAB_COLUMNS where table_name='''||L_destination_table||''' and	column_name NOT LIKE ''XX%'' order by  column_name ';

   OPEN cur FOR stmt_str	;   
   LOOP
      FETCH	cur INTO COL_NAME;
      EXIT WHEN cur%NOTFOUND;
      ret_str := ret_str||','||col_name;
   END LOOP;
   CLOSE cur;

   ret_str:= SUBSTR(ret_str,2,LENGTH(ret_str));
   debug('get_columns(-)');
EXCEPTION
WHEN OTHERS	THEN
   debug_p(p_tab_name => 'Procedure get_columns', p_script_name => l_global_script_name, p_error_msg => 'Exception in the get_columns '  || ' --  ' || sqlerrm); 
  
end get_columns;

-- create backup of table specified and add audit columns
PROCEDURE backup_tables_xxx(p_backup_ident number, 
                            p_tab_source_name varchar2,
                            p_tab_dest_str varchar2) is

l_str varchar2(3000);
L_destination_table varchar2(3000); 
BEGIN
   debug('backup_tables_xxx(+)');
 
   L_destination_table   :=  'temp_'||p_tab_dest_str||'_bkp'||p_backup_ident;

   debug('TABLE NAME '|| L_destination_table);

   l_str := 'create table  '||L_destination_table||'  as select * from '||p_tab_source_name||' where 1=2';
   Execute Immediate l_str;

   debug('Created table  '|| L_destination_table);

   Execute Immediate
       'alter table '||L_destination_table||
       ' add (XX_SCRIPT_NAME VARCHAR2(1000),  XX_BKP_CREATED_BY NUMBER , XX_BACKUP_DATE DATE DEFAULT SYSDATE , XX_SEQ_NO NUMBER )';

	    debug('backup_tables_xxx(-)');
		
EXCEPTION
When others then
   IF sqlcode = -955 then
      null;
   ELSE
      debug_p(p_tab_name => 'Procedure backup_tables_xxx', p_script_name => l_global_script_name, p_error_msg => 'Exception ' 
                                                                                              || sqlcode
                                                                                              || ' --  '
                                                                                              || sqlerrm);
      raise;
   END IF;
end backup_tables_xxx;

-- insert records into the backup table specified
PROCEDURE insert_table_xxx(p_where_clause varchar2,
                           p_backup_ident number,
                           p_tab_dest_str varchar2,
                           p_tab_source_name varchar2) IS
l_insert varchar2(32767);
l_destination_table varchar2(4000);
l_col_names varchar2(4000);
l_new_col_names varchar2(4000);
l_new_col_names_val varchar2(4000);

BEGIN

   debug('insert_table_xxx(+)');
 
   l_destination_table   :=  'temp_'||p_tab_dest_str||'_bkp'||p_backup_ident;
   get_columns(l_col_names, p_backup_ident, p_tab_dest_str);
   l_new_col_names := l_col_names ||', XX_SCRIPT_NAME, XX_BKP_CREATED_BY, XX_SEQ_NO ';  
   l_new_col_names_val := l_col_names||','''||l_global_script_name||''','||l_user_id||','||l_seq_no;
   l_insert := 'insert into  '||L_destination_table||' ('||l_new_col_names||')  '|| ' select '||l_new_col_names_val||' from '|| p_tab_source_name ||' where '|| p_where_clause;
	
   EXECUTE IMMEDIATE l_insert;
   debug('insert_table_xxx(-)');
	
EXCEPTION
When others then
   debug_p(p_tab_name => 'Procedure insert_table_xxx', p_script_name => l_global_script_name, p_error_msg => 'Exception ' 
                                                                                              || sqlcode
                                                                                              || ' --  '
                                                                                              || sqlerrm);
   raise;
END insert_table_xxx;

-- print the HTML table listing records with the data issues
PROCEDURE print_html_table
    (p_select_list      IN varchar2,
     p_table_in         IN varchar2,
     p_where_in         IN varchar2,
     p_fhandle in  utl_file.file_type
     ) IS
   
select_list1 varchar2(2000) DEFAULT p_select_list;
TYPE string_tab IS TABLE OF varchar2(100) INDEX BY binary_integer;
TYPE integer_tab IS TABLE OF number INDEX BY binary_integer;
colname string_tab;
coltype string_tab;
collen integer_tab;
owner_nm varchar2(100) DEFAULT user;
table_nm varchar2(100) DEFAULT upper (p_table_in);
where_clause varchar2(1000) DEFAULT ltrim (upper (p_where_in));
cur integer DEFAULT dbms_sql.open_cursor;
fdbk integer DEFAULT 0;
string_value varchar2(2000);
number_value number;
date_value date;
dot_loc integer;
cur_pos integer DEFAULT 1;
col_count integer DEFAULT 0;
col_line long;
col_list varchar2(2000);
l_message varchar2(2000) DEFAULT '<table border="5"><tr>';
BEGIN

   debug('print_html_table(+)');
 
   dot_loc := instr (table_nm
                     ,'.');

   IF dot_loc > 0 THEN
      owner_nm := substr (table_nm
                         ,1
                         ,dot_loc - 1);

      table_nm := substr (table_nm
                         ,dot_loc + 1);
   END IF;

   LOOP
      dot_loc := instr (select_list1
                       ,',');

      IF (dot_loc <= 0) THEN
         col_list := col_list
                    || ', '
                    || select_list1;

         col_count := col_count + 1;

         colname (col_count) := select_list1;

         l_message := l_message
                     || '<th>'
                     || colname (col_count)
                     || '</th></tr>';
      ELSE
         col_list := col_list
                    || ', '
                    || substr (select_list1
                              ,1
                              ,dot_loc - 1);

         col_count := col_count + 1;

         colname (col_count) := substr (select_list1
                                      ,1
                                      ,dot_loc - 1);

         cur_pos := dot_loc + 1;

         select_list1 := substr (select_list1
                               ,dot_loc + 1);

         l_message := l_message
                     || '<th>'
                     || colname (col_count)
                     || '</th>';
      END IF;

      SELECT  data_type
             ,data_length
      INTO    coltype (col_count)
             ,collen (col_count)
      FROM    all_tab_columns
      WHERE   owner = owner_nm
      AND     table_name = table_nm
      AND     column_name = colname (col_count);

      EXIT WHEN (dot_loc <= 0);
   END LOOP;

   col_list := rtrim (ltrim (col_list
                             ,', ')
                      ,', ');

   DEBUG(' col_list '||col_list);
   print (p_fhandle,l_message);
  

   IF where_clause IS NOT NULL THEN
      IF (where_clause NOT LIKE 'GROUP BY%'
         AND where_clause NOT LIKE 'ORDER BY%') THEN
         where_clause := 'WHERE '
                        || ltrim (where_clause
                                 ,'WHERE');
      END IF;
   END IF;

   dbms_sql.parse (cur
                   ,'SELECT '
                    || col_list
                    || '  FROM '
                    || p_table_in
                    || ' '
                    || where_clause
                   ,1);

   FOR col_ind IN 1 .. col_count LOOP
      IF (coltype (col_ind) IN ('CHAR','VARCHAR2')) THEN
         dbms_sql.define_column (cur
                               ,col_ind
                               ,string_value
                               ,collen (col_ind));
      ELSIF (coltype (col_ind) = 'NUMBER') THEN
         dbms_sql.define_column (cur
                               ,col_ind
                               ,number_value);
      ELSIF (coltype (col_ind) = 'DATE') THEN
        dbms_sql.define_column (cur
                               ,col_ind
                               ,date_value);
      END IF;
   END LOOP;

   fdbk := dbms_sql.execute (cur);

   LOOP
      fdbk := dbms_sql.fetch_rows (cur);

      EXIT WHEN fdbk = 0;

      col_line := NULL;

      l_message := '<tr>';

      FOR col_ind IN 1 .. col_count LOOP
         IF (coltype (col_ind) IN ('CHAR','VARCHAR2')) THEN
            dbms_sql.column_value (cur
                                ,col_ind
                                ,string_value);
         ELSIF (coltype (col_ind) = 'NUMBER') THEN
            dbms_sql.column_value (cur
                                ,col_ind
                                ,number_value);

            string_value := to_char (number_value);
         ELSIF (coltype (col_ind) = 'DATE') THEN
            dbms_sql.column_value (cur
                                ,col_ind
                                ,date_value);

            string_value := date_value;
         END IF;

         col_line := col_line
                    || ' '
                    || rpad (nvl (string_value
                                 ,' ')
                            ,collen (col_ind));

         l_message := l_message
                     || '<td>'
                     || nvl (string_value
                            ,' ')
                     || '</td>';
      END LOOP;

      l_message := l_message
                   || '</tr>';

   
      print_t (p_fhandle,l_message);
         
   END LOOP;
   
   print (p_fhandle,'</table>');

   IF l_read_only_mode = 'Y' THEN
      print (p_fhandle, '');
      print (p_fhandle,'<B>If there are any records above that you do not want the script to fix, run the update statement below to exclude them:</B>');
      print (p_fhandle,'  UPDATE ar_dfs_impact');
      print (p_fhandle,'  SET process_flag = ''N'''); 
      print (p_fhandle,'  WHERE doc_id IN (doc_id1, doc_id2, ...) AND SEQ_NO = '||L_SEQ_NO||'; '); 
   end if; 
   debug('print_html_table(-)');
	 
EXCEPTION
WHEN others THEN
   l_message := 'SELECT '
                   || col_list
                   || '  FROM '
                   || p_table_in
                   || ' '
                   || where_clause
                   || '<p>';
				   
   debug(l_message||sqlerrm||' - '||sqlcode);

   debug_p (p_tab_name    => 'Procedure Print_Html_Table'
               ,p_script_name => l_global_script_name
               ,p_error_msg   => 'Exception '
                                 || sqlcode
                                 || ' --  '
                                 || sqlerrm
                                 ||' -- '
                                 ||l_message );

   app_exception.raise_exception;
END print_html_table;

-- enable FND debugging
FUNCTION enable_fnd_log  return number is  
l_log_sequence number; 
begin 

   debug('enable_fnd_log(+)');
 
   fnd_profile.put ('AFLOG_ENABLED'
				  ,'Y');

   fnd_profile.put ('AFLOG_MODULE'
				  ,'%');

   fnd_profile.put ('AFLOG_LEVEL'
				  ,'1');

   fnd_log_repository.init;

   fnd_profile.put ('AR_ENABLE_DEBUG_OUTPUT'
				  ,'Y');

   SELECT  max (log_sequence)
   INTO    l_log_sequence
   FROM    fnd_log_messages;

   dbms_output.put_line ('log_sequence low '
						|| l_log_sequence);

   debug('enable_fnd_log(-)');
						 
   return l_log_sequence;
   
EXCEPTION
When others then
   debug_p(p_tab_name => 'Procedure enable_fnd_log', p_script_name => l_global_script_name, p_error_msg => 'Exception ' 
                                                                                              || sqlcode
                                                                                              || ' --  '
                                                                                              || sqlerrm);
   raise; 
End;

-- disable FND debugging   
FUNCTION disable_fnd_log  return number is  
l_high_log_sequence number;
begin

   debug('disable_fnd_log(+)');
   fnd_log_repository.init;

   fnd_profile.put ('AR_ENABLE_DEBUG_OUTPUT'
					  ,'N');

   SELECT  max (log_sequence)
   INTO    l_high_log_sequence
   FROM    fnd_log_messages;

   dbms_output.put_line ('log_sequence High '
							|| l_high_log_sequence);
							
   debug('disable_fnd_log(-)');							
					
   return l_high_log_sequence;
   
EXCEPTION
When others then
   debug_p(p_tab_name => 'Procedure disable_fnd_log', p_script_name => l_global_script_name, p_error_msg => 'Exception ' 
                                                                                              || sqlcode
                                                                                              || ' --  '
                                                                                              || sqlerrm);
   raise; 
end;

-- validate user_id parameter
function validate_user (p_user_id number) return boolean IS 
l_user_id number := 0 ; 
BEGIN 
   debug('validate_user(+)');
   SELECT USER_ID 
     INTO l_user_id 
     FROM FND_USER
    WHERE USER_ID = p_user_id
      AND user_id = decode(FND_GLOBAL.USER_ID, -1, user_id, FND_GLOBAL.USER_ID)  
      AND rownum < 2 ;
      
   debug('validate_user(-)');
   
   if (l_user_id is not null) then 
      return true;
   end if;

exception 
when others then 
   debug_p(p_tab_name    => 'function validate_user '
               ,p_script_name => l_global_script_name
               ,p_error_msg   => 'Exception '
                                 || sqlcode
                                 || ' --  '
                                 || sqlerrm );

   return false;
END validate_user;

-- validate the responsibility_id parameter
function validate_resp (p_resp_id number) return boolean IS 
l_resp_id number := null; 
BEGIN 
   debug('validate_resp(+)');
   SELECT RESP.RESPONSIBILITY_ID 
     INTO l_resp_id
     FROM FND_RESPONSIBILITY_VL RESP, FND_USER_RESP_GROUPS RG
    WHERE RESP.RESPONSIBILITY_ID = p_resp_id
      AND rg.user_id = decode(FND_GLOBAL.USER_ID, -1, rg.user_id, FND_GLOBAL.USER_ID)
      AND rg.responsibility_id = resp.responsibility_id
      AND nvl(rg.end_date, sysdate) >= sysdate
      AND ROWNUM  < 2 ;

   debug('validate_resp(-)');
	   
   if (l_resp_id is not null) then 
      return true ;
   end if;

exception 
when others then 
   debug_p (p_tab_name    => 'function validate_resp '
            ,p_script_name => l_global_script_name
            ,p_error_msg   => 'Exception '
                                 || sqlcode
                                 || ' --  '
                                 || sqlerrm );

   return false ;
END validate_resp;

-- validate seq_no parameter
Function validate_impact_rows(p_Seq_no number, p_org_id number) return number is 
l_cnt number := 0; 
begin 
   debug('validate_impact_rows(+)');
   
   select count(*) 
     into l_cnt 
     from ar_dfs_impact 
    where seq_no = p_Seq_no and org_id = p_org_id ; 
    
   debug('validate_impact_rows(-)');
  
   return l_cnt ;
exception 
when NO_DATA_FOUND then
   debug('validate_impact_rows - No record found but User is allowed to enter  ids  ');
   return 0;

when others then 
   debug_p(p_tab_name    => 'function validate_impact_rows '
           ,p_script_name => l_global_script_name
           ,p_error_msg   => 'Exception '
                                 || sqlcode
                                 || ' --  '
                                 || sqlerrm );
end validate_impact_rows; 


FUNCTION getOrgName(p_orgid in varchar2) RETURN VARCHAR2 IS
orgName  HR_ALL_ORGANIZATION_UNITS.name%TYPE := null;    
BEGIN  
    debug('getOrgName(+)');
   
    SELECT   name 
    INTO     orgName 
    FROM     HR_ALL_ORGANIZATION_UNITS
    WHERE    organization_id = p_orgid; 
	
    debug('getOrgName(-)');
	   
    return   orgName;   
EXCEPTION 
when NO_DATA_FOUND then
   debug('No record exists for the passed org_id.');
   return null ;
 
WHEN OTHERS THEN 
   return null; 
END getOrgName;

-- validate seq_no parameter

Function validate_org_id (p_org_id number, p_id number, p_tab_name varchar2, p_col_name VARCHAR2, p_correct_org_id out number, p_exception_msg out varchar2) return boolean is 
l_cnt number := 0; 
l_str varchar2(3000) ; 
l_org_id number := 0 ; 
l_exception varchar2(3000) ;
begin 
     
   debug('validate_org_id(+)');
   debug('ORG_ID Validation is required ?- '||l_required_org_id_validation);
   debug('p_tab_name: '||p_tab_name||' p_col_name: '||p_col_name||' p_id: '||p_id||' p_org_id: '||p_org_id);
   l_str :=  'SELECT org_id , COUNT(*) FROM '||p_tab_name||' WHERE '||p_col_name ||' = '||p_id ||'  AND rownum < 2  group by org_id' ;  
	
   debug(l_str);
	 
   EXECUTE IMMEDIATE l_str INTO  l_org_id , l_cnt ;
	 
   p_correct_org_id :=  l_org_id ;
	
   debug('l_cnt: '||l_cnt||' p_correct_org_id: '||l_org_id);
	
   if (l_cnt > 0 ) then 
				
      if (l_org_id  = p_org_id ) then 

         debug('Query returned Org_id is '||l_org_id||' User passed Org_id is '||p_org_id||' Data is good, returning True.');
		 return true ;

	  else 
         debug('Query returned Org_id is '||l_org_id||' User passed Org_id is '||p_org_id||' Data is bad, returning False.');			
				
         l_exception := 'Run the Script with a Receivables responsibility which is linked to "' ||    
         getOrgName(l_org_id) || '"  Correct org_id: '|| l_org_id||' for '||p_col_name ||' : "' || p_id || '"' ; 
 
 
         IF l_required_org_id_validation = 'Y' THEN  -- Return exception only when org_id validation is required. 
			p_exception_msg := l_exception;
			debug(l_exception);
			return false;	 
		 ELSE
		    DEBUG('ORG_ID Validation is not requried. ');
		 END IF; 
		 
	  end if;		     

	else 
 	   debug('Record exists but org_id does not match value in table. Org_id passed is  '||p_org_id||' Org_id value from the table is '||l_org_id);
	   return true ;
	
	end if; 

    debug('validate_org_id(-)');
		
exception 
when NO_DATA_FOUND then
 
   debug('validate_org_id - No record found, but user is allowed to enter IDs which do not exist in the system.');
   return true ;
 

when others then 
   debug_p(p_tab_name    => 'function validate_org_id '
           ,p_script_name => l_global_script_name
           ,p_error_msg   => 'Exception org_id passed is '
								 ||p_org_id
								 ||' documents is from org_id '
								 ||l_org_id 
								 ||' - '
                                 || sqlcode
                                 || ' --  '
                                 || sqlerrm );
								 
 
   return false ;
		
end validate_org_id; 
-- AR_DFS.12.end.
-----------------------------------------------------------------------------------------------------------------------------------------------

-- Start of the main code




BEGIN

-- AR_DFS.13.start.
-- Do not edit/delete till AR_DFS.13.end: Apps intialization and other mandatory assignments and procedure calls
   debug('setting variables');            

BEGIN
    dbms_session.set_nls ('NLS_TERRITORY', '"ARGENTINA"');
    dbms_session.set_nls ('NLS_LANGUAGE', '"LATIN AMERICAN SPANISH"');
    mo_global.set_policy_context ('S', 824);
    fnd_global.apps_initialize(6545,55827,7004);  -- AR   
END;
--    mo_global.set_policy_context ('S', 824);
--    fnd_global.apps_initialize(6545,52223,7004);  -- AR
--   fnd_global.apps_initialize(l_user_id, l_resp_id, 7004);
--   mo_global.init('AR');
--   mo_global.set_policy_context('S', l_org_id);
		
   exception_seq;
   impact_seq;
   exception_table;  

   l_file_name := l_global_script_name||'_'||l_run_mode; 
   l_global_debug := l_debug_mode;
--
--   debug('validating parameters');
--   
--   l_valid_user_id := validate_user(l_user_id);
--  
--   if (l_valid_user_id) then 
--      debug ('User_id is valid.');
--   else 
--      debug ('User_id is Invalid.');
--	  l_common_exception  := 'Parameter passed incorrectly, User ID is Invalid. Please re-run the script with correct value of User ID.';
--      RAISE common_exception;
--   end if;
--
--   l_valid_resp_id := validate_resp(l_resp_id);
--   
--   if (l_valid_resp_id) then 
--      debug ('Responsibility_id is valid.');
--   else 
--      debug ('Responsibility_id is Invalid.');
--      
--	  l_common_exception := 'Parameter passed incorrectly, Responsibility ID is Invalid.  Please re-run the script with correct value of Responsibility ID.';
--	  RAISE common_exception;	
--   end if; 
--   
   -- Checking the org_id 
--   l_valid_org_id   :=  getorgname(l_org_id) ;
--    
--   if (l_valid_org_id is not null ) then 
--      debug ('Org_id is valid.' );
--   else 
--      if l_required_org_id_validation = 'Y' then  -- Raise exception only when there is validation required. 
--         debug ('Org_id is Invalid.' );
--		 l_common_exception  := 'Parameter passed incorrectly, Org ID is Invalid. Please re-run the script with correct value of Org ID.';
--		 raise common_exception;
--	  else 
--	  	 debug ('Org_id validation is not required.' );
--	  end if;
--   end if;
	
   IF l_global_debug = 'Y' THEN 
      l_start_log := enable_fnd_log; -- Enabling Fnd log. 
   END IF;

   IF l_run_mode = 'FIX' THEN 
      l_read_only_mode := 'N';
   ELSIF l_run_mode = 'SEL' THEN 
      l_read_only_mode := 'Y';			
   ELSE 
      l_read_only_mode := 'Y';
   END IF; 
			
   IF nvl(upper (l_read_only_mode),'Y') = 'Y' THEN
      IF l_seq_no <> 0 THEN
	  	 debug ('Calling exception SEQ_PASSED '
					   || l_seq_no);
					   
         l_common_exception  := 'Parameter passed incorrectly, in SEL mode, SEQ_NO should be null. Please re-run the script with correct parameters.';
		 RAISE common_exception;	   
 
	  ELSE
	 	 l_seq_no := log_seq_max ('ar_dfs_impact_Seq');

         debug ('Getting max SEQ  '
					   || l_seq_no);
      END IF;
   ELSE
	  IF l_seq_no = 0
		 OR l_seq_no IS NULL THEN
		 debug ('Calling exception NO_SEQ_PASSED '
					   || l_seq_no);
         l_common_exception  :=  'Parameter passed incorrectly, in FIX mode, SEQ_NO should not be null. Value provided for SEQ_NO should exist in AR_DFS_IMPACT table. Please re-run the script with correct parameters.' ;
		 RAISE common_exception;
      ELSE
		 NULL;
 		 debug ('Setting null');
	  END IF;
   END IF;
	 		
   debug('l_read_only_mode: '||l_read_only_mode);	
   dbms_output.put_line('P_SEQ_NO \(Sequence Number to be used in FIX Mode\) : '||l_seq_no);   
   debug('l_seq_no: '||l_seq_no);
   debug('l_email_id: '||l_email_id);
   debug('l_backup_ident: '||l_backup_ident);
   debug('l_read_only_mode:  '||l_read_only_mode);	
   debug('l_org_id:  '||l_org_id);   
   debug('l_user_id:  '||l_user_id); 
   debug('l_resp_id:  '||l_resp_id); 
		 
-- AR_DFS.13.end.   

-- AR_DFS.14.start.
-- AR_DFS_ACTION.9: Debug messages to display local variable values.
--                  The following are examples, replace with local variables associated to the parameters of your script, which you defined in AR_DFS_ACTION.7.

   debug('l_start_gl_date: '||l_start_gl_date);
   debug('l_end_gl_date: '||l_end_gl_date);
   DEBUG('l_fix_type: '||l_fix_type);

-- AR_DFS.14.end.

-- AR_DFS.15.start.
-- Pre-process values from parameters provided, so 'good' values can be passed to the driving cursor   
-- AR_DFS_ACTION.10: Define logic to set parameter values when only one value in the range is provided
--                  The following shows logic for the sample parameters.
--                  You need to define logic for your parameters to replace the code below till
--                  AR_DFS.15.end.
-- 
 

    -- if only one date is given use it for both start and end date
   if l_start_gl_date <> to_date('01-01-1900','DD-MM-YYYY') and l_end_gl_date = to_date('01-01-1900','DD-MM-YYYY') then
      l_end_gl_date := l_start_gl_date;
   elsif l_start_gl_date = to_date('01-01-1900','DD-MM-YYYY') and l_end_gl_date <> to_date('01-01-1900','DD-MM-YYYY') then
      l_start_gl_date := l_end_gl_date;
   end if;
       
   -- Validate the org_id 	 
   IF nvl(upper (l_read_only_mode),'Y') = 'Y' THEN
					
	
      debug ('l_read_only_mode'||l_read_only_mode); --abhikuku
						
 	
      				
   else 
			
      L_VAL_ORG_ID := validate_org_id (p_org_id => l_org_id, 
                                       P_id => l_seq_no,
                                       P_tab_name => 'ar_dfs_impact ', 
                                       P_col_name => 'seq_no', 
                                       p_correct_org_id => l_correct_org_id, 
                                       p_exception_msg => l_exception_msg_fix) ; 
 
   end if;  -- l_read_only_mode 
-- AR_DFS.15.end.
 
-- AR_DFS.16.start
-- Opening log file and validating Sequence is passed when running in FIX mode.
-- Do not edit/delete till AR_DFS.16.end.
    
   log_files(p_fhandle  => l_fhandle, p_file_name => l_file_name, p_seq => l_seq_no, P_OUT_FILE => l_out_file); 
   l_log_file := L_OUT_FILE;
   debug('After Calling log_files l_out_file  '||l_out_file);	   
   
   print(l_fhandle,'<html><body>'); 
   
   debug('To print on html ');
   print(l_fhandle,' <b>Script Name:</b> '||l_global_script_name);
   print(l_fhandle,' <b>Script Version:</b> '||l_script_version); 
   print(l_fhandle,' <b>Log File:</b> '||l_out_file); 
   print(l_fhandle,' ');
   debug(' After printing version.');
-- AR_DFS.16.end

-- AR_DFS.17.start: Display local variable values from parameters
-- Do not remove the lines till AR_DFS.17.end.

   debug('Printing Log.   ');
   
   -- Debug mode printing parameters

   print(l_fhandle,' l_user_id: ' || l_user_id);
   print(l_fhandle,' l_resp_id: ' || l_resp_id);
   
	   If   (l_org_id  =  -3333) then  
		debug('Org id is not passed.   ');
	   else 
		print(l_fhandle,' l_org_id: '  || l_org_id);
	   end if; 
 
   print(l_fhandle,' l_debug_mode: ' || l_debug_mode);
   print(l_fhandle,' l_run_mode: ' || l_run_mode);
   
-- AR_DFS.17.end.

-- AR_DFS_ACTION.12: Display your script's local variable values
--                   The following till AR_DFS.18.start are examples. 
--                   Delete what you do not need, add what you need.

	   if nvl(upper(l_read_only_mode), 'Y') = 'Y' THEN 
		  
		  
		  if l_start_gl_date = to_date('01-01-1900','DD-MM-YYYY') and l_end_gl_date = to_date('01-01-1900','DD-MM-YYYY')  then
			 print(l_fhandle,'l_start_gl_date: null');
			 print(l_fhandle,'l_end_gl_date: null');
		  else
			 print(l_fhandle,'l_start_gl_date: ' || l_start_gl_date);
			 print(l_fhandle,'l_end_gl_date: ' || l_end_gl_date);
		  end if;
	   end if; 
   
		   if nvl(upper(l_read_only_mode), 'Y') = 'Y' THEN 
			  print(l_fhandle,' l_seq_no: null');
		   else
			  print(l_fhandle,' l_seq_no: '||l_seq_no);
		   end if;



IF l_fix_type = 'RCT' THEN 
	   DEBUG('In case of Receipt data fix case.');
       DEBUG('For Corruption related to AR_RECEIVABLE_APPLICATIONS_ALL.'); 	


		-- AR_DFS.18.start.
		-- AR_DFS_ACTION.13: Put your Script logic here. Following is an example.
		--                   The following is an example. You need to replace it with your own cursor name and corresponding ID, Type, Table, line id.

		   IF nvl(upper(l_read_only_mode), 'N') = 'Y' THEN  

			  FOR i IN ra_missing_event_rows LOOP
				 debug('Populating the AR_DFS_IMPACT for all Cash receipt id.');           

				 impact_p(p_doc_id =>i.cash_receipt_id,   
							   p_doc_type => 'RECEIPT', 
							   p_tab_name => 'AR_RECEIVABLE_APPLICATIONS_ALL',
							   p_event_id => i.event_id,
							   p_script_name => l_global_script_name ,
							   p_process_flag => l_process_flag ,
							   p_seq_no => l_seq_no,
							   p_doc_line_id => i.receivable_application_id,
							   p_org_id => l_org_id,
							   p_user_id => l_user_id,
							   p_script_version =>  l_script_version 
							   );
		 
			  END LOOP; 
		   END IF;
		-- AR_DFS.18.end.

		   -- The following code runs to FIX the data
		   IF nvl(upper(l_read_only_mode), 'Y') = 'N' THEN 
			  debug('Creating Back up table. ');
										
						-- AR_DFS.19.start.				
						-- AR_DFS_ACTION.14: Create a backup of the AR table you are altering. Following is an example.
						--                   The following till AR_DFS.19.end. are examples.
						--                   You need to replace with code to back-up the tables you are updating in your script.
							

										backup_tables_xxx (p_backup_ident =>l_backup_ident, p_tab_source_name =>'AR_RECEIVABLE_APPLICATIONS_ALL',p_tab_dest_str =>'RA');


										
						-- AR_DFS.19.end.					
										
						For fix in     
															  
														-- AR_DFS.20.start.
														-- AR_DFS_ACTION.15: Invoke the cursor to fix the appropriate records. 
														--                   The following is an example, you need to pass the table name and document type corresponding to your script.                         
																 cr_fixed(l_seq_no, 
																		  'AR_RECEIVABLE_APPLICATIONS_ALL',
																		  'RECEIPT',
																		  l_org_id
																		 )  
														 
																		 
														-- AR_DFS.20.end.

						LOOP               

														-- AR_DFS.21.start.
														-- AR_DFS_ACTION.16: Insert records that will be altered into backup table.
														--                   The following is an example, you need to pass the table name, ID corresponding to your script.

																		  
																insert_table_xxx(p_where_clause =>'receivable_application_id ='||FIX.doc_line_id 
																,p_backup_ident =>l_backup_ident 
																,p_tab_dest_str => 'RA'
																,p_tab_source_name =>'AR_RECEIVABLE_APPLICATIONS_ALL');
														 
														 
										 
														 
																		  
														-- AR_DFS.21.end.
																	 
														-- AR_DFS.22.start.
														-- AR_DFS_ACTION.17: Perform the actual fix against the AR data. Following is an example.
														--                   The statements below are examples of logic to fix data.
														--                   You MUST replace all the lines till AR_DFS_ACTION.18 with your own data-manipulating statements.

																		update ar_receivable_applications   
																		set event_id = null , gl_date = trunc(gl_date)
																		where  receivable_application_id = FIX.doc_line_id ; 
																		debug('Records updated RA '||SQL%ROWCOUNT); 
																		
																	-- Calling Event Creation Routines
																		l_xla_ev_rec.xla_from_doc_id := fix.doc_line_id;
																		l_xla_ev_rec.xla_to_doc_id := fix.doc_line_id;
																		l_xla_ev_rec.xla_mode := 'O';
																		l_xla_ev_rec.xla_call := 'B';
																		l_xla_ev_rec.xla_doc_table := 'APP';
																		arp_xla_events.create_events(p_xla_ev_rec => l_xla_ev_rec);
																
																
							

										DEBUG('Processed Above CR RA  : ');

						-- AR_DFS_ACTION.18: During FIX mode, you must update PROCESS_FLAG = 'P' for *ALL* records including other SEL runs that identified the same doc_id, doc_line_id, script_name, tab_name, doc_type
						--                   This is necessary to prevent multiple FIX runs on the same data which may cause new data issues.
						--                   The statement below is an example.
						--                   You MUST replace the Update statement with your own logic.

										 IF l_read_only_mode = 'N' THEN
												
											UPDATE ar_dfs_impact 
											set process_flag = 'P', upd_seq_no = l_seq_no, last_update_date = sysdate, last_updated_by = l_user_id
											WHERE  doc_id   = FIX.doc_id 
											AND doc_line_id = FIX.doc_line_id 
											AND script_name = l_global_script_name 
											AND tab_name = 'AR_RECEIVABLE_APPLICATIONS_ALL'
											AND doc_type = 'RECEIPT'
											AND process_flag <> 'P';
												
										 END IF; 
									
						END LOOP; -- end for impacted loop 

		-- AR_DFS.22.end.				
		   END IF; -- l_read_only_mode
		   
		   
		   ---AR_CASH_RECEIPT_HISTORY_ALL data corruption. 
		   
		   		 IF nvl(upper(l_read_only_mode), 'N') = 'Y' THEN  

					  FOR i IN crh_missing_event_rows LOOP 
						 debug('Populating the AR_DFS_IMPACT for all Cash receipt id.');           

						 impact_p(p_doc_id =>i.cash_receipt_id,   
									   p_doc_type => 'RECEIPT', 
									   p_tab_name => 'AR_CASH_RECEIPT_HISTORY_ALL',
									   p_event_id => i.event_id,
									   p_script_name => l_global_script_name ,
									   p_process_flag => l_process_flag ,
									   p_seq_no => l_seq_no,
									   p_doc_line_id => i.cash_receipt_history_id,
									   p_org_id => l_org_id,
									   p_user_id => l_user_id,
									   p_script_version =>  l_script_version 
									   );

					  END LOOP; -- crh_missing_event_rows
		         END IF;
		   
		   IF nvl(upper(l_read_only_mode), 'Y') = 'N' THEN 
			  debug('Creating Back up table. ');
				backup_tables_xxx (p_backup_ident =>l_backup_ident, p_tab_source_name =>'AR_CASH_RECEIPT_HISTORY_ALL',p_tab_dest_str =>'CRH');
				
						For fix in     

						 cr_fixed(l_seq_no, 
								  'AR_CASH_RECEIPT_HISTORY_ALL',
								  'RECEIPT',
								  l_org_id
								 )  
                        LOOP               
		  
								insert_table_xxx(p_where_clause =>'CASH_RECEIPT_HISTORY_ID ='||FIX.doc_line_id 
								,p_backup_ident =>l_backup_ident 
								,p_tab_dest_str => 'CRH'
								,p_tab_source_name =>'AR_CASH_RECEIPT_HISTORY_ALL');


								update ar_cash_receipt_history   
								set event_id = null , gl_date = trunc(gl_date)
								where  CASH_RECEIPT_HISTORY_ID = FIX.doc_line_id ;
								
								debug('Records updated CRH '||SQL%ROWCOUNT);
			 
								l_xla_ev_rec.xla_from_doc_id := FIX.doc_id;
								l_xla_ev_rec.xla_to_doc_id := FIX.doc_id;
								l_xla_ev_rec.xla_mode := 'O';
								l_xla_ev_rec.xla_call := 'B';
								l_xla_ev_rec.xla_doc_table := 'CRH';
								arp_xla_events.create_events(p_xla_ev_rec => l_xla_ev_rec);
								DEBUG('Processed above   CRH : ');


								 IF l_read_only_mode = 'N' THEN
										
									UPDATE ar_dfs_impact 
									set process_flag = 'P', upd_seq_no = l_seq_no, last_update_date = sysdate, last_updated_by = l_user_id
									WHERE  doc_id   = FIX.doc_id 
									AND doc_line_id = FIX.doc_line_id 
									AND script_name = l_global_script_name 
									AND tab_name = 'AR_CASH_RECEIPT_HISTORY_ALL'
									AND doc_type = 'RECEIPT'
									AND process_flag <> 'P';
										
								 END IF; 
									
						END LOOP; -- end for impacted loop AR_CASH_RECEIPT_HISTORY_ALL
			
		   END IF; -- l_read_only_mode
		   
		-- AR_MISC_CASH_DISTRIBUTIONS_ALL corruption    
		   	IF nvl(upper(l_read_only_mode), 'N') = 'Y' THEN  

					  FOR i IN misc_missing_event_rows LOOP
						 debug('Populating the AR_DFS_IMPACT for all Cash receipt id.');           

						 impact_p(p_doc_id =>i.cash_receipt_id,   
									   p_doc_type => 'MISC_RECEIPT', 
									   p_tab_name => 'AR_MISC_CASH_DISTRIBUTIONS_ALL',
									   p_event_id => i.event_id,
									   p_script_name => l_global_script_name ,
									   p_process_flag => l_process_flag ,
									   p_seq_no => l_seq_no,
									   p_doc_line_id => i.MISC_CASH_DISTRIBUTION_ID,
									   p_org_id => l_org_id,
									   p_user_id => l_user_id,
									   p_script_version =>  l_script_version 
									   );

					  END LOOP; -- misc_missing_event_rows
		END IF;
		   
		   IF nvl(upper(l_read_only_mode), 'Y') = 'N' THEN 
			  debug('Creating Back up table. ');
				backup_tables_xxx (p_backup_ident =>l_backup_ident, p_tab_source_name =>'AR_MISC_CASH_DISTRIBUTIONS_ALL',p_tab_dest_str =>'MCD');
				
						For fix in     

						 cr_fixed(l_seq_no, 
								  'AR_MISC_CASH_DISTRIBUTIONS_ALL',
								  'MISC_RECEIPT',
								  l_org_id
								 )  
                        LOOP               
		  
								insert_table_xxx(p_where_clause =>'MISC_CASH_DISTRIBUTION_ID ='||FIX.doc_line_id 
								,p_backup_ident =>l_backup_ident 
								,p_tab_dest_str => 'MCD'
								,p_tab_source_name =>'AR_MISC_CASH_DISTRIBUTIONS_ALL');


								   update AR_MISC_CASH_DISTRIBUTIONS  
									set event_id = null , gl_date = trunc(gl_date)
									where  cash_receipt_id = FIX.doc_id ;

                                    debug('Records updated MCD '||SQL%ROWCOUNT);
					
									l_xla_ev_rec.xla_from_doc_id := FIX.doc_id;
									l_xla_ev_rec.xla_to_doc_id := FIX.doc_id;
									l_xla_ev_rec.xla_mode := 'O';
									l_xla_ev_rec.xla_call := 'B';
									l_xla_ev_rec.xla_doc_table := 'MCD';
									l_xla_ev_rec.xla_call := 'D';
									arp_xla_events.create_events(p_xla_ev_rec => l_xla_ev_rec);
									DEBUG('Processed above   MCD : ');


								 IF l_read_only_mode = 'N' THEN
										
									UPDATE ar_dfs_impact 
									set process_flag = 'P', upd_seq_no = l_seq_no, last_update_date = sysdate, last_updated_by = l_user_id
									WHERE  doc_id   = FIX.doc_id 
									AND doc_line_id = FIX.doc_line_id 
									AND script_name = l_global_script_name 
									AND tab_name = 'AR_MISC_CASH_DISTRIBUTIONS_ALL'
									AND doc_type = 'MISC_RECEIPT'
									AND process_flag <> 'P';
										
								 END IF; 
									
						END LOOP; -- end for impacted loop 
			
		   END IF; -- l_read_only_mode
		   
   
 END IF; -- l_Fix_type IS 'RCT'  
 
 --abhikuku trx 
 IF l_fix_type = 'TRX' THEN 
	   DEBUG('In case of Transaction data fix case.');


		-- AR_DFS.18.start.
		-- AR_DFS_ACTION.13: Put your Script logic here. Following is an example.
		--                   The following is an example. You need to replace it with your own cursor name and corresponding ID, Type, Table, line id.

		   IF nvl(upper(l_read_only_mode), 'N') = 'Y' THEN   --1 

			  FOR i IN gld_missing_event_rows LOOP
				 debug('Populating the AR_DFS_IMPACT for all TRANSACTIONS in RA_CUST_TRX_LINE_GL_DIST_ALL id.');           

				 impact_p(p_doc_id =>i.customer_trx_id,   
							   p_doc_type => 'TRANSACTION', 
							   p_tab_name => 'RA_CUST_TRX_LINE_GL_DIST_ALL',
							   p_event_id => i.event_id,
							   p_script_name => l_global_script_name ,
							   p_process_flag => l_process_flag ,
							   p_seq_no => l_seq_no,
							   p_doc_line_id => i.CUST_TRX_LINE_GL_DIST_ID,
							   p_org_id => l_org_id,
							   p_user_id => l_user_id,
							   p_script_version =>  l_script_version
							   );
							   
			  END LOOP; -- gld_missing_event_rows
		   END IF; -- 1-- l_read_only_mode
		-- AR_DFS.18.end.

		   -- The following code runs to FIX the data
		   IF nvl(upper(l_read_only_mode), 'Y') = 'N' THEN  -- 2
			  debug('Creating Back up table. ');
										
						-- AR_DFS.19.start.				
						-- AR_DFS_ACTION.14: Create a backup of the AR table you are altering. Following is an example.
						--                   The following till AR_DFS.19.end. are examples.
						--                   You need to replace with code to back-up the tables you are updating in your script.
							
					backup_tables_xxx (p_backup_ident =>l_backup_ident, p_tab_source_name =>'RA_CUST_TRX_LINE_GL_DIST_ALL',p_tab_dest_str =>'GLD');
					backup_tables_xxx (p_backup_ident =>l_backup_ident, p_tab_source_name =>'AR_RECEIVABLE_APPLICATIONS_ALL',p_tab_dest_str =>'RA');

										
						-- AR_DFS.19.end.					
										
													   For fix in     
															  
														-- AR_DFS.20.start.
														-- AR_DFS_ACTION.15: Invoke the cursor to fix the appropriate records. 
														--                   The following is an example, you need to pass the table name and document type corresponding to your script.                         
																 cr_fixed(l_seq_no, 
																		  'RA_CUST_TRX_LINE_GL_DIST_ALL',
																		  'TRANSACTION',
																		  l_org_id
																		 ) 
 		 
														-- AR_DFS.20.end.

													   LOOP               

														-- AR_DFS.21.start.
														-- AR_DFS_ACTION.16: Insert records that will be altered into backup table.
														--                   The following is an example, you need to pass the table name, ID corresponding to your script.

																		  
																insert_table_xxx(p_where_clause =>'CUST_TRX_LINE_GL_DIST_ID = '||FIX.doc_line_id 
																,p_backup_ident =>l_backup_ident ,
																p_tab_dest_str => 'GLD',
																p_tab_source_name =>'RA_CUST_TRX_LINE_GL_DIST_ALL');
 				  
														-- AR_DFS.21.end.
																	 
														-- AR_DFS.22.start.
														-- AR_DFS_ACTION.17: Perform the actual fix against the AR data. Following is an example.
														--                   The statements below are examples of logic to fix data.
														--                   You MUST replace all the lines till AR_DFS_ACTION.18 with your own data-manipulating statements.

															update RA_CUST_TRX_LINE_GL_DIST  
															set event_id = null , gl_date = trunc(gl_date)
															where  customer_trx_id = FIX.doc_id ;
					 
															debug('Records updated GLD  '||SQL%ROWCOUNT);
															
															l_xla_ev_rec.xla_from_doc_id := FIX.doc_id;
															l_xla_ev_rec.xla_to_doc_id := FIX.doc_id;
															l_xla_ev_rec.xla_mode := 'O';
															l_xla_ev_rec.xla_call := 'B';
															l_xla_ev_rec.xla_doc_table := 'CT';
															arp_xla_events.create_events(p_xla_ev_rec => l_xla_ev_rec);
															DEBUG('Processed above   TRX : ');
 

						-- AR_DFS_ACTION.18: During FIX mode, you must update PROCESS_FLAG = 'P' for *ALL* records including other SEL runs that identified the same doc_id, doc_line_id, script_name, tab_name, doc_type
						--                   This is necessary to prevent multiple FIX runs on the same data which may cause new data issues.
						--                   The statement below is an example.
						--                   You MUST replace the Update statement with your own logic.

															 IF l_read_only_mode = 'N' THEN
																	
																UPDATE ar_dfs_impact 
																set process_flag = 'P', upd_seq_no = l_seq_no, last_update_date = sysdate, last_updated_by = l_user_id
																WHERE  doc_id   = FIX.doc_id 
																AND doc_line_id = FIX.doc_line_id 
																AND script_name = l_global_script_name 
																AND tab_name = 'RA_CUST_TRX_LINE_GL_DIST_ALL'
																AND doc_type = 'TRANSACTION'
																AND process_flag <> 'P';
																	
															 END IF; -- l_read_only_mode
									
					                            	END LOOP; -- end for impacted loop 

		-- AR_DFS.22.end.				
		   END IF;-- 2 -- l_read_only_mode

	 -- 5. Fix type is TRX but Transaction corruption is in table AR_RECEIVABLE_APPLICATIONS_ALL and it is Credit Memo 		   
	DEBUG('For Corruption related to TRX  AR_RECEIVABLE_APPLICATIONS_ALL.'); 	


		   IF nvl(upper(l_read_only_mode), 'N') = 'Y' THEN  -- l_read_only_mode 3
		FOR M IN cm_ra_missing_event_rows
		  LOOP
			 DEBUG('Transaction will be fix for Trx  : '||M.customer_trx_id);    

				 impact_p(p_doc_id =>M.customer_trx_id,   
							   p_doc_type => 'TRANSACTION', 
							   p_tab_name => 'AR_RECEIVABLE_APPLICATIONS_ALL',
							   p_event_id => M.event_id,
							   p_script_name => l_global_script_name ,
							   p_process_flag => l_process_flag ,
							   p_seq_no => l_seq_no,
							   p_doc_line_id => M.receivable_application_id,
							   p_org_id => l_org_id,
							   p_user_id => l_user_id,
							   p_script_version =>  l_script_version
							   );

		 END LOOP; -- cm_ra_missing_event_rows
	   END IF;  -- 3 l_read_only_mode

		 	   						 IF nvl(upper(l_read_only_mode), 'Y') = 'N' THEN  --4 
										
										For fix in cr_fixed(l_seq_no  , 'AR_RECEIVABLE_APPLICATIONS_ALL' , 'TRANSACTION',l_org_id)  
										loop
										DEBUG('Processing....cm_ra_missing_event_rows , CUST_TRX_LINE_GL_DIST_ID ' || FIX.doc_line_id) ;

										insert_table_xxx(p_where_clause =>'RECEIVABLE_APPLICATION_ID = '||FIX.doc_line_id ,
										p_backup_ident =>l_backup_ident ,
										p_tab_dest_str => 'RA',
										p_tab_source_name =>'AR_RECEIVABLE_APPLICATIONS_ALL');
 				
										
											update AR_RECEIVABLE_APPLICATIONS  
											set event_id = null , gl_date = trunc(gl_date)
											where  RECEIVABLE_APPLICATION_ID =  FIX.doc_line_id;

										    debug('Records updated TRX RA '||SQL%ROWCOUNT);
										
											l_xla_ev_rec.xla_from_doc_id := FIX.doc_line_id;
											l_xla_ev_rec.xla_to_doc_id := FIX.doc_line_id;
											l_xla_ev_rec.xla_mode := 'O';
											l_xla_ev_rec.xla_call := 'B';
											l_xla_ev_rec.xla_doc_table := 'CMAPP';
											arp_xla_events.create_events(p_xla_ev_rec => l_xla_ev_rec);
											DEBUG('Processed above   CMAPP : ');


											UPDATE ar_dfs_impact 
											set process_flag = 'P', upd_seq_no = l_seq_no, last_update_date = sysdate, last_updated_by = l_user_id
											WHERE  doc_id   = FIX.doc_id 
											AND doc_line_id = FIX.doc_line_id 
											AND script_name = l_global_script_name 
											AND tab_name = 'AR_RECEIVABLE_APPLICATIONS_ALL'
											AND doc_type = 'TRANSACTION'
											AND process_flag <> 'P';

										END LOOP;-- cm_ra_missing_event_rows

								    END IF;  -- 4-- l_read_only_mode  
		   
	   
 END IF; -- l_Fix_type IS 'trx'  
 

    IF l_fix_type = 'ADJ' THEN
		IF nvl(upper(l_read_only_mode), 'N') = 'Y' THEN  

					  FOR i IN adj_missing_event_rows LOOP
						 debug('Populating the AR_DFS_IMPACT for all ADJUSTMENT.');           

						 impact_p(p_doc_id =>i.adjustment_id,   
									   p_doc_type => 'ADJUSTMENT', 
									   p_tab_name => 'AR_ADJUSTMENTS_ALL',
									   p_event_id => i.event_id,
									   p_script_name => l_global_script_name ,
									   p_process_flag => l_process_flag ,
									   p_seq_no => l_seq_no,
									   p_doc_line_id => i.adjustment_id,
									   p_org_id => l_org_id,
									   p_user_id => l_user_id,
									   p_script_version =>  l_script_version 
									   );

					  END LOOP; -- adj_missing_event_rows
		END IF;
		   
		   IF nvl(upper(l_read_only_mode), 'Y') = 'N' THEN 
			  debug('Creating Back up table. ');
				backup_tables_xxx (p_backup_ident =>l_backup_ident, p_tab_source_name =>'AR_ADJUSTMENTS_ALL',p_tab_dest_str =>'ADJ');
				
						For fix in     

						 cr_fixed(l_seq_no, 
								  'AR_ADJUSTMENTS_ALL',
								  'ADJUSTMENT',
								  l_org_id
								 )  
                        LOOP               
		  
								insert_table_xxx(p_where_clause =>'adjustment_id = '||FIX.doc_line_id 
								,p_backup_ident =>l_backup_ident 
								,p_tab_dest_str => 'ADJ'
								,p_tab_source_name =>'AR_ADJUSTMENTS_ALL');


										update AR_ADJUSTMENTS  
										set event_id = null , gl_date = trunc(gl_date)
										where  adjustment_id =  FIX.doc_line_id;

										debug('Records updated ADJ '||SQL%ROWCOUNT);
										
                   
										l_xla_ev_rec.xla_from_doc_id := FIX.doc_line_id;
										l_xla_ev_rec.xla_to_doc_id := FIX.doc_line_id;
										l_xla_ev_rec.xla_mode := 'O';
										l_xla_ev_rec.xla_call := 'B';
										l_xla_ev_rec.xla_doc_table := 'ADJ';
										arp_xla_events.create_events(p_xla_ev_rec => l_xla_ev_rec);
										DEBUG('Processed above RA ADJ : ');


								 IF l_read_only_mode = 'N' THEN
										
									UPDATE ar_dfs_impact 
									set process_flag = 'P', upd_seq_no = l_seq_no, last_update_date = sysdate, last_updated_by = l_user_id
									WHERE  doc_id   = FIX.doc_id 
									AND doc_line_id = FIX.doc_line_id 
									AND script_name = l_global_script_name 
									AND tab_name = 'AR_ADJUSTMENTS_ALL'
									AND doc_type = 'ADJUSTMENT'
									AND process_flag <> 'P';
									
		 DEBUG('Updated records in ar_dfs_impact  '||SQL%ROWCOUNT);				
		 DEBUG('Updated record for EVENT_ID: - '||fix.doc_line_id ||' ID: '||fix.doc_id);
										
								 END IF; 
									
						END LOOP; -- end for impacted loop 
			
		   END IF; -- l_read_only_mode
		   
		   END IF; --- FIX_TYPE  = ADJ  
		   
        IF l_fix_type = 'BR' THEN  -- THIS IS BAD 
		IF nvl(upper(l_read_only_mode), 'N') = 'Y' THEN  

					  FOR i IN br_missing_event_rows LOOP
						 debug('Populating the AR_DFS_IMPACT for all BR.');           

						 impact_p(p_doc_id =>i.CUSTOMER_TRX_ID,   
									   p_doc_type => 'BILL_RECEIVABLES', 
									   p_tab_name => 'AR_TRANSACTION_HISTORY_ALL',
									   p_event_id => i.event_id,
									   p_script_name => l_global_script_name ,
									   p_process_flag => l_process_flag ,
									   p_seq_no => l_seq_no,
									   p_doc_line_id => i.transaction_history_id,
									   p_org_id => l_org_id,
									   p_user_id => l_user_id,
									   p_script_version =>  l_script_version 
									   );

					  END LOOP; -- br_missing_event_rows
		END IF;
		

		   IF nvl(upper(l_read_only_mode), 'Y') = 'N' THEN 
			  debug('Creating Back up table. ');
				backup_tables_xxx (p_backup_ident =>l_backup_ident, p_tab_source_name =>'AR_TRANSACTION_HISTORY_ALL',p_tab_dest_str =>'TRH');
				
						For fix in     

						 cr_fixed(l_seq_no, 
								  'AR_TRANSACTION_HISTORY_ALL',
								  'BILL_RECEIVABLES',
								  l_org_id
								 )  
                        LOOP               
		  
								insert_table_xxx(p_where_clause =>'TRANSACTION_HISTORY_ID = '||FIX.doc_line_id 
								,p_backup_ident =>l_backup_ident 
								,p_tab_dest_str => 'TRH'
								,p_tab_source_name =>'AR_TRANSACTION_HISTORY_ALL');


                                        update AR_TRANSACTION_HISTORY  
										set event_id = null , gl_date = trunc(gl_date)
										where  TRANSACTION_HISTORY_ID =  FIX.doc_line_id;

                                        debug('Records updated TRH '||SQL%ROWCOUNT);

                   
										l_xla_ev_rec.xla_from_doc_id := FIX.doc_line_id;
										l_xla_ev_rec.xla_to_doc_id := FIX.doc_line_id;
										l_xla_ev_rec.xla_mode := 'O';
										l_xla_ev_rec.xla_call := 'B';
										l_xla_ev_rec.xla_doc_table := 'TRH';
										arp_xla_events.create_events(p_xla_ev_rec => l_xla_ev_rec);
										DEBUG('Processed above TRH row : '||FIX.doc_line_id);



								 IF l_read_only_mode = 'N' THEN
										
									UPDATE ar_dfs_impact 
									set process_flag = 'P', upd_seq_no = l_seq_no, last_update_date = sysdate, last_updated_by = l_user_id
									WHERE  doc_id   = FIX.doc_id 
									AND doc_line_id = FIX.doc_line_id 
									AND script_name = l_global_script_name 
									AND tab_name = 'AR_TRANSACTION_HISTORY_ALL'
									AND doc_type = 'BILL_RECEIVABLES'
									AND process_flag <> 'P';
										
								 END IF; 
									
						END LOOP; -- end for impacted loop 
			
		   END IF; -- l_read_only_mode
		   
		   END IF; --- FIX_TYPE  = BR   	    
		   
 
-- AR_DFS.23.start.
-- Various Framework activities follow.
-- Do not edit/delete till AR_DFS.23.end. Except for AR_DFS_ACTION.19 where you have the option of defining additional exception handlers.

-- Printing the data identified by the Select script
   print(l_fhandle,'');

   -- Printing exception returned from validate_org_id  
   If l_exception_msg_low is not null then 
      print(l_fhandle,	l_exception_msg_low );
   end if ; 
   
   if l_exception_msg_high is not null then 
      print(l_fhandle,	l_exception_msg_high );         
   end if; 
   
   if l_exception_msg_fix is not null then 
      print(l_fhandle,	l_exception_msg_fix );         
   end if; 
   
   l_impact_record_flag := validate_impact_rows(l_seq_no, l_org_id) ;
   debug(' No of records l_impact_record_flag  '||l_impact_record_flag);
   
   if (l_impact_record_flag > 0  ) then 
      debug('Records found in ar_dfs_impact table. ');
     
	  IF l_read_only_mode = 'Y' THEN		 
		 debug('Records found in ar_dfs_impact table. l_read_only_mode '||l_read_only_mode);
		 print(l_fhandle,'<B><U>The following records have been identified:</U></B>'); 
		  
	     Print_Html_Table
			   (p_select_list	=> 'ID,DOC_ID,DOC_LINE_ID,DOC_TYPE,TAB_NAME,SCRIPT_NAME,PROCESS_FLAG,SEQ_NO',
				p_table_in		 => 'ar_dfs_impact',
				p_where_in		 => 'WHERE ROWNUM <  '||l_max_record_fixed||' and seq_no = '||l_seq_no,
				p_fhandle => l_fhandle );
			
	  ELSE 
         debug('Records found in ar_dfs_impact table. l_read_only_mode '||l_read_only_mode);
		 print(l_fhandle,'<B><U>The following distinct records with PROCESS_FLAG as P have been fixed:</U></B>'); 
         
	     -- In case of fix mode, don't show the seq_no in the table. 
	     Print_Html_Table
			   (p_select_list	=> 'ID,DOC_ID,DOC_LINE_ID,DOC_TYPE,TAB_NAME,SCRIPT_NAME,PROCESS_FLAG,LAST_UPDATE_DATE,LAST_UPDATED_BY,UPD_SEQ_NO',
				p_table_in		 => 'ar_dfs_impact',
				p_where_in		 => 'WHERE ROWNUM <  '||l_max_record_fixed||' and seq_no = '||l_seq_no||' and script_name = '''||l_global_script_name||'''' ,
				p_fhandle => l_fhandle );  
 
	  END IF ;

	  if ( l_impact_record_flag > 1000) then 
			
	     debug('There are more than 1000 records in ar_dfs_impact table. ');
			   
         print(l_fhandle,' '); 
		 print(l_fhandle,' <B><U> There are more than 1000 rows impacted by this run, only showing the first 1000 rows impacted. To see all impacted rows, run below query </U></B>'); 
		 print(l_fhandle,' '); 
			
		 print(l_fhandle,' <B>  SELECT * FROM AR_DFS_IMPACT'||'  WHERE  SEQ_NO = '||l_seq_no ||' ; </B>'); 
					
	  end if; 

    else
       debug('No records found in AR_DFS_IMPACT table. ');
	   print(l_fhandle,'<p style="color:#FF0000";><B><U>There are no records identified as per the parameters, Please verify the parameters.</U></B></p>');
   end if ;     

-- Printing instructions to collect exception errors in case script fails.
   if l_global_debug = 'Y' then 
      l_end_log := disable_fnd_log;
	
      print(l_fhandle,'');
	  print(l_fhandle,'<B>If this script fails with an error or exception, please provide the output of below query in excel format:</B> ');

	  print(l_fhandle,'SELECT * FROM fnd_log_messages');
	  print(l_fhandle,' WHERE log_sequence BETWEEN  '
					   || l_start_log
					   || ' AND '
					   || l_end_log || ';'
					    );
	  debug('In case of Exception/Error, please provide the output of below queries in excel format. ');

	  debug('Select * from fnd_log_messages where log_sequence between  '
																		|| l_start_log
																		|| ' and '
																		|| l_end_log
																		);
                                                                        
	  debug_p(p_tab_name => 'Debug', p_script_name => l_global_script_name, p_error_msg => 'Please provide the output of below queries in excel format ');
	  debug_p(p_tab_name => 'Debug', p_script_name => l_global_script_name, p_error_msg => 'Select * from fnd_log_messages where log_sequence between  '
																						|| l_start_log
																						|| ' and '
																						|| l_end_log);																						  
   end if;	
	
-- Printing success notification of FIX script in the log file.
   IF l_read_only_mode = 'N' THEN
      print(l_fhandle,'<B> Script executed successully! Please issue commit to save the data fix.</B> ');      
   END IF; 
    
   print(l_fhandle,'</body></html>'); 
  
   IF (l_email_id IS NOT NULL and l_log_file is not null  ) THEN     
      print(l_fhandle,' ******* Script Output END ********  ');  
      close_log_file(l_fhandle);
   END IF;
  
-- Sending success notification and log file via email.
   l_debug_info := 'Step 8: Email log/out file(s).'; 

   IF (l_email_id IS NOT NULL and l_log_file is not null  ) THEN 
      debug('l_email_id Before calling send_mail_clob_impl, l_Email_ID '||l_Email_ID);
      debug('l_email_id Before calling send_mail_clob_impl, l_log_file '||l_log_file);
      debug('l_email_id Before calling send_mail_clob_impl, l_file_name_l_SEQ_no '|| l_file_name||'_'||l_SEQ_no);
 	
      l_email_flag :=  send_mail_clob_impl(l_Email_ID,l_log_file, l_file_name||'_'||l_SEQ_no); 
	
 	  debug('l_email_id After  calling send_mail_clob_impl, l_email_flag ');
    	 
      IF (l_email_flag) THEN 
         dbms_output.put_line ('Email Sent.'); 
      ELSE 
         dbms_output.put_line ('Email Sending Failed.'); 
      END IF; 
   END IF; 
   COMMIT;
EXCEPTION
WHEN common_exception THEN 
   dbms_output.put_line('Known Exception: '||l_common_exception);
       
   debug_p(p_tab_name => 'Final common_exception', p_script_name => l_global_script_name, p_error_msg => l_common_exception 
                                                                                              || sqlcode
                                                                                              || ' --  '
                                                                                              || sqlerrm);
																							  
    print(l_fhandle,' ******* Script Output END ********  '); 																						  
    print(l_fhandle,'</body></html>'); 
    close_log_file(l_fhandle); 
		
    ROLLBACK;	
 
-- AR_DFS_ACTION.19: OPTIONAL: Define other exception handlers here if necessary.

WHEN OTHERS THEN
   
      debug('Exception: '||sqlcode||' - '||Sqlerrm);
      debug_p(p_tab_name => 'Final Other', p_script_name => l_global_script_name, p_error_msg => 'Other Exception in the script '
                                                                                              || sqlcode
                                                                                              || ' --  '
                                                                                              || sqlerrm);
        
	  print(l_fhandle,'<p style="color:#FF0000";>There is exception while executing the script, please contact Oracle support and upload the script log to SR.</p>');
      print(l_fhandle,' ******* Script Output END ********  '); 
	  print(l_fhandle,'</body></html>'); 
      close_log_file(l_fhandle); 
      ROLLBACK;

      -- Send exception/failure notification via email.
      l_debug_info := 'Step 8: Email log/out file(s).'; 

      IF (l_email_id IS NOT NULL and l_log_file is not null ) THEN 
    
         dbms_output.put_line('exception Before calling send_mail_clob_impl, l_Email_ID '||l_Email_ID);
         dbms_output.put_line('exception Before calling send_mail_clob_impl, l_log_file '||l_log_file);
         dbms_output.put_line('exception Before calling send_mail_clob_impl, l_file_name_l_SEQ_no'|| l_file_name||'_'||l_SEQ_no);
 
         l_email_flag :=  send_mail_clob_impl(l_Email_ID,l_log_file, l_file_name||'_'||l_SEQ_no);  
    
         IF (l_email_flag) THEN 
            dbms_output.put_line ('Email Sent, in exception.'); 
         ELSE 
            dbms_output.put_line ('Email Sending Failed, in exception.'); 
         END IF; 
      END IF; 

      RAISE;
		
END;
/
-- AR_DFS.23.end.



