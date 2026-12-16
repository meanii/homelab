# rhino

Arch Linux PC on the home LAN (8 cores, 13 GiB RAM) with Docker, Incus, Tailscale and the Beszel agent. It joins Pangolin on beetle as the site `rhino` through Newt.

| File | Live path |
| --- | --- |
| [`newt/compose.yaml`](newt/compose.yaml): Pangolin tunnel client (newt 1.20.1) | `/root/newt/compose.yaml` |
| [`newt/newt.env.example`](newt/newt.env.example): newt site id and secret | `/root/newt/newt.env` |

## Rebuild

1. In Pangolin, add a site `rhino` of type Newt and copy its ID and secret.
2. On rhino:

   ```sh
   mkdir -p /root/newt && cd /root/newt
   # copy newt/compose.yaml here; create newt.env from newt.env.example with the site's values
   chmod 600 newt.env
   docker compose up -d
   ```

3. Pangolin shows `rhino` as Online. Resources for this site are added in Pangolin and target rhino's own addresses.

