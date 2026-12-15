# WSL containers (`wslc`) and Dev Containers

WSL 2.9.3 and newer include **`wslc.exe`**, a built-in Windows CLI for building
and running Linux containers without installing a separate container engine.
Because WSL Launchpad requires WSL 3.0.0 or newer, `wslc.exe` is already
available on your Windows host.

## How `wslc` relates to `AzureLinux-4-GA`

- `wslc.exe` is a **Windows-only binary** (`C:\Program Files\WSL\wslc.exe`).
  There is no native Linux `wslc` binary inside `AzureLinux-4-GA`.
- `wslc` runs containers in its own dedicated WSL-backed session VM, separate
  from `AzureLinux-4-GA`.
- Settings in `.wslconfig` do **not** apply to `wslc`. Configure CPU, memory,
  storage, and networking with `wslc settings`, which opens
  `%LOCALAPPDATA%\wslc\settings.yaml`.

## Verify `wslc` from Windows PowerShell

```powershell
wslc version
wslc run --rm hello-world
```

Common commands:

```powershell
wslc image ls
wslc container list --all
wslc stats
wslc settings
```

## Use `wslc` with VS Code Dev Containers

Add these settings to your Windows VS Code user `settings.json`:

```json
{
  "dev.containers.dockerPath": "wslc",
  "dev.containers.executeInWSL": false
}
```

### Open from a local Windows VS Code window

When a folder lives inside WSL (opened via **Remote - WSL** or
`\\wsl.localhost\...`), the Dev Containers extension always runs its CLI inside
that WSL distro—even when `dev.containers.executeInWSL` is `false`. Because
there is no Linux `wslc` binary, opening a WSL-hosted folder fails with
`spawn wslc ENOENT`.

Instead, open Dev Containers from a **local Windows VS Code window** (no `WSL:`
indicator in the bottom-left) using one of these workflows:

1. **`Dev Containers: Clone Repository in Container Volume...`** *(recommended)*
   — runs `wslc.exe` natively on Windows and keeps source files in a Linux
   container volume for fast I/O.
2. **Windows folder checkout** (for example `C:\repos\<project>`) followed by
   **`Dev Containers: Reopen in Container`**.

### Limitations with `devcontainer.json` features

`wslc` does not expose a host `/var/run/docker.sock` Unix socket and does not
support `--privileged` containers:

- **`docker-outside-of-docker` is not supported** — bind-mounting
  `/var/run/docker.sock` fails at container startup.
- **`docker-in-docker` is not supported** — requires `--privileged`.

If a `devcontainer.json` includes `docker-outside-of-docker`:

- Remove that feature to run the dev container under `wslc`, and start any
  supporting containers (such as databases or message brokers) from Windows
  PowerShell with `wslc run -d -p ...`. Containers can reach services published
  on the Windows host via `host.wslc.internal` (configured by
  `session.hostLoopback` in `settings.yaml`).
- If your workflow requires `docker` inside the dev container itself, use a
  Docker Engine-compatible runtime instead of `wslc`.

## References

- [Microsoft Learn: WSL container overview](https://learn.microsoft.com/en-us/windows/wsl/wsl-container)
- [Microsoft Learn: Get started with containers on WSL (`wslc.exe` tutorial)](https://learn.microsoft.com/en-us/windows/wsl/tutorials/wsl-containers)
- [Microsoft Learn: WSL container settings (`settings.yaml`)](https://learn.microsoft.com/en-us/windows/wsl/wsl-container-settings)
- [Launchpad troubleshooting](troubleshooting.md#wsl-containers-wslc-and-dev-containers)
