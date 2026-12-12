# Running data2fig in Docker

The image holds R 4.5.2 and every package the scripts use (from a dated package snapshot, so a
rebuild gets the same versions); a local build also installs Arial. Use it when you want a figure script, which is code,
to run isolated from your computer, or when you want the same environment on every machine.

## Use the published image (no build)

```bash
docker pull ghcr.io/suyuhan070406-ops/data2fig:latest
```

Arial's licence allows installing it but not redistributing it, so the published image holds no
Arial: mount the folder with your own `arial.ttf`, read-only, at `/usr/share/fonts/host`.

| Computer | Font folder to mount |
|---|---|
| macOS | `/System/Library/Fonts/Supplemental` |
| Windows (Docker Desktop) | `C:/Windows/Fonts` |
| Linux with `ttf-mscorefonts-installer` | `/usr/share/fonts/truetype/msttcorefonts` |

```bash
docker run --rm -v /System/Library/Fonts/Supplemental:/usr/share/fonts/host:ro \
  ghcr.io/suyuhan070406-ops/data2fig:latest doctor
```

Release tags are published too (`ghcr.io/suyuhan070406-ops/data2fig:2.4.0`); use one in a paper's
methods so that readers get the same environment. In the commands below, replace `data2fig` with
the image name and add the font mount.

## Or build it yourself

```bash
docker build -t data2fig .
docker run --rm data2fig doctor
```

A local build downloads Arial from Microsoft's core fonts while it builds (installing is allowed),
so it needs no font mount. `docker build --build-arg WITH_ARIAL=no` builds the published variant.

## Draw a figure, locked down

Put the script and its data in `input/`; the figure files appear in `output/nature_figures/`.

```bash
mkdir -p output
docker run --rm --network none --read-only --tmpfs /tmp --cap-drop ALL \
  --security-opt no-new-privileges --cpus 2 --memory 4g --pids-limit 256 \
  -v "$PWD/input:/input:ro" -v "$PWD/output:/work" \
  data2fig render /input/my_figure.R /input/my_data.csv
```

| Option | What it prevents |
|---|---|
| `--network none` | The script cannot send data anywhere or download anything (every package is already installed). |
| `--read-only`, `--tmpfs /tmp` | The script cannot change the system; scratch files vanish with the container. |
| `-v .../input:/input:ro` | Your data are read-only to the script. |
| `-v .../output:/work` | The only folder the script can write to. |
| `--cap-drop ALL`, `--security-opt no-new-privileges`, non-root user | No root or extra privileges inside the container. |
| `--cpus`, `--memory`, `--pids-limit`, `D2F_TIMEOUT` (default 900 s) | A runaway script cannot exhaust the computer. |

`render` first checks that the script's kit is unchanged (`D2F-E5001`/`E5002`), runs the script in an
empty folder, audits every PDF with the trusted kit, and copies the files to `/work` only if all of
that passes. The other commands work the same way: `verify`, `audit`, `reproduce` (see
`skill/data2fig/scripts/data2fig.R`).

## What is and is not covered

- The container limits what a script can do; it does not judge whether the figure's statistics suit
  the study design. Read the legend.
- Docker itself must be trusted: these options rely on it, and on a correctly configured host.
- The GitHub Actions workflow [`docker.yml`](../.github/workflows/docker.yml) builds the image and checks
  it on every change: the doctor, no network inside, a figure rendered, audited and reproduced in the
  locked-down container, and a script that weakens a rule refused.
