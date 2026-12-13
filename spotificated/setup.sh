set -euo pipefail

REPO="itzdanti/spotificated"
NAME="spotificated"
DIR="${1:-$NAME}"

say(){ printf '\n=> %s\n' "$*"; }

need(){ command -v "$1" >/dev/null 2>&1 || { echo "$1 missing"; exit 1; }; }
need git
need gh

gh auth status >/dev/null 2>&1 || gh auth login

say "forking"
if gh repo view "$(gh api user --jq .login)/$NAME" >/dev/null 2>&1; then
  echo "fork exists"
else
  gh repo fork "$REPO" --clone=false
fi

say "cloning"
rm -rf "$DIR"
gh repo clone "$(gh api user --jq .login)/$NAME" "$DIR"
cd "$DIR"
git remote add upstream "https://github.com/$REPO.git" 2>/dev/null || true

say "vercel"
if [ ! -f vercel.json ]; then
  printf '{\n  "version": 2,\n  "public": true\n}\n' > vercel.json
fi
if command -v vercel >/dev/null 2>&1; then
  vercel --prod --yes
else
  echo "vercel cli not found — run: npm i -g vercel && vercel --prod"
fi

say "render"
echo "push to GitHub, then:"
echo "  render.com → New Static Site → $REPO"
echo "  build: (leave empty)"
echo "  publish: ."
echo "  or use: render services create --type static_site --repo https://github.com/$REPO --publish-directory . --name $NAME"

say "done"
