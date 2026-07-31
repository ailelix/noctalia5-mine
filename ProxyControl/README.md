# Proxy Control

Noctalia v5 Control Center shortcut for switching between Sing-box and
WireGuard.

## Plugin

| Field | Value |
| --- | --- |
| ID | `ailelix/proxy-control` |
| Control Center shortcut | `toggle` |

## Requirements

- `sudo`
- `systemctl`
- `sing-box`
- `wg-quick`
- Passwordless sudo access for the service commands

## Usage

Enable the plugin, then add `Proxy Control` under Settings -> Control Center ->
Home shortcuts.

Turning the shortcut on stops `wg-quick@wg-uk.service` before starting
`sing-box.service`. Turning it off stops Sing-box before starting WireGuard.
The shortcut is highlighted only when Sing-box is active and WireGuard is not.

The plugin calls these commands directly:

```text
systemctl is-active sing-box.service
systemctl is-active wg-quick@wg-uk.service
sudo systemctl stop wg-quick@wg-uk.service
sudo systemctl start sing-box.service
sudo systemctl stop sing-box.service
sudo systemctl start wg-quick@wg-uk.service
```

If the second service command fails, the plugin attempts to restore the service
that was stopped first.
