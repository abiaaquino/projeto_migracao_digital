# Migração para a fatura digital

Projeto de análise de dados feito para um case de estágio. A base tem 200 mil clientes de uma distribuidora de energia, e todos recebem a fatura em papel. O trabalho tem três partes: diagnóstico da base, segmentação dos clientes para orientar a migração para a fatura digital (e-mail, SMS ou WhatsApp) e um painel de acompanhamento no Power BI.

## O problema

- **Objetivo 1:** aumentar a adesão à fatura digital.
- **Objetivo 2:** reduzir o risco de reclamação e de fatura não entregue.
- **Restrição:** a abordagem digital não tem limite, mas em campo cada leiturista visita no máximo 10 clientes por dia.

## Resultado em resumo

A proposta separa os clientes em três ações, de acordo com a situação do cadastro de cada um:

| Ação | Para quem | Segmentos | Clientes | % da base |
| :-- | :-- | :-- | --: | --: |
| Oferecer a fatura digital | Tem e-mail ou celular atualizado | 1 a 3 | 140.185 | 70,1% |
| Atualizar o cadastro | Não tem contato atualizado, mas usa algum canal ou pode ser alcançado pela fatura impressa | 4, 6 e 7 | 54.424 | 27,2% |
| Visita de desfecho duplo | Não tem nenhum canal digital e relata dificuldade com a fatura em papel | 5 | 5.391 | 2,7% |

A visita do leiturista tem dois desfechos possíveis: adesão ao digital na hora, ou cadastro atualizado e entrega física corrigida. Para quem está sem contato, o primeiro objetivo é atualizar o cadastro, e a adesão vem depois.

## Estrutura do repositório

```
case_fatura_digital.ipynb   notebook com todos os passos, documentados
sql/transformacao.sql       regras de flags, segmentos, frentes e canal (DuckDB)
data/                       base original (não versionada)
data/output/                tabelas geradas pelo notebook para o Power BI
powerbi/img/                prints do painel
requirements.txt            bibliotecas Python
```

## Como reproduzir

1. Crie um ambiente virtual e instale as bibliotecas:
   ```
   python -m venv .venv
   .venv\Scripts\python.exe -m pip install -r requirements.txt
   ```
2. Coloque a base do case (arquivo Excel) na pasta `data/`. Ela não está no repositório.
3. Rode o notebook `case_fatura_digital.ipynb` do início ao fim. Ele já está salvo com as saídas, então dá para ler os resultados sem executar. Ao rodar, ele gera três arquivos em `data/output/`:
   - `base_tratada.parquet`: uma linha por cliente, com flags, segmento, frente e canal prioritário;
   - `dim_segmento.parquet`: a lista dos 7 segmentos e suas frentes;
   - `piloto_simulado.parquet`: meta e realizado semanais de um piloto simulado.
4. No Power BI, importe os três arquivos e relacione `dim_segmento` às outras duas tabelas pelo código do segmento.

## Lógica da segmentação

O primeiro corte é ter ou não um contato atualizado (e-mail ou celular). Cada cliente fica no primeiro segmento cuja regra atender:

| # | Segmento | Regra |
| --: | :-- | :-- |
| 1 | Digital, com dificuldade no papel | Contato atualizado e relato de dificuldade |
| 2 | Digital, já usa canais | Contato atualizado e interação digital nos últimos 90 dias |
| 3 | Digital, não usa canais | Contato atualizado, sem interação |
| 4 | Atualizar cadastro no WhatsApp | Sem contato atualizado, usou o WhatsApp de atendimento |
| 5 | Visita do leiturista | Sem contato, sem canal digital e com relato de dificuldade |
| 6 | Captação passiva em App/Agência Virtual | Sem contato, usou só App ou Agência Virtual |
| 7 | Chamada na fatura impressa | Sem contato, sem canal digital e sem relato de dificuldade |

## Painel

**[Abrir o painel no Power BI](https://app.powerbi.com/view?r=eyJrIjoiZjc1NDQzMDEtMzc4Yi00ZDA2LTgxZTItODU1YTIyOTUxMzIwIiwidCI6ImRmNzFmNmJiLWUzY2MtNGY1Yi1iNTMyLTc5ZGUyNjFiNTFhMiJ9)**

O painel tem duas páginas:

- **Diagnóstico:** contato, interação digital e dificuldade com o papel por região, faixa etária e município, além dos segmentos e dos clientes que precisam de visita.
- **Acompanhamento:** meta x realizado por semana, % de clientes digitais e atingimento por frente.

![Página Diagnóstico do painel](powerbi/img/diagnostico.png)

![Página Acompanhamento do painel, com dados ilustrativos](powerbi/img/acompanhamento.png)

A base não tem histórico de adesão. Por isso, a página de acompanhamento usa um piloto simulado de 8 semanas, só para mostrar como o painel seria lido. A meta vem do volume de cada segmento multiplicado por uma taxa de adesão esperada, e essas taxas são premissas.

## Premissas e limitações

- A base do case é fictícia.
- As taxas de adesão do piloto são supostas, não históricas.
- Nenhuma mensagem é enviada para celular marcado como desatualizado, para não falar com a pessoa errada.
- 1.409 clientes do segmento 6 relatam dificuldade e não recebem visita. Eles entram na fila do campo depois do segmento 5.
- Na zona rural a leitura pode ser plurimensal, então os prazos de campo são estimativas.

## Ferramentas

Python (pandas, DuckDB), SQL e Power BI.

---

Autora: Ana Beatriz Aquino
