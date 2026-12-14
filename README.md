# Práctica 3.4 – Dockerizar una aplicación web

## 1. Objetivo

Dockerizar la aplicación web **2048** utilizando Docker y Nginx.

El objetivo es:

1. Crear una imagen Docker personalizada.
2. Ejecutar un contenedor con la aplicación.
3. Publicar la imagen en Docker Hub.
4. Automatizar la construcción y publicación mediante GitHub Actions.
5. Desplegar la aplicación en EC2 utilizando Docker Compose.

## 2. Dockerfile

Se utiliza Ubuntu como imagen base y se instalan Git y Nginx.

```dockerfile
FROM ubuntu:latest

RUN apt-get update && \
    apt-get install -y git nginx && \
    rm -rf /var/lib/apt/lists/*

RUN git clone https://github.com/josejuansanchez/2048.git /tmp/2048 && \
    cp -r /tmp/2048/. /var/www/html/ && \
    rm -rf /tmp/2048

EXPOSE 80

CMD ["nginx", "-g", "daemon off;"]
```

### Explicación

- `FROM ubuntu:latest`: establece la imagen base.
- `RUN apt-get update`: actualiza los repositorios.
- `apt-get install`: instala Git y Nginx.
- `git clone`: descarga el código de la aplicación.
- `cp`: copia los archivos a `/var/www/html/`.
- `EXPOSE 80`: documenta el puerto utilizado por Nginx.
- `CMD`: inicia Nginx en primer plano para mantener vivo el contenedor.

## 3. Construcción de la imagen

Situarse en el directorio donde está el Dockerfile:

```bash
docker build -t nginx-2048 .
```

Comprobar que se ha creado:

```bash
docker images
```

## 4. Ejecución del contenedor

Crear y ejecutar el contenedor:

```bash
docker run -d --name web-2048 -p 80:80 nginx-2048
```

- `-d`: ejecuta el contenedor en segundo plano.
- `--name`: asigna el nombre `web-2048`.
- `-p 80:80`: conecta el puerto 80 del host con el puerto 80 del contenedor.

Comprobar que funciona:

```bash
docker ps
curl -I http://localhost
```

La respuesta HTTP debe ser correcta, normalmente `HTTP/1.1 200 OK`.

Finalmente, acceder desde el navegador mediante:

```text
http://IP_PUBLICA_EC2
```

**Importante:** si Apache ya está utilizando el puerto 80 del host, habrá que detenerlo antes de arrancar este contenedor:

```bash
sudo systemctl stop apache2
```

## 5. Publicación en Docker Hub

Primero se crean dos etiquetas para la imagen:

```bash
docker tag nginx-2048 izangarciamartn/nginx-2048:1.0

docker tag nginx-2048 izangarciamartn/nginx-2048:latest
```

Iniciar sesión:

```bash
docker login
```

Publicar ambas etiquetas:

```bash
docker push izangarciamartn/nginx-2048:1.0

docker push izangarciamartn/nginx-2048:latest
```

Repositorio de la imagen:

https://hub.docker.com/r/izangarciamartn/nginx-2048

## 6. Automatización con GitHub Actions

Archivo:

```text
.github/workflows/docker-publish.yml
```

El workflow automatiza la construcción y publicación de la imagen cada vez que se realiza un `push` a la rama `main`.

### Funcionamiento

1. `actions/checkout`: descarga el repositorio.
2. Inicia sesión en Docker Hub.
3. Construye la imagen utilizando el Dockerfile.
4. Publica las etiquetas `1.0` y `latest`.

### Secrets de GitHub

En el repositorio, acceder a:

`Settings → Secrets and variables → Actions`

Crear los siguientes secretos:

| Nombre | Contenido |
|---|---|
| `DOCKERHUB_USERNAME` | Usuario de Docker Hub |
| `DOCKERHUB_TOKEN` | Token de acceso de Docker Hub |

**Importante:** nunca escribir las credenciales directamente en el workflow. Se deben utilizar los secretos.

Para comprobar la ejecución:

`GitHub → Actions`

Un check verde indica que el workflow ha terminado correctamente.

## 7. Despliegue con Docker Compose

Archivo:

```text
docker-compose.yml
```

