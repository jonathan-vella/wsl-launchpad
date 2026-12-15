# Troubleshooting and recovery

The bootstrap resumes safely after a failure. Fix the reported problem, then
rerun the same command with the same Linux username. It reuses `AzureLinux-4-GA`
instead of resetting or recreating it.

If file access is slow, check [project storage and tool alignment](performance.md)
and [Defender guidance](defender.md). Do not disable Defender as a workaround.

## Windows and WSL prerequisites

- **WSL is missing or too old:** run `wsl --install --no-distribution` from an
  elevated terminal or `wsl --update`, complete any reboot, and rerun.
- **Windows needs a reboot:** finish Windows servicing and reboot before
  retrying.
- **Virtualization or WSL status error:** resolve the Windows or firmware issue
  reported by `wsl --status`, then rerun.
- **Download, digest, or API rate-limit failure:** retry when the official
  endpoint is available. Do not bypass checksum checks.

## Distribution checks

`wsl --list --verbose` shows the WSL version (`1` or `2`), not the Azure Linux
release. Check `cat /etc/os-release` and `uname -m` inside Linux, or follow
[setup verification](setup.md#3-verify-and-open-linux).

- **`AzureLinux-4-GA` uses WSL 1:** back it up first, convert it with
  `wsl --set-version AzureLinux-4-GA 2`, and rerun.
- **Architecture mismatch:** the existing distribution architecture must match
  the native Windows architecture (`x86_64` on x64, `aarch64` on ARM64).
- **systemd is not PID 1:** set `[boot] systemd=true` in `/etc/wsl.conf` while
  preserving other sections, exit open shells, run
  `wsl --terminate AzureLinux-4-GA`, and rerun.
- **Linux user rejected:** pass a non-root username matching
  `^[a-z_][a-z0-9_-]{0,31}$`. An existing account must have UID `>= 1000` and
  an existing absolute home directory.
- **Production feed check failed:** `AzureLinux-4-GA` must identify as Azure
  Linux 4.0 without beta/preview branding and use Microsoft's enabled
  production `azurelinux-base` and `azurelinux-microsoft` feeds. Investigate
  any conflicting configuration rather than unregistering the distribution.

## Startup issues

### Password rejected or user is not in the sudoers file

These are separate problems. Azure Linux requires passwords of at least 14
characters; Launchpad does not weaken this policy. New Launchpad accounts have
a locked password until you set one privately:

```powershell
wsl -d AzureLinux-4-GA -u root -- passwd devuser
```

Replace `devuser` with your Linux username. For an account created by an older
Launchpad version, rerun the updated bootstrap without `-NoSudo` to grant
standard sudo access. Exit and reopen existing Linux shells afterward.
See [Linux passwords and administrator access](setup.md#linux-passwords-and-administrator-access).

### Account already exists

The first interactive launch may prompt for an account and then report
"User account already exists, skipping creation". Launchpad already created
the user; this message is harmless. Confirm the default user with
[setup verification](setup.md#3-verify-and-open-linux).

### Failed to start the systemd user session

If the shell opens but user systemd services fail, inspect them inside Linux:

```bash
systemctl status "user@$(id -u).service" --no-pager
journalctl -b -u "user@$(id -u).service" --no-pager -n 50
```

If the journal reports `Failed to spawn executor: Device or resource busy`,
another running WSL distribution using the same UID (for example Ubuntu with
UID `1000`) can collide with the systemd user manager in WSL's shared cgroup
hierarchy.

To test this, save work in both distributions, list running distributions in
Windows PowerShell with `wsl --list --verbose`, stop the other distribution,
and restart `AzureLinux-4-GA`:

```powershell
wsl --terminate Ubuntu
wsl --terminate AzureLinux-4-GA
wsl -d AzureLinux-4-GA --cd "~"
```

Check `user@$(id -u).service` again. Do not unregister a distribution to
troubleshoot; unregistering permanently deletes its data.

### WSLg service fails with "are the same file"

Once the user manager is healthy, inspect `wslg-session.service` inside Linux:

```bash
systemctl --user status wslg-session.service --no-pager
journalctl --user -b -u wslg-session.service --no-pager -n 50
```

If `wslg-session.service` fails trying to link a PulseAudio socket onto itself,
terminal tools still work normally. Test GUI or audio separately; do not delete
audio sockets or edit generated service files.

## Sign-in, updates, and optional configuration

- Run `gh auth login`, `az login`, and `copilot` as your non-root Linux user.
- Run [dotfiles](dotfiles.md) installers as your Linux user, not `root`. To
  undo the starter, follow [undo the starter](dotfiles.md#undo-the-starter).
- For DNF timer failures, use the commands in
  [Linux package updates](maintenance.md#linux-package-updates). Rerun
  `bootstrap.ps1` to update standalone Bicep and Copilot CLI.
- Microsoft corporate/APEX users should check [CFS setup](cfs.md) if package
  downloads fail. Do not disable TLS verification.

## WSL containers (`wslc`) and Dev Containers

- **`Error: spawn wslc ENOENT` when reopening a folder in a Dev Container:**
  `wslc.exe` is a Windows-only binary. Opening a WSL-hosted folder (via
  Remote - WSL or `\\wsl.localhost\...`) causes Dev Containers to invoke `wslc`
  inside Linux, where no native binary exists. Open from a **local Windows VS
  Code window** using **Clone Repository in Container Volume** or a Windows
  folder checkout with `"dev.containers.dockerPath": "wslc"` and
  `"dev.containers.executeInWSL": false`. See [WSL containers](containers.md).
- **`error mounting ... to rootfs at "/var/run/docker-host.sock": not a directory`:**
  `wslc` does not expose a host `/var/run/docker.sock` socket, so the
  `docker-outside-of-docker` Dev Container feature fails on `wslc run`. Remove
  that feature when using `wslc`, or use a Docker Engine-compatible runtime if
  you need `docker` inside the dev container. See
  [WSL containers](containers.md#limitations-with-devcontainerjson-features).

## Recovery boundaries

- Launchpad saves original DNF and timer files next to the managed files with a
  `.wsl-launchpad-before-bootstrap` suffix and preserves unrelated INI
  settings. Inspect backups before restoring them.
- Restoring configuration files does not roll back package or binary updates.
- To restore a different default distribution, run
  `wsl --set-default <distro>`. To change a distribution's default user, check
  `wsl --help` for `--manage ... --set-default-user`.
- Never unregister a distribution to recover without backing up your data
  first.
