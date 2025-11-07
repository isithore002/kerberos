FROM ubuntu:24.04

ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update && apt-get install -y \
    krb5-kdc krb5-admin-server krb5-user \
    openssh-server sudo iproute2 iputils-ping net-tools \
    python3 python3-pip curl wget vim less telnet procps \
    && apt-get clean && rm -rf /var/lib/apt/lists/*

RUN mkdir /var/run/sshd

COPY entrypoint.sh /entrypoint.sh
COPY kdc-init.sh /kdc-init.sh
COPY perf-test.sh /perf-test.sh
RUN chmod +x /entrypoint.sh /kdc-init.sh /perf-test.sh

EXPOSE 22 88 749
ENTRYPOINT ["/entrypoint.sh"]

