# --- Stage 1: Build ---
FROM golang:1.26-alpine AS builder

WORKDIR /app

RUN apk add --no-cache ca-certificates git

COPY go.mod go.sum ./
RUN go mod download

COPY . .

RUN CGO_ENABLED=0 GOOS=linux GOARCH=amd64 go build -trimpath -ldflags="-s -w" -o /out/server ./cmd/server


# --- Stage 2: Runtime ---
FROM alpine:3.22

WORKDIR /app

RUN apk add --no-cache ca-certificates tzdata \
    && addgroup -S appgroup \
    && adduser -S appuser -G appgroup \
    && mkdir -p /app/data \
    && chown -R appuser:appgroup /app

COPY --from=builder /out/server /app/server

ENV TZ=Asia/Jakarta
ENV PORT=8080
# Contoh jika aplikasi membaca path DB dari env var (sesuaikan nama variabelnya)
ENV DB_PATH=/app/data/app.db

USER appuser

EXPOSE 8080

CMD ["/app/server"]
