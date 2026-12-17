# --- Stage 1: Build ---
FROM golang:1.23-alpine AS builder

WORKDIR /app

# Install ca-certificates dan git jika diperlukan saat go mod download
RUN apk add --no-cache ca-certificates git

# Cache dependencies terlebih dahulu
COPY go.mod go.sum ./
RUN go mod download

# Copy seluruh source code
COPY . .

# Compile binary statis untuk Linux
# CGO_ENABLED=0 memastikan binary tidak bergantung pada library C sistem
RUN CGO_ENABLED=0 GOOS=linux GOARCH=amd64 go build -trimpath -ldflags="-s -w" -o /out/server ./cmd/api


# --- Stage 2: Runtime ---
FROM alpine:3.21

WORKDIR /app

# Sertifikat TLS diperlukan jika API Go memanggil endpoint HTTPS eksternal
RUN apk add --no-cache ca-certificates tzdata

# Buat user non-root demi keamanan
RUN addgroup -S appgroup && adduser -S appuser -G appgroup

COPY --from=builder /out/server /app/server

# Set timezone (opsional, misalnya Asia/Jakarta)
ENV TZ=Asia/Jakarta
ENV PORT=8080

USER appuser

EXPOSE 8080

CMD ["/app/server"]