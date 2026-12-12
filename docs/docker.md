# Running data2fig in Docker

The image holds R 4.5.2, every package the scripts use (from a dated package snapshot, so a
rebuild gets the same versions) and Arial. Use it when you want a figure script, which is code,
to run isolated from your computer, or when you want the same environment on every machine.

## Build once

```bash
docker build -t data2fig .
docker run --rm data2fig doctor
```

Arial is downloaded from Microsoft's core fonts while the image is built; its licence allows
installing it but not redistributing it, so no prebuilt image is published.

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
