# Práctica 3.4. Dockerizar una web estática y publicarla en Docker Hub

## 1. Datos de la práctica

- **Repositorio de GitHub:** https://github.com/danimontoyadoucet/practica-3.4
- **Repositorio de Docker Hub:** https://hub.docker.com/r/danii2005/nginx-2048
- **Aplicación desplegada:** http://18.214.20.250
- **IP pública de EC2:** `18.214.20.250`

El objetivo de esta práctica es crear una imagen Docker que contenga una aplicación web estática, publicarla en Docker Hub y posteriormente desplegarla en una instancia EC2 de AWS utilizando Docker Compose.

La aplicación web utilizada es el juego 2048, obtenido del repositorio de GitHub del profesor.

## 2. Preparación del entorno

Para realizar esta práctica reutilicé la instancia EC2 de AWS que había utilizado en la práctica anterior.

Como Docker y Docker Compose ya estaban instalados, no fue necesario volver a instalarlos.

Primero comprobé que no hubiera contenedores ejecutándose mediante:

```bash
docker ps
```

El resultado mostró que no había contenedores activos.

## 3. Creación del Dockerfile

Dentro del repositorio `practica-3.4` creé un archivo llamado `Dockerfile`.

Este archivo contiene las instrucciones necesarias para construir una imagen Docker con Ubuntu, Git y Nginx, además de la aplicación web 2048.

El contenido utilizado fue:

```dockerfile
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
```

**Explicación de las instrucciones:**

- `FROM ubuntu:latest`: utiliza la última versión de Ubuntu como imagen base.
- `RUN apt-get update && apt-get install -y git nginx`: actualiza los paquetes e instala Git y Nginx.
- `RUN rm`: elimina la página predeterminada de Nginx.
- `RUN git clone`: descarga el repositorio de GitHub con la aplicación 2048 en `/var/www/html/`.
- `EXPOSE 80`: indica el puerto que utilizará Nginx.
- `CMD`: inicia Nginx en primer plano para mantener el contenedor en ejecución.

![Contenido del Dockerfile](img/img01.png)

## 4. Construcción de la imagen Docker

Una vez creado el Dockerfile, me situé en el directorio del proyecto y ejecuté el comando indicado en el enunciado:

```bash
docker build -t nginx-2048 .
```

Este comando construye una imagen Docker llamada `nginx-2048` utilizando las instrucciones del Dockerfile.

Durante el proceso se descargó Ubuntu, se instalaron Git y Nginx y se clonó el repositorio del juego 2048.

La construcción terminó correctamente.

![Construcción de la imagen Docker](img/img02.png)

## 5. Etiquetado de la imagen

Después de construir la imagen, utilicé el comando `docker tag` para asignarle el nombre de mi usuario de Docker Hub y las dos etiquetas solicitadas en la práctica.

Mi usuario de Docker Hub es `danii2005`.

Primero creé la etiqueta `1.0`:

```bash
docker tag nginx-2048 danii2005/nginx-2048:1.0
```

Después creé la etiqueta `latest`:

```bash
docker tag nginx-2048 danii2005/nginx-2048:latest
```

Las dos etiquetas apuntan a la misma imagen, pero permiten identificarla mediante dos versiones diferentes.

## 6. Publicación de la imagen en Docker Hub

Una vez etiquetada la imagen, inicié sesión en Docker Hub mediante:

```bash
docker login
```

Después de autenticarme correctamente, publiqué las dos etiquetas.

**Publicación de la versión 1.0:**

```bash
docker push danii2005/nginx-2048:1.0
```

![Publicación de la etiqueta 1.0](img/img03.png)

**Publicación de la versión latest:**

```bash
docker push danii2005/nginx-2048:latest
```

![Publicación de la etiqueta latest](img/img04.png)

Finalmente, accedí a Docker Hub para comprobar que el repositorio se había creado correctamente y que estaban disponibles las dos etiquetas.

- `danii2005/nginx-2048:1.0`
- `danii2005/nginx-2048:latest`

![Repositorio de Docker Hub con las dos etiquetas publicadas](img/img05.png)

## 7. Publicación automática mediante GitHub Actions

En el apartado 1.6 de la práctica se solicita configurar GitHub Actions para publicar automáticamente la imagen en Docker Hub cada vez que se realice un push al repositorio de GitHub.

Para ello, primero creé dos secretos desde:

**GitHub → Settings → Secrets and variables → Actions.**

Los secretos creados fueron:

- `DOCKERHUB_USERNAME`: contiene el nombre de usuario de Docker Hub.
- `DOCKERHUB_TOKEN`: contiene el token de acceso de Docker Hub con permisos de lectura y escritura.

Estos secretos permiten que GitHub Actions pueda autenticarse en Docker Hub sin tener que escribir las credenciales directamente en el código.

### 7.1. Archivo del workflow

Dentro del repositorio creé la siguiente estructura de carpetas:

```text
.github/
└── workflows/
    └── docker-publish.yml
```

