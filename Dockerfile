FROM eclipse-temurin:17-jdk AS build

WORKDIR /app
COPY . .

RUN apt-get update && apt-get install -y --no-install-recommends curl ca-certificates \
    && mkdir -p /war_build/WEB-INF/classes /war_build/WEB-INF/lib \
    && if ! find . -name "mysql-connector*.jar" | grep -q .; then \
         curl -fsSL -o /war_build/WEB-INF/lib/mysql-connector-j-8.4.0.jar \
         "https://repo1.maven.org/maven2/com/mysql/mysql-connector-j/8.4.0/mysql-connector-j-8.4.0.jar"; \
       fi \
    && rm -rf /var/lib/apt/lists/*

RUN find . -name "*.jar" -exec cp {} /war_build/WEB-INF/lib/ \;

RUN WEB_DIR=$(dirname "$(find . -name 'index.jsp' | head -n 1)") && \
    cp -r "$WEB_DIR"/* /war_build/

RUN find . -name "*.java" > /sources.txt && \
    if [ -s /sources.txt ]; then \
      LIB_CP=$(find /war_build/WEB-INF/lib -name "*.jar" | tr '\n' ':') && \
      javac -cp "$LIB_CP" -d /war_build/WEB-INF/classes @/sources.txt; \
    else \
      echo "Aviso: no se encontraron archivos .java en /app"; \
    fi && \
    jar -cf /ByStyle.war -C /war_build .

FROM tomcat:9.0-jdk17-openjdk-slim

ENV CATALINA_OPTS="-XX:-UseContainerSupport"

RUN rm -rf /usr/local/tomcat/webapps/*
COPY --from=build /ByStyle.war /usr/local/tomcat/webapps/ROOT.war

EXPOSE 8080
CMD ["catalina.sh", "run"]
