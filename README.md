# Pyra MCP

**A Fênix renasce da pira. O seu sistema antigo também.**

Pyra MCP é um servidor MCP (Model Context Protocol) que deixa a IA — Claude, ChatGPT, Copilot ou outro agente compatível — responder **em português** perguntas de gestão sobre o banco de dados de ERPs Delphi com PostgreSQL. Sem o usuário saber SQL e sem risco ao banco.

> "Quanto faturei em novembro?"
> "Quem está inadimplente?"
> "Quanto do que foi pedido virou nota fiscal este mês?"

**▶ [Assista à demonstração (1min21)](video/pyra-mcp-demo.mp4)**

---

## Para quem é

Software houses brasileiras que mantêm ERPs em **Delphi com banco PostgreSQL** e querem oferecer IA aos seus clientes **sem reescrever o sistema**.

O sistema continua como está. O Pyra se conecta ao banco, entende o que cada tabela e cada código significam, e responde ao dono da empresa na língua dele.

## O problema que resolve

Os servidores MCP de banco de dados que existem hoje são técnicos: entregam tabelas e colunas para a IA e deixam que ela adivinhe o resto. Num ERP antigo isso não funciona:

- tabelas e campos abreviados, sem documentação (`TB_CLI`, `CR_TIT`, `VL_LIMCRED`);
- status em letras (`A`, `F`, `C`) e datas guardadas como texto (`'20261201'`);
- nenhuma chave estrangeira declarada;
- clientes cadastrados em duplicidade;
- regras de negócio que só existem na cabeça de quem fez o sistema.

Faturamento é pedido ou nota fiscal? Inadimplente é quem atrasou um dia ou trinta? "Esta semana" começa quando? Sem essas respostas, a IA chuta. O Pyra não deixa chutar.

## Como funciona

### 1. Camada de significado (o módulo de customização)

Cada ERP tem o seu **dicionário** e o seu **glossário**, em arquivos YAML legíveis:

- **Dicionário** — o que é cada tabela e cada campo, em português; o significado dos códigos de status; quais campos têm data em texto; quais campos são sensíveis.
- **Glossário** — como calcular cada termo de negócio neste banco: faturamento, planejado, real x planejado, ticket médio, inadimplente, em atraso, curva ABC, margem aproximada, cliente parado, comissão e os períodos ("mês passado", "esta semana", "próximos 15 dias").

É aqui que o Pyra se adapta a cada sistema: um script lê a estrutura do banco, a IA propõe o rascunho e a software house revisa e aprova.

### 2. Quatro ferramentas para a IA

| Ferramenta | Para que serve |
|---|---|
| `contexto` | Primeiro passo: data de referência, regras gerais, tabelas, termos de negócio e ligações entre tabelas. |
| `descrever_tabela` | Campos de uma tabela em português, códigos de status, datas em texto, campos sensíveis. |
| `consultar_glossario` | Regra de cálculo de um termo de negócio. Aceita sinônimos ("caloteiro", "quanto vendi"). |
| `consultar` | Executa uma consulta de leitura e devolve o resultado. |

### 3. Segurança em camadas

1. **Banco:** usuário exclusivo da IA, só com permissão de leitura.
2. **Banco:** a IA só enxerga visões com CPF, CNPJ, telefone, e-mail e endereço já mascarados.
3. **Servidor:** aceita uma consulta por vez, só `SELECT` ou `WITH`, sem palavras de alteração e sem funções perigosas.
4. **Servidor:** toda consulta roda em transação somente leitura, com tempo máximo, e é desfeita no fim.
5. **Servidor:** limite de linhas por resposta.
6. **Servidor:** segunda máscara sobre o resultado, caso algum dado sensível escape.
7. **Servidor:** registro de auditoria de cada pergunta e consulta, inclusive as recusadas.

Pensado para a LGPD: a IA trabalha com dados mascarados, sem poder alterar nada, e tudo fica registrado.

## Resultados da demonstração

Testado com um banco que imita um ERP Delphi típico (detalhes abaixo):

- **Autoteste interno:** 23 de 23 casos aprovados (validação de SQL, banco, máscaras e camada de significado).
- **Teste com o Claude Desktop, perguntas de gestão em português:**
  - 1ª rodada: 7 de 11 corretas. Falhas: clientes duplicados contados duas vezes e períodos ambíguos.
  - Correção: identificação única de cliente no dicionário e períodos definidos no glossário.
  - 2ª rodada (01/12/2026): **11 de 11 corretas**.

As respostas são conferidas contra um gabarito em SQL (`banco-demo/04_conferencia.sql` e `banco-demo/conferencia_resultado.txt`). Exemplos do gabarito: 35 clientes inadimplentes somando R$ 186.298,00; faturamento de novembro de 2026 de R$ 805.920,02.

## O que tem neste repositório

```
banco-demo/            Banco de demonstração de um ERP antigo (dados 100% fictícios)
  01_estrutura.sql       13 tabelas no estilo legado
  02a a 02d              Carga de dados: cadastros, pedidos, notas, financeiro
  03_usuario_leitura.sql Usuário de leitura da IA
  04_conferencia.sql     Gabarito das 11 perguntas
  05_verificar_carga.sql Conferência da carga
  06_perfil_banco.sql    Leitura da estrutura de qualquer banco PostgreSQL (base do dicionário)
  07_visoes_mascaradas.sql Visões com dados sensíveis mascarados
  gerar_dados.py         Gerador dos dados (semente fixa)
  conferencia_resultado.txt / perfil_resultado.txt  Resultados de referência
camada-significado/    Exemplo de dicionário e glossário para o banco demo
video/                 Vídeo de demonstração (reconstituição com os números do gabarito)
```

O banco demo simula uma distribuidora fictícia de materiais de construção: 206 clientes, 240 produtos, 2 anos de movimento (dezembro de 2024 a novembro de 2026), cerca de 75 mil linhas. Instruções de carga em [`banco-demo/README.md`](banco-demo/README.md).

**O código do servidor Pyra MCP não está neste repositório.**

## Quer ver no seu sistema?

Se você tem uma software house com ERP em Delphi e PostgreSQL e quer ver o Pyra respondendo perguntas sobre o banco do seu sistema, abra uma [issue](https://github.com/elianeelisaferroni/pyra-mcp/issues) ou entre em contato pelo perfil no GitHub.

## Licença

O material deste repositório está sob a licença [CC BY-NC 4.0](LICENSE) (Atribuição-NãoComercial). O código do servidor Pyra MCP não faz parte deste repositório e não está coberto por esta licença.
