FROM golang:1.26-alpine AS builder
WORKDIR /src
COPY go.mod go.sum* ./
RUN go mod download
COPY . .
RUN CGO_ENABLED=0 GOOS=linux go build -o /out/mediaflow-server ./cmd/server

FROM alpine:3.21
RUN adduser -D -H -u 10001 mediaflow
USER mediaflow
WORKDIR /app
COPY --from=builder /out/mediaflow-server /app/mediaflow-server
COPY migrations /app/migrations
EXPOSE 8080
ENTRYPOINT ["/app/mediaflow-server"]
