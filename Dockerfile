FROM tomcat:9.0-jdk17-openjdk-slim

ENV CATALINA_OPTS="-XX:-UseContainerSupport"

# Limpia las aplicaciones por defecto de Tomcat
RUN rm -rf /usr/local/tomcat/webapps/*

# Copia tu archivo ByStyle.war directamente como aplicación raíz (ROOT.war)
COPY ByStyle.war /usr/local/tomcat/webapps/ROOT.war

# Descarga el conector de MySQL en lib de Tomcat para asegurar la conexión
RUN apt-get update && apt-get install -y --no-install-recommends curl ca-certificates \
    && curl -fsSL -o /usr/local/tomcat/lib/mysql-connector-j-8.4.0.jar \
       "https://repo1.maven.org/maven2/com/mysql/mysql-connector-j/8.4.0/mysql-connector-j-8.4.0.jar" \
    && rm -rf /var/lib/apt/lists/*

EXPOSE 8080
CMD ["catalina.sh", "run"]
