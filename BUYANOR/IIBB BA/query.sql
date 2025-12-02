
select *
from ar_vat_tax_all_b

SELECT EXC.ROWID
    FROM   jl_zz_ar_tx_exc_cus_all exc,
           ar_vat_tax_all_b tax
    WHERE  address_id           = :p_address_id
    AND    tax.vat_tax_id       = :p_vat_tax_id
    AND    exc.tax_code         = tax.tax_code
    AND    tax_category_id       = 55
    AND    EXC.END_DATE_ACTIVE  = TO_DATE('31/08/2025', 'DD/MM/YYYY')
;
    

SELECT max(end_date_active)
    FROM   jl_zz_ar_tx_exc_cus_all exc
    WHERE  address_id           = :p_address_id
--    AND    tax.vat_tax_id       = :p_vat_tax_id
--    AND    exc.tax_code         = tax.tax_code
    AND    tax_category_id       = 55;    