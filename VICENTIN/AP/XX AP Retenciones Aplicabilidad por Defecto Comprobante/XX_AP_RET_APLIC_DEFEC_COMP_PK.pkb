CREATE OR REPLACE PACKAGE BODY BOLINF.xx_ap_ret_aplic_defec_comp_pk AS

/*=========================================================================+
|                                                                          |
| Public Function                                                          |
|    process_reten_aplic_comp                                              |
|                                                                          |
| Description                                                              |
|    Proceso Retenciones Aplicabilidad por Defecto Comprobante             |
|                                                                          |
| Parameters                                                               |
|                                                                          |
+=========================================================================*/
PROCEDURE process_reten_aplic_comp(errbuf                  OUT     VARCHAR2
                                    ,retcode                 OUT     NUMBER
                                    ,p_debug_flag            IN      VARCHAR2
									,p_vendor_id             IN      NUMBER
									,p_date_from             IN      VARCHAR2
                                     )
IS
    v_new_supp_awt_code_id       NUMBER;
	v_cont_wh_new                NUMBER;
    l_error_status               VARCHAR2(1);
    l_error_msg                  VARCHAR2(1000);

    -- Selecciono las facturas impagas de hacienda para la unidad oparativa desde donde ejecuto el concurrente
	CURSOR c_invoices(p_vendor_id   NUMBER)
	IS
	SELECT ai.invoice_id
          ,aid.invoice_line_number
          ,aid.invoice_distribution_id
          ,aid.distribution_line_number
	      ,ai.global_attribute12  letra_fc
	      ,ai.vendor_id
    FROM ap_invoices              ai
        ,ap_invoice_distributions aid
        ,ap_invoice_lines         ail
    WHERE ai.payment_status_flag            IN ('N', 'P') -- No pagada -- Parcialmente Paga
    AND   ai.cancelled_date                 is null
    AND   ai.invoice_id                     = ail.invoice_id
    AND   ail.invoice_id                    = aid.invoice_id
    AND   ail.line_number                   = aid.invoice_line_number
	AND   ai.vendor_id                      = NVL(p_vendor_id, ai.vendor_id)
	AND   (p_date_from IS NULL OR ai.invoice_date >= TRUNC(TO_DATE(p_date_from, 'YYYY-MM-DD HH24:MI:SS')))     
    ORDER BY ai.invoice_id
            ,aid.invoice_line_number
            ,aid.distribution_line_number
    ;

BEGIN

  IF p_debug_flag = 'Y' THEN
    xx_debug_pk.force_on
                    (p_output          => 'CONC_LOG'
                    ,p_level           => 1
                    ,p_directory       => NULL
                    ,p_file            => NULL
                    ,p_other_statement => NULL
                    ,p_message_length  => 4000
                    );
  END IF;
  xx_debug_pk.debug('Comienzo.');

  FND_FILE.Put_Line( FND_FILE.OUTPUT, 'FACTURAS CON ERROR EN ACTUALIZACION DE DISTRIBUCION:');
  FND_FILE.Put_Line( FND_FILE.OUTPUT, '');
  FND_FILE.Put_Line( FND_FILE.OUTPUT, 'Nro. Factura:       Proveedor:                    Linea Distribucion     Tipo Retencion      ');
  FND_FILE.Put_Line( FND_FILE.OUTPUT, '---------------------------------------------------------------------------------------------');

  FOR r_invoices IN c_invoices(p_vendor_id)
  LOOP
    jl_zz_ap_awt_default_pkg.supp_wh_def
           (r_invoices.invoice_id,              -- p_invoice_id
            null,                               -- p_inv_line_num
            r_invoices.invoice_distribution_id, -- p_inv_dist_id
            'JLZZPIDW');                        -- p_calling_module


  END LOOP;
  retcode := 0;  -- Termina OK
EXCEPTION
  WHEN OTHERS THEN
    retcode := 2; -- Termina con error (rojo)

END process_reten_aplic_comp;

END XX_AP_RET_APLIC_DEFEC_COMP_PK;
/