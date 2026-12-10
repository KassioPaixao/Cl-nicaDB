USE ClinicaDB;

-- Cenário 1: Cadastro inicial de categorias, fabricantes, remédios, médicos e serviços
INSERT INTO Categoria (idCategoria, descricao, tarja) VALUES
    (1, 'Analgésicos e Antitérmicos', 'Sem Tarja'),
    (2, 'Antibióticos', 'Tarja Vermelha'),
    (3, 'Anti-hipertensivos', 'Tarja Vermelha'),
    (4, 'Anti-inflamatórios', 'Tarja Vermelha'),
    (5, 'Ansiolíticos e Sedativos', 'Tarja Preta');

INSERT INTO Fabricante (idFabricante, nomeFantasia, cnpj, paisOrigem) VALUES
    (1, 'MedSaúde Farmacêutica', '12345678000190', 'Brasil'),
    (2, 'VitaCorp Labs', '23456789000181', 'Brasil'),
    (3, 'EuroMed International', '34567890000172', 'Alemanha'),
    (4, 'BioFarma Sul', '45678901000163', 'Argentina'),
    (5, 'GlobalCare Pharma', '56789012000154', 'Estados Unidos');

INSERT INTO Medicamento (idMedicamento, nomeComercial, dosagem, valor, idCategoria, idFabricante) VALUES
    (1, 'Dipirona Sódica', '500mg', 14.50, 1, 1),
    (2, 'Amoxicilina', '500mg', 32.90, 2, 2),
    (3, 'Losartana Potássica', '50mg', 24.00, 3, 3),
    (4, 'Ibuprofeno', '600mg', 21.80, 4, 1),
    (5, 'Clonazepam', '2mg', 28.50, 5, 5),
    (6, 'Paracetamol', '750mg', 16.00, 1, 4);

INSERT INTO Medico (idMedico, nome, crm, especialidade, valorConsulta) VALUES
    (1, 'Dra. Helena Vasconcelos', 'CRM-SP 112233', 'Clínica Geral', 200.00),
    (2, 'Dr. Rafael Nogueira', 'CRM-SP 223344', 'Cardiologia', 280.00),
    (3, 'Dra. Camila Ribeiro', 'CRM-SP 334455', 'Infectologia', 250.00),
    (4, 'Dr. Lucas Azevedo', 'CRM-SP 445566', 'Ortopedia', 260.00),
    (5, 'Dra. Beatriz Monteiro', 'CRM-SP 556677', 'Psiquiatria', 300.00);

INSERT INTO Servico (idServico, nomeServico, tipoServico, valorServico, duracaoMinutos) VALUES
    (1, 'Hemograma Completo', 'Exame Laboratorial', 45.00, 15),
    (2, 'Eletrocardiograma (ECG)', 'Exame de Imagem', 90.00, 25),
    (3, 'Raio-X Digital de Articulação', 'Exame de Imagem', 110.00, 20),
    (4, 'Sessão de Psicoterapia Breve', 'Terapia', 150.00, 50),
    (5, 'Infiltração Articular Guiada', 'Procedimento Clínico', 220.00, 40),
    (6, 'Teste Rápido Painel Viral', 'Exame Laboratorial', 85.00, 15);

-- Cenário 2: Pacientes e histórico de cada caso
-- 1. Ana Carolina: veio por dor de cabeça e febre leve; depois marcou retorno preventivo no cardiologista.
-- 2. Bruno Henrique: tem histórico familiar de pressão alta, fez consulta cardiológica e eletrocardiograma.
-- 3. Carla Fernanda: tratou uma infecção de garganta, cancelou o retorno e depois pediu para inativar o cadastro.
-- 4. Diego Martins: torceu o joelho correndo, passou no ortopedista e fez raio-X.
-- 5. Eduarda Costa: procurou psiquiatria por ansiedade e insônia; teve um problema no cartão na hora de pagar.
-- 6. Fernando Augusto: fez o cadastro na recepção mas ainda não marcou nenhuma consulta.

INSERT INTO Paciente (idPaciente, nome, cpf, dataNascimento, sexo, ativo) VALUES
    (1, 'Ana Carolina Souza', '11122233344', '1992-04-15', 'F', TRUE),
    (2, 'Bruno Henrique Lima', '22233344455', '1985-09-23', 'M', TRUE),
    (3, 'Carla Fernanda Rocha', '33344455566', '1978-01-10', 'F', TRUE),
    (4, 'Diego Martins Silva', '44455566677', '2000-12-05', 'M', TRUE),
    (5, 'Eduarda Costa Mendes', '55566677788', '1995-07-30', 'F', TRUE),
    (6, 'Fernando Augusto Alves', '66677788899', '1972-03-18', 'M', TRUE);

INSERT INTO Paciente_Email (idEmail, idPaciente, email, principal) VALUES
    (1, 1, 'ana.souza@email.com', TRUE),
    (2, 1, 'anacarol.trabalho@empresa.com', FALSE),
    (3, 2, 'bruno.lima@email.com', TRUE),
    (4, 3, 'carla.rocha@email.com', TRUE),
    (5, 4, 'diego.silva@email.com', TRUE),
    (6, 5, 'eduarda.mendes@email.com', TRUE),
    (7, 6, 'fernando.alves@email.com', TRUE);

