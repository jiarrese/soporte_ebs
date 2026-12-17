/* =====================================================================
   *** VERSION PROD (carpeta sql\PROD) - salida en salidas\PROD - archivo: 19_checklist_instalacion.sql ***
   SIRCIP - VICENTIN (org 83) - PASO 40: Checklist de instalacion (que ya esta pasado y que falta).
   Pensado para PROD (sirve en cualquier ambiente). Solo SELECT.
   Cada bloque es independiente: si un objeto no existe da ORA-00942/ORA-00904 = FALTA.
   Columnas: PASO (script o tarea), CONTROL, ESTADO (OK / FALTA / REVISAR), DETALLE.
   Correr con F5 en TOAD (como APPS).
   Salida: D:\soporte_ebs\VICENTIN\AR\SIRCIP\salidas\PROD\sircip_paso40_checklist_instalacion.txt
   ===================================================================== */
SET ECHO OFF
SET FEEDBACK OFF
SET VERIFY OFF
SET DEFINE OFF
SET TIMING OFF
SET SQLBLANKLINES ON
SET TRIMSPOOL ON
SET LINESIZE 32767
SET PAGESIZE 50000
WHENEVER SQLERROR CONTINUE
SPOOL D:\soporte_ebs\VICENTIN\AR\SIRCIP\salidas\PROD\sircip_paso40_checklist_instalacion.txt

PROMPT >>> 0. Ambiente
SELECT name base, (SELECT applications_system_name FROM fnd_product_groups) ebs, SYSDATE fecha FROM v$database;

PROMPT >>> 1. Objetos de base (paso1, paso8)
SELECT 'paso1/8' paso, o.owner || '.' || o.objeto control,
       CASE WHEN MAX(d.status) IS NULL THEN 'FALTA' WHEN MIN(d.status) = 'VALID' THEN 'OK' ELSE 'REVISAR' END estado,
       LISTAGG(d.object_type || ' ' || d.status, ', ') WITHIN GROUP (ORDER BY d.object_type) detalle
  FROM (SELECT 'XX_SIRCIP_ALICUOTAS' objeto, 'BOLINF' owner FROM dual UNION ALL
        SELECT 'XX_SIRCIP_PADRON', 'BOLINF' FROM dual UNION ALL
        SELECT 'XX_SIRCIP_LOG', 'BOLINF' FROM dual UNION ALL
        SELECT 'XX_SIRCIP_LOG_S', 'BOLINF' FROM dual UNION ALL
        SELECT 'XX_SIRCIP_PADRON_STG', 'BOLINF' FROM dual UNION ALL
        SELECT 'XX_SIRCIP_PADRON_V', 'APPS' FROM dual UNION ALL
        SELECT 'XX_SIRCIP_PADRON_STG', 'APPS' FROM dual UNION ALL
        SELECT 'XX_SIRCIP_LOG', 'APPS' FROM dual) o,
       dba_objects d
 WHERE d.object_name (+) = o.objeto AND d.owner (+) = o.owner
 GROUP BY o.owner, o.objeto
 ORDER BY 2;

PROMPT >>> 2. Alicuotas (paso1) - esperado 24 letras
SELECT 'paso1' paso, 'Alicuotas cargadas' control, DECODE(COUNT(*), 24, 'OK', 'REVISAR') estado,
       COUNT(*) || ' letras, desde ' || TO_CHAR(MIN(fecha_desde), 'DD/MM/YYYY') detalle
  FROM bolinf.xx_sircip_alicuotas WHERE fecha_hasta IS NULL;

PROMPT >>> 3. TAG de provincias (paso2) - esperado 24 jurisdicciones 901..924
SELECT 'paso2' paso, 'TAG 90x en JLZZ_STATE_PROVINCE' control,
       DECODE(COUNT(DISTINCT tag), 24, 'OK', 'FALTA') estado, COUNT(DISTINCT tag) || ' jurisdicciones con TAG' detalle
  FROM fnd_lookup_values WHERE lookup_type = 'JLZZ_STATE_PROVINCE' AND tag LIKE '9__';

