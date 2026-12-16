# Oracle APEX Financeiro

Aplicação financeira demonstrável em **Oracle APEX + PL/SQL**: contas a pagar/receber, baixa com regra de negócio no banco, fluxo de caixa e inadimplência. O backend é instalável por scripts SQL em qualquer Oracle (XE, Always Free ou corporativo); as telas APEX são descritas página a página para reprodução em minutos no App Builder.

> Projeto autoral de portfólio, com dados fictícios. Nenhum código de cliente ou empregador.

## Problema

Em sistemas legados Oracle, regra financeira costuma morar em trigger de tela (Forms) ou em validação de página (APEX): cada tela nova reimplementa "pode baixar?", "qual o saldo?", "está vencido?" — e as respostas divergem.

## Solução

Regra de negócio **uma vez só, em package PL/SQL** (`fin_pkg`), com constraints no modelo e views de relatório. APEX (ou Forms, ou uma API) vira apenas apresentação: chama a package e exibe o resultado.

## Arquitetura

```
APEX (páginas) ──► fin_pkg (regras) ──► tabelas + constraints
      │                                        │
      └──── relatórios ◄── views (fluxo, inadimplência, saldos)
```

| Camada | Arquivo |
|---|---|
| Modelo | [`sql/01_modelo.sql`](sql/01_modelo.sql) |
| Dados de demonstração | [`sql/02_seed.sql`](sql/02_seed.sql) |
| Regras (package) | [`sql/03_fin_pkg.sql`](sql/03_fin_pkg.sql) |
| Relatórios (views) | [`sql/04_relatorios.sql`](sql/04_relatorios.sql) |
| Telas APEX descritas | [`docs/telas-apex.md`](docs/telas-apex.md) |
| Testes | [`tests/test_fin_pkg.sql`](tests/test_fin_pkg.sql) |

## Stack

Oracle Database 19c/23ai · PL/SQL · Oracle APEX · SQL

## Como rodar

```sql
-- SQLcl, SQL*Plus ou SQL Developer, conectado num schema de estudo
@sql/01_modelo.sql
@sql/02_seed.sql
@sql/03_fin_pkg.sql
@sql/04_relatorios.sql
@tests/test_fin_pkg.sql
```

Depois, no APEX: crie o app apontando para as tabelas/views e siga [`docs/telas-apex.md`](docs/telas-apex.md) (dashboard, lançamentos, baixa, fluxo de caixa).

## O que este projeto demonstra

- Modelagem relacional com integridade declarativa (FK, CHECK, UNIQUE) antes de código.
- Package PL/SQL como fronteira de regra de negócio, com exceções nomeadas e mensagens claras para a tela.
- Baixa parcial, vencimento e saldo calculados no banco — a mesma resposta para APEX, Forms ou API.
- Relatórios como views testáveis, não SQL solto em página.

## Autor

André de Oliveira França — Especialista Oracle | Desenvolvedor Back-end Sênior, 18 anos de Oracle Forms & Reports, PL/SQL e APEX.
[LinkedIn](https://www.linkedin.com/in/andre-o-franca) · Série **Oracle na Prática**

Licença MIT.

## Arquitetura

```mermaid
flowchart LR
    A[Telas APEX] --> PK[fin_pkg<br/>regras financeiras]
    PK --> T[(Títulos e baixas)]
    V[Views fluxo de caixa<br/>e inadimplência] --> A
    T --> V
    TS[Testes PL/SQL] --> PK
```

## O que este projeto demonstra

- Backend financeiro completo em PL/SQL, instalável por scripts
- Baixa parcial/total com trava de linha e cancelamento consistente
- APEX consumindo regra pronta, sem duplicar lógica na tela
