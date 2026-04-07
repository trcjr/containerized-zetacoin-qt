FROM ubuntu:21.10

ENV DEBIAN_FRONTEND=noninteractive
ENV APP_USER=zetacoin
ENV APP_HOME=/home/zetacoin
ARG ZETACOIN_RELEASE_URL="https://github.com/WikiMin3R/ZetacoinE/releases/download/v0.14.1.2/Zetacoin-Qt-Ubuntu-21.10"
ARG ZETACOIN_SHA256="7b7384efdd1189a978589a0f17e4149437b6332f371052e3cffcf279f7550b37"
ENV ZETACOIN_BIN_DIR=/opt/zetacoin/bin
ENV ZETACOIN_BIN_PATH=/opt/zetacoin/bin/Zetacoin-Qt-Ubuntu-21.10

RUN useradd -m -d "$APP_HOME" -s /bin/bash "$APP_USER"

RUN mkdir -p "$APP_HOME/.vnc" "$APP_HOME/.zetacoin"


# Ubuntu 21.10 is EOL, so point apt sources at old-releases.
RUN sed -i 's|archive.ubuntu.com|old-releases.ubuntu.com|g; s|security.ubuntu.com|old-releases.ubuntu.com|g' /etc/apt/sources.list

RUN apt-get update

RUN apt-get install -y --no-install-recommends \
        python3 \
        curl \
        ca-certificates \
        websockify \
        libnss3 \
        libglu1-mesa \
        x11vnc \
        xvfb \
        fluxbox \
        xterm \
        novnc \
        libxcb-xinerama0 \
        libxkbcommon-x11-0 \
        libglu1-mesa \
        libxss1 \
        libasound2 \
        libdbus-1-3 \
        libfontconfig1 \
        libfreetype6 \
        libx11-6 \
        libxext6 \
        libxrender1 \
        libxi6 \
        libxtst6

RUN apt-get install -y --no-install-recommends \
        libqt5core5a \
        libqt5dbus5 \
        libqt5network5 \
        libqt5gui5 \
        libqt5widgets5 \
        libqt5svg5 \
        libqt5x11extras5 \
        qtwayland5 \
        qt5-gtk-platformtheme

RUN mkdir -p "$ZETACOIN_BIN_DIR" \
        && curl -fsSL "$ZETACOIN_RELEASE_URL" -o "$ZETACOIN_BIN_PATH" \
        && echo "$ZETACOIN_SHA256  $ZETACOIN_BIN_PATH" | sha256sum -c - \
        && chmod 0755 "$ZETACOIN_BIN_PATH"

# Clean up apt cache to reduce image size but not now
# RUN rm -rf /var/lib/apt/lists/*

RUN chown -R "$APP_USER:$APP_USER" "$APP_HOME"
COPY entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh

EXPOSE 22011 5900 6080

USER zetacoin
WORKDIR /home/zetacoin

ENTRYPOINT ["/entrypoint.sh"]