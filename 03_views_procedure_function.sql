-- Avaliação Subjetiva 2 - Prática Avançada de Banco de Dados (MySQL 8.0+)
-- Aluno: Lucas Ferreira | Ciências da Computação - UniAteneu
-- Premissas (detalhadas no PDF):
--  1. O curso e a disciplina da matrícula vêm da turma (turmas.id_curso e turmas.id_disciplina).
--  2. Turma aberta é a que tem situacao = 'Aberta', que é o valor que aparece nas turmas.
--  3. Matrícula ativa é situacao = 'Ativo' (o banco só aceita 'Ativo' ou 'Inativo'). Só as ativas ocupam vaga.
--  4. A frequência está em porcentagem (75 = 75%) e a nota vai de 0 a 10.
--  5. "Já matriculado" quer dizer que existe qualquer matrícula desse aluno nessa turma.
--  6. Se a turma não tiver qtd_maxima_alunos, a procedure recusa, porque não dá para checar as vagas.
--  7. Na function, se a matrícula não existir, o retorno é NULL.
--
-- Questão 5 é só discursiva (está no PDF).

-- ============================================================
-- QUESTÃO 1 - vw_matriculas_academicas
-- ============================================================

CREATE OR REPLACE VIEW vw_matriculas_academicas AS
SELECT
    m.id_matricula,
    u.nome       AS nome_aluno,       -- o nome fica em usuarios, não em alunos
    c.nome       AS nome_curso,
    d.nome       AS nome_disciplina,
    t.turno      AS turno_turma,
    m.data_matricula,
    m.situacao   AS situacao_matricula,
    m.nota_final,
    m.frequencia_final
FROM matriculas  m
JOIN alunos      a ON a.id_aluno      = m.id_aluno
JOIN usuarios    u ON u.id_usuario    = a.id_usuario
JOIN turmas      t ON t.id_turma      = m.id_turma
JOIN cursos      c ON c.id_curso      = t.id_curso
JOIN disciplinas d ON d.id_disciplina = t.id_disciplina;

-- teste
SELECT * FROM vw_matriculas_academicas;

-- ============================================================
-- QUESTÃO 2 - view para coordenadores
-- ============================================================

-- só as colunas acadêmicas; cpf, endereço e contatos não entram na view
CREATE OR REPLACE SQL SECURITY DEFINER VIEW vw_coordenacao_alunos AS
SELECT
    u.nome       AS nome_aluno,
    c.nome       AS nome_curso,
    d.nome       AS nome_disciplina,
    m.nota_final,
    m.frequencia_final
FROM matriculas  m
JOIN alunos      a ON a.id_aluno      = m.id_aluno
JOIN usuarios    u ON u.id_usuario    = a.id_usuario
JOIN turmas      t ON t.id_turma      = m.id_turma
JOIN cursos      c ON c.id_curso      = t.id_curso
JOIN disciplinas d ON d.id_disciplina = t.id_disciplina;

-- exemplo de permissão (comentado: o nome do banco e do usuário variam)
-- GRANT SELECT ON seu_banco.vw_coordenacao_alunos TO 'coordenador'@'%';

-- teste
SELECT * FROM vw_coordenacao_alunos;

-- ============================================================
-- QUESTÃO 3 - sp_realizar_matricula
-- ============================================================

DELIMITER $$

DROP PROCEDURE IF EXISTS sp_realizar_matricula$$

