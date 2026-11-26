# Análise e Auditoria de Ordens de Serviço em Contratos Públicos (SQL + Modelagem Dimensional)

**Autor:** Bruno Emerick — Analista de TI | Negócios, Processos, Governança e Dados  
**Tecnologias:** SQL (ANSI / SQLite / PostgreSQL), Modelagem Relacional (3FN), Modelagem Dimensional (Star Schema / Kimball), Node.js (`node:sqlite` nativo para validação)  
**Nota:** Todos os registros, contratos, nomes e valores presentes neste repositório são **100% fictícios**, criados exclusivamente para fins de estudo e portfólio.

---

## Problema de Negócio

Em operações de serviços prestados a órgãos públicos (hospitais e escolas) espalhados por diferentes regionais, o faturamento mensal depende da comprovação de cada Ordem de Serviço (OS) por meio de **geolocalização validada** e **evidências fotográficas (antes e depois)**.

Este projeto modela o banco de dados transacional (OLTP), cria consultas analíticas de negócio e implementa uma camada dimensional (**Star Schema**) para responder a perguntas críticas de gestão:
1. Qual o percentual de cumprimento de **SLA** e o **faturamento aprovado vs. retido** por regional?
2. Quais **motivos de pendência na auditoria** mais travam o faturamento?
3. Há diferença de desempenho operacional entre **Hospitais** e **Escolas**?
4. Quais Ordens de Serviço exigem **ação corretiva imediata** antes do fechamento da medição mensal?

---

## 1. Modelo Relacional (OLTP — 3ª Forma Normal)

```mermaid
erDiagram
    REGIONAIS ||--o{ UNIDADES_PUBLICAS : possui
    REGIONAIS ||--o{ COLABORADORES : aloca
    UNIDADES_PUBLICAS ||--o{ ORDENS_SERVICO : recebe
    COLABORADORES ||--o{ ORDENS_SERVICO : executa
    ORDENS_SERVICO ||--|| EVIDENCIAS_AUDITORIA : gera
    ORDENS_SERVICO ||--|| FATURAMENTO_ITENS : origina
```

- [`sql/01_schema.sql`](./sql/01_schema.sql): criação das tabelas com chaves primárias, chaves estrangeiras e restrições de integridade (`CHECK`, `UNIQUE`).
- [`sql/02_seed.sql`](./sql/02_seed.sql): carga de dados fictícios cobrindo 5 regionais (`DF`, `SP`, `RJ`, `TO`, `RR`), 10 unidades públicas e 18 Ordens de Serviço.

---

## 2. Modelagem Dimensional (Data Warehouse — Star Schema)

Para análises gerenciais e consumo por ferramentas de BI, os dados transacionais são transformados (ETL em SQL) em um **Esquema Estrela (Kimball)**:

```mermaid
erDiagram
    FATO_ORDENS_SERVICO }o--|| DIM_TEMPO : sk_tempo
    FATO_ORDENS_SERVICO }o--|| DIM_REGIONAL : sk_regional
    FATO_ORDENS_SERVICO }o--|| DIM_UNIDADE : sk_unidade
    FATO_ORDENS_SERVICO }o--|| DIM_SERVICO : sk_servico
```

- [`sql/04_star_schema_dw.sql`](./sql/04_star_schema_dw.sql): criação das dimensões, tabela fato, carga ETL e consulta OLAP.

---

## 3. Principais Resultados Obtidos (Consultas Verificadas)

### Painel Executivo por Regional (`Q1`)

| Regional | Total OS | Dentro do SLA | % SLA | Faturamento Aprovado (R$) | Retido (R$) | Perda por Reprovação (R$) |
|---|---:|---:|---:|---:|---:|---:|
| **DF** | 4 | 3 | 75,0% | 4.450,00 | 950,00 | 0,00 |
| **SP** | 4 | 3 | 75,0% | 3.750,00 | 1.600,00 | 0,00 |
| **RJ** | 4 | 2 | 50,0% | 3.200,00 | 1.300,00 | 980,00 |
| **TO** | 3 | 2 | 66,7% | 2.800,00 | 890,00 | 0,00 |
| **RR** | 3 | 2 | 66,7% | 2.100,00 | 0,00 | 1.380,00 |

### Insights de Negócio Extraídos
- **Impacto das pendências de auditoria:** Das 18 OS analisadas, 12 foram aprovadas (**R\$ 16.300,00**), enquanto 6 apresentaram pendências ou reprovação (**R\$ 7.100,00 em risco**, equivalente a ~30% do volume total).
- **Principal causa de retenção:** Ausência de foto de conclusão (*depois*) e divergência de perímetro GPS concentram a maior parte dos valores retidos — problema diretamente mitigável por validação obrigatória na origem (ver projeto complementar de BPMN/Requisitos).
- **Visão OLAP por serviço:** *Manutenção Preventiva* em hospitais atingiu **100% de SLA e 100% de aprovação**, enquanto *Limpeza Geral* em escolas apresentou apenas **40% de aprovação na auditoria**, indicando prioridade de treinamento operacional.

---

## 4. Como Executar Localmente

O projeto não exige instalação de banco de dados externo: basta ter **Node.js 22+** (que já inclui `node:sqlite` nativo):

```bash
node scripts/executar_analise.mjs
```

Os arquivos `.sql` da pasta `sql/` também podem ser executados diretamente no **SQLite**, **DB Browser for SQLite** ou **PostgreSQL**.
