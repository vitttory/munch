FROM golang:1.26-alpine AS build
WORKDIR /src
COPY go.mod go.sum ./
RUN go mod download
COPY . .
RUN CGO_ENABLED=0 go build -trimpath -ldflags="-s -w" -o /out/server ./cmd/server

FROM alpine:3.21
RUN apk add --no-cache ca-certificates wget
WORKDIR /app
COPY --from=build /out/server ./server
COPY migrations ./migrations
ENV HTTP_ADDR=:8080
ENV MIGRATIONS_PATH=migrations
EXPOSE 8080
USER nobody
ENTRYPOINT ["./server"]
