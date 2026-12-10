CREATE DATABASE IF NOT EXISTS ClinicaDB;
USE ClinicaDB;

-- 1. Categoria
CREATE TABLE Categoria (
    idCategoria INT UNSIGNED NOT NULL PRIMARY KEY,
    descricao VARCHAR(100) NOT NULL UNIQUE,
    tarja VARCHAR(20) NOT NULL DEFAULT 'Sem Tarja',
    dataCadastro TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT chk_categoria_tarja CHECK (tarja IN ('Sem Tarja', 'Tarja Amarela', 'Tarja Vermelha', 'Tarja Preta'))
);

-- 2. Fabricante
CREATE TABLE Fabricante (
    idFabricante INT UNSIGNED NOT NULL PRIMARY KEY,
    nomeFantasia VARCHAR(120) NOT NULL,
    cnpj CHAR(14) NOT NULL UNIQUE,
    paisOrigem VARCHAR(60) NOT NULL DEFAULT 'Brasil'
);

-- 3. Medicamento
CREATE TABLE Medicamento (
    idMedicamento INT UNSIGNED NOT NULL PRIMARY KEY,
    nomeComercial VARCHAR(120) NOT NULL,
    dosagem VARCHAR(50) NOT NULL,
    valor DECIMAL(10, 2) NOT NULL,
    idCategoria INT UNSIGNED NOT NULL,
    idFabricante INT UNSIGNED NOT NULL,
    CONSTRAINT chk_medicamento_valor CHECK (valor >= 0.00),
    CONSTRAINT fk_medicamento_categoria FOREIGN KEY (idCategoria) REFERENCES Categoria(idCategoria),
    CONSTRAINT fk_medicamento_fabricante FOREIGN KEY (idFabricante) REFERENCES Fabricante(idFabricante)
);

-- 4. Paciente
CREATE TABLE Paciente (
    idPaciente INT UNSIGNED NOT NULL PRIMARY KEY,
    nome VARCHAR(125) NOT NULL,
    cpf CHAR(11) NOT NULL UNIQUE,
    dataNascimento DATE NOT NULL,
    sexo CHAR(1) NOT NULL DEFAULT 'N',
    ativo BOOLEAN NOT NULL DEFAULT TRUE,
    CONSTRAINT chk_paciente_sexo CHECK (sexo IN ('M', 'F', 'O', 'N'))
);

-- 5. Paciente_Email
CREATE TABLE Paciente_Email (
    idEmail INT UNSIGNED NOT NULL PRIMARY KEY,
    idPaciente INT UNSIGNED NOT NULL,
    email VARCHAR(120) NOT NULL,
    principal BOOLEAN NOT NULL DEFAULT FALSE,
    CONSTRAINT uq_paciente_email UNIQUE (idPaciente, email),
    CONSTRAINT fk_paciente_email FOREIGN KEY (idPaciente) REFERENCES Paciente(idPaciente) ON DELETE CASCADE
);

-- 6. Medico
CREATE TABLE Medico (
    idMedico INT UNSIGNED NOT NULL PRIMARY KEY,
    nome VARCHAR(125) NOT NULL,
    crm VARCHAR(20) NOT NULL UNIQUE,
    especialidade VARCHAR(80) NOT NULL,
    valorConsulta DECIMAL(10, 2) NOT NULL DEFAULT 150.00,
    CONSTRAINT chk_medico_valor_consulta CHECK (valorConsulta >= 0.00)
);

-- 7. Servico (exames, procedimentos e terapias)
CREATE TABLE Servico (
    idServico INT UNSIGNED NOT NULL PRIMARY KEY,
    nomeServico VARCHAR(120) NOT NULL UNIQUE,
    tipoServico VARCHAR(40) NOT NULL,
    valorServico DECIMAL(10, 2) NOT NULL,
    duracaoMinutos INT UNSIGNED NOT NULL DEFAULT 30,
    CONSTRAINT chk_servico_valor CHECK (valorServico >= 0.00),
    CONSTRAINT chk_servico_tipo CHECK (tipoServico IN ('Exame Laboratorial', 'Exame de Imagem', 'Procedimento Clínico', 'Terapia'))
);

-- 8. Agendamento
CREATE TABLE Agendamento (
    idAgendamento INT UNSIGNED NOT NULL PRIMARY KEY,
    idPaciente INT UNSIGNED NOT NULL,
    idMedico INT UNSIGNED NOT NULL,
    dataHoraPrevista DATETIME NOT NULL,
    canalAgendamento VARCHAR(30) NOT NULL DEFAULT 'WhatsApp',
    statusAgendamento VARCHAR(20) NOT NULL DEFAULT 'Confirmado',
    CONSTRAINT chk_agendamento_canal CHECK (canalAgendamento IN ('WhatsApp', 'Telefone', 'Portal Web', 'Presencial')),
    CONSTRAINT chk_agendamento_status CHECK (statusAgendamento IN ('Pendente', 'Confirmado', 'Compareceu', 'Cancelado', 'Faltou')),
    CONSTRAINT fk_agendamento_paciente FOREIGN KEY (idPaciente) REFERENCES Paciente(idPaciente),
    CONSTRAINT fk_agendamento_medico FOREIGN KEY (idMedico) REFERENCES Medico(idMedico)
);