PROMPT >>> 4. Paquete XX_SIRCIP_PKG (paso3) - version final
SELECT 'paso3' paso, 'XX_SIRCIP_PKG ' || o.object_type control, DECODE(o.status, 'VALID', 'OK', 'REVISAR') estado,
       o.status || ' ' || TO_CHAR(o.last_ddl_time, 'DD/MM/YYYY') detalle
  FROM dba_objects o WHERE o.owner = 'APPS' AND o.object_name = 'XX_SIRCIP_PKG'
UNION ALL
SELECT 'paso3', 'Existe el paquete', DECODE(COUNT(*), 0, 'FALTA', 'OK'), NULL
  FROM dba_objects WHERE owner = 'APPS' AND object_name = 'XX_SIRCIP_PKG'
UNION ALL
SELECT 'paso3', 'Funcion LEYENDA (leyenda de impresion)', DECODE(COUNT(*), 0, 'FALTA', 'OK'), NULL
  FROM dba_procedures WHERE owner = 'APPS' AND object_name = 'XX_SIRCIP_PKG' AND procedure_name = 'LEYENDA'
UNION ALL
SELECT 'paso3', 'Version 25/11 (sin advertencia por jurisdiccion)', DECODE(COUNT(*), 0, 'FALTA', 'OK'), NULL
  FROM dba_source WHERE owner = 'APPS' AND name = 'XX_SIRCIP_PKG' AND type = 'PACKAGE BODY'
   AND text LIKE '%IF n_err > 0 OR n_conf > 0 OR n_c7_noadh > 0 THEN%'
UNION ALL
SELECT 'paso3', 'GRANT EXECUTE a BOLINF', DECODE(COUNT(*), 0, 'FALTA', 'OK'), NULL
  FROM dba_tab_privs WHERE owner = 'APPS' AND table_name = 'XX_SIRCIP_PKG' AND grantee = 'BOLINF' AND privilege = 'EXECUTE';

PROMPT >>> 5. Concurrentes y grupos (paso4, paso4b, paso8)
SELECT 'paso4/8' paso, c.prog control,
       CASE WHEN p.concurrent_program_id IS NULL THEN 'FALTA'
            WHEN NOT EXISTS (SELECT 1 FROM fnd_request_group_units u WHERE u.request_unit_type = 'P'
                              AND u.unit_application_id = p.application_id AND u.request_unit_id = p.concurrent_program_id)
            THEN 'REVISAR (sin grupo)' ELSE 'OK' END estado,
       'habilitado ' || NVL(p.enabled_flag, '-') || ' / grupos: ' ||
       (SELECT LISTAGG(rg.request_group_name, ', ') WITHIN GROUP (ORDER BY rg.request_group_name)
          FROM fnd_request_group_units u, fnd_request_groups rg
         WHERE u.request_unit_type = 'P' AND u.unit_application_id = p.application_id
           AND u.request_unit_id = p.concurrent_program_id
           AND rg.request_group_id = u.request_group_id AND rg.application_id = u.application_id) detalle
  FROM (SELECT 'XXARSIRCIPPAD' prog FROM dual UNION ALL SELECT 'XXARSIRCIPDDJJ' FROM dual UNION ALL
        SELECT 'XXARSIRCIPLDR' FROM dual) c,
       fnd_concurrent_programs p
 WHERE p.concurrent_program_name (+) = c.prog
UNION ALL
SELECT 'paso4b', 'P_ARCHIVO oculto / P_PERIODO obligatorio',
       CASE WHEN SUM(CASE WHEN end_user_column_name = 'P_ARCHIVO' AND display_flag = 'N' THEN 1 ELSE 0 END) = 1
             AND SUM(CASE WHEN end_user_column_name = 'P_PERIODO' AND required_flag = 'Y' THEN 1 ELSE 0 END) = 1
            THEN 'OK' ELSE 'FALTA' END, NULL
  FROM fnd_descr_flex_column_usages
 WHERE descriptive_flexfield_name = '$SRS$.XXARSIRCIPPAD';