CREATE PROCEDURE sp_realizar_matricula(IN p_id_aluno INT, IN p_id_turma INT)
BEGIN
    DECLARE v_turma_achada   TINYINT DEFAULT 1;
    DECLARE v_situacao_turma VARCHAR(10);
    DECLARE v_qtd_maxima     INT;
    DECLARE v_aluno_existe   INT DEFAULT 0;
    DECLARE v_ja_matriculado INT DEFAULT 0;
    DECLARE v_qtd_ativas     INT DEFAULT 0;

    -- v_turma_achada começa em 1 (achou). Quando um SELECT ... INTO não encontra linha,
    -- o MySQL executa este handler sozinho e troca o valor para 0 (não achou)
    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_turma_achada = 0;

    -- qualquer erro: desfaz a transação e repassa a mesma mensagem
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    IF p_id_aluno IS NULL OR p_id_turma IS NULL THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Informe o aluno e a turma.';
    END IF;

    START TRANSACTION;

    -- busca a situação da turma e trava a linha, para duas matrículas ao mesmo tempo
    -- não passarem do limite de vagas. Se a turma não existir, cai no handler acima
    SELECT situacao
      INTO v_situacao_turma
      FROM turmas
     WHERE id_turma = p_id_turma
       FOR UPDATE;

    -- busca o limite de alunos da turma e guarda em v_qtd_maxima
    SELECT qtd_maxima_alunos
      INTO v_qtd_maxima
      FROM turmas
     WHERE id_turma = p_id_turma;

    -- 1) turma existe? (v_turma_achada = 0 quer dizer que os SELECTs acima não acharam a turma)
    IF v_turma_achada = 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Turma não encontrada.';
    END IF;

    -- 2) turma aberta?
    IF IFNULL(v_situacao_turma, '') <> 'Aberta' THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'A turma não está aberta para matrícula.';
    END IF;

    -- 3) aluno existe?
    SELECT COUNT(*) INTO v_aluno_existe
      FROM alunos
     WHERE id_aluno = p_id_aluno;

    IF v_aluno_existe = 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Aluno não encontrado.';
    END IF;

    -- 4) já está matriculado nessa turma?
    SELECT COUNT(*) INTO v_ja_matriculado
      FROM matriculas
     WHERE id_aluno = p_id_aluno
       AND id_turma = p_id_turma;

    IF v_ja_matriculado > 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'O aluno já está matriculado nesta turma.';
    END IF;

    -- 5) ainda tem vaga? (conta só as matrículas ativas)
    IF v_qtd_maxima IS NULL THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'A turma não tem limite de alunos definido.';
    END IF;

    SELECT COUNT(*) INTO v_qtd_ativas
      FROM matriculas
     WHERE id_turma = p_id_turma
       AND situacao = 'Ativo';

    IF v_qtd_ativas >= v_qtd_maxima THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Turma lotada: não há vagas.';
    END IF;

    -- passou em tudo: grava a matrícula
    INSERT INTO matriculas (id_aluno, id_turma, data_matricula, situacao)
    VALUES (p_id_aluno, p_id_turma, CURDATE(), 'Ativo');

    COMMIT;

    SELECT LAST_INSERT_ID() AS id_matricula, 'Matrícula realizada.' AS mensagem;
END$$

DELIMITER ;

-- exemplos de chamada
-- CALL sp_realizar_matricula(1, 1);
-- CALL sp_realizar_matricula(1, 1);     -- repetida: erro
-- CALL sp_realizar_matricula(9999, 1);  -- aluno inexistente: erro

-- ============================================================
-- QUESTÃO 4 - fn_situacao_academica
-- ============================================================

DELIMITER $$

DROP FUNCTION IF EXISTS fn_situacao_academica$$

CREATE FUNCTION fn_situacao_academica(p_id_matricula INT)
RETURNS VARCHAR(30)
READS SQL DATA
BEGIN
    DECLARE v_nota       DECIMAL(5,2);
    DECLARE v_frequencia DECIMAL(5,2);
    DECLARE v_achou      TINYINT DEFAULT 1;

    -- matrícula inexistente
    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_achou = 0;

    SELECT nota_final, frequencia_final
      INTO v_nota, v_frequencia
      FROM matriculas
     WHERE id_matricula = p_id_matricula;

    IF v_achou = 0 THEN
        RETURN NULL;
    END IF;

    -- nota ou frequência sem valor: ainda não dá para classificar
    IF v_nota IS NULL OR v_frequencia IS NULL THEN
        RETURN 'Pendente';
    END IF;

    IF v_frequencia < 75 THEN
        RETURN 'Reprovado por frequência';
    END IF;

    IF v_nota >= 7.0 THEN
        RETURN 'Aprovado';
    END IF;

    RETURN 'Reprovado por nota';
END$$

DELIMITER ;

-- lista cada matrícula com a situação calculada
SELECT
    m.id_matricula,
    m.nota_final,
    m.frequencia_final,
    fn_situacao_academica(m.id_matricula) AS situacao_calculada
FROM matriculas m
ORDER BY m.id_matricula;
