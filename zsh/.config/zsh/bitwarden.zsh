# =========================================================
# Bitwarden: API tokens from the vault via the official CLI (bw)
# =========================================================
# Tokens are loaded on demand with `load-tokens`, not at every shell start:
# each bw call takes about a second, and secrets stay out of shells that don't need them.
# Store each token in the vault as a Login item named after its variable, with the token as the password.

# Unlock the vault for this shell (asks for your master password)
bwu() { export BW_SESSION="$(bw unlock --raw)" && bw sync --quiet; }

# Lock the vault and forget this shell's session
bwl() { bw lock >/dev/null; unset BW_SESSION; }

# Print one secret by item name
bwget() { bw get password "$1"; }

# Export tokens into this shell
load-tokens() {
  [[ -n "$BW_SESSION" ]] || bwu || return
  export GITHUB_MCP_PAT="$(bwget GITHUB_MCP_PAT)"
  # add more: export NAME="$(bwget NAME)"
}
