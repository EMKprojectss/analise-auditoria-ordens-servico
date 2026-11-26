-- ============================================================================
-- 02_seed.sql
-- Massa de dados 100% ficticia representando operacao em 5 regionais
-- (DF, SP, RJ, TO, RR) com hospitais e escolas publicas.
-- ============================================================================

INSERT INTO regionais (id_regional, sigla_uf, nome_regional, gerente_conta) VALUES
(1, 'DF', 'Regional Centro-Oeste (DF)', 'Carla Mendes'),
(2, 'SP', 'Regional Sudeste I (SP)',    'Ricardo Almeida'),
(3, 'RJ', 'Regional Sudeste II (RJ)',   'Fernanda Costa'),
(4, 'TO', 'Regional Norte I (TO)',      'Marcos Teixeira'),
(5, 'RR', 'Regional Norte II (RR)',     'Juliana Rocha');

INSERT INTO unidades_publicas (id_unidade, id_regional, nome_unidade, tipo_unidade, contrato_codigo) VALUES
(1, 1, 'Hospital Regional Norte - DF',       'Hospital', 'CT-2025-DF01'),
(2, 1, 'Escola Classe 14 - Asa Norte',       'Escola',   'CT-2025-DF02'),
(3, 2, 'Hospital Estadual Zona Leste - SP',  'Hospital', 'CT-2025-SP01'),
(4, 2, 'Escola Estadual Vila Mariana - SP',  'Escola',   'CT-2025-SP02'),
(5, 3, 'Hospital Municipal Centro - RJ',     'Hospital', 'CT-2025-RJ01'),
(6, 3, 'Escola Municipal Tijuca - RJ',       'Escola',   'CT-2025-RJ02'),
(7, 4, 'Hospital Geral de Palmas - TO',      'Hospital', 'CT-2025-TO01'),
(8, 4, 'Escola Estadual Plano Diretor - TO', 'Escola',   'CT-2025-TO02'),
(9, 5, 'Hospital Geral de Roraima - RR',     'Hospital', 'CT-2025-RR01'),
(10, 5, 'Escola Estadual Boa Vista - RR',    'Escola',   'CT-2025-RR02');

INSERT INTO colaboradores (id_colaborador, id_regional, nome, funcao, ativo) VALUES
(1, 1, 'Lucas Pereira',   'Tecnico de Campo', 1),
(2, 1, 'Amanda Silva',    'Tecnico de Campo', 1),
(3, 2, 'Diego Santos',    'Tecnico de Campo', 1),
(4, 2, 'Beatriz Lima',    'Supervisor Local', 1),
(5, 3, 'Rafael Oliveira', 'Tecnico de Campo', 1),
(6, 3, 'Camila Souza',    'Tecnico de Campo', 1),
(7, 4, 'Thiago Ferreira', 'Tecnico de Campo', 1),
(8, 5, 'Patricia Gomes',  'Tecnico de Campo', 1);

INSERT INTO ordens_servico (
    id_os, codigo_os, id_unidade, id_colaborador, tipo_servico,
    data_abertura, data_conclusao, sla_horas_meta, horas_execucao, status_os, valor_unitario
) VALUES
-- DF
(1,  'OS-2026-0001', 1, 1, 'Higienizacao Critica',   '2026-01-05 08:00:00', '2026-01-05 11:30:00', 4,  3.5,  'Concluida',          1200.00),
(2,  'OS-2026-0002', 1, 2, 'Manutencao Preventiva',  '2026-01-08 09:00:00', '2026-01-08 15:00:00', 8,  6.0,  'Concluida',          1850.00),
(3,  'OS-2026-0003', 2, 1, 'Limpeza Geral',          '2026-01-12 07:30:00', '2026-01-12 13:00:00', 6,  5.5,  'Pendente Auditoria',  950.00),
(4,  'OS-2026-0004', 2, 2, 'Manutencao Corretiva',   '2026-02-03 10:00:00', '2026-02-03 18:30:00', 6,  8.5,  'Concluida',          1400.00),
-- SP
(5,  'OS-2026-0005', 3, 3, 'Higienizacao Critica',   '2026-01-06 06:00:00', '2026-01-06 09:30:00', 4,  3.5,  'Concluida',          1350.00),
(6,  'OS-2026-0006', 3, 4, 'Manutencao Corretiva',   '2026-01-14 08:00:00', '2026-01-14 16:00:00', 6,  8.0,  'Pendente Auditoria', 1600.00),
(7,  'OS-2026-0007', 4, 3, 'Limpeza Geral',          '2026-02-02 07:00:00', '2026-02-02 11:00:00', 6,  4.0,  'Concluida',          1050.00),
(8,  'OS-2026-0008', 3, 4, 'Higienizacao Critica',   '2026-02-10 08:00:00', '2026-02-10 11:00:00', 4,  3.0,  'Concluida',          1350.00),
-- RJ
(9,  'OS-2026-0009', 5, 5, 'Higienizacao Critica',   '2026-01-07 08:00:00', '2026-01-07 13:30:00', 4,  5.5,  'Pendente Auditoria', 1300.00),
(10, 'OS-2026-0010', 5, 6, 'Manutencao Preventiva',  '2026-01-19 09:00:00', '2026-01-19 15:30:00', 8,  6.5,  'Concluida',          1750.00),
(11, 'OS-2026-0011', 6, 5, 'Limpeza Geral',          '2026-02-05 07:00:00', '2026-02-05 14:30:00', 6,  7.5,  'Rejeitada',           980.00),
(12, 'OS-2026-0012', 6, 6, 'Manutencao Corretiva',   '2026-02-14 08:00:00', '2026-02-14 13:00:00', 6,  5.0,  'Concluida',          1450.00),
-- TO
(13, 'OS-2026-0013', 7, 7, 'Higienizacao Critica',   '2026-01-10 07:00:00', '2026-01-10 10:30:00', 4,  3.5,  'Concluida',          1150.00),
(14, 'OS-2026-0014', 8, 7, 'Limpeza Geral',          '2026-01-22 08:00:00', '2026-01-22 15:30:00', 6,  7.5,  'Pendente Auditoria',  890.00),
(15, 'OS-2026-0015', 7, 7, 'Manutencao Preventiva',  '2026-02-11 08:00:00', '2026-02-11 14:00:00', 8,  6.0,  'Concluida',          1650.00),
-- RR
(16, 'OS-2026-0016', 9, 8, 'Higienizacao Critica',   '2026-01-11 08:00:00', '2026-01-11 11:45:00', 4,  3.75, 'Concluida',          1180.00),
(17, 'OS-2026-0017', 9, 8, 'Manutencao Corretiva',   '2026-01-25 09:00:00', '2026-01-25 17:00:00', 6,  8.0,  'Rejeitada',          1380.00),
(18, 'OS-2026-0018', 10, 8, 'Limpeza Geral',         '2026-02-15 07:30:00', '2026-02-15 12:30:00', 6,  5.0,  'Concluida',           920.00);

