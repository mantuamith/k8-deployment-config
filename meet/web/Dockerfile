ARG BASE_REGISTRY=test
FROM ${BASE_REGISTRY}/web:web-1.0.8725-1
COPY ../build/ /usr/share/jitsi-meet
RUN mv /usr/share/jitsi-meet/interface_config.js /defaults
