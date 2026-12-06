# Utilizar la última versión de Ubuntu
FROM ubuntu:latest

# Actualizar los paquetes e instalar Git y Nginx
RUN apt-get update && apt-get install -y git nginx

# Eliminar la página predeterminada de Nginx
RUN rm -f /var/www/html/index.nginx-debian.html

# Clonar el repositorio 2048 en el directorio de Nginx
RUN git clone https://github.com/josejuansanchez/2048.git /var/www/html/

# Indicar que se utilizará el puerto 80
EXPOSE 80

# Iniciar Nginx en primer plano
CMD ["nginx", "-g", "daemon off;"]