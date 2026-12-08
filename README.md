# Yurei-run

Jogo 2D de **endless runner** com tema de folclore japonês, integrado a uma aplicação web em **Java Spring Boot** com banco **PostgreSQL**. Trabalho final da disciplina **Desenvolvimento Web II (2026)**.

A personagem **Ema** (uma fantasma) corre para a frente enquanto yokais surgem no caminho. O jogo é feito no **Godot**, exportado para a web e servido pelo próprio backend. Ele conversa com a aplicação por uma API REST. O backend guarda jogadores, recordes, partidas e skins, e oferece telas web para consultar o ranking e gerenciar as skins.

**Aplicação online:** https://yureirun.onrender.com/jogo/index.html

## Integrantes

- Nicolas Paulo Portulan de Araujo
- Matheus Nascimento Evangelista

## Tecnologias

| Parte | Tecnologia |
|---|---|
| Backend | Java 27, Spring Boot 4.1.2, Spring Data JPA, Thymeleaf, Bean Validation |
| Build | Maven (Maven Wrapper incluído) e Docker |
| Banco de dados | PostgreSQL (Neon em produção) `[A CONFIRMAR: versão]` |
| Hospedagem | Render (aplicação, via Dockerfile) e Neon (banco) |
| Jogo | Godot 4.7 (GDScript, renderizador Compatibility), exportado para Web |

## Arquitetura

```
Navegador ── carrega /jogo/index.html (Godot Web, arquivos estáticos do Spring)
    │
    └──HTTP/JSON──►  Spring Boot  ──►  PostgreSQL (Neon)
                     API REST + telas Thymeleaf
```

O jogo exportado fica em `src/main/resources/static/jogo/` e é servido pela mesma aplicação que expõe a API. Por isso, no navegador, o jogo usa o endereço de onde foi carregado (`window.location.origin`) para chamar a API, sem problemas de CORS. Ao rodar pelo editor do Godot, o endereço é `http://localhost:8080`.

Pacotes Java (`n.m.com.br.Yurei_run`): `config`, `model`, `repository` (camada de persistência, equivalente ao DAO), `service`, `controller`, `dto`, `handler`.

## Variáveis de ambiente

| Variável | Descrição | Padrão |
|---|---|---|
| `DB_URL` | URL JDBC do banco | `jdbc:postgresql://localhost/yurei_run` |
| `DB_USER` | Usuário do banco | `postgres` |
| `DB_PASSWORD` | Senha do banco | (obrigatória) |
| `PORT` | Porta HTTP (o Render define sozinho) | `8080` |
| `SHOW_SQL` | Mostra as consultas SQL no log | `false` |

Nunca coloque senhas ou strings de conexão no código ou no repositório. Use sempre variáveis de ambiente.

## Pré-requisitos (execução local)

- JDK 27
- PostgreSQL em execução em `localhost` (ou um banco no Neon)
- Godot 4.7 (apenas para editar o jogo)

## Como executar localmente

### 1. Banco de dados

Crie o banco `yurei_run` no PostgreSQL (usuário `postgres`):

```sql
CREATE DATABASE yurei_run;
```

As tabelas (`tb_jogador`, `tb_partida`, `tb_skin`) são criadas automaticamente pelo Hibernate na primeira execução (`spring.jpa.hibernate.ddl-auto=update`). Scripts SQL de entrega: `[A CONFIRMAR]`.

Para usar um banco no Neon, defina `DB_URL`, `DB_USER` e `DB_PASSWORD` no formato JDBC, por exemplo:

```
DB_URL=jdbc:postgresql://HOST_DO_NEON/neondb?sslmode=require
```

### 2. Backend

Defina a senha e execute na raiz do projeto.

Linux/macOS:

```bash
export DB_PASSWORD=sua_senha
./mvnw spring-boot:run
```

Windows (PowerShell):

```powershell
$env:DB_PASSWORD="sua_senha"
.\mvnw.cmd spring-boot:run
```

