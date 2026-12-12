# Fluvy (Home Assistant look)

[Fluvy](https://github.com/acosta290/fluvy) styles all of Home Assistant: a theme, its own cards, automatic
dashboards, and Home Assistant's own pages (sidebar, Settings, dialogs, Activity, History). It is a custom
integration, installed from Home Assistant's built-in Marketplace, which also offers its updates.

State on VM 120:

- Fluvy v1.28.2 from the Marketplace (`acosta290/fluvy`, category integration). The integration entry is created by
  the install; it writes its theme to `/config/themes/fluvy/` (read through the existing
  `frontend: themes: !include_dir_merge_named themes`).
- Day scene: [`packages/day_mode.yaml`](packages/day_mode.yaml) (`script.desk_day`: both lamps off, purifier on
  Auto), the first of the scene buttons on Home; the others (Work, Movie, Night, All off) are in `desk.yaml`.
- Default theme `Fluvy Dark` for light and dark (`frontend.set_theme`, both modes), so every device is dark.
- One dashboard, [`dashboards/home.yaml`](dashboards/home.yaml) (`dashboard-home`, the default page), all Fluvy
  cards in three columns: the house (greeting, alerts, scenes, rooms, shopping list, weather), the server (mantis,
  storage, power and cost, machines) and the services (containers, network, media, updates, backups). Saved with
  `lovelace/config/save`. Room cards list their tiles by hand so the Homeserver plug (assigned to Master Room) never
  gets a toggle. The former Homelab and Desk dashboards are folded into it and deleted; Fluvy's automatic
  dashboard is not used; Map is hidden from the sidebar.
- Desk phone (user `Moto G52`): its default page (frontend user data `core`, set as that user) is
  `dashboard-home`, and the `kiosk_mode` block in `home.yaml` hides its sidebar and header buttons. The
  `homelab-desk` theme is no longer used.
- Sidebar order for the owner (`frontend/set_user_data`, key `sidebar`): Home, Energy, History, Activity,
  Calendar, To-do, Media, Fluvy, then Matterbridge, File editor, Terminal.
- House settings (palette Linen, scope everywhere) are Fluvy's defaults, set in the **Fluvy** sidebar panel; export
  them there after a change and keep the file with this one.

Rebuild (an admin must first open **Settings → Marketplace** once and accept its third-party warning):

```text
websocket  marketplace/repository/install   {repository: "1390720234", version: "v1.28.2"}   # acosta290/fluvy
ssh        ha core restart
scp        packages/day_mode.yaml root@<ha>:/config/packages/ ; service script.reload
service    frontend.set_theme               {name: Fluvy Dark, mode: light}  and  {name: Fluvy Dark, mode: dark}
websocket  lovelace/config/save             {url_path: dashboard-home, config: <dashboards/home.yaml>}
websocket  lovelace/dashboards/update       {dashboard_id: map, show_in_sidebar: false}
websocket  frontend/set_user_data           {key: core, value: {default_panel: dashboard-home}}   # as user Moto G52
```

Uninstall: remove the integration entry, then `marketplace/repository/uninstall`; set another default theme.
