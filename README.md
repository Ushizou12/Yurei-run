# Yurei-run

Jogo 2D de **endless runner** com tema de folclore japonês, integrado a uma aplicação web em **Java Spring Boot** com banco **PostgreSQL**. Trabalho final da disciplina **Desenvolvimento Web II (2026)**.

A personagem **Yurei** (uma fantasma) corre para a frente enquanto yokais surgem no caminho. O jogo é feito no **Godot** e conversa com o backend por uma API REST. O backend guarda jogadores, recordes, partidas e skins, e oferece telas web para consultar o ranking e gerenciar as skins.

## Integrantes

- Nicolas Paulo Portulan de Araujo
- Matheus Nascimento Evangelista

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
2. Com o backend em execução, aperte **F5**. O jogo abre na tela inicial.
3. Digite um nickname e clique em **Entrar**. Após o login, o jogo carrega a cena principal (`main`).
4. Na cena principal, a personagem corre sozinha para a frente. Segure **Espaço** para voar (consome stamina; a stamina recarrega quando a personagem está no chão).
5. **Temporário:** como ainda não há inimigos, aperte **Esc** para encerrar a partida. A distância percorrida é enviada ao backend, que registra a partida, converte a distância em moedas e atualiza o recorde. O resultado aparece no painel de saída do Godot.

O endereço do servidor está fixo como `http://localhost:8080` nos scripts do jogo, então o backend precisa estar rodando na mesma máquina.

Sempre inicie o jogo pela tela inicial (F5). Se a cena `main` for executada direto (F6), o jogador não passou pelo login, o `jogador_id` fica `0` e o backend responde 404 ao registrar a partida.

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

### Registro de partida (`POST /api/partidas`)

Requisição (os nomes dos campos seguem o `PartidaRequest`, em camelCase):

```json
{ "jogadorId": 1, "distancia": 39 }
```

Resposta `201 Created`:

```json
{
  "distancia": 39,
  "moedasGanhas": 3,
  "moedasTotais": 3,
  "melhorScore": 39,
  "novoRecorde": true
}
```

Responde `404` se o jogador não existir e `400` se a distância for nula ou negativa.

## Status das funcionalidades

| Funcionalidade | Status |
|---|---|
| Cadastro completo de Skin (incluir, editar, excluir, listar) | Implementado e testado |
| Ranking Top 10 (tela e API) | Implementado `[A CONFIRMAR: teste]` |
| Identificação do jogador pelo nickname (Godot → API → banco) | Implementado e testado |
| Transição da tela inicial para a cena principal após o login | Implementado e testado |
| Registro de partida pela API (`/api/partidas`) e integração com o jogo | Implementado e testado (partida de 39 m registrada no banco, com 3 moedas ganhas) |
| Cena principal do jogo (personagem animada, chão com tiles, câmera) | Implementado |
| Corrida automática com contador de distância (HUD) | Implementado |
| Voo com stamina (HUD com a chama de stamina) | Implementado |
| Conversão de distância em moedas | Implementado e testado (1 moeda a cada 10 de distância, configurável em `app.moedas.razao`) |
| Fim de partida | Parcial: o envio do resultado funciona, mas é disparado pela tecla Esc (temporária) |
| Jogo jogável completo (obstáculos, inimigos, game over) | **Não implementado** |
| Loja de skins (compra e equipar) | **Não implementado** |

## Planejado (ainda não implementado)

Ideias de design do jogo, em ordem de prioridade:

- **Spawn contínuo de inimigos** conforme o jogador avança.
- **Game over por colisão:** o envio da partida para `/api/partidas` já está pronto (usa o `jogador_id` guardado no autoload `Global`). Falta o jogo emitir o sinal `morreu` ao colidir com um inimigo, no lugar da tecla Esc, e mostrar uma tela de game over com as moedas ganhas.
- **Moedas na interface:** exibir o saldo de moedas do jogador (já guardado em `Global.moedas`) no jogo.
- **Final do jogo:** a fase termina quando o jogador atinge uma distância específica (`[A DEFINIR]`).
- **Yokais inimigos** (meta de 5, se houver tempo):
  - **Shikigami:** carrega uma foice e ataca quando o jogador se aproxima.
  - **Gozu** e **Mezu:** comportamento ainda não definido.
  - **Wanyudo:** roda que vem quicando na direção do jogador; evita-se deslizando.
  - **Kasha:** inimigo aéreo, que impede o jogador de ficar sempre voando.
- **Jogo no navegador:** exportação web do Godot e hospedagem online, para qualquer pessoa jogar sem executar o projeto localmente (`[A CONFIRMAR]`).

## Limitações conhecidas

- O endereço da API está fixo em `localhost:8080` no jogo.
- A cena principal ainda não tem obstáculos nem game over por colisão; a partida só termina pela tecla Esc (temporária), que envia a distância ao backend.
- O resultado da partida (moedas ganhas e totais) só é mostrado no painel de saída do Godot, ainda não na interface do jogo.
- Algumas pastas do projeto Godot têm maiúsculas (`Main`, `Player`, `HUD`), mas as referências nos arquivos usam minúsculas. Isso funciona no Windows, mas pode falhar no Linux e na exportação web.
