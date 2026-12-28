#!/bin/bash
# tools/pages.sh [show|settings|pages|https|lock]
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
#   lock      no issues and no discussions; pull
#             requests only from those who can
#             write here; a commit made on the
#             website gets a sign-off; and a rule
#             for main: changes come by a pull
#             request, no force push, and it
#             cannot be deleted. Can run at any
#             point after settings.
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
wiki: \(.has_wiki)  projects: \(.has_projects)
issues: \(.has_issues)  pull requests: \(.has_pull_requests)
pull requests from: \(.pull_request_creation_policy)
sign-off on the website: \(.web_commit_signoff_required)"'
  gh api "repos/$R/rulesets" --jq '"rules: \([.[] |
    "\(.name) (\(.enforcement))"] | join(", "))"'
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
lock)
  gh api -X PATCH "repos/$R" \
    -F has_issues=false -F has_discussions=false \
    -F has_pull_requests=true \
    -f pull_request_creation_policy=collaborators_only \
    -F allow_squash_merge=true \
    -F allow_merge_commit=true \
    -F allow_rebase_merge=false \
    -F delete_branch_on_merge=true \
    -F web_commit_signoff_required=true \
    --jq '"issues: \(.has_issues)
pull requests: \(.pull_request_creation_policy)
sign-off on the website: \(.web_commit_signoff_required)"'
  # the rule is made once, and written again after
  ID=$(gh api "repos/$R/rulesets" \
    --jq '.[] | select(.name == "main") | .id')
  if [ -n "$ID" ]; then
    M=PUT P="repos/$R/rulesets/$ID"
  else
    M=POST P="repos/$R/rulesets"
  fi
  gh api -X $M "$P" --input - \
    --jq '"rule: \(.name) (\(.enforcement))"' <<'J'
{
  "name": "main",
  "target": "branch",
  "enforcement": "active",
  "conditions": {"ref_name": {
    "include": ["~DEFAULT_BRANCH"], "exclude": []}},
  "bypass_actors": [],
  "rules": [
    {"type": "deletion"},
    {"type": "non_fast_forward"},
    {"type": "pull_request", "parameters": {
      "required_approving_review_count": 0,
      "dismiss_stale_reviews_on_push": false,
      "require_code_owner_review": false,
      "require_last_push_approval": false,
      "required_review_thread_resolution": false}}
  ]
}
J
  ;;
*)
  echo "pages.sh: show, settings, pages, https or lock" >&2
  exit 2
  ;;
esac
