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

COPY ./src/product-catalog/go.mod go.mod
COPY ./src/product-catalog/go.sum go.sum

COPY ./src/product-catalog/genproto/oteldemo/ genproto/oteldemo/
COPY ./src/product-catalog/main.go main.go

RUN go mod tidy && CGO_ENABLED=0 GOOS=linux GO111MODULE=on go build -ldflags "-s -w" -o product-catalog main.go

FROM gcr.io/distroless/static-debian12:nonroot

WORKDIR /usr/src/app/

COPY --from=builder /usr/src/app/product-catalog/ ./

EXPOSE 3550
ENTRYPOINT [ "./product-catalog" ]
