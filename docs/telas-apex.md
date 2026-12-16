# Telas APEX (guia de reprodução)

Backend pronto nos scripts `sql/`; no App Builder, crie um app vazio sobre o schema e monte:

## 1. Dashboard
- Cards (região de lista/SQL): total a receber, total a pagar, vencidos — de `fin_vw_lancamento`.
- Gráfico de barras do fluxo mensal — de `fin_vw_fluxo_caixa`.
- Interactive Report de inadimplência — de `fin_vw_inadimplencia`.

## 2. Lançamentos
- Interactive Grid sobre `fin_vw_lancamento` (somente leitura) com filtros por status, categoria e vencimento.
- Botão "Novo lançamento" abre formulário sobre `fin_lancamento`; validações de tela apenas de formato — regra fica no banco.

## 3. Baixa
- Formulário modal: valor, data, observação.
- Processo PL/SQL de página chama **somente** `fin_pkg.baixar(:P_ID, :P_VALOR, :P_DATA, :P_OBS)`.
- Erro da package (`-20001/-20002`) aparece como mensagem amigável — a tela não decide regra.

## 4. Fluxo de caixa
- Interactive Report + gráfico sobre `fin_vw_fluxo_caixa`, com download CSV habilitado.

## Por que assim
Se amanhã a mesma regra for exposta numa API REST ou numa tela Forms remanescente, nada muda no banco: todos chamam `fin_pkg` e leem as mesmas views. É o padrão que aplico em modernização de legado Oracle.
