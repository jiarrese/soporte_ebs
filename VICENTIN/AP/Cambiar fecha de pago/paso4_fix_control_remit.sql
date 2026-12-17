-- PASO 4 - Fix XX_AP_REMIT_BANK_VALIDAT_PK: l_stmt_str VARCHAR2(4000) -> VARCHAR2(32767). Correr con F5 (primero TAAA1I, despues PAAA1I).
-- Rollback: recompilar el body desde BOLINF.BKP_XX_AP_REMIT_BANK_20261127 (fuente original).
SET ECHO OFF
SET FEEDBACK OFF
SET VERIFY OFF
SET DEFINE OFF
SET TIMING OFF
SET SQLBLANKLINES ON
SET TRIMSPOOL ON
SET LINESIZE 400
SET PAGESIZE 50000
WHENEVER SQLERROR CONTINUE
SPOOL "D:\soporte_ebs\VICENTIN\AP\Cambiar fecha de pago\salidas\paso4_fix_control_remit.txt"

PROMPT >>> 1. Backup fuente original en BOLINF.BKP_XX_AP_REMIT_BANK_20261127
CREATE TABLE bolinf.bkp_xx_ap_remit_bank_20261127 AS
SELECT owner, name, type, line, text FROM all_source
 WHERE owner = 'BOLINF' AND name = 'XX_AP_REMIT_BANK_VALIDAT_PK';
SELECT type, COUNT(*) lineas FROM bolinf.bkp_xx_ap_remit_bank_20261127 GROUP BY type;

PROMPT >>> 2. CREATE OR REPLACE PACKAGE BODY
CREATE OR REPLACE PACKAGE BODY bolinf.xx_ap_remit_bank_validat_pk AS
/* $Header: 1.0 03/02/2014 $ */

/*=========================================================================+
|                                                                          |
| Public Procedure                                                         |
|    indent                                                                |
|                                                                          |
| Description                                                              |
|    Procedimiento privado que indenta.                                    |
|                                                                          |
| Parameters                                                               |
|                                                                          |
+=========================================================================*/
PROCEDURE control_remit(p_in_cond             IN  VARCHAR2
                       ,x_valid               OUT VARCHAR2
                       ,x_status              OUT VARCHAR2
                       ,x_errmsg              OUT VARCHAR2
                       )
IS
  l_temp_site       VARCHAR2(25);
  l_temp_bank_acc   NUMBER;
  l_temp_remit      NUMBER;
  l_first_rec       VARCHAR2(1):= 'Y';

  TYPE cur_resp_typ IS RECORD(pay_group_lookup_code     VARCHAR2(25),
                              external_bank_account_id  NUMBER
                             );
  TYPE ref_cur_type  IS REF CURSOR;
  l_ref_cursor       ref_cur_type;
  l_stmt_str         VARCHAR2(32767);  -- antes VARCHAR2(4000): ORA-06502 con muchas facturas seleccionadas en XXAPLIPA
  l_in_cond          VARCHAR2(2000);
  l_cur_resp         cur_resp_typ;
  TYPE cur_resp_typ2 IS RECORD(pay_group_lookup_code     VARCHAR2(25),
                              remit_to_supplier_id  NUMBER
                             );
  l_cur_resp2        cur_resp_typ2;

