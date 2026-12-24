{ theme, ... }:
let
  c = theme.css;
  name = "catppuccin-${theme.flavor}-${theme.accent}";
in
{
  programs.posting = {
    enable = true;
    settings.theme = name;
    themes.${name} = ''
      name: "${name}"
      primary: "${c.accent}" # buttons, fixed table columns
      secondary: "${c.accent}"  # method selector, some minor labels
      accent: "${c.rosewater}"  # header text, scrollbars, cursors, focus highlights
      background: "${c.bg}" # background colors
      surface: "${c.surface}"  # panels, etc
      error: "${c.red}"  # error messages
      success: "${c.green}"  # success messages
      warning: "${c.yellow}"  # warning messages
      dark: "${if theme.dark then "true" else "false"}"

      text_area:
        cursor: "reverse ${c.rosewater}"
        cursor_line: "underline ${c.text}"
        selection: "reverse ${c.overlay2}"
        gutter: "bold ${c.green}"
        matched_bracket: "reverse ${c.subtext1}"

      url:
        base: "italic ${c.blue}"
        protocol: "bold ${c.teal}"
        separator: "${c.text}"

      syntax:
        json_key: "italic ${c.blue}"
        json_number: "${c.peach}"
        json_string: "${c.green}"
        json_boolean: "${c.sky}"
        json_null: "${c.overlay2}"

      method:
        get: "bold ${c.blue}"
        post: "bold ${c.green}"
        put: "bold ${c.yellow}"
        delete: "bold ${c.red}"
        patch: "bold ${c.teal}"
        options: "bold ${c.lavender}"
        head: "bold ${c.accent}"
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
