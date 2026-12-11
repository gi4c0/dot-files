# Telegram bot that searches/downloads songs into the Navidrome library.
# Source: github.com/gi4c0/music_bot (module comes from its flake).
{
  config,
  lib,
  pkgs,
  inputs,
  ...
}:

{
  # Env file with TELOXIDE_TOKEN (and optionally SPOTIFY_CLIENT_ID /
  # SPOTIFY_CLIENT_SECRET), rendered by sops-nix from secrets.yaml.
  sops.secrets."music_bot_env" = { };

  services.music-bot = {
    enable = true;
    # Own subfolder inside the Navidrome library: ScanWatcher picks new
    # songs up, and the bot never touches the rest of the library.
    downloadDir = "/mnt/storage/music/Telegram";
    # The library is navidrome:navidrome 0700, so write as navidrome too.
    user = "navidrome";
    group = "navidrome";
    allowedUsernames = [ "mr_pan4" ];
    # /movie and /show drop .torrent files into rTorrent's watch dirs
    # (apps/rtorrent.nix). The bot joins rTorrent's group (users) via
    # torrentStatus, and those dirs are group-writable.
    movieTorrentDir = "/home/nas/Downloads/torrents/movies";
    showTorrentDir = "/home/nas/Downloads/torrents/shows";
    environmentFile = config.sops.secrets."music_bot_env".path;
    ytDlpPackage = inputs.nixpkgs-unstable.legacyPackages.${pkgs.stdenv.hostPlatform.system}.yt-dlp;
  };
}
