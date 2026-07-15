{ ... }: {
  programs.posting = {
    enable = true;
    settings.theme = "catppuccin-mocha-mauve";
    themes.catppuccin-mocha-mauve = ''
      name: "catppuccin-mocha-mauve"
      primary: "#cba6f7" # buttons, fixed table columns
      secondary: "#cba6f7"  # method selector, some minor labels
      accent: "#e7d7fb"  # header text, scrollbars, cursors, focus highlights
      background: "#1e1e2e" # background colors
      surface: "#313244"  # panels, etc
      error: "#f38ba8"  # error messages
      success: "#a6e3a1"  # success messages
      warning: "#f9e2af"  # warning messages
      dark: "true"

      text_area:
        cursor: "reverse #f5e0dc"
        cursor_line: "underline #cdd6f4"
        selection: "reverse #9399b2"
        gutter: "bold #a6e3a1"
        matched_bracket: "reverse #bac2de"

      url:
        base: "italic #89b4fa"
        protocol: "bold #94e2d5"
        separator: "#cdd6f4"

      syntax:
        json_key: "italic #89b4fa"
        json_number: "#fab387"
        json_string: "#a6e3a1"
        json_boolean: "#89dceb"
        json_null: "#9399b2"

      method:
        get: "bold #89b4fa"
        post: "bold #a6e3a1"
        put: "bold #f9e2af"
        delete: "bold #f38ba8"
        patch: "bold #94e2d5"
        options: "bold #b4befe"
        head: "bold #cba6f7"
    '';
  };

  # Non-secret. Fetches a CDF token via the client-credentials flow and caches it
  # as a session variable. Reference it from a request via:
  #   scripts.setup: setup.py
  #   auth: { type: bearer_token, bearer_token: { token: "${cdf_token}" } }
  #
  # Requires client_id/client_secret/tenant_id/cluster in the collection's .env,
  # which is NOT managed here (kept out of the nix store and git).
  xdg.dataFile."posting/cognite/setup.py".text = ''
    import time
    import httpx

    def setup(posting):
        cached_expiry = posting.get_variable("cdf_token_expiry")
        if cached_expiry and time.time() < cached_expiry:
            return

        variables = posting.variables
        response = httpx.post(
            f"https://login.microsoftonline.com/{variables['tenant_id']}/oauth2/v2.0/token",
            data={
                "grant_type": "client_credentials",
                "client_id": variables["client_id"],
                "client_secret": variables["client_secret"],
                "scope": f"https://{variables['cluster']}.cognitedata.com/.default",
            },
        )
        response.raise_for_status()
        token = response.json()

        posting.set_variable("cdf_token", token["access_token"])
        posting.set_variable("cdf_token_expiry", time.time() + token["expires_in"] - 60)
  '';
}
