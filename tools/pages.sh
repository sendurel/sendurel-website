#!/bin/bash
# tools/pages.sh [show|settings|pages|https]
# Sets up this repository and its GitHub Pages
# site, with `gh` signed in as an owner of the
# organization. Run the steps in this order:
#
#   show      prints the state, changes nothing.
#             It is the default.
#   settings  main as the default branch, the
#             description and the home page, no
#             wiki and no projects.
#   pages     turns Pages on for main, folder
#             /docs, with the domain. The repository
#             must be public first, which is done
#             by hand, and so is verifying the
#             domain in the organization.
#   https     enforces HTTPS, once GitHub has
#             made the certificate.
#
# It never makes the repository public and never
# touches DNS.
set -euo pipefail
R=${REPO:-sendurel/sendurel-website}
D=${DOMAIN:-sendurel.org}
case "${1:-show}" in
show)
  gh api "repos/$R" --jq '"visibility: \(.visibility)
default branch: \(.default_branch)
home page: \(.homepage)
wiki: \(.has_wiki)  projects: \(.has_projects)"'
  if P=$(gh api "repos/$R/pages" --jq '"pages: \(.status)
domain: \(.cname)
https enforced: \(.https_enforced)
certificate: \(.https_certificate.state)"' 2> /dev/null); then
    echo "$P"
  else
    echo "pages: off"
  fi
  ;;
settings)
  gh api -X PATCH "repos/$R" \
    -f default_branch=main \
    -f description="The site of the Sendurel programming language" \
    -f homepage="https://$D" \
    -F has_wiki=false -F has_projects=false \
    --jq '"default branch: \(.default_branch)"'
  ;;
pages)
  gh api -X POST "repos/$R/pages" \
    -f build_type=legacy \
    -f "source[branch]=main" -f "source[path]=/docs" \
    --jq '"pages: \(.html_url)"'
  gh api -X PUT "repos/$R/pages" -f cname="$D"
  echo "domain: $D"
  ;;
https)
  gh api -X PUT "repos/$R/pages" \
    -F https_enforced=true
  echo "https enforced"
  ;;
*)
  echo "pages.sh: show, settings, pages or https" >&2
  exit 2
  ;;
esac
