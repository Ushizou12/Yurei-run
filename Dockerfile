# Etapa 1: Compilação (Build)
FROM eclipse-temurin:27-jdk AS build
WORKDIR /app

# Copia os arquivos do Maven Wrapper e o pom.xml primeiro (aproveita o cache do Docker)
COPY .mvn/ .mvn
COPY mvnw pom.xml ./

# Garante permissão de execução no script mvnw e baixa as dependências
RUN chmod +x mvnw
RUN ./mvnw dependency:go-offline

# Copia o código-fonte e gera o arquivo .jar pulando os testes
COPY src ./src
RUN ./mvnw package -DskipTests

# Etapa 2: Execução (Runtime)
FROM eclipse-temurin:27-jre
WORKDIR /app

# Copia apenas o .jar gerado na etapa anterior
COPY --from=build /app/target/*.jar app.jar

# Expõe a porta padrão da aplicação (altere se necessário)
EXPOSE 8080

# Comando para iniciar a aplicação
ENTRYPOINT ["java", "-jar", "app.jar"]
