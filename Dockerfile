# Image worker AbsentMotion siap pakai buat Vast.ai.
# Base vastai mini: layer-nya umum ter-cache di host Vast dan
# lingkungan CUDA/EGL NVIDIA-nya terbukti jalan. Image Ubuntu polos
# gagal ekspor Java 15 Des 2026 22.53 WITA, EGL NVIDIA tidak ada.
# Isi: Node 22, JDK 17, ffmpeg, libEGL/GL, AbsentMotion 5.7.0
# terpasang di /root/lumina-gpu-worker/AbsentMotion.
# Paket worker privat (kode + env rahasia) tetap dikirim pemicu
# lewat onstart, image ini tidak memuat rahasia apa pun.
FROM vastai/base-image:cuda-12.9-mini-py312-2026-11-20
ENV DEBIAN_FRONTEND=noninteractive \
    EXPORT_QUALITY=1.0
RUN apt-get update \
 && apt-get install -y --no-install-recommends \
      ca-certificates curl xz-utils zip ffmpeg libegl1 libgl1 \
      default-jdk-headless \
 && rm -rf /var/lib/apt/lists/*
ARG NODE_VERSION=22.14.0
RUN curl -fsSL "https://nodejs.org/dist/v${NODE_VERSION}/node-v${NODE_VERSION}-linux-x64.tar.xz" \
      | tar -xJ -C /usr/local --strip-components=1 \
 && node --version
ARG ABSENT_VERSION=5.7.0
RUN mkdir -p /root/lumina-gpu-worker /tmp/absent-extract \
 && curl -fsSL -o /tmp/absentmotion.tar.gz \
      "https://github.com/Comett1225/AbsentMotion/releases/download/v${ABSENT_VERSION}/AbsentMotion-${ABSENT_VERSION}-linux-x86_64.tar.gz" \
 && tar -xzf /tmp/absentmotion.tar.gz -C /tmp/absent-extract \
 && FOUND=$(find /tmp/absent-extract -maxdepth 3 -type d -name AbsentMotion | head -1) \
 && [ -n "$FOUND" ] \
 && mv "$FOUND" /root/lumina-gpu-worker/AbsentMotion \
 && rm -rf /tmp/absentmotion.tar.gz /tmp/absent-extract \
 && ls /root/lumina-gpu-worker/AbsentMotion
RUN javac -version && ffmpeg -version | head -1 && node --version
WORKDIR /root
