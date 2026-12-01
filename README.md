# SS14 Starlight in your browser (free, no local install)

## Chromebook route: GitHub Codespaces
1. Make a free GitHub account, create a new repo, and upload every file here
   (including the `.devcontainer` folder) with "Add file > Upload files".
2. Repo page > Code > Codespaces > Create codespace on main.
3. Wait. First start downloads + builds Starlight (10-20 min). Watch progress:
   `tail -f /tmp/start.log`
4. When it prints READY, open the Ports tab, click the globe next to port 6080,
   and add `/vnc.html?autoconnect=1&resize=scale` to the URL.
5. To let friends in: right-click port 6080 > Port Visibility > Public, send them the link.
6. Stop the codespace when done (free hours are limited, ~60 on a 2-core).

## Own PC / VPS (Docker)
    docker compose up --build
Then open http://localhost:6080/vnc.html?autoconnect=1&resize=scale
