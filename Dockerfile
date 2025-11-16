FROM alpine:3.22
#ARG HTTP_PROXY
#ARG HTTPS_PROXY
#ARG NO_PROXY=localhost,127.0.0.1
#ENV http_proxy="${HTTP_PROXY}" \
#    https_proxy="${HTTPS_PROXY}" \
#    no_proxy="${NO_PROXY}" \
#    HTTP_PROXY="${HTTP_PROXY}" \
#    HTTPS_PROXY="${HTTPS_PROXY}" \
RUN apk update && apk add bird bash
EXPOSE 179/tcp
CMD ["bird","-f","-R","-c","/etc/bird/bird.conf"]