-- Cenário 3: Agendamentos, atendimentos realizados, exames, receitas e pagamentos
INSERT INTO Agendamento (idAgendamento, idPaciente, idMedico, dataHoraPrevista, canalAgendamento, statusAgendamento) VALUES
    (1, 1, 1, '2026-11-10 09:00:00', 'WhatsApp', 'Compareceu'),
    (2, 2, 2, '2026-11-10 10:30:00', 'Portal Web', 'Compareceu'),
    (3, 3, 3, '2026-11-11 14:00:00', 'Telefone', 'Compareceu'),
    (4, 4, 4, '2026-11-12 16:15:00', 'WhatsApp', 'Compareceu'),
    (5, 5, 5, '2026-11-13 11:00:00', 'Portal Web', 'Compareceu'),
    (6, 1, 2, '2026-11-28 08:30:00', 'WhatsApp', 'Confirmado'),
    (7, 3, 1, '2026-11-15 15:00:00', 'Presencial', 'Cancelado');

INSERT INTO Atendimento (idAtendimento, idAgendamento, dataHoraInicio, dataHoraFim, diagnostico, valorTotal, statusAtendimento) VALUES
    (1, 1, '2026-11-10 09:05:00', '2026-11-10 09:35:00', 'Cefaleia tensional aguda e estado febril leve', 281.30, 'Finalizado'),
    (2, 2, '2026-11-10 10:30:00', '2026-11-10 11:15:00', 'Hipertensão arterial sistêmica estágio 1', 418.00, 'Finalizado'),
    (3, 3, '2026-11-11 14:10:00', '2026-11-11 14:40:00', 'Faringoamigdalite bacteriana aguda', 367.90, 'Finalizado'),
    (4, 4, '2026-11-12 16:20:00', '2026-11-12 17:00:00', 'Entorse ligamentar grau I em joelho direito', 406.30, 'Finalizado'),
    (5, 5, '2026-11-13 11:00:00', '2026-11-13 11:55:00', 'Transtorno de ansiedade generalizada e insônia inicial', 478.50, 'Finalizado');

INSERT INTO Atendimento_Servico (idAtendimento, idServico, quantidade, observacaoTecnica) VALUES
    (1, 1, 1, 'Coleta venosa para descartar infecção'),
    (2, 2, 1, 'Traçado com leve sobrecarga ventricular'),
    (3, 6, 1, 'Negativo para vírus respiratórios'),
    (4, 3, 1, 'Raio-X do joelho direito sem fratura'),
    (5, 4, 1, 'Sessão inicial de acompanhamento');

INSERT INTO Atendimento_Medicamento (idAtendimento, idMedicamento, quantidade, posologia) VALUES
    (1, 1, 1, '1 comprimido a cada 6 horas se tiver dor ou febre'),
    (1, 4, 1, '1 comprimido a cada 8 horas por 3 dias'),
    (2, 3, 2, '1 comprimido pela manhã em jejum'),
    (3, 2, 1, '1 cápsula a cada 8 horas por 7 dias'),
    (4, 4, 1, '1 comprimido a cada 8 horas por 5 dias'),
    (4, 6, 1, '1 comprimido se houver dor forte'),
    (5, 5, 1, 'Meio comprimido à noite antes de dormir');

INSERT INTO Pagamento (idPagamento, idAtendimento, dataPagamento, formaPagamento, valorPago, statusPagamento) VALUES
    (1, 1, '2026-11-10 09:40:00', 'PIX', 281.30, 'Aprovado'),
    (2, 2, '2026-11-10 11:20:00', 'Cartão de Crédito', 418.00, 'Aprovado'),
    (3, 3, '2026-11-11 14:45:00', 'Convênio', 367.90, 'Aprovado'),
    (4, 4, '2026-11-12 17:05:00', 'Cartão de Débito', 406.30, 'Aprovado'),
    (5, 5, '2026-11-13 12:00:00', 'Cartão de Crédito', 478.50, 'Pendente');

-- Cenário 4 — Auditoria e Atualização Cadastral/Operacional (Etapa 2 - Parte A)

-- 1 e 2. Ajuste de preço/apresentação da Dipirona e baixa de estoque do Clonazepam
UPDATE Medicamento
SET valor = 16.90,
    dosagem = '500mg/mL solução oral (frasco 20mL)'
WHERE idMedicamento = 1;

UPDATE Medicamento
SET disponivelEstoque = FALSE
WHERE idMedicamento = 5;

-- 3 e 4. Aprovação do pagamento pendente da Eduarda (com desconto) e ajuste de parcelas do Bruno
UPDATE Pagamento
SET statusPagamento = 'Aprovado',
    valorDesconto = 28.50,
    valorPago = 450.00,
    parcelas = 3
WHERE idPagamento = 5;

UPDATE Pagamento
SET parcelas = 2
WHERE idPagamento = 2;

-- 5. Atualização do agendamento da Ana Carolina após comparecer
UPDATE Agendamento
SET statusAgendamento = 'Compareceu'
WHERE idAgendamento = 6;

-- 6. Reajuste no valor da consulta de Cardiologia
UPDATE Medico
SET valorConsulta = 310.00
WHERE idMedico = 2;

-- 7 e 8. Correção no nome do Diego e inativação do cadastro da Carla
UPDATE Paciente
SET nome = 'Diego Martins da Silva'
WHERE idPaciente = 4;

UPDATE Paciente
SET ativo = FALSE
WHERE idPaciente = 3;

-- Cenário 5 — Expurgo de Registros Inválidos (Etapa 2 - Parte B)

-- 1. Apagar agendamento cancelado que não gerou atendimento
DELETE FROM Agendamento
WHERE idAgendamento = 7;

-- 2. Apagar e-mail secundário antigo da paciente Ana Carolina
DELETE FROM Paciente_Email
WHERE idEmail = 2;

-- 3. Apagar serviço descontinuado que nunca foi usado
DELETE FROM Servico
WHERE idServico = 5;