PROMPT >>> 6. Lookups (setup manual)
SELECT 'setup' paso, c.lt || ' / ' || c.lc control,
       CASE WHEN COUNT(v.lookup_code) >= 1 THEN 'OK' ELSE 'FALTA' END estado,
       COUNT(v.lookup_code) || ' idiomas' detalle
  FROM (SELECT 'JLZZ_AR_TX_CATEGRY' lt, 'TOPSI' lc FROM dual UNION ALL
        SELECT 'CONTRIBUTOR_ATTRIBUTE', 'TO SI CONT STATUS' FROM dual UNION ALL
        SELECT 'ORGANIZATION_ATTRIBUTE', 'TO SI ORG STATUS' FROM dual UNION ALL
        SELECT 'TRANSACTION_ATTRIBUTE', 'TO SI TRANS STATUS' FROM dual) c,
       fnd_lookup_values v
 WHERE v.lookup_type (+) = c.lt AND v.lookup_code (+) = c.lc AND v.enabled_flag (+) = 'Y'
 GROUP BY c.lt, c.lc ORDER BY 2;

PROMPT >>> 7. Categoria TOPSI org 83 (setup manual + paso6b)
SELECT 'setup/6b' paso, 'Categoria TOPSI' control,
       CASE WHEN MAX(c.tax_category_id) IS NULL THEN 'FALTA'
            WHEN MAX(c.tax_authority_code) IS NULL OR NVL(MAX(c.threshold_check_grp_by), 'x') <> 'TO SI TRANS STATUS' THEN 'REVISAR (paso6b)'
            ELSE 'OK' END estado,
       'id ' || MAX(c.tax_category_id) || ' / autoridad ' || MAX(c.tax_authority_code) || ' / grp ' || MAX(c.threshold_check_grp_by) detalle
  FROM jl_zz_ar_tx_categ_all c
 WHERE c.tax_category = 'TOPSI' AND c.org_id = 83
UNION ALL
SELECT 'setup', 'Atributos de condicion (3)', DECODE(COUNT(*), 3, 'OK', 0, 'FALTA', 'REVISAR'), COUNT(*) || ' atributos'
  FROM jl_zz_ar_tx_cat_att_all a, jl_zz_ar_tx_categ_all c
 WHERE c.tax_category = 'TOPSI' AND c.org_id = 83 AND a.tax_category_id = c.tax_category_id AND a.org_id = c.org_id
UNION ALL
SELECT 'setup', 'Valores de condicion (como TOPSF: 20)', DECODE(COUNT(*), 20, 'OK', 0, 'FALTA', 'REVISAR'), COUNT(*) || ' valores'
  FROM jl_zz_ar_tx_att_val_all a, jl_zz_ar_tx_categ_all c
 WHERE c.tax_category = 'TOPSI' AND c.org_id = 83 AND a.tax_category_id = c.tax_category_id AND a.org_id = c.org_id
UNION ALL
SELECT 'setup', 'Reglas RATE (10 y 20)', DECODE(COUNT(*), 2, 'OK', 0, 'FALTA', 'REVISAR'),
       LISTAGG(r.priority || ' ' || r.rule, ', ') WITHIN GROUP (ORDER BY r.priority)
  FROM jl_zz_ar_tx_rules_all r, jl_zz_ar_tx_categ_all c
 WHERE c.tax_category = 'TOPSI' AND c.org_id = 83 AND r.tax_category_id = c.tax_category_id AND r.org_id = c.org_id
UNION ALL
SELECT 'setup', 'Clases con TOPSI (14 + las de Chaco)', CASE WHEN COUNT(*) >= 14 THEN 'OK' WHEN COUNT(*) = 0 THEN 'FALTA' ELSE 'REVISAR' END,
       COUNT(*) || ' clases: ' || LISTAGG(a.tax_attr_class_code, ', ') WITHIN GROUP (ORDER BY a.tax_attr_class_code)
  FROM jl_zz_ar_tx_att_cls_all a, jl_zz_ar_tx_categ_all c
 WHERE c.tax_category = 'TOPSI' AND c.org_id = 83 AND a.tax_category_id = c.tax_category_id AND a.org_id = c.org_id
   AND a.enabled_flag = 'Y';

