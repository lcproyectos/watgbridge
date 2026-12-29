FROM ghcr.io/akshettrj/watgbridge:latest
WORKDIR /app
COPY config.yaml /app/config.yaml
CMD ["sh", "-c", "while true; do printf 'HTTP/1.1 200 OK\r\nContent-Length: 2\r\n\r\nOK' | nc -l -p ${PORT:-8080}; done & ./watgbridge"]
