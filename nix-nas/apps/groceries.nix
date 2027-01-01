# Groceries: shared shopping list (web app, and server for the Android app).
# Source: github.com/gi4c0/groceries (module and packages come from its flake).
# Uses the local PostgreSQL (peer auth); everything, photos included, is in there.
# Public: https://groceries.panchenkos.com through the Cloudflare Tunnel defined in
# photo-gallery.nix (cloudflared connects out, so no port is opened).
# The server does not read client IPs and serves the web app itself, so the tunnel
# points straight at it, without an nginx site.
# Registration needs an invite code except for the first account: register right after deploy.
{
  config,
  ...
}:

let
  publicDomain = "groceries.panchenkos.com";
  tunnelId = "5d607d03-d696-4a42-836b-44c82a5fc737";
  groceriesPort = 4546;
in
{
  # Key of the Firebase service account (JSON, stored as a string in secrets.yaml),
  # for notifications on phones.
  sops.secrets."groceries_firebase_key" = {
    restartUnits = [ "groceries.service" ];
  };

  services.groceries = {
    enable = true;
    listenAddress = "127.0.0.1:${toString groceriesPort}";
    firebaseKeyFile = config.sops.secrets."groceries_firebase_key".path;
  };

  services.cloudflared.tunnels.${tunnelId}.ingress.${publicDomain} =
    "http://127.0.0.1:${toString groceriesPort}";
}
