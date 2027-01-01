# shellcheck shell=bash
# deps_for FILE SECTION...: print the package names in those sections of a deps list
deps_for() {
  local file="$1"; shift
  awk -v want=" $* " '
    /^# \[[a-z-]+\]/ { s = $2; gsub(/[][]/, "", s); on = index(want, " " s " ") > 0; next }
    /^#/ || /^[[:space:]]*$/ { next }
    on { sub(/#.*/, ""); for (i = 1; i <= NF; i++) print $i }' "$file"
}
