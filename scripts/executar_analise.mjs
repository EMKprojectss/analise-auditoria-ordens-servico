import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { DatabaseSync } from 'node:sqlite';

const __dirname = path.dirname(fileURLToPath(import.meta.url));
const sqlDir = path.resolve(__dirname, '..', 'sql');

const db = new DatabaseSync(':memory:');

function readSql(filename) {
  return fs.readFileSync(path.join(sqlDir, filename), 'utf8');
}

// 1. Cria schema relacional e popula dados ficticios
db.exec(readSql('01_schema.sql'));
db.exec(readSql('02_seed.sql'));

// 2. Executa consultas analiticas (separadas por ';')
const queriesRaw = readSql('03_queries_analiticas.sql');
const statements = queriesRaw
  .split(/;\s*(?:\r?\n|$)/)
  .map(s => s.trim())
  .filter(s => s && !s.split('\n').every(l => l.trim().startsWith('--') || l.trim() === ''));

console.log('=== RESULTADOS DAS CONSULTAS ANALITICAS (OLTP) ===\n');
statements.forEach((stmt, idx) => {
  const titleLine = stmt.split('\n').find(l => l.trim().startsWith('-- Q')) || `-- Consulta ${idx + 1}`;
  console.log(titleLine.replace(/^--\s*/, ''));
  const rows = db.prepare(stmt).all();
  console.table(rows);
});

// 3. Cria Star Schema, executa ETL e consulta OLAP
const dwRaw = readSql('04_star_schema_dw.sql');
const dwStatements = dwRaw
  .split(/;\s*(?:\r?\n|$)/)
  .map(s => s.trim())
  .filter(s => s && !s.split('\n').every(l => l.trim().startsWith('--') || l.trim() === ''));

const olapQuery = dwStatements.pop();
for (const stmt of dwStatements) {
  db.exec(stmt);
}

console.log('=== CONSULTA OLAP (STAR SCHEMA / DATA WAREHOUSE) ===\n');
console.table(db.prepare(olapQuery).all());