INSERT INTO evidencias_auditoria (
    id_evidencia, id_os, foto_antes, foto_depois, gps_validado, status_auditoria, motivo_pendencia
) VALUES
(1,  1,  1, 1, 1, 'Aprovada',  NULL),
(2,  2,  1, 1, 1, 'Aprovada',  NULL),
(3,  3,  1, 0, 1, 'Pendente',  'Ausencia de foto de conclusao (depois)'),
(4,  4,  1, 1, 1, 'Aprovada',  NULL),
(5,  5,  1, 1, 1, 'Aprovada',  NULL),
(6,  6,  1, 1, 0, 'Pendente',  'Coordenada GPS fora do perimetro da unidade'),
(7,  7,  1, 1, 1, 'Aprovada',  NULL),
(8,  8,  1, 1, 1, 'Aprovada',  NULL),
(9,  9,  0, 1, 1, 'Pendente',  'Ausencia de foto inicial (antes)'),
(10, 10, 1, 1, 1, 'Aprovada',  NULL),
(11, 11, 0, 0, 0, 'Reprovada', 'Sem evidencias fotograficas e sem check-in GPS'),
(12, 12, 1, 1, 1, 'Aprovada',  NULL),
(13, 13, 1, 1, 1, 'Aprovada',  NULL),
(14, 14, 1, 0, 1, 'Pendente',  'Ausencia de foto de conclusao (depois)'),
(15, 15, 1, 1, 1, 'Aprovada',  NULL),
(16, 16, 1, 1, 1, 'Aprovada',  NULL),
(17, 17, 1, 0, 0, 'Reprovada', 'GPS divergente e ausencia de foto final'),
(18, 18, 1, 1, 1, 'Aprovada',  NULL);

INSERT INTO faturamento_itens (id_faturamento, id_os, competencia, valor_faturado, status_faturamento) VALUES
(1,  1,  '2026-01', 1200.00, 'Aprovado'),
(2,  2,  '2026-01', 1850.00, 'Aprovado'),
(3,  3,  '2026-01',  950.00, 'Retido'),
(4,  4,  '2026-02', 1400.00, 'Aprovado'),
(5,  5,  '2026-01', 1350.00, 'Aprovado'),
(6,  6,  '2026-01', 1600.00, 'Retido'),
(7,  7,  '2026-02', 1050.00, 'Aprovado'),
(8,  8,  '2026-02', 1350.00, 'Aprovado'),
(9,  9,  '2026-01', 1300.00, 'Retido'),
(10, 10, '2026-01', 1750.00, 'Aprovado'),
(11, 11, '2026-02',  980.00, 'Cancelado'),
(12, 12, '2026-02', 1450.00, 'Aprovado'),
(13, 13, '2026-01', 1150.00, 'Aprovado'),
(14, 14, '2026-01',  890.00, 'Retido'),
(15, 15, '2026-02', 1650.00, 'Aprovado'),
(16, 16, '2026-01', 1180.00, 'Aprovado'),
(17, 17, '2026-01', 1380.00, 'Cancelado'),
(18, 18, '2026-02',  920.00, 'Aprovado');