PROMPT >>> 8. Clases de contribuyente con alguna TOPxx, usadas en sitios de provincias adheridas, SIN TOPSI (paso30) - esperado 0 filas
SELECT 'paso30' paso, hcas.global_attribute8 clase, 'FALTA TOPSI' estado, COUNT(DISTINCT hcas.cust_acct_site_id) || ' sitios' detalle
  FROM hz_cust_acct_sites_all hcas, hz_cust_site_uses_all hcsu, hz_party_sites hps, hz_locations hl
 WHERE hcas.org_id = 83 AND hcas.status = 'A' AND hcas.global_attribute8 IS NOT NULL
   AND hcsu.cust_acct_site_id = hcas.cust_acct_site_id AND hcsu.site_use_code = 'SHIP_TO' AND hcsu.status = 'A'
   AND hps.party_site_id = hcas.party_site_id AND hl.location_id = hps.location_id
   AND UPPER(CONVERT(hl.province, 'US7ASCII')) IN ('CHACO', 'LA PAMPA', 'RIO NEGRO', 'SAN JUAN', 'SANTIAGO DEL ESTERO', 'TIERRA DEL FUEGO')
   AND NOT EXISTS (SELECT 1 FROM jl_zz_ar_tx_att_cls_all a, jl_zz_ar_tx_categ_all c
                    WHERE a.tax_attr_class_type = 'CONTRIBUTOR_CLASS' AND a.tax_attr_class_code = hcas.global_attribute8
                      AND a.org_id = 83 AND a.enabled_flag = 'Y'
                      AND c.tax_category_id = a.tax_category_id AND c.org_id = a.org_id AND c.tax_category = 'TOPSI')
   AND EXISTS (SELECT 1 FROM jl_zz_ar_tx_att_cls_all a, jl_zz_ar_tx_categ_all c
                WHERE a.tax_attr_class_type = 'CONTRIBUTOR_CLASS' AND a.tax_attr_class_code = hcas.global_attribute8
                  AND a.org_id = 83 AND a.enabled_flag = 'Y'
                  AND c.tax_category_id = a.tax_category_id AND c.org_id = a.org_id AND c.tax_category LIKE 'TOP%')
 GROUP BY hcas.global_attribute8 ORDER BY 1;

PROMPT >>> 9. Cuenta 30303026 y codigos de impuesto (setup manual) - esperado 50 codigos con 01.30303026...
SELECT 'setup' paso, 'Valor de cuenta 30303026' control, DECODE(COUNT(*), 0, 'FALTA', 'OK') estado, MAX(t.description) detalle
  FROM fnd_flex_values v, fnd_flex_values_tl t, fnd_flex_value_sets s
 WHERE s.flex_value_set_name = 'XX_GL_CUENTA' AND v.flex_value_set_id = s.flex_value_set_id AND v.flex_value = '30303026'
   AND t.flex_value_id = v.flex_value_id AND t.language = USERENV('LANG')
UNION ALL
SELECT 'setup', 'Codigos SIRCIP en AR (50)', DECODE(COUNT(*), 50, 'OK', 0, 'FALTA', 'REVISAR'),
       COUNT(*) || ' codigos / categoria: ' || MAX(v.global_attribute1)
  FROM ar_vat_tax_all_b v WHERE v.org_id = 83 AND v.tax_code LIKE 'SIRCIP%'
