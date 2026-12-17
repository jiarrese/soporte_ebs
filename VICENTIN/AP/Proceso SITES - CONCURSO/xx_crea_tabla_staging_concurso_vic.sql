CREATE TABLE bolinf.xx_concurso_vic_sites (
  segment1               VARCHAR2(30)  NOT NULL,
  vendor_name            VARCHAR2(240),
  new_site_code          VARCHAR2(15),
  pay_group_lookup_code  VARCHAR2(25),
  site_primario_usado    VARCHAR2(15),
  estado                 VARCHAR2(10)  DEFAULT 'PENDIENTE',
  vendor_site_id_creado  NUMBER,
  mensaje                VARCHAR2(2000),
  pmt_estado             VARCHAR2(500)
);

CREATE TABLE bolinf.bkp_ap_supplier_sites_all_20261008 AS
SELECT * FROM ap_supplier_sites_all WHERE org_id = 83;
