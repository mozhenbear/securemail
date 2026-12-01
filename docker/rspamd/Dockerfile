FROM alpine:3.19

RUN apk add --no-cache \
    rspamd \
    bash \
    ca-certificates \
    curl

COPY local.d/ /etc/rspamd/local.d/
COPY start.sh /start.sh

RUN chmod +x /start.sh && \
    mkdir -p /var/lib/rspamd /run/rspamd && \
    chown -R rspamd:rspamd /var/lib/rspamd /run/rspamd

EXPOSE 11332 11333 11334

CMD ["/start.sh"]
