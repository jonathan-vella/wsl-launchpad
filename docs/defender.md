# Microsoft Defender on Windows 11 with WSL

WSL Launchpad does not modify Defender, firewall, or Intune settings. On a
managed device, follow your organization's policy before changing any security
setting.

## Personal devices

1. Keep Microsoft Defender Antivirus real-time protection, cloud-delivered
   protection, and tamper protection on.
2. Keep Windows and WSL current with Windows Update and `wsl --update`.
3. Before changing antivirus settings for slow builds, check
   [project storage and toolchain guidance](performance.md).
4. Do not add exclusions by default. If a measured slowdown remains, limit any
   exclusion to a single build or cache folder. Never exclude
   `%LOCALAPPDATA%\Packages`, `wsl.exe`, or an entire drive.
5. Leave Windows Firewall on. On Windows 11 22H2+ with WSL 2.0.9+, Windows
   Firewall rules apply to WSL automatically.
6. Never commit tokens. Use the
   [Linux sign-in steps](setup.md#4-sign-in-inside-linux) and keep secrets out
   of project files.

## Organization-managed devices

- The Defender for Endpoint plug-in gives security teams visibility into WSL 2
  distributions (requires WSL 2.0.7.0+ and Defender for Endpoint Plan 2).
- The plug-in does not support ARM64 devices, multi-session Windows, or custom
  kernels. It provides visibility only, not antimalware or response commands.
  A distribution can take up to 30 minutes to appear in the Defender portal.
- Admins can control WSL settings with Intune. Do not work around your
  organization's policy.
- Check plug-in health with `healthcheck.exe` in
  `%ProgramFiles%\Microsoft Defender for Endpoint plug-in for WSL\tools`.

## Sources

- [Defender for Endpoint plug-in for WSL](https://learn.microsoft.com/defender-endpoint/mde-plugin-wsl)
- [WSL enterprise setup](https://learn.microsoft.com/windows/wsl/enterprise)
- [Manage WSL with Intune](https://learn.microsoft.com/windows/wsl/intune)
