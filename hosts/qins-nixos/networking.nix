{ hostname, pkgs, ... }:

{
  networking.hostName = hostname;
  networking.networkmanager = {
    enable = true;
    plugins = with pkgs; [
      networkmanager-openconnect
    ];
    ensureProfiles.profiles.nus-student-vpn = {
      connection = {
        id = "NUS Student VPN";
        type = "vpn";
        autoconnect = false;
      };
      vpn = {
        service-type = "org.freedesktop.NetworkManager.openconnect";
        gateway = "8d0c.vpn.sse.cisco.com/NUSStudent";
        protocol = "anyconnect";
        useragent = "AnyConnect";
        # Per-login secrets returned by the auth dialog. Mark them "not saved"
        # (2), as nm-connection-editor does, so NetworkManager never stores the
        # single-use session cookie in the profile and reuses it once expired.
        cookie-flags = 2;
        gateway-flags = 2;
        gwcert-flags = 2;
        resolve-flags = 2;
        # The auth dialog's own state, stored system-wide (0), also as the
        # editor does. Declaring a system-owned secret is what makes
        # NetworkManager check the agent's modify permission (granted by the
        # networkmanager group); without it the agent is treated as
        # unprivileged and the whole reply, cookie included, is discarded.
        xmlconfig-flags = 0;
        lasthost-flags = 0;
        autoconnect-flags = 0;
        certsigs-flags = 0;
      };
      ipv4.method = "auto";
      ipv6.method = "auto";
    };
  };
  time.timeZone = "Asia/Singapore";
}
