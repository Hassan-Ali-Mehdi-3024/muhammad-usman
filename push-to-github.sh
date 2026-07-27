#!/usr/bin/env bash
# Creates the GitHub repo and pushes this site to it.
#
#   bash push-to-github.sh              -> public repo named muhammad-usman
#   bash push-to-github.sh my-repo-name -> public repo with a different name
#   VISIBILITY=private bash push-to-github.sh
#
# Needs: git, and the GitHub CLI (gh) logged in.

set -uo pipefail

REPO="${1:-muhammad-usman}"
VISIBILITY="${VISIBILITY:-public}"
DESC="Portfolio site for Muhammad Usman — video editor, web developer and graphic designer, Lahore."

step() { printf "\n\033[1m[%s/6]\033[0m %s\n" "$1" "$2"; }
die()  { printf "\n\033[31mStopped:\033[0m %s\n\n%s\n\n" "$1" "$2"; exit 1; }

echo "======================================================="
echo " Pushing this site to GitHub as: $REPO ($VISIBILITY)"
echo "======================================================="

# ---------------------------------------------------------------- 1. tooling
step 1 "Checking tools"
command -v git >/dev/null || die "git is not installed." "Install it with: brew install git"
command -v gh  >/dev/null || die "The GitHub CLI is not installed." "Install it with: brew install gh"
echo "  git $(git --version | awk '{print $3}')  |  gh $(gh --version | head -1 | awk '{print $3}')"

# ---------------------------------------------------------------- 2. auth
step 2 "Checking GitHub login"
if ! gh auth status >/dev/null 2>&1; then
  die "You are not logged in to GitHub." "Run: gh auth login    then run this script again."
fi
WHO=$(gh api user --jq .login 2>/dev/null || echo "unknown")
echo "  logged in as $WHO"

# ---------------------------------------------------------------- 3. identity
step 3 "Checking commit identity"
NAME=$(git config user.name || true)
MAIL=$(git config user.email || true)
if [ -z "$NAME" ] || [ -z "$MAIL" ]; then
  die "Git does not know who you are, so the commit would be unattributed." \
"Run these two, then run this script again:
  git config --global user.name  \"Your Name\"
  git config --global user.email \"you@example.com\""
fi
echo "  committing as $NAME <$MAIL>"

# ---------------------------------------------------------------- 4. repo
step 4 "Preparing the local repository"
if [ -d .git ]; then
  echo "  .git already exists, reusing it"
else
  git init -q -b main
  echo "  initialised on branch main"
fi
git add -A
FILES=$(git diff --cached --name-only | wc -l | tr -d ' ')
if [ "$FILES" = "0" ]; then
  echo "  nothing new to stage"
else
  echo "  staged $FILES files ($(du -sh . 2>/dev/null | cut -f1) on disk)"
fi

BIG=$(find . -path ./.git -prune -o -type f -size +45M -print 2>/dev/null | head -5)
if [ -n "$BIG" ]; then
  echo
  echo "  WARNING — these files are over 45 MB. GitHub warns above 50 MB and"
  echo "  refuses above 100 MB. Consider Git LFS (see .gitattributes):"
  echo "$BIG" | sed 's/^/    /'
fi

# ---------------------------------------------------------------- 5. commit
step 5 "Committing"
if git rev-parse HEAD >/dev/null 2>&1; then
  if git diff --cached --quiet; then
    echo "  no changes since the last commit"
  else
    git commit -q -m "Update portfolio site"
    echo "  committed: Update portfolio site"
  fi
else
  git commit -q -m "Portfolio site: playful artist redesign

- Single-file static site, self-hosted Outfit variable font
- 30 design pieces across three clients with a lightbox gallery
- 7 videos re-encoded for web with poster frames
- Responsive and checked at 20 viewports"
  echo "  first commit created"
fi

# ---------------------------------------------------------------- 6. push
step 6 "Creating the repo and pushing"
if gh repo view "$WHO/$REPO" >/dev/null 2>&1; then
  echo "  $WHO/$REPO already exists, pushing to it"
  git remote get-url origin >/dev/null 2>&1 || git remote add origin "https://github.com/$WHO/$REPO.git"
  git push -u origin main || die "Push was rejected." \
"Usually this means the remote has commits yours does not. Try:
  git pull --rebase origin main && git push -u origin main"
else
  gh repo create "$REPO" --"$VISIBILITY" --source=. --remote=origin --push --description "$DESC" \
    || die "Could not create the repository." \
"Check the name is free at https://github.com/new and that gh has repo scope:
  gh auth refresh -s repo"
fi

URL="https://github.com/$WHO/$REPO"
echo
echo "======================================================="
echo " Done: $URL"
echo "======================================================="
echo
echo "Next, to get automatic deploys:"
echo "  1. vercel.com/new  ->  Import Git Repository  ->  $REPO"
echo "  2. Framework preset: Other. Leave build and output settings empty."
echo "  3. Deploy. Every push to main goes live from then on."
echo