UNION ALL
SELECT 'setup', 'Cuenta de los codigos',
       CASE WHEN COUNT(*) = 0 THEN 'FALTA'
            WHEN MIN(g.concatenated_segments) = '01.30303026.00.00000.0000.00'
             AND MAX(g.concatenated_segments) = '01.30303026.00.00000.0000.00' THEN 'OK' ELSE 'REVISAR' END,
       MIN(g.concatenated_segments) || ' / ' || MAX(g.concatenated_segments)
  FROM ar_vat_tax_all_b v, gl_code_combinations_kfv g
 WHERE v.org_id = 83 AND v.tax_code LIKE 'SIRCIP%' AND g.code_combination_id = v.tax_account_id
UNION ALL
SELECT 'setup', 'Tasas E-Business Tax TOPSI (50)', DECODE(COUNT(*), 50, 'OK', 0, 'FALTA', 'REVISAR'), COUNT(*) || ' tasas'
  FROM zx_rates_b r WHERE r.tax = 'TOPSI' AND r.tax_rate_code LIKE 'SIRCIP%';

PROMPT >>> 10. Grupo GRDEB fila TOPSI (setup manual + paso25)
SELECT 'setup/25' paso, 'GRDEB con fila TOPSI' control,
       CASE WHEN COUNT(*) = 0 THEN 'FALTA'
            WHEN MAX(g.tax_code) <> 'SIRCIP NA 0.00' THEN 'REVISAR (codigo)'
            WHEN MAX(g.tax_inclusive) IS NOT NULL OR MAX(g.tributary_substitution) IS NOT NULL OR MAX(g.used_to_reduce) IS NOT NULL
              OR MAX(g.tax_category_to_reduce_id) IS NOT NULL THEN 'FALTA paso25'
            ELSE 'OK' END estado,
       MAX(g.tax_code) || ' / ' || MAX(g.establishment_type) || ' ' || MAX(g.contributor_type) || ' ' || MAX(g.transaction_nature) detalle
  FROM jl_zz_ar_tx_groups_all g, jl_zz_ar_tx_categ_all c, ar_vat_tax_all_b gv
 WHERE g.org_id = 83 AND c.tax_category_id = g.tax_category_id AND c.org_id = g.org_id AND c.tax_category = 'TOPSI'
   AND gv.vat_tax_id = g.group_tax_id AND gv.tax_code = 'GRDEB';

PROMPT >>> 11. DFF (setup manual, paso17)
SELECT 'setup' paso, d.ctl control, DECODE(COUNT(u.application_column_name), 0, 'FALTA', 'OK') estado, MAX(u.end_user_column_name) detalle
  FROM (SELECT 'Fecha inicio SIRCIP (lookup ATTRIBUTE2)' ctl, 'FND_COMMON_LOOKUPS' dff, 'JLZZ_STATE_PROVINCE' ctx, 'ATTRIBUTE2' col FROM dual UNION ALL
        SELECT 'Tipo cbte SIRCIP (value set ATTRIBUTE1)', 'FND_FLEX_VALUES', 'XX_AP_TIPO_DOC_VENTAS_RG3685', 'ATTRIBUTE1' FROM dual UNION ALL
        SELECT 'Jurisdiccion sede (excepcion ATTRIBUTE3)', 'JL_ZZ_AR_TX_EXC_CUS', 'Global Data Elements', 'ATTRIBUTE3' FROM dual UNION ALL
        SELECT 'CRC (excepcion ATTRIBUTE4)', 'JL_ZZ_AR_TX_EXC_CUS', 'Global Data Elements', 'ATTRIBUTE4' FROM dual) d,
       fnd_descr_flex_column_usages u
 WHERE u.descriptive_flexfield_name (+) = d.dff AND u.descriptive_flex_context_code (+) = d.ctx
   AND u.application_column_name (+) = d.col AND u.enabled_flag (+) = 'Y'
 GROUP BY d.ctl ORDER BY 2;

