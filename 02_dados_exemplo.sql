-- Dados fictícios para testar as views, a procedure e a function.
-- Rode depois do 01_criar_banco.sql.
USE controle_academico;

INSERT INTO usuarios (nome, cpf, genero, data_nascimento) VALUES
('Ana Souza',    '00000000001', 'F', '2005-03-10'),
('Bruno Lima',   '00000000002', 'M', '2004-07-22'),
('Carla Mendes', '00000000003', 'F', '2005-11-05'),
('Diego Alves',  '00000000004', 'M', '2004-01-18'),
('Elisa Rocha',  '00000000005', 'F', '2005-09-30'),
('Felipe Costa', '00000000006', 'M', '2004-12-12');

INSERT INTO alunos (id_usuario, data_ingresso) VALUES
(1, '2026-02-01'), (2, '2026-02-01'), (3, '2026-02-01'),
(4, '2026-02-01'), (5, '2026-02-01'), (6, '2026-02-01');

INSERT INTO cursos (qtd_semestre, situacao, data_criacao, modalidade, nome, carga_horaria, duracao_prevista)
VALUES (8, 'A', '2020-01-01', 'P', 'Ciência da Computação', 3200, 8);

INSERT INTO disciplinas (nome, ch_teorica, ch_pratica, qtd_creditos) VALUES
('Banco de Dados', 40, 40, 4),
('Algoritmos Computacionais', 40, 40, 4),
('Redes de Computadores', 40, 40, 4);

-- turma 1: aberta, limite 3 (vai ter 2 ativos: sobra 1 vaga)
-- turma 2: aberta, limite 2 (vai ter 2 ativos: lotada)
-- turma 3: fechada
INSERT INTO turmas (id_curso, id_disciplina, situacao, turno, qtd_maxima_alunos, dia_semana, horario) VALUES
(1, 1, 'Aberta',  'Noite', 3,  'SEG', 'AB'),
(1, 2, 'Aberta',  'Noite', 2,  'TER', 'CD'),
(1, 3, 'Fechada', 'Noite', 30, 'QUA', 'AB');

INSERT INTO matriculas (id_aluno, id_turma, nota_final, frequencia_final, data_matricula, situacao) VALUES
(1, 1, 8.50, 92.00, '2026-02-05', 'Ativo'),   -- Aprovado
(2, 1, 5.00, 85.00, '2026-02-05', 'Ativo'),   -- Reprovado por nota
(3, 2, 9.00, 60.00, '2026-02-05', 'Ativo'),   -- Reprovado por frequência
(4, 2, NULL, NULL,  '2026-02-05', 'Ativo');   -- Pendente
