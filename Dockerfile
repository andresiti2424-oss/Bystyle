FROM eclipse-temurin:11-jdk AS build

WORKDIR /app
COPY . .

# Descargar driver JDBC de MySQL 8.x si no viene ya en el proyecto
RUN apt-get update && apt-get install -y --no-install-recommends curl ca-certificates \
    && mkdir -p /war_build/WEB-INF/classes /war_build/WEB-INF/lib \
    && if ! find . -name "mysql-connector*.jar" | grep -q .; then \
         curl -fsSL -o /war_build/WEB-INF/lib/mysql-connector-j-8.4.0.jar \
         "https://repo1.maven.org/maven2/com/mysql/mysql-connector-j/8.4.0/mysql-connector-j-8.4.0.jar"; \
       fi \
    && rm -rf /var/lib/apt/lists/*

# Copiar JARs existentes del proyecto a WEB-INF/lib
RUN find . -name "*.jar" -exec cp {} /war_build/WEB-INF/lib/ \;

# Localizar carpeta web (donde está index.jsp o WEB-INF) y copiarla al WAR
RUN WEB_DIR=$(dirname "$(find . -name 'index.jsp' | head -n 1)") && \
    cp -r "$WEB_DIR"/* /war_build/

# Compilar todos los archivos .java encontrados usando el classpath de WEB-INF/lib y Tomcat
RUN find . -name "*.java" > /sources.txt && \
    cat /sources.txt && \
    LIB_CP=$(find /war_build/WEB-INF/lib -name "*.jar" | tr '\n' ':') && \
    javac -cp "$LIB_CP" -d /war_build/WEB-INF/classes @/sources.txt && \
    jar -cf /ByStyle.war -C /war_build .

FROM tomcat:9.0-jdk11-openjdk-slim

RUN rm -rf /usr/local/tomcat/webapps/*
COPY --from=build /ByStyle.war /usr/local/tomcat/webapps/ROOT.war

EXPOSE 8080
CMD ["catalina.sh", "run"]