PROMPT >>> 12. Datos: perfil TOPSI (paso13), mapeo RG3685 (paso18), fechas de inicio, TOPxx (paso26)
SELECT 'paso13' paso, 'Sitios con perfil propio con TOPSI' control,
       CASE WHEN COUNT(*) = 0 THEN 'FALTA' WHEN SUM(CASE WHEN x.con_topsi = 0 THEN 1 ELSE 0 END) = 0 THEN 'OK' ELSE 'FALTA' END estado,
       COUNT(*) || ' sitios con perfil / ' || SUM(CASE WHEN x.con_topsi = 0 THEN 1 ELSE 0 END) || ' sin TOPSI' detalle
  FROM (SELECT p.address_id, SUM(CASE WHEN c.tax_category = 'TOPSI' THEN 1 ELSE 0 END) con_topsi
          FROM jl_zz_ar_tx_cus_cls_all p, jl_zz_ar_tx_categ_all c
         WHERE p.org_id = 83 AND c.tax_category_id = p.tax_category_id AND c.org_id = p.org_id
         GROUP BY p.address_id) x
UNION ALL
SELECT 'paso18', 'Mapeo tipo cbte SIRCIP en RG3685', DECODE(COUNT(v.attribute1), 0, 'FALTA', 'OK'),
       COUNT(v.attribute1) || ' de ' || COUNT(*) || ' codigos con tipo SIRCIP'
  FROM fnd_flex_values v, fnd_flex_value_sets s
 WHERE s.flex_value_set_name = 'XX_AP_TIPO_DOC_VENTAS_RG3685' AND v.flex_value_set_id = s.flex_value_set_id
UNION ALL
SELECT 'fechas', 'Fecha inicio SIRCIP (esperado 906 911 916 918 922 923 = 2026/12/01, sin 913)',
       CASE WHEN COUNT(*) = 0 THEN 'FALTA'
            WHEN LISTAGG(t, ' ') WITHIN GROUP (ORDER BY t) = '906 911 916 918 922 923' THEN 'OK'
            ELSE 'REVISAR' END,
       LISTAGG(t || '=' || f, ' ') WITHIN GROUP (ORDER BY t)
  FROM (SELECT tag t, MAX(SUBSTR(attribute2, 1, 10)) f FROM fnd_lookup_values
         WHERE lookup_type = 'JLZZ_STATE_PROVINCE' AND attribute2 IS NOT NULL AND tag LIKE '9__' GROUP BY tag)
UNION ALL
SELECT 'paso26', 'TOPxx de adheridas abiertas en grupos (esperado 0 filas abiertas)',
       DECODE(COUNT(*), 0, 'OK', 'FALTA'),
       LISTAGG(c.tax_category || ' ' || g.tax_code, ', ') WITHIN GROUP (ORDER BY c.tax_category)
  FROM jl_zz_ar_tx_groups_all g, jl_zz_ar_tx_categ_all c
 WHERE g.org_id = 83 AND c.tax_category_id = g.tax_category_id AND c.org_id = g.org_id
   AND c.tax_category IN ('TOPCC', 'TOPLP', 'TOPRN', 'TOPSJ', 'TOPSE', 'TOPTF')
   AND NVL(g.end_date_active, TO_DATE('31/12/4712', 'DD/MM/YYYY')) > TO_DATE('30/11/2026', 'DD/MM/YYYY');

PROMPT >>> 13. Direcciones "S.DEL ESTERO" (paso38) - esperado 0
SELECT 'paso38' paso, 'Direcciones org 83 con S.DEL ESTERO / SANTIANGO' control,
       DECODE(COUNT(DISTINCT hl.location_id), 0, 'OK', 'FALTA') estado, COUNT(DISTINCT hl.location_id) || ' direcciones' detalle
  FROM hz_cust_acct_sites_all s, hz_party_sites ps, hz_locations hl
 WHERE s.org_id = 83 AND ps.party_site_id = s.party_site_id AND hl.location_id = ps.location_id
   AND UPPER(TRIM(hl.province)) IN ('S.DEL ESTERO', 'SANTIANGO DEL ESTERO');

