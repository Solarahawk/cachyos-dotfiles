# =========================================================
# API tokens from the KeePassXC database (keepassxc-cli)
# =========================================================
# Tokens are loaded on demand with `load-tokens`, not at every shell start, so secrets
# stay out of shells that don't need them. keepassxc-cli reads the database file itself
# and asks for the master password each time; the tokens aren't in the group exposed to
# the Secret Service, which any program in the session can read without asking.
# Store each token in the database's Tokens group as an entry titled after its variable,
# with the token as the password. See README: API tokens.

# The database, and the tokens `load-tokens` exports when given no names
: ${KDBX_DATABASE:=$HOME/KeePassXC/Passwords.kdbx}
KDBX_TOKENS=(GITHUB_MCP_PAT)

# load-tokens [NAME...]: export tokens into this shell (all of KDBX_TOKENS by default)
load-tokens() {
  emulate -L zsh
  local name value pw err errfile failed=0
  local -a names lines
  if (( $# )); then names=("$@"); else names=("${KDBX_TOKENS[@]}"); fi
  [[ -r $KDBX_DATABASE ]] || { print -u2 "load-tokens: no database at $KDBX_DATABASE"; return 1; }
  read -rs "pw?Password for ${KDBX_DATABASE:t}: " || return
  print
  errfile=$(mktemp) || return   # keepassxc-cli's prompt and errors only, never a secret
  for name in $names; do
    # print is a builtin, so the password never shows up in a process's arguments
    if value=$(print -r -- "$pw" | keepassxc-cli show -s -a Password -- \
          "$KDBX_DATABASE" "Tokens/$name" 2>"$errfile") && [[ -n $value ]]; then
      export "$name=$value"
      print "  $name"
    else
      # stderr is the password prompt, then the error
      lines=("${(@f)$(<$errfile)}")
      err=${lines[2]}
      print -u2 "  $name: not loaded (${err:-empty password})"
      failed=1
      # A wrong password fails every entry the same way: stop there
      [[ $err == *"Invalid credentials"* ]] && break
    fi
  done
  rm -f "$errfile"
  unset pw value
  return $failed
}