BEGIN

    x_valid := 'Y';

        -- Validacion de external_bank_account_id
        l_stmt_str :=
        'SELECT DISTINCT ai.pay_group_lookup_code, aps.external_bank_account_id
        FROM ap_invoices_all         ai,
             ap_payment_schedules    aps
        WHERE ai.invoice_id IN ' || p_in_cond
        || ' AND ai.invoice_id = aps.invoice_id
        AND aps.amount_remaining <> 0
        AND ai.pay_group_lookup_code <> ''PROD-CORREDOR''
        ORDER BY ai.pay_group_lookup_code'
        ;

        l_first_rec := 'Y';
        OPEN l_ref_cursor FOR l_stmt_str;
        LOOP
          FETCH l_ref_cursor INTO l_cur_resp;
          EXIT WHEN l_ref_cursor%NOTFOUND;
          IF l_first_rec = 'Y' THEN
            l_temp_site     := Nvl(l_cur_resp.pay_group_lookup_code, 'NULO');
            l_temp_bank_acc := Nvl(l_cur_resp.external_bank_account_id, 999999999999999);
            l_first_rec     := 'N';
          ELSE
            IF l_temp_site = Nvl(l_cur_resp.pay_group_lookup_code, 'NULO') THEN
              IF l_temp_bank_acc <> Nvl(l_cur_resp.external_bank_account_id, 999999999999999) THEN
                x_errmsg := 'DISTINTAS CTAS. BANCARIAS EN PAGOS PROGRAMADOS.';
                x_valid := 'N';
                exit;
              END IF;
            ELSE
              l_temp_site := Nvl(l_cur_resp.pay_group_lookup_code, 'NULO');
            END IF;
          END IF;
        END LOOP;
        CLOSE l_ref_cursor;

        --Validacion de remit_to_supplier_id
        l_stmt_str :=
        'SELECT DISTINCT ai.pay_group_lookup_code, aps.remit_to_supplier_id
         FROM ap_invoices_all         ai,
              ap_payment_schedules    aps
         WHERE ai.invoice_id IN ' || p_in_cond
         || ' AND ai.invoice_id = aps.invoice_id
         AND aps.amount_remaining <> 0
         AND ai.pay_group_lookup_code <> ''PROD-CORREDOR''
         ORDER BY ai.pay_group_lookup_code'
         ;

        l_first_rec := 'Y';
        OPEN l_ref_cursor FOR l_stmt_str;
        LOOP
          FETCH l_ref_cursor INTO l_cur_resp2;
          EXIT WHEN l_ref_cursor%NOTFOUND;
          IF l_first_rec = 'Y' THEN
            l_temp_site     := Nvl(l_cur_resp2.pay_group_lookup_code, 'NULO');
            l_temp_remit    := Nvl(l_cur_resp2.remit_to_supplier_id, 999999999999999);
            l_first_rec     := 'N';
          ELSE
            IF l_temp_site = Nvl(l_cur_resp2.pay_group_lookup_code, 'NULO') THEN
              IF l_temp_remit <> Nvl(l_cur_resp2.remit_to_supplier_id, 999999999999999) THEN
                x_errmsg := 'DISTINTOS CAMPOS PROVEEDOR REMITOS EN PAGOS PROGRAMADOS.';
                x_valid := 'N';
                exit;
              END IF;
            ELSE
              l_temp_site := Nvl(l_cur_resp2.pay_group_lookup_code, 'NULO');
            END IF;
          END IF;
        END LOOP;
        CLOSE l_ref_cursor;

      x_status := 'S';
EXCEPTION
    WHEN OTHERS THEN
      x_status := 'F';
      x_errmsg := 'Error inesperado al efectuar control de remito y cuenta bancaria.';

END control_remit;

END XX_AP_REMIT_BANK_VALIDAT_PK;
/

PROMPT >>> 3. Errores de compilacion
SELECT line, position, text FROM all_errors
 WHERE owner = 'BOLINF' AND name = 'XX_AP_REMIT_BANK_VALIDAT_PK' ORDER BY sequence;

PROMPT >>> 4. Estado
SELECT object_type, status, last_ddl_time FROM all_objects
 WHERE owner = 'BOLINF' AND object_name = 'XX_AP_REMIT_BANK_VALIDAT_PK';

PROMPT >>> 5. Linea modificada
SELECT line, text FROM all_source
 WHERE owner = 'BOLINF' AND name = 'XX_AP_REMIT_BANK_VALIDAT_PK' AND type = 'PACKAGE BODY'
   AND UPPER(text) LIKE '%L_STMT_STR%VARCHAR2%';

PROMPT >>> 6. Prueba con las 476 facturas del Excel (debe dar STATUS = S)
SET SERVEROUTPUT ON SIZE UNLIMITED
DECLARE
  l_in VARCHAR2(31000);
  l_v  VARCHAR2(1);
  l_s  VARCHAR2(1);
  l_e  VARCHAR2(2000);
BEGIN
  FOR r IN (SELECT ai.invoice_id
              FROM ap_invoices_all ai, bolinf.xx_ap_cambio_vto_20261127 s
             WHERE ai.org_id = 83 AND ai.invoice_num = s.invoice_num
               AND ai.cancelled_date IS NULL) LOOP
    l_in := l_in || CASE WHEN l_in IS NULL THEN '(' ELSE ',' END || r.invoice_id;
  END LOOP;
  l_in := l_in || ')';
  bolinf.xx_ap_remit_bank_validat_pk.control_remit(l_in, l_v, l_s, l_e);
  DBMS_OUTPUT.PUT_LINE('LARGO=' || LENGTH(l_in) || ' STATUS=' || l_s || ' VALID=' || l_v || ' MSG=' || l_e);
END;
/

PROMPT ===== FIN =====
SPOOL OFF
