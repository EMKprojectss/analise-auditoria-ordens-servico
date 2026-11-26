-- ============================================================================
-- 04_star_schema_dw.sql
-- Modelagem Dimensional (Esquema Estrela / Kimball) para BI e OLAP
-- Demonstra carga ETL a partir das tabelas transacionais (OLTP -> OLAP).
-- ============================================================================

DROP TABLE IF EXISTS fato_ordens_servico;
DROP TABLE IF EXISTS dim_tempo;
DROP TABLE IF EXISTS dim_regional;
DROP TABLE IF EXISTS dim_unidade;
DROP TABLE IF EXISTS dim_servico;

CREATE TABLE dim_tempo (
    sk_tempo    INTEGER PRIMARY KEY,   -- YYYYMM
    ano         INTEGER NOT NULL,
    mes         INTEGER NOT NULL,
    competencia CHAR(7) NOT NULL
);

CREATE TABLE dim_regional (
    sk_regional   INTEGER PRIMARY KEY,
    sigla_uf      CHAR(2) NOT NULL,
    nome_regional VARCHAR(60) NOT NULL
);

CREATE TABLE dim_unidade (
    sk_unidade    INTEGER PRIMARY KEY,
    nome_unidade  VARCHAR(100) NOT NULL,
    tipo_unidade  VARCHAR(20) NOT NULL
);

CREATE TABLE dim_servico (
    sk_servico    INTEGER PRIMARY KEY,
    tipo_servico  VARCHAR(50) NOT NULL UNIQUE
);

CREATE TABLE fato_ordens_servico (
    id_os              INTEGER PRIMARY KEY,
    sk_tempo           INTEGER NOT NULL,
    sk_regional        INTEGER NOT NULL,
    sk_unidade         INTEGER NOT NULL,
    sk_servico         INTEGER NOT NULL,
    horas_execucao     REAL,
    sla_atendido       INTEGER NOT NULL, -- 1 = Sim, 0 = Nao
    auditoria_aprovada INTEGER NOT NULL, -- 1 = Sim, 0 = Nao
    valor_aprovado     REAL NOT NULL,
    valor_em_risco     REAL NOT NULL,
    FOREIGN KEY (sk_tempo)    REFERENCES dim_tempo(sk_tempo),
    FOREIGN KEY (sk_regional) REFERENCES dim_regional(sk_regional),
    FOREIGN KEY (sk_unidade)  REFERENCES dim_unidade(sk_unidade),
    FOREIGN KEY (sk_servico)  REFERENCES dim_servico(sk_servico)
);

-- Carga ETL simplificada (OLTP -> Star Schema)
INSERT INTO dim_tempo (sk_tempo, ano, mes, competencia)
SELECT DISTINCT
    CAST(REPLACE(competencia, '-', '') AS INTEGER),
    CAST(SUBSTR(competencia, 1, 4) AS INTEGER),
    CAST(SUBSTR(competencia, 6, 2) AS INTEGER),
    competencia
FROM faturamento_itens;

INSERT INTO dim_regional (sk_regional, sigla_uf, nome_regional)
SELECT id_regional, sigla_uf, nome_regional FROM regionais;

INSERT INTO dim_unidade (sk_unidade, nome_unidade, tipo_unidade)
SELECT id_unidade, nome_unidade, tipo_unidade FROM unidades_publicas;

INSERT INTO dim_servico (sk_servico, tipo_servico)
SELECT ROW_NUMBER() OVER (ORDER BY tipo_servico), tipo_servico
FROM (SELECT DISTINCT tipo_servico FROM ordens_servico);

INSERT INTO fato_ordens_servico (
    id_os, sk_tempo, sk_regional, sk_unidade, sk_servico,
    horas_execucao, sla_atendido, auditoria_aprovada, valor_aprovado, valor_em_risco
)
SELECT
    os.id_os,
    CAST(REPLACE(f.competencia, '-', '') AS INTEGER) AS sk_tempo,
    u.id_regional                                    AS sk_regional,
    u.id_unidade                                     AS sk_unidade,
    ds.sk_servico                                    AS sk_servico,
    os.horas_execucao,
    CASE WHEN os.horas_execucao <= os.sla_horas_meta THEN 1 ELSE 0 END AS sla_atendido,
    CASE WHEN e.status_auditoria = 'Aprovada' THEN 1 ELSE 0 END        AS auditoria_aprovada,
    CASE WHEN f.status_faturamento = 'Aprovado' THEN f.valor_faturado ELSE 0 END AS valor_aprovado,
    CASE WHEN f.status_faturamento <> 'Aprovado' THEN f.valor_faturado ELSE 0 END AS valor_em_risco
FROM ordens_servico os
JOIN unidades_publicas u    ON u.id_unidade = os.id_unidade
JOIN evidencias_auditoria e ON e.id_os = os.id_os
JOIN faturamento_itens f    ON f.id_os = os.id_os
JOIN dim_servico ds         ON ds.tipo_servico = os.tipo_servico;

-- Consulta OLAP no Star Schema: Faturamento Aprovado vs Risco por Tipo de Servico e Tipo de Unidade
SELECT
    ds.tipo_servico,
    du.tipo_unidade,
    COUNT(ft.id_os)                                             AS qtd_os,
    ROUND(100.0 * AVG(ft.sla_atendido), 1)                      AS pct_sla,
    ROUND(100.0 * AVG(ft.auditoria_aprovada), 1)                AS pct_auditoria_ok,
    ROUND(SUM(ft.valor_aprovado), 2)                            AS valor_aprovado_brl,
    ROUND(SUM(ft.valor_em_risco), 2)                            AS valor_em_risco_brl
FROM fato_ordens_servico ft
JOIN dim_servico ds ON ds.sk_servico = ft.sk_servico
JOIN dim_unidade du ON du.sk_unidade = ft.sk_unidade
GROUP BY ds.tipo_servico, du.tipo_unidade
ORDER BY valor_aprovado_brl DESC;
