FROM ghcr.io/wilkware/tuya2mqtt@sha256:9efac5a39b944785a216b8e7a258bd592842d72d4340dd6d25c6b00b04378e8a

USER root
RUN apk add --no-cache su-exec

COPY --chmod=0755 gen_config.js /opt/domnapstryk/gen_config.js
COPY --chmod=0755 run.sh /opt/domnapstryk/run.sh

LABEL \
    io.hass.name="DomNaPstryk Tuya2MQTT" \
    io.hass.description="Most Tuya LAN <-> MQTT (wilkware/tuya2mqtt) dla instalacji DomNaPstryk." \
    io.hass.type="addon" \
    io.hass.version="0.1.5" \
    org.opencontainers.image.title="DomNaPstryk Tuya2MQTT" \
    org.opencontainers.image.url="https://domnapstryk.pl" \
    org.opencontainers.image.licenses="LicenseRef-Proprietary"

ENTRYPOINT ["/opt/domnapstryk/run.sh"]
