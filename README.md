# ClinicaDB

Sistema de gestão clínica, operacional e financeira para controle de agendamentos, atendimentos médicos, prescrições e faturamento.

## Contexto

Banco de dados relacional desenvolvido em SQL (MySQL) para simular o ciclo de vida real de uma clínica médica em produção — desde o cadastro de pacientes e profissionais, reserva de horários e execução clínica (exames, terapias e receitas) até a liquidação financeira, saneamento de dados e extração de relatórios gerenciais para tomada de decisão.

## Arquitetura do Banco (12 Tabelas)

* **Cadastros Base:** `Paciente` (com controle de status ativo/inativo), `Paciente_Email` (suporte a múltiplos e-mails por paciente), `Medico` (especialidade, CRM e valor de consulta), `Servico` (exames laboratoriais, de imagem, procedimentos e terapias), `Categoria`, `Fabricante` e `Medicamento` (classificação por tarja, dosagem e disponibilidade em estoque).
* **Fluxo Operacional:** `Agendamento` (rastreio por canal como WhatsApp, Portal Web, Telefone ou Presencial e status de comparecimento) e `Atendimento` (horários de início/fim, diagnóstico clínico e vínculo com o agendamento).
* **Relacionamentos Clínicos (N:M):** `Atendimento_Servico` (exames e procedimentos realizados no atendimento) e `Atendimento_Medicamento` (prescrições, quantidades e posologia).
* **Módulo Financeiro:** `Pagamento` (modalidades como PIX, Cartão de Crédito/Débito, Convênio e Dinheiro, além de controle de status, descontos aplicados e parcelamento).

## Estrutura do Repositório

Para manter a separação de responsabilidades (*Separation of Concerns*), o projeto está dividido em três scripts principais:

* **`script-ddl.sql`:** Criação da estrutura física (`CREATE TABLE`), restrições de integridade (`PRIMARY KEY`, `FOREIGN KEY`, `UNIQUE`, `CHECK`, `ON DELETE CASCADE`) e evolução do esquema via `ALTER TABLE` (controle de estoque em medicamentos e descontos/parcelas em pagamentos).
* **`script-dml.sql`:** Povoamento inicial com cenários e histórias clínicas reais de pacientes, seguido de atualizações cadastrais/operacionais (`UPDATE`) e expurgo seguro de registros inválidos (`DELETE`).
* **`script-dql.sql`:** Consultas investigativas prévias (para validar chaves primárias e integridade referencial antes de alterações/exclusões) e relatórios gerenciais cruzados (`INNER JOIN`, `LEFT JOIN` para identificação de pacientes ociosos e `GROUP BY` com métricas de faturamento e ticket médio).

<img width="503" height="635" alt="image" src="https://github.com/user-attachments/assets/00d00253-9ce9-4f98-b4bf-6ba901750d24" />
