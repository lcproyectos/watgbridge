FROM golang:1.26.0-alpine3.22 AS build

RUN apk --no-cache add gcc g++ make git libwebp-tools ffmpeg imagemagick
WORKDIR /go/src/watgbridge
COPY go.mod go.sum ./
RUN go mod download

COPY . ./
RUN go build

FROM alpine:3.19
RUN apk --no-cache add tzdata libwebp-tools ffmpeg imagemagick git busybox-extras
WORKDIR /go/src/watgbridge
COPY --from=build /go/src/watgbridge/watgbridge .

RUN printf '#!/bin/sh\ncat <<EOF > /go/src/watgbridge/config.yaml\ntime_zone: America/Santiago\ntime_format: "02 Jan, 2006 - Mon @ 15:04"\ngit_executable: /usr/bin/git\ngo_executable: /usr/bin/go\nffmpeg_executable: /usr/bin/ffmpeg\ndebug_mode: false\nuse_github_binaries: false\ndatabase:\n  type: postgres\n  host: "${DB_HOST}"\n  port: 5432\n  user: "${DB_USER}"\n  password: "${DB_PASS}"\n  dbname: "${DB_NAME}"\n  sslmode: require\n  time_zone: America/Santiago\ntelegram:\n  bot_token: "${BOT_TOKEN}"\n  self_hosted_api: false\n  owner_id: ${OWNER_ID}\n  sudo_users_id:\n    - ${OWNER_ID}\n  target_chat_id: ${CHAT_ID}\n  silent_confirmation: true\n  confirmation_type: "emoji"\n  skip_startup_message: false\n  reactions: true\nwhatsapp:\n  login_database:\n    type: postgres\n    host: "${DB_HOST}"\n    port: 5432\n    user: "${DB_USER}"\n    password: "${DB_PASS}"\n    dbname: "${DB_NAME}"\n    sslmode: require\n    time_zone: America/Santiago\n  session_name: SuperTelegram\n  use_pairing_code: true\n  phone_number: "56233460873"\n  skip_status: true\n  send_revoked_message_updates: true\nEOF\nhttpd -p ${PORT:-8080} -h /tmp\nexec ./watgbridge\n' > start.sh && chmod +x start.sh

CMD ["./start.sh"]
