ARG CI_PROJECT_URL=''
ARG CI_COMMIT_SHA=''
ARG CI_COMMIT_TAG=''

ARG ALPINE_VERSION=3.24
ARG IMAGE_DISTRO=alpine${ALPINE_VERSION}
# ARG IMAGE_DISTRO=slim-bookworm
# ARG NGINX_VERSION=1.31.3-r1
# ARG PYTHON_VERSION=3.12.16
ARG PYTHON_VERSION=3.13.18
ARG RECEPTOR_VERSION=1.6.11


FROM quay.io/ansible/receptor:v${RECEPTOR_VERSION} AS receptor



FROM python:${PYTHON_VERSION}-${IMAGE_DISTRO} AS prepare



COPY --from=receptor /usr/bin/receptor /usr/bin/receptor

COPY includes /


RUN addgroup -g 55123 ansible
# RUN addgroup --gid 55123 ansible

RUN adduser -S -D -u 55123 ansible ansible
# RUN adduser --system --disabled-password --uid 55123 --gid 55123 ansible

RUN mkdir -p \
    /home/ansible/.ansible/tmp \
    /home/ansible/.ansible/roles \
    /home/ansible/.ansible/collections \
    /home/ansible/.ansible/facts_cache \
    /home/ansible/.ansible/cp


COPY requirements.txt /home/ansible/


RUN chown ansible:ansible -R /home/ansible

RUN apk update; apk upgrade;


WORKDIR /home/ansible


# USER ansible


RUN pip install -r requirements.txt



FROM scratch



ARG RECEPTOR_VERSION


LABEL \
  org.opencontainers.image.vendor="No Fuss Computing" \
  org.opencontainers.image.title="Cohort Command Mesh" \
  org.opencontainers.image.description="A dedicated management network for Centurion ERP that offers connectivity to different components of infrastructure for the purpose of remote management operations." \
  io.artifacthub.package.license="AGPL-3.0-only"


COPY \
    --from=prepare \
    --exclude=root/.cache/*/* \
    --exclude=var/cache/*/* \
    / /


USER ansible


ENV PATH="/home/ansible/.local/bin:${PATH}"


ENV RECEPTOR_VERSION=${RECEPTOR_VERSION}


WORKDIR /home/ansible


CMD [ \
        "/usr/bin/receptor", \
        "--config-v2", \
        "-c", \
        "/etc/receptor/receptor.conf" \
    ]
