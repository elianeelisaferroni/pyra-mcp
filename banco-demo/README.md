# Banco de demonstração — ERP antigo típico

Parte do protótipo "IA para sistemas antigos". Simula o banco de um ERP de uma
distribuidora fictícia de materiais de construção, no estilo de um sistema Delphi
migrado para PostgreSQL. **Todos os dados são fictícios.**

## O que imita de sistema antigo, de propósito

- Nomes de tabela e campo abreviados, sem documentação (TB_CLI, CR_TIT, VL_LIMCRED).
- Status em letras: ST_PED (A aberto, F faturado, C cancelado), ST_TIT (A aberto, P pago).
- Datas de contas a receber e de cadastro de cliente guardadas como texto 'AAAAMMDD'.
- Nenhuma chave estrangeira declarada.
- 6 clientes cadastrados em duplicidade (códigos 201 a 206, com espaço sobrando no nome).
- Tabela de parâmetros com códigos sem explicação (TB_PAR).

## Conteúdo

- 206 clientes, 240 produtos em 12 grupos, 40 fornecedores, 8 vendedores.
- 2 anos de movimento: dezembro de 2024 a novembro de 2026.
- 7.092 pedidos, 21.141 itens, 6.797 notas fiscais.
- 12.726 parcelas de contas a receber, com 35 clientes inadimplentes há mais de 30 dias.
- 900 parcelas de contas a pagar.
- Data de referência: 01/12/2026. As perguntas "próximos 15 dias" ou "mês passado"
  são calculadas a partir dela.

## Arquivos e ordem de execução

Testado em PostgreSQL 16 e 18 (carga completa conferida em 01/12/2026).

Carga recomendada pelo psql, no terminal do VS Code (PowerShell). A extensão de
PostgreSQL do VS Code trava com os arquivos 02, que são grandes:

```
$env:PGCLIENTENCODING="UTF8"
$psql = "C:\Program Files\PostgreSQL\18\bin\psql.exe"
& $psql -U postgres -d erp_demo -f 01_estrutura.sql
& $psql -U postgres -d erp_demo -f 02a_dados_cadastros.sql
& $psql -U postgres -d erp_demo -f 02b_dados_pedidos.sql
& $psql -U postgres -d erp_demo -f 02c_dados_notas.sql
& $psql -U postgres -d erp_demo -f 02d_dados_financeiro.sql
& $psql -U postgres -d erp_demo -f 03_usuario_leitura.sql
& $psql -U postgres -d erp_demo -f 05_verificar_carga.sql
& $psql -U postgres -d erp_demo -f 07_visoes_mascaradas.sql
```

O 04 (gabarito) pode ser rodado no VS Code, uma consulta por vez.

Ordem e conteúdo dos arquivos:

1. Crie o banco `erp_demo` e conecte nele.
2. `01_estrutura.sql` — cria as 13 tabelas.
3. `02a_dados_cadastros.sql` — cidades, vendedores, grupos, fornecedores, produtos, clientes, parâmetros.
4. `02b_dados_pedidos.sql` — pedidos e itens.
5. `02c_dados_notas.sql` — notas fiscais e itens.
6. `02d_dados_financeiro.sql` — contas a receber e a pagar.
7. `05_verificar_carga.sql` — confere se todas as tabelas carregaram. Tudo tem que dar OK.
8. `03_usuario_leitura.sql` — cria o usuário `ia_leitura`, que o agente de IA vai usar.
9. `04_conferencia.sql` — gabarito das 11 perguntas. Rode uma consulta por vez.
10. `06_perfil_banco.sql` — lê estrutura e amostras de qualquer banco PostgreSQL (base do dicionário).
11. `07_visoes_mascaradas.sql` — o usuário da IA passa a ver só visões com dados sensíveis mascarados.

Os arquivos 02 podem ser rodados de novo sem problema: cada um apaga antes o que já tinha carregado.
O antigo `02_dados.sql`, arquivo único, foi substituído pelos 02a a 02d e pode ser apagado.

Outros arquivos:
- `conferencia_resultado.txt` — resultado do gabarito, para comparar com as respostas da IA.
- `gerar_dados.py` — gera os arquivos 02 de novo. A semente é fixa: sempre gera os mesmos dados.

## Proteções do usuário ia_leitura (testadas em PostgreSQL 16)

| Tentativa | Resultado |
|---|---|
| SELECT | Funciona |
| INSERT, DELETE, CREATE TABLE | Bloqueado: transação somente leitura |
| `COMMIT; DROP TABLE` (o ataque que derrubou o servidor oficial de PostgreSQL) | Bloqueado |
| Desligar o modo somente leitura e tentar UPDATE ou CREATE | Bloqueado: sem permissão na tabela e no schema |
| Consulta com mais de 15 segundos | Cancelada |

Troque a senha `troque-esta-senha` antes de usar fora do protótipo.
