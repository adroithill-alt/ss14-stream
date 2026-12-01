FROM ubuntu:24.04
ENV DEBIAN_FRONTEND=noninteractive
RUN apt-get update && apt-get install -y --no-install-recommends \
    ca-certificates curl git python3 procps \
    xvfb x11vnc novnc websockify openbox \
    libgl1-mesa-dri libglx-mesa0 libegl1 libopenal1 \
    libfreetype6 libfontconfig1 libx11-6 libxcursor1 libxi6 libxrandr2 libssl3 \
    && rm -rf /var/lib/apt/lists/*
COPY start.sh /usr/local/bin/start.sh
RUN chmod +x /usr/local/bin/start.sh
EXPOSE 6080
CMD ["/usr/local/bin/start.sh"]
