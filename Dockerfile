# data2fig in a fixed, isolated environment: R 4.5.2, every package the scripts use, and Arial.
#
#   docker build -t data2fig .
#   docker run --rm data2fig doctor
#   docker run --rm --network none --read-only --tmpfs /tmp --cap-drop ALL \
#     --security-opt no-new-privileges --cpus 2 --memory 4g --pids-limit 256 \
#     -v "$PWD/input:/input:ro" -v "$PWD/output:/work" \
#     data2fig render /input/my_figure.R /input/my_data.csv
#
# The script runs with no network (nothing can be sent anywhere or downloaded), as a
# user without root, on a read-only system; it can read /input and write only to /work.
# A run is stopped after D2F_TIMEOUT seconds (default 900). See docs/docker.md.
FROM rocker/r-ver:4.5.2
LABEL org.opencontainers.image.source="https://github.com/suyuhan070406-ops/data2fig" \
      org.opencontainers.image.description="data2fig: draw and check Nature-standard figures in R, isolated" \
      org.opencontainers.image.licenses="MIT"

# rocker/r-ver installs R packages from a dated Posit Package Manager snapshot, so a
# rebuild gets the same package versions. Arial comes from Microsoft's core fonts,
# downloaded while the image is built (its licence lets it be installed, not redistributed).
# The published image (ghcr.io/suyuhan070406-ops/data2fig) is built with WITH_ARIAL=no and so
# holds no Arial: mount your own, read-only, at /usr/share/fonts/host (docs/docker.md).
ARG WITH_ARIAL=yes
ENV DEBIAN_FRONTEND=noninteractive
RUN fonts=""; if [ "$WITH_ARIAL" = "yes" ]; then fonts="ttf-mscorefonts-installer"; \
      echo "ttf-mscorefonts-installer msttcorefonts/accepted-mscorefonts-eula select true" | debconf-set-selections; fi \
 && apt-get update \
 && apt-get install -y --no-install-recommends $fonts fontconfig libcairo2-dev libharfbuzz-dev \
      libfribidi-dev libfreetype6-dev libpng-dev libtiff5-dev libjpeg-dev libpoppler-cpp-dev libgdal-dev libgeos-dev \
      libproj-dev libudunits2-dev libglpk-dev libxml2-dev libcurl4-openssl-dev libssl-dev cmake \
 && fc-cache -f \
 && rm -rf /var/lib/apt/lists/*

COPY setup.R /opt/setup.R
RUN Rscript /opt/setup.R && rm /opt/setup.R

COPY skill/data2fig /opt/data2fig
RUN useradd --create-home --uid 1000 figures
USER figures
WORKDIR /work
ENV HOME=/tmp D2F_TIMEOUT=900
ENTRYPOINT ["sh", "-c", "exec timeout \"$D2F_TIMEOUT\" Rscript /opt/data2fig/scripts/data2fig.R \"$@\"", "data2fig"]
CMD ["doctor"]
