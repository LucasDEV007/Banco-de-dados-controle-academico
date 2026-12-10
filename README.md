# Banco de Dados - Controle Acadêmico (MySQL)

Trabalho da disciplina **Prática Avançada de Banco de Dados** (Centro Universitário Ateneu - UniAteneu, 2026).
Aqui eu uso **views**, uma **stored procedure** e uma **function** em cima de um banco de controle acadêmico (alunos, cursos, disciplinas, turmas e matrículas).

> O modelo das tabelas (`01_criar_banco.sql`) foi fornecido pelo professor nas aulas. O que eu fiz foi o `03_views_procedure_function.sql`.

## O que tem aqui

| Arquivo | O que faz |
|---|---|
| `sql/01_criar_banco.sql` | Cria o banco `controle_academico` e as tabelas (**recria o banco, apagando o que já existir com esse nome**) |
| `sql/02_dados_exemplo.sql` | Dados fictícios para testar |
| `sql/03_views_procedure_function.sql` | As views, a procedure e a function |

## Objetos criados

| Objeto | Para que serve |
|---|---|
| `vw_matriculas_academicas` | Junta matrícula, aluno, curso, disciplina e turma, para a secretaria não repetir os JOINs |
| `vw_coordenacao_alunos` | Só nome, curso, disciplina, nota e frequência. Não mostra CPF nem endereço |
| `sp_realizar_matricula(aluno, turma)` | Valida e faz a matrícula (turma existe e está aberta, aluno existe, não está duplicado e ainda tem vaga) |
| `fn_situacao_academica(id_matricula)` | Devolve Aprovado, Reprovado por frequência, Reprovado por nota ou Pendente |

## Como executar

Precisa de MySQL 8.0 ou superior (testei no MySQL Workbench). Rode os arquivos nesta ordem:

```sql
SOURCE sql/01_criar_banco.sql;
SOURCE sql/02_dados_exemplo.sql;
SOURCE sql/03_views_procedure_function.sql;
```

## Testando

Com os dados de exemplo, a turma 1 tem uma vaga, a turma 2 está lotada e a turma 3 está fechada:

```sql
CALL sp_realizar_matricula(5, 1);   -- Matrícula realizada
CALL sp_realizar_matricula(6, 2);   -- Erro: Turma lotada
CALL sp_realizar_matricula(1, 1);   -- Erro: O aluno já está matriculado nesta turma
CALL sp_realizar_matricula(6, 3);   -- Erro: A turma não está aberta para matrícula
CALL sp_realizar_matricula(99, 1);  -- Erro: Aluno não encontrado

SELECT id_matricula, nota_final, frequencia_final,
       fn_situacao_academica(id_matricula) AS situacao
FROM matriculas;
```

Resultado da function com os dados de exemplo:

| nota | frequência | situação |
|---|---|---|
| 8,5 | 92 | Aprovado |
| 5,0 | 85 | Reprovado por nota |
| 9,0 | 60 | Reprovado por frequência |
| NULL | NULL | Pendente |

## O que eu aprendi

- A view guarda só a consulta, não os dados. Ela organiza e ajuda na segurança, mas não deixa a consulta mais rápida sozinha.
- A procedure serve para operações com várias etapas (validar, inserir e desfazer se der erro), usando `SIGNAL`, handlers e transação.
- Na function é preciso tratar `NULL` antes de comparar, senão uma nota vazia vira "Reprovado por nota" por engano.

## Autor

Lucas Ferreira - estudante de Ciência da Computação (UniAteneu)
[LinkedIn](https://www.linkedin.com/in/lucas-ferreira-de-morais-81a564399)
