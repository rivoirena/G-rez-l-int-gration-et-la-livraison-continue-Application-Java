# ---- Étape 1 : build Gradle (JDK 21) ----
FROM eclipse-temurin:21.0.13.1_2-jdk AS build
WORKDIR /workspace

COPY gradlew settings.gradle build.gradle ./
COPY gradle gradle
RUN sed -i 's/\r$//' gradlew && chmod +x gradlew && ./gradlew --version

COPY src src
# Le build exécute openApiGenerate, compile, puis package le WAR exécutable
RUN ./gradlew clean bootWar -x test --no-daemon

# ---- Étape 2 : exécution (JRE uniquement) ----
FROM eclipse-temurin:21.0.13.1_2-jre
WORKDIR /app

RUN groupadd --system spring && useradd --system --gid spring spring
COPY --from=build /workspace/build/libs/*.war app.war
USER spring

EXPOSE 8080
ENTRYPOINT ["java", "-jar", "app.war"]