# BrainRAM sync server (notes/items app for Android).
# Source: github.com/gi4c0/BrainRAM, backend/ (module comes from its flake).
# Uses the local PostgreSQL (peer auth). Blobs live on the storage array.
# Public: https://brainram.panchenkos.com through the Cloudflare Tunnel defined in
# photo-gallery.nix (cloudflared connects out, so no port is opened).
# The server does not read client IPs and cloudflared proxies WebSockets, so the
# tunnel points straight at it, without an nginx site.
# Registration is closed except for the first account: register right after deploy.
{
  config,
  ...
}:

let
  publicDomain = "brainram.panchenkos.com";
  tunnelId = "5d607d03-d696-4a42-836b-44c82a5fc737";
  brainramPort = 4545;
in
{
  # Env file with JWT_SECRET=<openssl rand -hex 32>, rendered by sops-nix from secrets.yaml.
  sops.secrets."brainram_env" = { };

  services.brainram = {
    enable = true;
    listenAddress = "127.0.0.1:${toString brainramPort}";
    dataDir = "/mnt/storage/brainram";
    environmentFile = config.sops.secrets."brainram_env".path;
    # Cloudflare rejects request bodies over 100 MB, so cap uploads below that.
    settings.MAX_BLOB_BYTES = "99000000";
  };

  services.cloudflared.tunnels.${tunnelId}.ingress.${publicDomain} =
    "http://127.0.0.1:${toString brainramPort}";
}
