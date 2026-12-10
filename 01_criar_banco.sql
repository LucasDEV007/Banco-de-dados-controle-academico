-- Geração de Modelo físico - Controle Academico

DROP DATABASE if EXISTS controle_academico;

CREATE DATABASE controle_academico;

USE controle_academico;

CREATE TABLE usuarios (
	id_usuario INT PRIMARY KEY auto_increment,
	nome VARCHAR(100) NOT NULL,
	cpf CHAR(11) NOT NULL,
	genero CHAR(1) CHECK (genero in ('M','F','O')),
	data_nascimento DATE NOT NULL
);

CREATE TABLE alunos (
	id_aluno INT PRIMARY KEY auto_increment,
	id_usuario INT,
	situacao_academica varchar(50), 
	data_ingresso DATE NOT NULL,
FOREIGN KEY(id_usuario) REFERENCES usuarios (id_usuario)
);

CREATE TABLE professores (
	id_professor INT PRIMARY KEY auto_increment,
	id_usuario INT,
	data_admissao DATE NOT NULL,
	matricula CHAR(10) NOT NULL,
	maior_titulacao VARCHAR(100),
	regime_trabalho VARCHAR(100),
FOREIGN KEY(id_usuario) REFERENCES usuarios (id_usuario)
);

CREATE TABLE funcionarios_adm (
	id_funcionario INT PRIMARY KEY auto_increment,
	id_usuario INT,
	matricula_funcional CHAR(10) NOT NULL,
	cargo VARCHAR(50),
	setor VARCHAR(100),
	data_admissao DATE NOT NULL,
FOREIGN KEY(id_usuario) REFERENCES usuarios (id_usuario)
);

CREATE TABLE bolsista_integral (
	id_bolsista_integral INT PRIMARY KEY auto_increment,
	id_aluno INT,
	data_inicial DATE,
	data_final DATE,
	programa_concedente VARCHAR(100),
FOREIGN KEY(id_aluno) REFERENCES alunos (id_aluno)
);

CREATE TABLE bolsista_parcial (
	id_bolsitsta_parcial INT PRIMARY KEY auto_increment,
	id_aluno INT,
	programa_concedente VARCHAR(100),
	data_inicial DATE NOT NULL,
	data_final DATE,
	percentual_bolsa NUMERIC(5,2) CHECK(percentual_bolsa>0),
FOREIGN KEY(id_aluno) REFERENCES alunos (id_aluno)
);

CREATE TABLE endereco (
	id_endereco INT PRIMARY KEY auto_increment,
	id_usuario INT,
	logradouro VARCHAR(100),
	numero VARCHAR(10),
	complemento VARCHAR(100),
	bairro VARCHAR(100),
	cidade VARCHAR(100),
	uf CHAR(2),
	cep CHAR(8),
 FOREIGN KEY(id_usuario) REFERENCES usuarios (id_usuario)
);

CREATE TABLE telefone (
	id_telefone INT PRIMARY KEY auto_increment,
	id_usuario INT,
	telefone CHAR(11) NOT NULL,
 FOREIGN KEY(id_usuario) REFERENCES usuarios (id_usuario)
);

CREATE TABLE email (
	id_email INT PRIMARY KEY auto_increment,
	id_usuario INT,
	email VARCHAR(100) NOT NULL UNIQUE,
FOREIGN KEY(id_usuario) REFERENCES usuarios (id_usuario)
);

CREATE TABLE cursos (
	id_curso INT PRIMARY KEY auto_increment,
	qtd_semestre INT CHECK(qtd_semestre>0),
	situacao CHAR(1) NOT NULL CHECK (situacao in ('A','I','C')),
	data_criacao DATE NOT NULL,
	modalidade CHAR(1) CHECK (modalidade in ('P','D','H')),
	nome VARCHAR(100) NOT NULL,
	carga_horaria INT NOT NULL CHECK(carga_horaria>20),
	duracao_prevista INT
);

CREATE TABLE graduacao (
	id_curso_graduacao INT PRIMARY KEY auto_increment,
	id_curso INT,
	qtd_min_creditos INT CHECK(qtd_min_creditos>1),
FOREIGN KEY(id_curso) REFERENCES cursos (id_curso)
);

