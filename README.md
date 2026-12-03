# Yurei-run

Jogo 2D de **endless runner** com tema de folclore japonês, integrado a uma aplicação web em **Java Spring Boot** com banco **PostgreSQL**. Trabalho final da disciplina **Desenvolvimento Web II (2026)**.

A personagem **Yurei** (uma fantasma) corre para a frente enquanto yokais surgem no caminho. O jogo é feito no **Godot** e conversa com o backend por uma API REST. O backend guarda jogadores, recordes, partidas e skins, e oferece telas web para consultar o ranking e gerenciar as skins.

## Integrantes

- Nicolas Paulo Portulan de Araujo
- `[A CONFIRMAR: nome do colega]`

## Tecnologias

| Parte | Tecnologia |
|---|---|
| Backend | Java 27, Spring Boot 4.1.2, Spring Data JPA, Thymeleaf, Bean Validation |
| Build | Maven (Maven Wrapper incluído) |
| Banco de dados | PostgreSQL (`[A CONFIRMAR: versão]`) |
| Jogo | Godot 4.7 (GDScript, renderizador Compatibility) |

## Arquitetura

```
Godot (jogo)  ──HTTP/JSON──►  Spring Boot  ──►  PostgreSQL
                              API REST + telas Thymeleaf
```

Pacotes Java (`n.m.com.br.Yurei_run`): `model`, `repository` (camada de persistência, equivalente ao DAO), `service`, `controller`, `dto`, `handler`.

## Pré-requisitos

- JDK 27
- PostgreSQL em execução em `localhost`
- Godot 4.7 (para abrir o jogo)

## Como executar

### 1. Banco de dados

Crie o banco `yurei_run` no PostgreSQL (usuário `postgres`):

```sql
CREATE DATABASE yurei_run;
```

As tabelas são criadas automaticamente pelo Hibernate na primeira execução (`spring.jpa.hibernate.ddl-auto=update`). Scripts SQL de entrega: `[A CONFIRMAR]`.

### 2. Senha do banco

A senha do usuário `postgres` é lida da variável de ambiente `DB_PASSWORD`. Defina-a antes de executar a aplicação.

### 3. Backend

Na raiz do projeto:

```bash
./mvnw spring-boot:run
```

No Windows: `mvnw.cmd spring-boot:run`. Também é possível executar `YureiRunApplication` pelo IntelliJ IDEA. A aplicação sobe em `http://localhost:8080`.

`[A CONFIRMAR]` Comando verificado por execução.

### 4. Jogo

1. Abra o Godot 4.7 e importe a pasta `yūrei-run-jogo` (arquivo `project.godot`).
2. Com o backend em execução, aperte **F5**.

O endereço do servidor está fixo como `http://localhost:8080` no script da tela inicial, então o backend precisa estar rodando na mesma máquina.

## Telas web e API

| Tela | Endereço |
|---|---|
| Menu | `/` |
| Ranking (Top 10) | `/ranking` |
| Skins (listar, incluir, editar, excluir) | `/skins` |

| Método | Rota | Descrição |
|---|---|---|
| POST | `/api/jogadores` | Cria ou identifica o jogador pelo nickname |
| POST | `/api/partidas` | Registra a distância de uma partida, atualiza moedas e recorde |
| GET | `/api/rankings` | Retorna o Top 10 |

## Status das funcionalidades

| Funcionalidade | Status |
|---|---|
| Cadastro completo de Skin (incluir, editar, excluir, listar) | Implementado e testado |
| Ranking Top 10 (tela e API) | Implementado `[A CONFIRMAR: teste]` |
| Identificação do jogador pelo nickname (Godot → API → banco) | Implementado e testado |
| Registro de partida pela API (`/api/partidas`) | Implementado no backend; integração com o jogo ainda não feita |
| Cena de teste do jogo (personagem animada e chão com tiles) | Em desenvolvimento |
| Jogo jogável (corrida, obstáculos, game over) | **Não implementado** |
| Conversão de distância em moedas | Implementado no backend (1 moeda a cada 10 de distância, configurável em `app.moedas.razao`) |
| Loja de skins (compra e equipar) | **Não implementado** |

## Planejado (ainda não implementado)

Ideias de design do jogo, em ordem de prioridade:

- **Corrida automática:** a personagem corre sozinha para a frente, com contador de distância em metros.
- **Voo com stamina:** a personagem pode voar para cima, mas por tempo limitado, para não evitar todos os inimigos voando.
- **Spawn contínuo de inimigos** conforme o jogador avança.
- **Final do jogo:** a fase termina quando o jogador atinge uma distância específica (`[A DEFINIR]`).
- **Yokais inimigos** (meta de 5, se houver tempo):
  - **Shikigami:** carrega uma foice e ataca quando o jogador se aproxima.
  - **Gozu** e **Mezu:** comportamento ainda não definido.
  - **Wanyudo:** roda que vem quicando na direção do jogador; evita-se deslizando.
  - **Kasha:** inimigo aéreo, que impede o jogador de ficar sempre voando.
- **Jogo no navegador:** exportação web do Godot e hospedagem online, para qualquer pessoa jogar sem executar o projeto localmente (`[A CONFIRMAR]`).

## Limitações conhecidas

- O endereço da API está fixo em `localhost:8080` no jogo.
- Após o login, a tela inicial ainda não leva à tela do jogo.