En el archivo `docker-publish.yml` configuré un workflow que se ejecuta cuando se realiza un push a la rama `main`.

El workflow realiza las siguientes acciones:

1. Descarga el repositorio.
2. Inicia sesión en Docker Hub utilizando los secretos.
3. Configura Docker Buildx.
4. Construye la imagen a partir del Dockerfile.
5. Publica las etiquetas `1.0` y `latest` en Docker Hub.

![Archivo de configuración de GitHub Actions](img/img06.png)

### 7.2. Comprobación de GitHub Actions

Una vez creado el workflow, añadí los archivos al repositorio, realicé un commit y ejecuté:

```bash
git push -u origin main
```

Al realizar el push, GitHub Actions detectó automáticamente los cambios y ejecutó el workflow.

La ejecución terminó correctamente y todos los pasos aparecieron con el indicador verde.

![Ejecución correcta de GitHub Actions](img/img07.png)

De esta manera, cada vez que se realice un push a la rama `main`, GitHub Actions podrá construir y publicar automáticamente la imagen en Docker Hub.

## 8. Despliegue de la aplicación con Docker Compose

Una vez publicada la imagen en Docker Hub, pasé a realizar el despliegue de la aplicación en la instancia EC2 de AWS.

Para ello, creé un archivo llamado `compose.yaml` dentro de la carpeta del proyecto.

El contenido utilizado fue:

```yaml
services:
  web:
    image: danii2005/nginx-2048:1.0
    ports:
      - "80:80"
    restart: always
```

**Descripción de la configuración:**

- `services`: define los servicios que se van a ejecutar.
- `web`: nombre del servicio.
- `image`: indica la imagen que se descargará desde Docker Hub.
- `ports`: conecta el puerto 80 del contenedor con el puerto 80 de la máquina virtual EC2.
- `restart: always`: establece una política de reinicio para que el contenedor se inicie automáticamente cuando se detenga.

Es importante destacar que el archivo `compose.yaml` utiliza la imagen publicada en Docker Hub y no construye una nueva imagen mediante `build`, tal como exige el enunciado.

![Contenido del archivo compose.yaml](img/img08.png)

### 8.1. Inicio del despliegue

Para desplegar la aplicación ejecuté el siguiente comando en el directorio donde se encuentra `compose.yaml`:

```bash
docker compose up -d
```

Docker Compose creó la red del proyecto e inició el contenedor utilizando la imagen publicada en Docker Hub.

![Inicio del contenedor mediante Docker Compose](img/img09.png)

### 8.2. Comprobación del contenedor

Después comprobé que el contenedor estaba funcionando correctamente mediante:

```bash
docker compose ps
```

El resultado mostró el servicio `web` en estado `Up` y el puerto 80 del contenedor publicado en el puerto 80 de la instancia EC2.

![Comprobación del estado del contenedor](img/img10.png)

También comprobé que Nginx respondía correctamente desde la propia máquina EC2 utilizando:

```bash
curl -I http://localhost
```

La respuesta obtenida fue `HTTP/1.1 200 OK`, lo que confirmó que el servidor web estaba funcionando.

## 9. Acceso a la aplicación desde el navegador

Por último, accedí a la consola de AWS y consulté la dirección IP pública de la instancia EC2.

La IP pública obtenida fue:

`18.214.20.250`

Desde el navegador de mi ordenador introduje la siguiente dirección:

**http://18.214.20.250**

La aplicación web 2048 se mostró correctamente, por lo que quedó comprobado que el despliegue en AWS funcionaba y que se podía acceder a la web desde Internet.

![Juego 2048 funcionando desde la IP pública de EC2](img/img11.png)

## 10. Resultado final

La práctica ha finalizado correctamente.

Se ha creado una imagen Docker basada en Ubuntu que contiene Nginx y la aplicación web estática 2048.

La imagen se ha publicado en Docker Hub con las etiquetas `1.0` y `latest`.

También se ha configurado GitHub Actions para automatizar la construcción y publicación de la imagen cada vez que se realiza un push a la rama `main`.

Finalmente, se ha utilizado Docker Compose para desplegar la aplicación en una instancia EC2 de AWS y se ha comprobado su funcionamiento desde un navegador web.

**Enlaces finales:**

- **Repositorio de GitHub:** https://github.com/danimontoyadoucet/practica-3.4
- **Imagen en Docker Hub:** https://hub.docker.com/r/danii2005/nginx-2048
- **Aplicación web desplegada:** http://18.214.20.250

## 11. Archivos del proyecto

La estructura final del proyecto es la siguiente:

```text
practica-3.4/
│
├── .github/
│   └── workflows/
│       └── docker-publish.yml
│
├── img/
│   ├── img01.png
│   ├── img02.png
│   ├── img03.png
│   ├── img04.png
│   ├── img05.png
│   ├── img06.png
│   ├── img07.png
│   ├── img08.png
│   ├── img09.png
│   ├── img10.png
│   └── img11.png
│
├── Dockerfile
├── compose.yaml
└── README.md
```