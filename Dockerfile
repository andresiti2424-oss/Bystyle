# syntax=docker/dockerfile:1

FROM eclipse-temurin:17-jdk-jammy AS build

WORKDIR /app

# Copia primero descriptores/dependencias si usas Maven/Gradle para aprovechar caché
COPY . .

# Diagnóstico opcional del contexto recibido en Railway (útil solo para depurar)
RUN echo "=== Contenido de /app ===" && find . -maxdepth 4 -not -path '*/.*'

# Instala herramientas necesarias y limpia caché de apt en una sola capa
RUN apt-get update \
    && apt-get install -y --no-install-recommends curl ca-certificates \
    && rm -rf /var/lib/apt/lists/* /tmp/* /var/tmp/*

# Prepara estructura WEB-INF y descarga el conector MySQL solo si no existe ya en el proyecto
RUN mkdir -p /war_build/WEB-INF/classes /war_build/WEB-INF/lib \
    && if ! find . -name "mysql-connector*.jar" | grep -q .; then \
        curl -fsSL -o /war_build/WEB-INF/lib/mysql-connector-j-8.4.0.jar \
            "https://repo1.maven.org/maven2/com/mysql/mysql-connector-j/8.4.0/mysql-connector-j-8.4.0.jar"; \
    fi

# --- Ajusta esta sección según tu estructura real (src/main/java, web/, lib/, etc.) ---
# Ejemplo de compilación de clases y empaquetado del .war:
# RUN javac -encoding UTF-8 -d /war_build/WEB-INF/classes $(find src -name "*.java")
# RUN cp -r web/* /war_build/ 2>/dev/null || true
# RUN jar -cvf /app/ROOT.war -C /war_build .
