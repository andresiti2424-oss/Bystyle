
# Imagen oficial de Tomcat 9 con Java 11
FROM tomcat:9.0-jdk11-openjdk-slim

# Eliminar aplicaciones predeterminadas
RUN rm -rf /usr/local/tomcat/webapps/*

# Copiar la aplicación web compilada
COPY web/ /usr/local/tomcat/webapps/ROOT/

# Puerto de Railway
EXPOSE 8080

# Iniciar Tomcat
CMD ["catalina.sh", "run"]
