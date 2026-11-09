# Serves the pre-generated tile pyramid (./0 ./1 ./2 ./3) as static files.
# This is ~14GB of PNGs, so the build context/image are large and the build
# itself is mostly "copy a lot of small files" — expect it to take a while.
FROM nginx:1.27-alpine

COPY nginx.conf /etc/nginx/conf.d/default.conf

COPY 0 /usr/share/nginx/html/0
COPY 1 /usr/share/nginx/html/1
COPY 2 /usr/share/nginx/html/2
COPY 3 /usr/share/nginx/html/3

# Plane 0 around Ardougne rendered without map icons, served as /noicons/<plane>/<z>/<x>/<y>.png.
COPY noicons /usr/share/nginx/html/noicons

EXPOSE 3004

HEALTHCHECK --interval=30s --timeout=3s --start-period=10s \
    CMD wget -qO- http://127.0.0.1:3004/health || exit 1
