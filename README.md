# http-on-file-change
Simple app to watch text file and send HTTP request on change

## Run with Docker

1. Download `http-on-file-change-<version>.zip` from the [Releases](https://github.com/RTAinJapan/http-on-file-change/releases) page and extract it.
2. Copy `.env.sample` to `.env` and edit it.
   - `WATCH_DIR`: directory on the host that contains the file to watch. It is mounted read-only at `/data`.
   - `TARGET_FILE_NAME`: name of the file inside `WATCH_DIR`.
   - `REQUEST_ENDPOINT`: inside the container `localhost` is the container itself. Use `host.docker.internal` to reach a server on the host (e.g. NodeCG).
3. Start it in the extracted directory:

   ```sh
   docker compose -f production.yaml up -d
   ```

Notes:

- The file is polled (`CHOKIDAR_USEPOLLING=true`, every 500 ms by default) because file change notifications do not cross from a Windows or macOS host into the container. Change the interval with `CHOKIDAR_INTERVAL`.
- The directory is mounted, not the file itself. A single-file bind mount keeps pointing at the old file when an app saves by replacing it.

## Run with Node.js

```sh
npm ci
npm run build
npm start
```

Set `ID`, `TARGET_FILE_PATH` (full path of the file), `REQUEST_ENDPOINT` and `REQUEST_METHOD` in `.env`.

## Release

The `Release` workflow builds the image, pushes it to `ghcr.io/rtainjapan/http-on-file-change` and creates a GitHub release with `production.yaml` and `.env.sample` in a zip. It runs either:

- from the Actions tab: run `Release` on `main` and enter a semver version (e.g. `1.2.3`, `1.2.3-rc.1`). The workflow creates the `v<version>` tag on the current `main`.
- on push of a `v<version>` tag.

Images are tagged `<version>`, `<major>.<minor>`, `<major>` and `latest`. Pre-releases get only `<version>`; `0.x` versions get no `<major>` tag.
