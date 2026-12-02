# Keep the builder's Go version in step with the toolchain line in go.mod.
FROM --platform=$BUILDPLATFORM golang:1.26.11-alpine3.24 AS build
ARG TARGETOS
ARG TARGETARCH
WORKDIR /src
COPY go.mod go.sum ./
RUN go mod download
COPY . .
RUN CGO_ENABLED=0 GOOS=$TARGETOS GOARCH=$TARGETARCH go build -trimpath -ldflags '-s -w' -o /out/iap_auth .

FROM alpine:3.24

RUN apk --update upgrade && \
    apk add curl ca-certificates && \
    update-ca-certificates && \
    rm -rf /var/cache/apk/*

COPY --from=build /out/iap_auth /iap_auth

ENV PORT=8088 \
	LOGGER_LEVEL=INFO \
  REFRESH_TIME_SECONDS= \
	IAP_HOST= \
	SERVICE_ACCOUNT_CREDENTIALS= \
	CLIENT_ID=
EXPOSE ${PORT}
CMD /iap_auth
