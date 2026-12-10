# Copyright The OpenTelemetry Authors
# SPDX-License-Identifier: Apache-2.0


FROM golang:1.26-bookworm AS builder

# The Vortiq Go SDK comes from the Vortiq agent release's offline bundle (vortiq-go-sdk-<version>.tar.gz),
# given to the build as the extra context "vortiq-go-sdk":
#   docker build --build-context vortiq-go-sdk=<unpacked bundle>/vortiq-go-sdk ...
COPY --from=vortiq-go-sdk proxy/ /vortiq-go-sdk/proxy/
ENV GOPROXY=file:///vortiq-go-sdk/proxy,https://proxy.golang.org \
    GONOSUMDB=github.com/nephele

WORKDIR /usr/src/app/

COPY ./src/checkout/go.mod go.mod
COPY ./src/checkout/go.sum go.sum

COPY ./src/checkout/genproto/oteldemo/ genproto/oteldemo/
COPY ./src/checkout/kafka/ kafka/
COPY ./src/checkout/money/ money/
COPY ./src/checkout/main.go main.go

RUN go mod tidy && CGO_ENABLED=0 GOOS=linux go build -ldflags "-s -w" -o checkout main.go

FROM gcr.io/distroless/static-debian12:nonroot

WORKDIR /usr/src/app/

COPY --from=builder /usr/src/app/checkout/ ./

EXPOSE 5050
ENTRYPOINT [ "./checkout" ]
