# Build stage: git is only needed to install nii2dcm
FROM python:3.10-slim-bookworm AS builder

ARG NII2DCM_REVISION=0.2.3

RUN apt-get update && apt-get install -y --no-install-recommends git \
    && rm -rf /var/lib/apt/lists/*

RUN python -m venv /opt/venv
ENV PATH="/opt/venv/bin:${PATH}"

RUN pip install --no-cache-dir dcm2bids==3.2.0 \
    "git+https://github.com/onset-lab/nii2dcm.git@${NII2DCM_REVISION}"

# Runtime stage
FROM python:3.10-slim-bookworm

LABEL maintainer="Onset-Lab"

RUN apt-get update && apt-get install -y --no-install-recommends \
        dcm2niix dcmtk pigz procps unzip \
    && rm -rf /var/lib/apt/lists/*

COPY --from=builder /opt/venv /opt/venv
ENV PATH="/opt/venv/bin:${PATH}"

WORKDIR /
