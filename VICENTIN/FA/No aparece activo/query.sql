BEGIN
    dbms_session.set_nls ('NLS_TERRITORY', '"ARGENTINA"');
    dbms_session.set_nls ('NLS_LANGUAGE', '"LATIN AMERICAN SPANISH"');
    mo_global.set_policy_context ('S', 83);
    fnd_global.apps_initialize(6545,56339,7004);  -- AR   
END;


select *
from ap_invoices_all
where invoice_num = '0006-00005969'


SELECT invoice_id, invoice_line_number, asset_category_id, queue_name, posting_status
FROM   fa_mass_additions
WHERE  invoice_id = :invoice_id;


-- ============================================================
-- 0) Identificar la factura y su(s) distribución(es)
-- ============================================================
SELECT ai.invoice_id,
       ai.invoice_num,
       ai.invoice_date,
       ai.vendor_id,
       ai.gl_date
FROM   ap_invoices_all ai
WHERE  ai.invoice_num = :p_invoice_num;   -- <-- completar


-- ============================================================
-- 1) Distribución de la línea: track_as_asset, cuenta, estado contable
-- ============================================================
SELECT aid.invoice_id,
       aid.invoice_distribution_id,
       aid.line_type_lookup_code,
       aid.amount,
--       aid.track_as_asset_flag,
       aid.assets_addition_flag,      -- U=Unprocessed, P=Processed, N=No
       aid.assets_tracking_flag,
       aid.posted_flag,
       aid.accounting_date,
       gcc.concatenated_segments AS cuenta
FROM   ap_invoice_distributions_all aid
       JOIN gl_code_combinations_kfv gcc
         ON gcc.code_combination_id = aid.dist_code_combination_id
WHERE  aid.invoice_id = :p_invoice_id;   -- <-- usar invoice_id obtenido en el paso 0


-- ============================================================
-- 2) ¿Ya llegó a FA_MASS_ADDITIONS?
-- ============================================================
SELECT fma.mass_addition_id,
       fma.invoice_id,
       fma.invoice_line_number,
       fma.asset_category_id,
       fac.segment1 AS categoria,
       fma.queue_name,         -- NEW, COST ADJUSTMENT, POSTED, etc.
       fma.posting_status,
--       fma.expensed_flag,
--       fma.asset_cost,
--       fma.exception_reason,
       fma.created_by,
       fma.creation_date
FROM   fa_mass_additions fma
       LEFT JOIN fa_categories_b fac
         ON fac.category_id = fma.asset_category_id
WHERE  fma.invoice_id = :p_invoice_id;


-- ============================================================
-- 3) Si NO aparece en fa_mass_additions: revisar el log del
--    concurrent request "Create Mass Additions" más reciente
-- ============================================================
SELECT fcr.request_id,
       fcr.request_date,
       fcr.phase_code,
       fcr.status_code,
       fcv.user_concurrent_program_name,
       fcr.outfile_name,
       fcr.logfile_name
FROM   fnd_concurrent_requests fcr
       JOIN fnd_concurrent_programs_vl fcv
         ON fcv.concurrent_program_id = fcr.concurrent_program_id
WHERE  fcv.user_concurrent_program_name LIKE '%Mass Additions%'
ORDER  BY fcr.request_date DESC
FETCH FIRST 10 ROWS ONLY;
-- Con el request_id, revisar el logfile_name en el filesystem
-- (ahí Oracle tira el motivo puntual de exclusión, ej. categoría no encontrada)


-- ============================================================
-- 4) Validar matching cuenta -> categoría en el libro VIC HIST
--    (¿hay más de una categoría con la misma cuenta de compensación?)
-- ============================================================
SELECT fac.segment1 AS categoria,
       fcb.code_combination_id,
       gcc.concatenated_segments AS cuenta_compensacion,
       fcb.start_date_active,
       fcb.end_date_active,
       fbc.book_type_code
FROM   fa_category_books fbc
       JOIN fa_categories_b fac
         ON fac.category_id = fbc.category_id
       JOIN fa_category_ccid_segs fcb     -- si tu versión usa otra tabla, avisame y ajusto
         ON fcb.category_id = fbc.category_id
       JOIN gl_code_combinations_kfv gcc
         ON gcc.code_combination_id = fcb.code_combination_id
WHERE  fbc.book_type_code = 'VIC HIST'
  AND  gcc.concatenated_segments = '01.20302099.00.00000.0000.00';
-- Nota: el nombre exacto de la tabla de "asset clearing account" por categoría
-- varía según si están usando FA_CATEGORY_BOOKS.ASSET_COST_CCID o si la cuenta
-- de compensación se valida por FA_CATEGORY_BOOK_DEFAULTS / FA_CATEGORIES_B
-- directamente -- te confirmo la query exacta apenas me pases versión EBS.


-- ============================================================
-- 5) Período FA abierto para el libro a la fecha de la factura
-- ============================================================
SELECT fdp.period_name,
       fdp.calendar_period_close_date,
       fdp.period_close_date,
       fb.book_type_code
FROM   fa_deprn_periods fdp
       JOIN fa_book_controls fb
         ON fb.book_type_code = fdp.book_type_code
WHERE  fdp.book_type_code = 'VIC HIST'
ORDER  BY fdp.period_counter DESC
FETCH FIRST 5 ROWS ONLY;
-- period_close_date NULL = período abierto


SELECT invoice_distribution_id,
       line_type_lookup_code,
       asset_category_id,
       asset_book_type_code,
       assets_addition_flag,
       po_distribution_id,
       dist_code_combination_id
FROM   ap_invoice_distributions_all
WHERE  invoice_distribution_id = 76576695;


SELECT fbc.book_type_code,
       fac.segment1 AS categoria,
       gcc.concatenated_segments AS cuenta_compensacion
FROM   fa_categories_b fac,
       fa_category_books fbc,
       gl_code_combinations_kfv gcc
WHERE  fbc.category_id = fac.category_id
AND    gcc.concatenated_segments = '01.20302099.00.00000.0000.00'
AND    fbc.asset_clearing_account_ccid = gcc.code_combination_id;


SELECT category_id, segment1, segment2
FROM   fa_categories_b
WHERE  segment1 = '15';

DESC fa_category_books;

UPDATE ap_invoice_distributions_all
SET    asset_category_id     = 5001,   -- el de 15-15
       assets_addition_flag  = 'U'
WHERE  invoice_distribution_id IN (76576695, 76576697)  -- ITEM y NONREC_TAX, misma cuenta
AND    asset_book_type_code  = 'VIC HIST';

COMMIT;