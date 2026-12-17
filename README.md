# osrs_map_tiles

The OSRS map split into tiles for use with map viewers.

## Generating tiles

1. Install docker: https://docs.docker.com/get-docker/
2. Update your docker settings to set the maximum memory to 8GB
3. You may also need to turn on osxfs(Legacy) in Docker > Settings > General
4. Open powershell in windows, or the terminal in other OS'
5. From the root directory of this repo run

### Windows
```
$Env:DOCKER_BUILDKIT=0
docker build ./tile_generator -t "map-tile-generator"
docker run -it -v "${pwd}:/repo" map-tile-generator
```

### Mac / Unix
```
export DOCKER_BUILDKIT=0
docker build ./tile_generator -t "map-tile-generator"
docker run -it -v $(pwd):/repo map-tile-generator
```

## Generating a restricted set

The generator reads three optional environment variables, so a smaller set can be generated beside the full one:

| Variable | Meaning |
|---|---|
| `TILE_PLANES` | Comma separated planes to tile, default `0,1,2,3` |
| `TILE_CROP` | Only keep tiles touching this game tile rectangle, as `minX,minY,maxX,maxY` |
| `RENDER_ICONS` | `true` or `false`, whether the map dumper draws the map icons (bank, stalls, and so on) |

Mount an empty folder instead of the repo so the full set and its baseline images are left alone, then copy the plane folder out of it:

```
docker run --rm -v "$(pwd)/work:/repo" \
  -e TILE_PLANES=0 -e TILE_CROP=2560,3200,2760,3400 -e RENDER_ICONS=false \
  map-tile-generator
mkdir -p noicons && cp -r work/0 noicons/0
```

The Dockerfile serves `noicons/` at `/noicons/<plane>/<zoom>/<x>/<y>.png`.

## Deploying tiles

The image only contains nginx; the tiles live in a persistent volume mounted at
`/usr/share/nginx/html` (Coolify: the app's Persistent Storage, volume mount, destination
`/usr/share/nginx/html`). Fill or update it from the folder that holds `0/ 1/ 2/ 3/ noicons/`:

```
docker volume inspect <volume-name> --format '{{ .Mountpoint }}'   # run on the server
rsync -a --partial --info=progress2 0 1 2 3 noicons <user>@<server>:<mountpoint>/
```

`rsync -a` only transfers files whose size or mtime changed, so after a new OSRS cache just
regenerate and run it again. Tiles are cached for a day (`nginx.conf`), so purge the
Cloudflare cache after a sync if the new tiles need to show up sooner.