Também é possível executar `YureiRunApplication` pelo IntelliJ IDEA. A aplicação sobe em `http://localhost:8080`.

### 3. Jogo

**Pelo navegador (versão exportada):** com o backend rodando, abra `http://localhost:8080/jogo/index.html`.

**Pelo editor do Godot:**

1. Abra o Godot 4.7 e importe a pasta `yurei-run-jogo` (arquivo `project.godot`).
2. Com o backend em execução, aperte **F5**. O jogo abre na tela inicial.

Sempre inicie o jogo pela tela inicial. Se a cena `main` for executada direto (F6), o jogador não passou pela identificação, o `jogador_id` fica `0` e o backend responde 404 ao registrar a partida.

## Como jogar

1. Digite um nickname e clique em **Entrar**. Não há senha nem conta: o backend encontra o jogador com esse nome ou cria um novo.
2. A personagem corre sozinha para a frente. Segure **Espaço** para voar. Voar consome stamina, e a stamina recarrega quando a personagem está no chão.
3. Yokais surgem à frente. Encostar neles encerra a partida.
4. Ao fim da partida, a distância percorrida é enviada ao backend, que registra a partida, converte a distância em moedas (1 moeda a cada 10 m, configurável em `app.moedas.razao`) e atualiza o recorde. Em seguida, o jogo volta para a tela inicial.
5. O botão **Ranking** da tela inicial mostra o Top 10.
6. **Temporário:** a tecla **Esc** também encerra a partida, para facilitar testes.

## Telas web e API

| Tela | Endereço |
|---|---|
| Menu | `/` |
| Jogo | `/jogo/index.html` |
| Ranking (Top 10) | `/ranking` |
| Skins (listar, incluir, editar, excluir) | `/skins` |

| Método | Rota | Descrição |
|---|---|---|
| POST | `/api/jogadores` | Cria ou identifica o jogador pelo nickname |
| POST | `/api/partidas` | Registra a distância de uma partida, atualiza moedas e recorde |
| GET | `/api/rankings` | Retorna o Top 10 |

As rotas `/api/**` aceitam requisições de outras origens (`CorsConfig`), com os métodos GET, POST e OPTIONS.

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

## Deploy (Render + Neon)

### Neon (banco)

1. Crie um projeto no Neon e copie host, usuário e senha.
2. Monte a URL no formato JDBC: `jdbc:postgresql://HOST/NOME_DO_BANCO?sslmode=require` (sem `channel_binding`, e com usuário e senha separados).
3. As tabelas são criadas sozinhas na primeira execução da aplicação.

### Render (aplicação)

1. Em **New → Web Service**, conecte o repositório do GitHub.
2. **Runtime:** Docker (o Render usa o `Dockerfile` da raiz).
3. Em **Environment Variables**, defina `DB_URL`, `DB_USER` e `DB_PASSWORD`. Não é preciso definir `PORT`.
4. Em **Advanced → Health Check Path**, use `/`.
5. A cada `git push`, o Render reconstrói e publica a aplicação.

O `Dockerfile` tem duas etapas: compila o `.jar` com o JDK e executa com o JRE, limitando a memória da JVM para caber no plano gratuito.

### Atualizando o jogo na versão online

O jogo online é o que está exportado em `src/main/resources/static/jogo/`. Depois de alterar o projeto Godot:

1. No Godot, use **Projeto → Exportar → Exportar projeto** com o preset `yurei run` (Web). O destino já está configurado para `../src/main/resources/static/jogo/index.html`.
2. Faça commit e push dos arquivos da pasta `static/jogo` (principalmente `index.pck`).
3. Aguarde o deploy no Render e recarregue a página com **Ctrl+Shift+R** para ignorar o cache do navegador.

Rodar com F5 no editor não atualiza a versão exportada.

## Status das funcionalidades

