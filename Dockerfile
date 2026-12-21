# MRtrix3 binaries (mrconvert, mrinfo) are taken from scilus: built on
# Ubuntu 24.04, they need glibc >= 2.38, hence the Debian trixie base below
FROM scilus/scilus:2.2.2 AS mrtrix

# Build stage: git is only needed to install nii2dcm
FROM python:3.10-slim-trixie AS builder

ARG NII2DCM_REVISION=0.2.3

RUN apt-get update && apt-get install -y --no-install-recommends git \
    && rm -rf /var/lib/apt/lists/*

RUN python -m venv /opt/venv
ENV PATH="/opt/venv/bin:${PATH}"

RUN pip install --no-cache-dir dcm2bids==3.2.0 \
    "git+https://github.com/onset-lab/nii2dcm.git@${NII2DCM_REVISION}"

# Runtime stage
FROM python:3.10-slim-trixie

LABEL maintainer="Onset-Lab"

RUN apt-get update && apt-get install -y --no-install-recommends \
        dcm2niix dcmtk pigz procps unzip \
        libpng16-16t64 libtiff6 zlib1g \
    && rm -rf /var/lib/apt/lists/*

# mrconvert/mrinfo find libmrtrix.so through their $ORIGIN/../lib rpath
COPY --from=mrtrix /mrtrix3_install/bin/mrconvert /mrtrix3_install/bin/mrinfo /opt/mrtrix3/bin/
COPY --from=mrtrix /mrtrix3_install/lib/libmrtrix.so /opt/mrtrix3/lib/

COPY --from=builder /opt/venv /opt/venv
ENV PATH="/opt/venv/bin:/opt/mrtrix3/bin:${PATH}"

WORKDIR /
