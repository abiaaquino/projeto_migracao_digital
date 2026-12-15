-- Case Fatura Digital - Neoenergia Coelba
-- Cria a base_tratada: uma linha por cliente, com flags, segmento, frente e canal prioritário.
-- A tabela raw é a aba "Base de clientes" do Excel, carregada pelo notebook.

CREATE OR REPLACE TABLE base_tratada AS
WITH base AS (
    SELECT
        "ID do cliente"                   AS id_cliente,
        "Faixa etária"                    AS faixa_etaria,
        "Município (BA)"                  AS municipio,
        "Zona"                            AS zona,
        "Bairro ou localidade"            AS bairro_localidade,
        "Situação do e-mail"              AS situacao_email,
        "Situação do celular"             AS situacao_celular,
        "Interação digital (90 dias)"     AS interacao_digital_90d,
        "Dificuldade com fatura em papel" AS dificuldade_papel,

        situacao_email = 'Atualizado'                       AS flag_email_ok,
        situacao_celular = 'Atualizado'                     AS flag_cel_ok,
        flag_email_ok OR flag_cel_ok                        AS flag_contato_ok,
        interacao_digital_90d <> 'Sem interação registrada' AS flag_interacao_90d,
        dificuldade_papel = 'Relato registrado'             AS flag_dificuldade_papel
    FROM raw
)
SELECT
    *,
    -- regra de desempate: o cliente fica no segmento da primeira regra que atender
    CASE
        WHEN flag_contato_ok AND flag_dificuldade_papel THEN 1
        WHEN flag_contato_ok AND flag_interacao_90d THEN 2
        WHEN flag_contato_ok THEN 3
        WHEN flag_interacao_90d THEN 4
        WHEN flag_dificuldade_papel THEN 5
        ELSE 6
    END AS cod_segmento,
    CASE cod_segmento
        WHEN 1 THEN '1. Digital - Com dificuldade no papel'
        WHEN 2 THEN '2. Digital - Já usa canais'
        WHEN 3 THEN '3. Digital - Não usa canais'
        WHEN 4 THEN '4. Atualizar cadastro no atendimento'
        WHEN 5 THEN '5. Visita do leiturista'
        WHEN 6 THEN '6. Chamada na fatura impressa'
    END AS segmento,
    -- frentes de trabalho que rodam em paralelo
    CASE
        WHEN cod_segmento IN (1, 2, 3) THEN 'Digital ativo'
        WHEN cod_segmento = 4 THEN 'Atualização de cadastro'
        ELSE 'Campo e fatura impressa'
    END AS frente,
    CASE
        WHEN flag_cel_ok AND flag_email_ok THEN 'WhatsApp/SMS + E-mail'
        WHEN flag_cel_ok THEN 'WhatsApp/SMS'
        WHEN flag_email_ok THEN 'E-mail'
        -- sem contato no cadastro: quem conversou pelo WhatsApp pode ter o número registrado na conversa
        WHEN interacao_digital_90d IN ('WhatsApp', 'App e WhatsApp') THEN 'WhatsApp (confirmar número)'
        WHEN flag_interacao_90d THEN 'App/Agência (cadastrar contato no acesso)'
        ELSE 'Campo / Fatura Impressa'
    END AS canal_prioritario
FROM base
ORDER BY id_cliente;
