-- ============================================================================
-- 03_queries_analiticas.sql
-- Consultas analiticas de negocio: SLA, Auditoria de Evidencias e Faturamento
-- ============================================================================

-- Q1: Painel Executivo por Regional (Volume de OS, Cumprimento de SLA e Faturamento)
SELECT
    r.sigla_uf                                                                  AS regional,
    COUNT(os.id_os)                                                             AS total_os,
    SUM(CASE WHEN os.horas_execucao <= os.sla_horas_meta THEN 1 ELSE 0 END)     AS os_dentro_sla,
    ROUND(
        100.0 * SUM(CASE WHEN os.horas_execucao <= os.sla_horas_meta THEN 1 ELSE 0 END)
        / COUNT(os.id_os), 1
    )                                                                           AS pct_sla,
    ROUND(SUM(CASE WHEN f.status_faturamento = 'Aprovado'  THEN f.valor_faturado ELSE 0 END), 2) AS faturamento_aprovado,
    ROUND(SUM(CASE WHEN f.status_faturamento = 'Retido'    THEN f.valor_faturado ELSE 0 END), 2) AS faturamento_retido,
    ROUND(SUM(CASE WHEN f.status_faturamento = 'Cancelado' THEN f.valor_faturado ELSE 0 END), 2) AS perda_reprovacao
FROM regionais r
JOIN unidades_publicas u  ON u.id_regional = r.id_regional
JOIN ordens_servico os    ON os.id_unidade = u.id_unidade
JOIN faturamento_itens f  ON f.id_os = os.id_os
GROUP BY r.sigla_uf
ORDER BY faturamento_aprovado DESC;

-- Q2: Taxa de Conformidade de Auditoria e Impacto Financeiro por Motivo de Pendencia
SELECT
    COALESCE(e.motivo_pendencia, 'Conforme (Sem Pendencias)') AS diagnostico_auditoria,
    e.status_auditoria,
    COUNT(os.id_os)                                           AS qtd_os,
    ROUND(SUM(f.valor_faturado), 2)                           AS valor_total_brl
FROM evidencias_auditoria e
JOIN ordens_servico os   ON os.id_os = e.id_os
JOIN faturamento_itens f ON f.id_os = os.id_os
GROUP BY diagnostico_auditoria, e.status_auditoria
ORDER BY valor_total_brl DESC;

-- Q3: Comparativo Hospitais vs Escolas (SLA e Valor Medio por OS)
SELECT
    u.tipo_unidade,
    COUNT(os.id_os)                                                             AS total_os,
    ROUND(AVG(os.horas_execucao), 2)                                            AS media_horas_execucao,
    ROUND(
        100.0 * SUM(CASE WHEN os.horas_execucao <= os.sla_horas_meta THEN 1 ELSE 0 END)
        / COUNT(os.id_os), 1
    )                                                                           AS pct_sla,
    ROUND(AVG(os.valor_unitario), 2)                                            AS ticket_medio_os
FROM unidades_publicas u
JOIN ordens_servico os ON os.id_unidade = u.id_unidade
GROUP BY u.tipo_unidade;

-- Q4: Evolucao Mensal de Faturamento (Aprovado vs Retido vs Cancelado)
SELECT
    f.competencia,
    COUNT(f.id_os)                                                                               AS qtd_os,
    ROUND(SUM(CASE WHEN f.status_faturamento = 'Aprovado'  THEN f.valor_faturado ELSE 0 END), 2) AS aprovado_brl,
    ROUND(SUM(CASE WHEN f.status_faturamento = 'Retido'    THEN f.valor_faturado ELSE 0 END), 2) AS retido_brl,
    ROUND(SUM(CASE WHEN f.status_faturamento = 'Cancelado' THEN f.valor_faturado ELSE 0 END), 2) AS cancelado_brl
FROM faturamento_itens f
GROUP BY f.competencia
ORDER BY f.competencia;

-- Q5: Auditoria Detalhada - OS Retidas ou Reprovadas (Fila de Acao Corretiva)
SELECT
    os.codigo_os,
    r.sigla_uf        AS uf,
    u.nome_unidade,
    c.nome            AS colaborador,
    e.status_auditoria,
    e.motivo_pendencia,
    f.valor_faturado  AS valor_em_risco
FROM ordens_servico os
JOIN unidades_publicas u     ON u.id_unidade = os.id_unidade
JOIN regionais r             ON r.id_regional = u.id_regional
JOIN colaboradores c         ON c.id_colaborador = os.id_colaborador
JOIN evidencias_auditoria e  ON e.id_os = os.id_os
JOIN faturamento_itens f     ON f.id_os = os.id_os
WHERE e.status_auditoria <> 'Aprovada'
ORDER BY f.valor_faturado DESC;
