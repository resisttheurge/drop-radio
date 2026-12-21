FROM debian:12-slim AS base

LABEL org.opencontainers.image.source="https://github.com/resisttheurge/drop-radio"
LABEL org.opencontainers.image.description="Drop Radio Server Docker Image"

COPY --from=docker.io/mwader/static-ffmpeg:6.1.1\
    /ffmpeg /ffprobe /usr/local/bin/

COPY dist/bin/drop-radio-server /usr/local/bin/

ENV INPUT_DIRECTORY=/usr/app/share/drop-radio-server/\
    OUTPUT_DIRECTORY=/tmp/drop-radio-server/\
    RTMP_URL=rtmp://localhost
RUN mkdir -p ${INPUT_DIRECTORY} ${OUTPUT_DIRECTORY}

EXPOSE 80

CMD ["drop-radio-server"]
