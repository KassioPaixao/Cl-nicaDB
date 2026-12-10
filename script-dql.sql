USE ClinicaDB;

-- INVESTIGAÇÃO PARA OS AJUSTES (UPDATES)

-- 1. Conferir IDs e valores atuais da Dipirona e do Clonazepam
SELECT idMedicamento, nomeComercial, dosagem, valor, disponivelEstoque
FROM Medicamento
WHERE nomeComercial IN ('Dipirona Sódica', 'Clonazepam');
-- Resultado encontrado:
-- | idMedicamento | nomeComercial   | dosagem | valor | disponivelEstoque |
-- | 1             | Dipirona Sódica | 500mg   | 14.50 | 1                 |
-- | 5             | Clonazepam      | 2mg     | 28.50 | 1                 |

-- 2. Verificar pagamentos no cartão de crédito (pendentes e parcelas)
SELECT idPagamento, idAtendimento, formaPagamento, valorPago, valorDesconto, parcelas, statusPagamento
FROM Pagamento
WHERE formaPagamento = 'Cartão de Crédito';
-- Resultado encontrado:
-- | idPagamento | idAtendimento | formaPagamento    | valorPago | valorDesconto | parcelas | statusPagamento |
-- | 2           | 2             | Cartão de Crédito | 418.00    | 0.00          | 1        | Aprovado        |
-- | 5           | 5             | Cartão de Crédito | 478.50    | 0.00          | 1        | Pendente        |

-- 3. Buscar agendamento confirmado da Ana Carolina e valor atual da consulta do Dr. Rafael
SELECT a.idAgendamento, p.nome AS paciente, m.idMedico, m.nome AS medico, m.valorConsulta, a.statusAgendamento
FROM Agendamento a
INNER JOIN Paciente p ON a.idPaciente = p.idPaciente
INNER JOIN Medico m ON a.idMedico = m.idMedico
WHERE a.statusAgendamento = 'Confirmado';
-- Resultado encontrado:
-- | idAgendamento | paciente           | idMedico | medico              | valorConsulta | statusAgendamento |
-- | 6             | Ana Carolina Souza | 2        | Dr. Rafael Nogueira | 280.00        | Confirmado        |

-- 4. Buscar IDs dos pacientes Carla e Diego pelos CPFs para corrigir cadastro
SELECT idPaciente, nome, cpf, ativo
FROM Paciente
WHERE cpf IN ('44455566677', '33344455566');
-- Resultado encontrado:
-- | idPaciente | nome                 | cpf         | ativo |
-- | 3          | Carla Fernanda Rocha | 33344455566 | 1     |
-- | 4          | Diego Martins Silva  | 44455566677 | 1     |


-- INVESTIGAÇÃO PARA EXCLUSÃO (DELETES)

-- 1. Checar se o agendamento cancelado tem atendimento vinculado antes de apagar
SELECT ag.idAgendamento, ag.idPaciente, ag.statusAgendamento, at.idAtendimento
FROM Agendamento ag
LEFT JOIN Atendimento at ON ag.idAgendamento = at.idAgendamento
WHERE ag.statusAgendamento = 'Cancelado';
-- Resultado encontrado:
-- | idAgendamento | idPaciente | statusAgendamento | idAtendimento |
-- | 7             | 3          | Cancelado         | NULL          |
-- Sem registro filho em Atendimento (NULL), pode excluir direto.

-- 2. Localizar e-mail secundário da Ana Carolina para remoção
SELECT idEmail, idPaciente, email, principal
FROM Paciente_Email
WHERE principal = FALSE;
-- Resultado encontrado:
-- | idEmail | idPaciente | email                         | principal |
-- | 2       | 1          | anacarol.trabalho@empresa.com | 0         |
-- Tabela filha sem dependentes, exclusão direta pelo idEmail = 2.

-- 3. Conferir se o serviço 'Infiltração Articular Guiada' já foi usado em algum atendimento
SELECT s.idServico, s.nomeServico, ats.idAtendimento
FROM Servico s
LEFT JOIN Atendimento_Servico ats ON s.idServico = ats.idServico
WHERE s.nomeServico = 'Infiltração Articular Guiada';
-- Resultado encontrado:
-- | idServico | nomeServico                  | idAtendimento |
-- | 5         | Infiltração Articular Guiada | NULL          |
-- Nenhum atendimento vinculado (NULL), pode excluir direto.


-- ETAPA 3: RELATÓRIOS GERENCIAIS