PROMPT >>> 14. Impresion: paquete BOLINF.XX_AR_IMP_FACTURAS_PK (paso35a/35b)
SELECT 'paso35b' paso, 'Leyenda SIRCIP (2 lineas)' control, DECODE(COUNT(*), 2, 'OK', 0, 'FALTA', 'REVISAR') estado, COUNT(*) || ' lineas' detalle
  FROM dba_source WHERE owner = 'BOLINF' AND name = 'XX_AR_IMP_FACTURAS_PK' AND type = 'PACKAGE BODY'
   AND UPPER(text) LIKE '%XX_SIRCIP_PKG.LEYENDA%'
UNION ALL
SELECT 'paso35b', 'Direccion de envio (hzl_ship)', DECODE(COUNT(*), 0, 'FALTA', 'OK'), COUNT(*) || ' lineas'
  FROM dba_source WHERE owner = 'BOLINF' AND name = 'XX_AR_IMP_FACTURAS_PK' AND type = 'PACKAGE BODY'
   AND UPPER(text) LIKE '%HZL_SHIP%'
UNION ALL
SELECT 'paso35b', 'Estado paquete', DECODE(MIN(status), 'VALID', 'OK', 'REVISAR'), MIN(status) || ' ' || TO_CHAR(MAX(last_ddl_time), 'DD/MM/YYYY')
  FROM dba_objects WHERE owner = 'BOLINF' AND object_name = 'XX_AR_IMP_FACTURAS_PK';

PROMPT >>> 15. Impresion: plantillas RTF de XXARXNPX (leyenda ancha + Domicilio de Envio)
SELECT 'plantillas' paso, l.file_name || ' (' || l.language || ')' control,
       CASE WHEN DBMS_LOB.INSTR(l.file_data, UTL_RAW.CAST_TO_RAW('CF_DIRECCION_CLT_SHIP')) > 0
             AND DBMS_LOB.INSTR(l.file_data, UTL_RAW.CAST_TO_RAW('trleft2589')) > 0 THEN 'OK'
            ELSE 'FALTA' END estado,
       'actualizada ' || TO_CHAR(l.last_update_date, 'DD/MM/YYYY') detalle
  FROM xdo_lobs l
 WHERE l.lob_type = 'TEMPLATE_SOURCE' AND l.lob_code = 'XXARXNPX'
 ORDER BY 2;

PROMPT >>> 16. Archivos en el servidor (no se ven desde la base)
SELECT 'servidor' paso, 'XXARXNPX.rdf con formula CF_DIRECCION_CLT_SHIP' control, 'VER SERVIDOR' estado,
       'ls -l $XBOL_TOP/reports/ESA/XXARXNPX.rdf' detalle FROM dual
UNION ALL
SELECT 'servidor', 'XXARXNPR.rdf con Domicilio de Envio', 'VER SERVIDOR', 'ls -l $XBOL_TOP/reports/ESA/XXARXNPR.rdf' FROM dual
UNION ALL
SELECT 'servidor', 'XXARSIRCIPLDR.ctl', 'VER SERVIDOR', 'ls -l $XBOL_TOP/bin/XXARSIRCIPLDR.ctl' FROM dual;

PROMPT >>> 17. Ultimas corridas (loader / padron) y padrones cargados
SELECT 'corrida' paso, p.concurrent_program_name control,
       r.status_code || ' ' || TO_CHAR(r.actual_start_date, 'DD/MM/YY HH24:MI') estado, SUBSTR(r.argument_text, 1, 120) detalle
  FROM fnd_concurrent_requests r, fnd_concurrent_programs p
 WHERE p.concurrent_program_name IN ('XXARSIRCIPLDR', 'XXARSIRCIPPAD')
   AND r.concurrent_program_id = p.concurrent_program_id AND r.program_application_id = p.application_id
   AND r.request_id = (SELECT MAX(r2.request_id) FROM fnd_concurrent_requests r2
                        WHERE r2.concurrent_program_id = p.concurrent_program_id AND r2.program_application_id = p.application_id)
UNION ALL
SELECT 'padron', 'Periodo ' || periodo, 'CARGADO', COUNT(*) || ' CUITs'
  FROM bolinf.xx_sircip_padron GROUP BY periodo;

PROMPT ===== FIN =====
SPOOL OFF