-- 9. Atendimento
CREATE TABLE Atendimento (
    idAtendimento INT UNSIGNED NOT NULL PRIMARY KEY,
    idAgendamento INT UNSIGNED NOT NULL UNIQUE,
    dataHoraInicio DATETIME NOT NULL,
    dataHoraFim DATETIME NULL,
    diagnostico VARCHAR(255) NOT NULL,
    valorTotal DECIMAL(10, 2) NOT NULL DEFAULT 0.00,
    statusAtendimento VARCHAR(20) NOT NULL DEFAULT 'Em Andamento',
    CONSTRAINT chk_atendimento_valor CHECK (valorTotal >= 0.00),
    CONSTRAINT chk_atendimento_status CHECK (statusAtendimento IN ('Em Andamento', 'Finalizado', 'Interrompido')),
    CONSTRAINT fk_atendimento_agendamento FOREIGN KEY (idAgendamento) REFERENCES Agendamento(idAgendamento)
);

-- 10. Atendimento_Servico
CREATE TABLE Atendimento_Servico (
    idAtendimento INT UNSIGNED NOT NULL,
    idServico INT UNSIGNED NOT NULL,
    quantidade INT UNSIGNED NOT NULL DEFAULT 1,
    observacaoTecnica VARCHAR(150) NOT NULL DEFAULT 'Realizado sem intercorrências',
    PRIMARY KEY (idAtendimento, idServico),
    CONSTRAINT chk_atend_serv_qtd CHECK (quantidade > 0),
    CONSTRAINT fk_atend_serv_atendimento FOREIGN KEY (idAtendimento) REFERENCES Atendimento(idAtendimento) ON DELETE CASCADE,
    CONSTRAINT fk_atend_serv_servico FOREIGN KEY (idServico) REFERENCES Servico(idServico)
);

-- 11. Atendimento_Medicamento
CREATE TABLE Atendimento_Medicamento (
    idAtendimento INT UNSIGNED NOT NULL,
    idMedicamento INT UNSIGNED NOT NULL,
    quantidade INT UNSIGNED NOT NULL DEFAULT 1,
    posologia VARCHAR(150) NOT NULL DEFAULT 'Conforme orientacao medica',
    PRIMARY KEY (idAtendimento, idMedicamento),
    CONSTRAINT chk_atend_med_qtd CHECK (quantidade > 0),
    CONSTRAINT fk_atend_med_atendimento FOREIGN KEY (idAtendimento) REFERENCES Atendimento(idAtendimento) ON DELETE CASCADE,
    CONSTRAINT fk_atend_med_medicamento FOREIGN KEY (idMedicamento) REFERENCES Medicamento(idMedicamento)
);

-- 12. Pagamento
CREATE TABLE Pagamento (
    idPagamento INT UNSIGNED NOT NULL PRIMARY KEY,
    idAtendimento INT UNSIGNED NOT NULL,
    dataPagamento DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    formaPagamento VARCHAR(30) NOT NULL,
    valorPago DECIMAL(10, 2) NOT NULL,
    statusPagamento VARCHAR(20) NOT NULL DEFAULT 'Aprovado',
    CONSTRAINT chk_pagamento_forma CHECK (formaPagamento IN ('PIX', 'Cartão de Crédito', 'Cartão de Débito', 'Convênio', 'Dinheiro')),
    CONSTRAINT chk_pagamento_valor CHECK (valorPago >= 0.00),
    CONSTRAINT chk_pagamento_status CHECK (statusPagamento IN ('Pendente', 'Aprovado', 'Estornado', 'Recusado')),
    CONSTRAINT fk_pagamento_atendimento FOREIGN KEY (idAtendimento) REFERENCES Atendimento(idAtendimento)
);

-- ETAPA 1: ALTERAÇÕES NA ESTRUTURA (ALTER TABLE)

-- Regra de negócio (Medicamento): precisamos indicar quando um remédio está em falta no estoque
-- e aumentar o tamanho do campo dosagem para caber descrições maiores (ex: soluções e compostos).
ALTER TABLE Medicamento
    ADD COLUMN disponivelEstoque BOOLEAN NOT NULL DEFAULT TRUE,
    MODIFY COLUMN dosagem VARCHAR(120) NOT NULL;

-- Regra de negócio (Pagamento): o financeiro pediu para registrar o valor de desconto dado no balcão
-- e a quantidade de parcelas quando o paciente pagar no cartão de crédito.
ALTER TABLE Pagamento
    ADD COLUMN valorDesconto DECIMAL(10, 2) NOT NULL DEFAULT 0.00,
    ADD COLUMN parcelas TINYINT UNSIGNED NOT NULL DEFAULT 1,
    ADD CONSTRAINT chk_pagamento_desconto CHECK (valorDesconto >= 0.00),
    ADD CONSTRAINT chk_pagamento_parcelas CHECK (parcelas BETWEEN 1 AND 12);