| Funcionalidade | Status |
|---|---|
| Cadastro completo de Skin (incluir, editar, excluir, listar) | Implementado e testado |
| Ranking Top 10 (tela web e API) | Implementado |
| Ranking Top 10 dentro do jogo (painel na tela inicial) | Implementado |
| Identificação do jogador pelo nickname (Godot → API → banco) | Implementado e testado |
| Transição da tela inicial para a cena principal | Implementado e testado |
| Registro de partida pela API (`/api/partidas`) e integração com o jogo | Implementado e testado |
| Conversão de distância em moedas | Implementado e testado |
| Cena principal (personagem animada, chão com tiles, parallax, câmera) | Implementado |
| Corrida automática com contador de distância (HUD) | Implementado |
| Voo com stamina (HUD com a chama de stamina) | Implementado |
| Geração contínua de inimigos, com dificuldade crescente | Implementado |
| Inimigos: Wanyudo e Shinigami | Implementado |
| Game over por colisão com inimigo, enviando a partida ao backend | Implementado |
| Música durante a partida | Implementado |
| Exportação web do Godot e hospedagem (Render + Neon) | Implementado |
| Tela de game over com moedas ganhas | **Não implementado** (o resultado só aparece no painel de saída do Godot) |
| Moedas na interface do jogo | **Não implementado** |
| Demais yokais (Gozu, Mezu, Kasha) | **Não implementado** |
| Final do jogo por distância | **Não implementado** |
| Loja de skins (compra e equipar) | **Não implementado** |

## Inimigos

- **Wanyudo:** roda que vem quicando na direção do jogador.
- **Shinigami:** carrega uma foice e ataca uma vez quando o jogador entra na zona de detecção.

O gerador (`gerador_inimigos.gd`) sorteia o inimigo e o intervalo entre eles. No início, os inimigos surgem a cada 3 a 5 segundos. Ao longo de 90 segundos, o intervalo diminui para 1,5 a 2,5 segundos. Para adicionar um novo inimigo, basta incluir a cena na lista `cenas_inimigos` do gerador.

## Planejado (ainda não implementado)

- **Tela de game over** com as moedas ganhas, no lugar do retorno direto à tela inicial.
- **Moedas na interface:** exibir o saldo de moedas do jogador (já guardado em `Global.moedas`).
- **Mais yokais** (meta de 5, se houver tempo):
  - **Gozu** e **Mezu:** comportamento ainda não definido.
  - **Kasha:** inimigo aéreo, que impede o jogador de ficar sempre voando.
- **Final do jogo:** a fase termina quando o jogador atinge uma distância específica (`[A DEFINIR]`).
- **Loja de skins:** compra com moedas e equipar a skin no jogo.

## Limitações conhecidas

- **Plano gratuito do Render:** o serviço adormece após cerca de 15 minutos sem acesso, e a primeira visita pode levar cerca de 50 segundos. O Neon também suspende o banco quando ocioso, então a primeira requisição pode demorar alguns segundos.
- **Cache do navegador:** depois de reexportar o jogo, o navegador pode continuar usando o `index.pck` antigo. Recarregue com Ctrl+Shift+R.
- **Sem autenticação de jogadores:** qualquer pessoa pode usar o nickname de outra.
- **A tela `/skins` é pública:** qualquer pessoa com o link pode incluir, editar e excluir skins.
- O resultado da partida (moedas ganhas e totais) só é mostrado no painel de saída do Godot, não na interface do jogo.
- A tecla Esc ainda encerra a partida (recurso de teste).
- Algumas pastas do projeto Godot têm maiúsculas (`Main`, `Fonts`, `Img`), mas as referências nos arquivos usam minúsculas. Isso funciona no Windows e pode falhar em sistemas que diferenciam maiúsculas de minúsculas. Vale padronizar tudo em minúsculas.

## Créditos

- Música da partida: "Spooky Scary Skeletons" `[A CONFIRMAR: autoria e licença de uso]`.
- Fonte: Upheaval (`upheavtt.ttf`) `[A CONFIRMAR: licença]`.
- Arte (sprites, tiles e fundos): Nicolas Paulo Portulan de Araujo.
