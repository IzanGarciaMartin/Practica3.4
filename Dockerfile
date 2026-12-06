FROM ubuntu:latest

RUN apt-get update && \
    apt-get install -y git nginx && \
    rm -rf /var/lib/apt/lists/*

RUN git clone https://github.com/josejuansanchez/2048.git /tmp/2048 && \
    cp -r /tmp/2048/. /var/www/html/ && \
    rm -rf /tmp/2048

EXPOSE 80

CMD ["nginx", "-g", "daemon off;"]
