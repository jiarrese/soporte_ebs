

SELECT global_attribute2,
	         global_attribute8,
           TO_CHAR(fnd_date.canonical_to_date(global_Attribute9), 'DD/MM/RR'),
           start_date
	    INTO v_numerador,
	         v_cai,
	         v_fecha_vto,
	         v_fecha_inicio_activ
	    FROM ra_batch_sources 
	   WHERE batch_source_id = :source_id;
	   :C_NUMERADOR := v_numerador;
	   :C_CAI       := v_cai;
	   :C_FECHA_VTO := v_fecha_vto;
	   :C_FECHA_INICIO_ACTIV := v_fecha_inicio_activ;