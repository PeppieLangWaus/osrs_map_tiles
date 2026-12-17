# Serves the pre-generated tile pyramid (0/ 1/ 2/ 3/ and noicons/) as static files.
# The tiles are deliberately NOT baked into the image: mount a persistent volume at
# /usr/share/nginx/html that holds them (see README, "Deploying tiles"), so a new OSRS
# cache is an rsync into that volume instead of a 12GB image rebuild and redeploy.
FROM nginx:1.27-alpine

COPY nginx.conf /etc/nginx/conf.d/default.conf

EXPOSE 3004

HEALTHCHECK --interval=30s --timeout=3s --start-period=10s \
    CMD wget -qO- http://127.0.0.1:3004/health || exit 1
