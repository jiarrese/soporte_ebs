

SELECT *
FROM FND_USER
WHERE USER_NAME = 'NCUMIANO'

SELECT *
FROM RA_CUSTOMER_TRX_ALL
WHERE CREATION_DATE LIKE SYSDATE


BEGIN
    dbms_session.set_nls ('NLS_TERRITORY', '"ARGENTINA"');
    dbms_session.set_nls ('NLS_LANGUAGE', '"LATIN AMERICAN SPANISH"');
    mo_global.set_policy_context ('S', 824);
    fnd_global.apps_initialize(6545,55827,7004);  -- AR   
END;

select x.*, x.rowid
from xla_events x
where event_id = 132946537

SELECT *
FROM AR_CASH_RECEIPT_HISTORY_ALL
WHERE CASH_RECEIPT_ID = 18195141

SELECT x.*, x.rowid
FROM ar_dfs_impact x



SELECT  DISTINCT
			ra.receivable_application_id receivable_application_id
		   ,ra.cash_receipt_id cash_receipt_id
		   ,ra.event_id
	FROM    ar_receivable_applications ra
	WHERE   ra.cash_receipt_id IS NOT NULL
	AND     nvl (ra.postable ,'Y') = 'Y'
	AND     ra.posting_control_id = - 3
	AND     ra.gl_date BETWEEN :l_start_gl_date AND  :l_end_gl_date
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
	AND     ra.gl_date BETWEEN :l_start_gl_date AND  :l_end_gl_date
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
 
