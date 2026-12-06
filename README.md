# Práctica 3.4 - Dockerizar una aplicación web

## 1. Introducción

En esta práctica se ha dockerizado la aplicación web [2048](https://github.com/josejuansanchez/2048), utilizando Docker y Nginx como servidor web.

El objetivo es crear una imagen Docker personalizada, publicarla en Docker Hub, automatizar su construcción mediante GitHub Actions y desplegarla posteriormente en una instancia EC2 de AWS utilizando Docker Compose.

## 2. Construcción de la imagen Docker

Se ha creado un `Dockerfile` basado en Ubuntu, que realiza las siguientes operaciones:

- Actualiza los repositorios del sistema.
- Instala Git y Nginx.
- Clona el repositorio de la aplicación 2048.
- Copia los archivos de la aplicación al directorio `/var/www/html/`.
- Expone el puerto 80.
- Inicia Nginx en primer plano.

Para construir la imagen se ha utilizado:

```bash
docker build -t nginx-2048 .
```

La imagen generada se ha comprobado mediante:

```bash
docker images
```

**Evidencias:**
![Dockerfile](evidencias/01-Dockerfile.png)
![Imagen Creada](evidencias/02-ImagenCreada.png)

## 3. Ejecución del contenedor

Una vez construida la imagen, se ha creado un contenedor publicando el puerto 80 del host:

```bash
docker run -d --name web-2048 -p 80:80 nginx-2048
```

Se ha comprobado su funcionamiento mediante:

```bash
docker ps
```

También se ha realizado una petición HTTP para verificar que Nginx responde correctamente:

```bash
curl -I http://localhost
```

Finalmente, se ha accedido a la aplicación desde el navegador utilizando la IP pública de la instancia EC2.

**Evidencias:**
![Contenedor Funcionando](evidencias/03-ContenedorFuncionando.png)
![Web 2048](evidencias/04-Web2048.png)

## 4. Publicación de la imagen en Docker Hub

Se han creado dos etiquetas para la imagen, utilizando el usuario de Docker Hub:

```bash
docker tag nginx-2048 izangarciamartn/nginx-2048:1.0

docker tag nginx-2048 izangarciamartn/nginx-2048:latest
```

A continuación, se ha iniciado sesión en Docker Hub:

```bash
docker login
```

Y se han publicado ambas versiones:

```bash
docker push izangarciamartn/nginx-2048:1.0

docker push izangarciamartn/nginx-2048:latest
```

La imagen está disponible en:

[Docker Hub - nginx-2048](https://hub.docker.com/r/izangarciamartn/nginx-2048)

**Evidencias:**
![Docker push](evidencias/05-DockerPush.png)
![Push latest](evidencias/06-PushLatest.png)

## 5. Automatización con GitHub Actions

Se ha configurado un workflow de GitHub Actions para automatizar la construcción y publicación de la imagen en Docker Hub cada vez que se realiza un push a la rama `main`.

El archivo de configuración se encuentra en:

```text
.github/workflows/docker-publish.yml
```

El workflow realiza las siguientes operaciones:

1. Descarga el código del repositorio mediante `actions/checkout`.
2. Inicia sesión en Docker Hub utilizando los secretos del repositorio.
3. Construye la imagen a partir del Dockerfile.
4. Publica las etiquetas `1.0` y `latest` en Docker Hub.

Para gestionar las credenciales de forma segura se han configurado los siguientes secretos en GitHub:

- `DOCKERHUB_USERNAME`: usuario de Docker Hub.
- `DOCKERHUB_TOKEN`: token de acceso de Docker Hub.

De esta manera, no es necesario incluir las credenciales directamente en el código del proyecto.

**Evidencias:**
![Crear token docker](evidencias/07-CrearToken.png)
![Github Actions](evidencias/08-GithubActions.png)

## 6. Despliegue mediante Docker Compose

Para facilitar el despliegue de la aplicación se ha creado el archivo `docker-compose.yml`.

Su configuración utiliza directamente la imagen publicada en Docker Hub:

```yaml
services:
  web:
    image: izangarciamartn/nginx-2048:latest
    container_name: web-2048
    ports:
      - "80:80"
    restart: always
```

El despliegue se ha realizado mediante:

```bash
docker compose up -d
```

Posteriormente, se ha comprobado que el contenedor está funcionando y que utiliza la imagen publicada en Docker Hub:

```bash
docker ps
```

La aplicación queda accesible desde el navegador mediante la IP pública de la instancia EC2.

**Evidencia:**
![Compose up de la pagina](evidencias/09-ComposeUp.png)

## 7. Conclusión

Con esta práctica se ha completado el proceso de dockerización y despliegue de una aplicación web.

Se ha creado una imagen personalizada con Docker, se ha publicado en Docker Hub con dos etiquetas y se ha automatizado su construcción y publicación mediante GitHub Actions.

Finalmente, se ha desplegado la aplicación en AWS EC2 utilizando Docker Compose, permitiendo ejecutar la aplicación a partir de la imagen almacenada en Docker Hub.

De esta forma, se ha trabajado con un flujo completo de construcción, publicación, automatización y despliegue de aplicaciones mediante contenedores.