-- 3.1. Relatório de Cruzamento Completo (INNER JOIN + ORDER BY)
-- Pergunta: Quais atendimentos já foram finalizados, mostrando paciente, médico,
-- serviço feito, forma de pagamento e valor pago (do mais recente para o mais antigo e maior valor)?
SELECT 
    at.idAtendimento AS Atendimento,
    at.dataHoraInicio AS Data_Hora,
    p.nome AS Paciente,
    m.nome AS Medico,
    s.nomeServico AS Servico_Realizado,
    pg.formaPagamento AS Forma_Pagamento,
    pg.valorPago AS Valor_Pago
FROM Atendimento at
INNER JOIN Agendamento ag ON at.idAgendamento = ag.idAgendamento
INNER JOIN Paciente p ON ag.idPaciente = p.idPaciente
INNER JOIN Medico m ON ag.idMedico = m.idMedico
INNER JOIN Atendimento_Servico ats ON at.idAtendimento = ats.idAtendimento
INNER JOIN Servico s ON ats.idServico = s.idServico
INNER JOIN Pagamento pg ON at.idAtendimento = pg.idAtendimento
WHERE at.statusAtendimento = 'Finalizado'
ORDER BY at.dataHoraInicio DESC, pg.valorPago DESC;

-- Resultado:
-- | Atendimento | Data_Hora           | Paciente               | Medico                  | Servico_Realizado               | Forma_Pagamento   | Valor_Pago |
-- | 5           | 2026-11-13 11:00:00 | Eduarda Costa Mendes   | Dra. Beatriz Monteiro   | Sessão de Psicoterapia Breve    | Cartão de Crédito | 450.00     |
-- | 4           | 2026-11-12 16:20:00 | Diego Martins da Silva | Dr. Lucas Azevedo       | Raio-X Digital de Articulação   | Cartão de Débito  | 406.30     |
-- | 3           | 2026-11-11 14:10:00 | Carla Fernanda Rocha   | Dra. Camila Ribeiro     | Teste Rápido Painel Viral       | Convênio          | 367.90     |
-- | 2           | 2026-11-10 10:30:00 | Bruno Henrique Lima    | Dr. Rafael Nogueira     | Eletrocardiograma (ECG)         | Cartão de Crédito | 418.00     |
-- | 1           | 2026-11-10 09:05:00 | Ana Carolina Souza     | Dra. Helena Vasconcelos | Hemograma Completo              | PIX               | 281.30     |

-- 3.2. Relatório de Ociosidade ou Pendências (LEFT JOIN + WHERE ... IS NULL)
-- Pergunta: Quais pacientes ativos estão cadastrados mas nunca fizeram nenhum agendamento?
SELECT 
    p.idPaciente AS ID_Paciente,
    p.nome AS Nome_Paciente,
    p.cpf AS CPF,
    pe.email AS Email_Principal
FROM Paciente p
LEFT JOIN Paciente_Email pe ON p.idPaciente = pe.idPaciente AND pe.principal = TRUE
LEFT JOIN Agendamento ag ON p.idPaciente = ag.idPaciente
LEFT JOIN Atendimento at ON ag.idAgendamento = at.idAgendamento
WHERE p.ativo = TRUE
  AND ag.idAgendamento IS NULL
ORDER BY p.nome ASC;

-- Resultado:
-- | ID_Paciente | Nome_Paciente          | CPF         | Email_Principal          |
-- | 6           | Fernando Augusto Alves | 66677788899 | fernando.alves@email.com |

-- 3.3. Relatório de Indicadores e Agrupamento (INNER JOIN + GROUP BY + Agregações)
-- Pergunta: Quanto a clínica faturou por forma de pagamento (quantidade, total, ticket médio e descontos)?
SELECT 
    pg.formaPagamento AS Forma_Pagamento,
    COUNT(pg.idPagamento) AS Qtd_Transacoes,
    SUM(pg.valorPago) AS Receita_Total,
    ROUND(AVG(pg.valorPago), 2) AS Ticket_Medio,
    SUM(pg.valorDesconto) AS Total_Descontos
FROM Pagamento pg
INNER JOIN Atendimento at ON pg.idAtendimento = at.idAtendimento
INNER JOIN Agendamento ag ON at.idAgendamento = ag.idAgendamento
WHERE pg.statusPagamento = 'Aprovado'
GROUP BY pg.formaPagamento
ORDER BY Receita_Total DESC;

-- Resultado:
-- | Forma_Pagamento   | Qtd_Transacoes | Receita_Total | Ticket_Medio | Total_Descontos |
-- | Cartão de Crédito | 2              | 868.00        | 434.00       | 28.50           |
-- | Cartão de Débito  | 1              | 406.30        | 406.30       | 0.00            |
-- | Convênio          | 1              | 367.90        | 367.90       | 0.00            |
-- | PIX               | 1              | 281.30        | 281.30       | 0.00            |