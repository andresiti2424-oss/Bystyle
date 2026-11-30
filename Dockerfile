FROM tomcat:9.0-jdk17-temurin

# Eliminar aplicaciones por defecto de Tomcat
RUN rm -rf /usr/local/tomcat/webapps/*

# Copiar el WAR desde la raíz del repositorio como aplicación principal (ROOT)
COPY ByStyle.war /usr/local/tomcat/webapps/ROOT.war

# Evitar warnings/bloqueos de preferencias de Java en contenedores
ENV JAVA_OPTS="-Djava.util.prefs.systemRoot=/tmp/.java -Djava.util.prefs.userRoot=/tmp/.java/.userPrefs"

EXPOSE 8080

# Ajustar el puerto de Tomcat al que asigne Railway (o 8080 si no está definido) y arrancar
CMD ["sh", "-c", "sed -i \"s/port=\\\"8080\\\"/port=\\\"${PORT:-8080}\\\"/g\" /usr/local/tomcat/conf/server.xml && catalina.sh run"]
