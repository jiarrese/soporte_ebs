/* =====================================================================
   *** VERSION PROD (carpeta sql\PROD) - salida en salidas\PROD - archivo: 01_objetos.sql ***
   SIRCIP - Vicentin (org 83) - PASO 1: Objetos de base (BOLINF)
   Orden:  paso1 objetos -> paso2 tags provincias -> paso3 paquete
           -> paso4 concurrentes -> paso5 carga padron prueba -> paso6 validacion setup
   Correr con F5 en TOAD, primero en TAAA1I. Salida:
   D:\soporte_ebs\VICENTIN\AR\SIRCIP\salidas\PROD\sircip_paso1_objetos.txt
   Re-ejecutable: los CREATE TABLE fallan si ya existen (sin efecto).
   *** PROD: cambiar la ruta del directorio XX_SIRCIP_IN (bloque 5) a
       /interface/i_aaaa/PAAA1I/incoming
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
SPOOL D:\soporte_ebs\VICENTIN\AR\SIRCIP\salidas\PROD\sircip_paso1_objetos.txt

PROMPT >>> 1. Tabla de alicuotas (letra -> %), con vigencia
CREATE TABLE bolinf.xx_sircip_alicuotas (
    letra          VARCHAR2(1)  NOT NULL,
    porcentaje     NUMBER(5,2)  NOT NULL,
    fecha_desde    DATE         NOT NULL,
    fecha_hasta    DATE,
    creation_date  DATE         DEFAULT SYSDATE NOT NULL,
    created_by     NUMBER       DEFAULT 6545 NOT NULL,
    CONSTRAINT xx_sircip_alicuotas_pk PRIMARY KEY (letra, fecha_desde)
);

PROMPT >>> 2. Carga de alicuotas COMARB (vigentes desde 01/11/2026, primer padron)
INSERT INTO bolinf.xx_sircip_alicuotas (letra, porcentaje, fecha_desde)
SELECT letra, pct, TO_DATE('01/11/2026','DD/MM/YYYY') FROM (
          SELECT 'A' letra, 0.00 pct FROM dual
UNION ALL SELECT 'B', 0.01 FROM dual
UNION ALL SELECT 'C', 0.05 FROM dual
UNION ALL SELECT 'D', 0.10 FROM dual
UNION ALL SELECT 'E', 0.20 FROM dual
UNION ALL SELECT 'F', 0.30 FROM dual
UNION ALL SELECT 'G', 0.40 FROM dual
UNION ALL SELECT 'H', 0.50 FROM dual
UNION ALL SELECT 'I', 0.60 FROM dual
UNION ALL SELECT 'J', 0.70 FROM dual
UNION ALL SELECT 'K', 0.80 FROM dual
UNION ALL SELECT 'L', 1.00 FROM dual
UNION ALL SELECT 'M', 1.20 FROM dual
UNION ALL SELECT 'N', 1.40 FROM dual
UNION ALL SELECT 'O', 1.50 FROM dual
UNION ALL SELECT 'P', 1.60 FROM dual
UNION ALL SELECT 'Q', 1.80 FROM dual
UNION ALL SELECT 'R', 2.00 FROM dual
UNION ALL SELECT 'S', 2.50 FROM dual
UNION ALL SELECT 'T', 3.00 FROM dual
UNION ALL SELECT 'U', 3.50 FROM dual
UNION ALL SELECT 'V', 4.00 FROM dual
UNION ALL SELECT 'W', 4.50 FROM dual
UNION ALL SELECT 'X', 5.00 FROM dual)
WHERE NOT EXISTS (SELECT 1 FROM bolinf.xx_sircip_alicuotas);
COMMIT;

PROMPT >>> 3. Tabla padron mensual historico (diseno COMARB, 7 campos)
CREATE TABLE bolinf.xx_sircip_padron (
    periodo            VARCHAR2(6)   NOT NULL,   -- campo 1 aaaamm
    cuit               VARCHAR2(11)  NOT NULL,   -- campo 2
    razon_social       VARCHAR2(200),            -- campo 3
    jurisdiccion_sede  VARCHAR2(3),              -- campo 4
    crc                NUMBER(2)     NOT NULL,   -- campo 5 (va en DDJJ campo 2)
    letra              VARCHAR2(1)   NOT NULL,   -- campo 6
    campo7             VARCHAR2(25)  NOT NULL,   -- campo 7 (estado x jurisdiccion)
    archivo            VARCHAR2(240),
    request_id         NUMBER,
    creation_date      DATE          DEFAULT SYSDATE NOT NULL,
    created_by         NUMBER        DEFAULT -1 NOT NULL,
    CONSTRAINT xx_sircip_padron_pk PRIMARY KEY (periodo, cuit)
);

PROMPT >>> 4. Tabla de log de procesos (padron y DDJJ)
CREATE TABLE bolinf.xx_sircip_log (
    log_id           NUMBER         NOT NULL,
    request_id       NUMBER,
    proceso          VARCHAR2(10),    -- CARGA / PADRON / DDJJ
    nivel            VARCHAR2(10),    -- INFO / WARN / ERROR
    accion           VARCHAR2(30),
    periodo          VARCHAR2(6),
    cuit             VARCHAR2(11),
    cust_account_id  NUMBER,
    address_id       NUMBER,
    jurisdiccion     VARCHAR2(3),
    tax_code         VARCHAR2(50),
    customer_trx_id  NUMBER,
    mensaje          VARCHAR2(4000),
    creation_date    DATE DEFAULT SYSDATE NOT NULL,
    CONSTRAINT xx_sircip_log_pk PRIMARY KEY (log_id)
);
CREATE INDEX bolinf.xx_sircip_log_n1 ON bolinf.xx_sircip_log (request_id);
CREATE SEQUENCE bolinf.xx_sircip_log_s START WITH 1 INCREMENT BY 1 CACHE 100;

PROMPT >>> 5. Vista padron con % resuelto
CREATE OR REPLACE VIEW bolinf.xx_sircip_padron_v AS
SELECT p.periodo, p.cuit, p.razon_social, p.jurisdiccion_sede, p.crc, p.letra,
       a.porcentaje, p.campo7, p.archivo, p.request_id, p.creation_date
  FROM bolinf.xx_sircip_padron p, bolinf.xx_sircip_alicuotas a
 WHERE a.letra (+) = p.letra
   AND TO_DATE(p.periodo || '01', 'YYYYMMDD') >= a.fecha_desde (+)
   AND TO_DATE(p.periodo || '01', 'YYYYMMDD') <= NVL(a.fecha_hasta (+), TO_DATE('31/12/4712','DD/MM/YYYY'));

PROMPT >>> 6. Directorio de lectura del archivo de padron (TEST). PROD: /interface/i_aaaa/PAAA1I/incoming
CREATE OR REPLACE DIRECTORY xx_sircip_in AS '/interface/j_aaaa/PAAA1I/incoming';
GRANT READ ON DIRECTORY xx_sircip_in TO apps;

PROMPT >>> 7. Grants y sinonimos en APPS
GRANT ALL ON bolinf.xx_sircip_alicuotas TO apps;
GRANT ALL ON bolinf.xx_sircip_padron TO apps;
GRANT ALL ON bolinf.xx_sircip_log TO apps;
GRANT SELECT ON bolinf.xx_sircip_log_s TO apps;
GRANT SELECT ON bolinf.xx_sircip_padron_v TO apps;
CREATE OR REPLACE SYNONYM apps.xx_sircip_alicuotas FOR bolinf.xx_sircip_alicuotas;
CREATE OR REPLACE SYNONYM apps.xx_sircip_padron FOR bolinf.xx_sircip_padron;
CREATE OR REPLACE SYNONYM apps.xx_sircip_log FOR bolinf.xx_sircip_log;
CREATE OR REPLACE SYNONYM apps.xx_sircip_log_s FOR bolinf.xx_sircip_log_s;
CREATE OR REPLACE SYNONYM apps.xx_sircip_padron_v FOR bolinf.xx_sircip_padron_v;

PROMPT >>> 8. Validacion: objetos creados
SELECT owner, object_name, object_type, status
  FROM dba_objects
 WHERE object_name LIKE 'XX_SIRCIP%'
 ORDER BY owner, object_name, object_type;

PROMPT >>> 9. Validacion: alicuotas (deben ser 24, A=0.00 ... X=5.00)
SELECT letra, porcentaje, fecha_desde, fecha_hasta FROM bolinf.xx_sircip_alicuotas ORDER BY letra;

PROMPT >>> 10. Validacion: directorio
SELECT directory_name, directory_path FROM dba_directories WHERE directory_name = 'XX_SIRCIP_IN';

PROMPT ===== FIN =====
SPOOL OFF