CREATE TABLE pos_graduacao (
	id_curso_pos INT PRIMARY KEY auto_increment,
	id_curso INT,
	tipo_pos VARCHAR(100) NOT NULL,
	ch_minima INT CHECK(ch_minima>0),
	requisito_ingresso VARCHAR(100) NOT NULL,
	gradu_academico VARCHAR(50),
FOREIGN KEY(id_curso) REFERENCES cursos (id_curso)
);

CREATE TABLE disciplinas (
	id_disciplina INT PRIMARY KEY auto_increment,
	nome varchar(100) NOT NULL,
	ementa TEXT,
	ch_teorica INT CHECK (ch_teorica>0),
	ch_pratica INT CHECK (ch_pratica>0),
	qtd_creditos INT CHECK (qtd_creditos>0)
);

CREATE TABLE pre_requisito (
	id_disciplina_pre INT PRIMARY KEY auto_increment,
	id_disciplina INT,
	data_inclusao DATE NOT NULL,
FOREIGN KEY(id_disciplina) REFERENCES disciplinas (id_disciplina)
);

CREATE TABLE alunos_cursos (
	id_aluno_curso INT PRIMARY KEY auto_increment,
	id_aluno INT,
	id_curso INT,
	data_ingresso DATE NOT NULL,
	numero_matricula CHAR(10),
	data_conclusao_desligamento DATE,
	situacao_ingresso CHAR(1) CHECK (situacao_ingresso in ('A','I','C')),
	forma_ingresso VARCHAR(100),
	turno VARCHAR(10),
FOREIGN KEY(id_aluno) REFERENCES alunos (id_aluno),
FOREIGN KEY(id_curso) REFERENCES cursos (id_curso)
);

CREATE TABLE disciplinas_cursos (
	id_disciplina_turma INT PRIMARY KEY auto_increment,
	id_curso INT,
	id_disciplina INT,
	semestre_recomendado CHAR(6),
	tipo_disciplina VARCHAR(20),
	carga_horaria INT CHECK (carga_horaria>0),
	data_inicio_vigencia DATE,
	data_final_vigencia DATE,
FOREIGN KEY(id_curso) REFERENCES cursos (id_curso),
FOREIGN KEY(id_disciplina) REFERENCES disciplinas (id_disciplina)
);

CREATE TABLE turmas (
	id_turma INT PRIMARY KEY auto_increment,
	id_curso INT,
	id_disciplina INT,
	situacao VARCHAR(10),
	turno VARCHAR(20),
	qtd_maxima_alunos INT,
	dia_semana CHAR(3),
	horario VARCHAR(4) CHECK (horario in ('AB','CD','ABCD')),
FOREIGN KEY(id_curso) REFERENCES cursos (id_curso),
FOREIGN KEY(id_disciplina) REFERENCES disciplinas (id_disciplina)
);

CREATE TABLE matriculas (
	id_matricula INT PRIMARY KEY auto_increment,
	id_aluno INT,
	id_turma INT,
	resultado_final CHAR(10) CHECK(resultado_final in ('Aprovado','Reprovado','Trancado','Abandono')),
	nota_final NUMERIC(5,2),
	frequencia_final NUMERIC(5,2),
	data_matricula DATE NOT NULL,
	situacao VARCHAR(10) CHECK(situacao in ('Ativo','Inativo')),
FOREIGN KEY(id_aluno) REFERENCES alunos (id_aluno),
FOREIGN KEY(id_turma) REFERENCES turmas (id_turma)
);

CREATE TABLE salas (
	id_sala INT PRIMARY KEY auto_increment,
	id_turma INT,
	bloco VARCHAR(20) NOT NULL,
	capacidade INT NOT NULL,
FOREIGN KEY(id_turma) REFERENCES turmas (id_turma)
);

CREATE TABLE professores_turmas (
	id_professor_turma INT PRIMARY KEY auto_increment,
	id_professor INT,
	id_turma INT,
	data_atribuicao DATE NOT NULL,
	carga_horaria INT,
FOREIGN KEY(id_professor) REFERENCES professores (id_professor),
FOREIGN KEY(id_turma) REFERENCES turmas (id_turma)
);

CREATE TABLE area_formacao (
	id_area_formacao INT PRIMARY KEY auto_increment,
	id_professor INT,
	area_formacao VARCHAR(100),
FOREIGN KEY(id_professor) REFERENCES professores (id_professor)
);