Contenido:

```yaml
services:
  web:
    image: izangarciamartn/nginx-2048:latest
    container_name: web-2048
    ports:
      - "80:80"
    restart: always
```

### Explicación

- `image`: utiliza la imagen publicada en Docker Hub.
- `container_name`: establece el nombre del contenedor.
- `ports`: publica el puerto 80 del contenedor en el puerto 80 del host.
- `restart: always`: reinicia el contenedor automáticamente si se detiene.

### Comandos de despliegue

Situarse en el directorio donde está el archivo Compose:

```bash
docker compose pull
```

Descarga la imagen de Docker Hub.

```bash
docker compose up -d
```

Crea e inicia el contenedor en segundo plano.

Comprobar:

```bash
docker ps
```

Y acceder desde el navegador:

```text
http://IP_PUBLICA_EC2
```

## 8. Comandos importantes

| Comando | Función |
|---|---|
| `docker build -t nginx-2048 .` | Construye la imagen |
| `docker images` | Lista las imágenes |
| `docker run -d --name web-2048 -p 80:80 nginx-2048` | Ejecuta el contenedor |
| `docker ps` | Lista contenedores activos |
| `docker ps -a` | Lista todos los contenedores |
| `docker stop web-2048` | Detiene el contenedor |
| `docker rm web-2048` | Elimina el contenedor |
| `docker tag` | Crea una etiqueta para una imagen |
| `docker login` | Inicia sesión en Docker Hub |
| `docker push` | Publica una imagen |
| `docker pull` | Descarga una imagen |
| `docker compose up -d` | Despliega mediante Compose |
| `docker compose down` | Detiene y elimina los recursos del proyecto |
| `docker compose logs` | Consulta los registros |

## 9. Problemas habituales

| Problema | Solución |
|---|---|
| El puerto 80 está ocupado | Comprobar qué servicio lo utiliza y detenerlo si procede |
| No aparece la imagen | Revisar `docker build` y `docker images` |
| No funciona la aplicación | Consultar `docker ps` y los logs |
| Error al publicar en Docker Hub | Comprobar `docker login`, etiquetas y permisos |
| GitHub Actions falla | Revisar los secretos y los logs del workflow |
| No se accede desde fuera | Comprobar el grupo de seguridad de EC2 y el puerto 80 |
| Compose no encuentra la imagen | Comprobar el nombre y la etiqueta de Docker Hub |

## 10. Evidencias

Capturas utilizadas en la práctica:

1. `01-Dockerfile.png`: contenido del Dockerfile.
2. `02-ImagenCreada.png`: imagen construida.
3. `03-ContenedorFuncionando.png`: contenedor en ejecución.
4. `04-Web2048.png`: aplicación funcionando en el navegador.
5. `05-DockerPush.png`: publicación de la imagen en Docker Hub.

## 11. Resumen para el examen

### Flujo completo

1. Crear el Dockerfile.
2. Construir la imagen con `docker build`.
3. Comprobar con `docker images`.
4. Ejecutar el contenedor con `docker run`.
5. Comprobar con `docker ps` y `curl`.
6. Etiquetar la imagen con `docker tag`.
7. Iniciar sesión con `docker login`.
8. Publicar con `docker push`.
9. Configurar GitHub Actions y sus secretos.
10. Desplegar desde Docker Hub con `docker compose up -d`.

### Diferencia entre los dos despliegues

- **Docker run:** crea el contenedor directamente a partir de una imagen local.
- **Docker Compose:** utiliza un archivo YAML para definir y desplegar los servicios.
- **Docker Hub:** almacena y distribuye las imágenes.
- **GitHub Actions:** automatiza la construcción y publicación de imágenes.
Se ha creado una imagen personalizada con Docker, se ha publicado en Docker Hub con dos etiquetas y se ha automatizado su construcción y publicación mediante GitHub Actions.

Finalmente, se ha desplegado la aplicación en AWS EC2 utilizando Docker Compose, permitiendo ejecutar la aplicación a partir de la imagen almacenada en Docker Hub.

De esta forma, se ha trabajado con un flujo completo de construcción, publicación, automatización y despliegue de aplicaciones mediante contenedores.
