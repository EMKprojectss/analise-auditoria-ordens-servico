-- ============================================================================
-- 01_schema.sql
-- Modelo Relacional (3FN) - Auditoria e Faturamento de Ordens de Servico
-- Compativel com SQLite 3 e PostgreSQL (ajustes minimos de tipos se necessario)
-- Todos os dados sao 100% ficticios para fins de estudo e portfolio.
-- ============================================================================

DROP TABLE IF EXISTS faturamento_itens;
DROP TABLE IF EXISTS evidencias_auditoria;
DROP TABLE IF EXISTS ordens_servico;
DROP TABLE IF EXISTS colaboradores;
DROP TABLE IF EXISTS unidades_publicas;
DROP TABLE IF EXISTS regionais;

CREATE TABLE regionais (
    id_regional     INTEGER PRIMARY KEY,
    sigla_uf        CHAR(2) NOT NULL UNIQUE,
    nome_regional   VARCHAR(60) NOT NULL,
    gerente_conta   VARCHAR(80) NOT NULL
);

CREATE TABLE unidades_publicas (
    id_unidade      INTEGER PRIMARY KEY,
    id_regional     INTEGER NOT NULL,
    nome_unidade    VARCHAR(100) NOT NULL,
    tipo_unidade    VARCHAR(20) NOT NULL CHECK (tipo_unidade IN ('Hospital', 'Escola')),
    contrato_codigo VARCHAR(20) NOT NULL,
    FOREIGN KEY (id_regional) REFERENCES regionais(id_regional)
);

CREATE TABLE colaboradores (
    id_colaborador  INTEGER PRIMARY KEY,
    id_regional     INTEGER NOT NULL,
    nome            VARCHAR(80) NOT NULL,
    funcao          VARCHAR(40) NOT NULL,
    ativo           INTEGER NOT NULL DEFAULT 1 CHECK (ativo IN (0, 1)),
    FOREIGN KEY (id_regional) REFERENCES regionais(id_regional)
);

CREATE TABLE ordens_servico (
    id_os               INTEGER PRIMARY KEY,
    codigo_os           VARCHAR(20) NOT NULL UNIQUE,
    id_unidade          INTEGER NOT NULL,
    id_colaborador      INTEGER NOT NULL,
    tipo_servico        VARCHAR(50) NOT NULL,
    data_abertura       TEXT NOT NULL,          -- YYYY-MM-DD HH:MM:SS
    data_conclusao      TEXT,                   -- YYYY-MM-DD HH:MM:SS
    sla_horas_meta      INTEGER NOT NULL,
    horas_execucao      REAL,
    status_os           VARCHAR(20) NOT NULL CHECK (status_os IN ('Concluida', 'Em Andamento', 'Pendente Auditoria', 'Rejeitada')),
    valor_unitario      REAL NOT NULL,
    FOREIGN KEY (id_unidade) REFERENCES unidades_publicas(id_unidade),
    FOREIGN KEY (id_colaborador) REFERENCES colaboradores(id_colaborador)
);

CREATE TABLE evidencias_auditoria (
    id_evidencia        INTEGER PRIMARY KEY,
    id_os               INTEGER NOT NULL UNIQUE,
    foto_antes          INTEGER NOT NULL CHECK (foto_antes IN (0, 1)),
    foto_depois         INTEGER NOT NULL CHECK (foto_depois IN (0, 1)),
    gps_validado        INTEGER NOT NULL CHECK (gps_validado IN (0, 1)),
    status_auditoria    VARCHAR(20) NOT NULL CHECK (status_auditoria IN ('Aprovada', 'Pendente', 'Reprovada')),
    motivo_pendencia    VARCHAR(120),
    FOREIGN KEY (id_os) REFERENCES ordens_servico(id_os)
);

CREATE TABLE faturamento_itens (
    id_faturamento      INTEGER PRIMARY KEY,
    id_os               INTEGER NOT NULL UNIQUE,
    competencia         CHAR(7) NOT NULL,       -- YYYY-MM
    valor_faturado      REAL NOT NULL,
    status_faturamento  VARCHAR(20) NOT NULL CHECK (status_faturamento IN ('Aprovado', 'Retido', 'Cancelado')),
    FOREIGN KEY (id_os) REFERENCES ordens_servico(id_os)
);
