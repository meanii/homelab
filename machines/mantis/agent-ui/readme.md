# agent-ui (CT 126)

Static preview site of agent-ui-sdk, served by nginx at `ui.aniicrite.dev` and `ui.forkvm.dev`. The project's `scripts/deploy.sh` builds the site and swaps it into `/var/www/agent-ui` (the previous build stays in `/var/www/agent-ui-old`). It connects as `root@10.10.10.126` with `ProxyJump mantis` (host `agent-ui` in crab's `~/.ssh/config`).

Path: newt in CT 107 (resource `ui` in [`../nginxproxymanager/newt/blueprint.yaml`](../nginxproxymanager/newt/blueprint.yaml)) -> `http://10.10.10.126:80`. On beetle, Caddy sends `ui.aniicrite.dev` to Pangolin, and `ui.forkvm.dev` too with the `Host` header rewritten to `ui.aniicrite.dev`, the only name Pangolin knows.

| File | Live path in CT 126 |
| --- | --- |
| [`agent-ui.nginx`](agent-ui.nginx) | `/etc/nginx/sites-available/agent-ui`, linked from `sites-enabled` (default site removed) |
| [`90-nginx-nonlocal-bind.conf`](90-nginx-nonlocal-bind.conf) | `/etc/sysctl.d/90-nginx-nonlocal-bind.conf` |
| [`../proxmox/firewall/126.fw`](../proxmox/firewall/126.fw) | `/etc/pve/firewall/126.fw` on mantis |

nginx listens on `10.10.10.126` only. At boot nginx can start before `eth1` has that address, and then fails with `bind() ... (99: Cannot assign requested address)` and stays down (the site answers 502). The sysctl file lets nginx bind the address before it exists.

## Rebuild

```bash
pct create 126 local:vztmpl/debian-13-standard_13.1-2_amd64.tar.zst \
  --hostname agent-ui --cores 1 --memory 512 --swap 256 --rootfs slowbird:4 \
  --unprivileged 1 --features nesting=1 --onboot 1 --startup order=20 --tags docs \
  --nameserver "1.1.1.1 8.8.8.8" \
  --net0 name=eth0,bridge=vmbr0,firewall=1,gw=192.168.0.1,ip=192.168.0.225/24 \
  --net1 name=eth1,bridge=vmbr1,ip=10.10.10.126/24
pct start 126
pct exec 126 -- sh -c 'apt-get update && apt-get install -y nginx && rm /etc/nginx/sites-enabled/default'
pct push 126 agent-ui.nginx /etc/nginx/sites-available/agent-ui
pct push 126 90-nginx-nonlocal-bind.conf /etc/sysctl.d/90-nginx-nonlocal-bind.conf
pct exec 126 -- sh -c 'ln -s ../sites-available/agent-ui /etc/nginx/sites-enabled/ && systemctl restart systemd-sysctl nginx'
```

Then copy the built site to `/var/www/agent-ui`, add the `ui` resource to newt's blueprint (`docker restart newt` in CT 107), and add the Caddy blocks on beetle.
