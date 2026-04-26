# MetaControl Human-Eval — GitHub Pages site

This is a self-contained static site that lets annotators evaluate the
80-item MetaControl-v9 human subset. After deployment your shareable URL
looks like:

```
https://<you>.github.io/<repo-name>/?annotator=NAME
```

(Optionally with `&endpoint=...&token=...` to enable cloud submission.)

## One-time setup (≈5 minutes)

```bash
# In a fresh directory:
cp -R "/Users/vedansh/Desktop/Stanford/Classes/Sp26/Metacognition_BM/gh_pages" metacontrol-human-eval
cd metacontrol-human-eval
git init
git add .
git commit -m "MetaControl human-eval interface"
gh repo create metacontrol-human-eval --public --source=. --push
gh repo edit --enable-pages --pages-source-branch=main --pages-source-path=/
```

If you don't have GitHub's `gh` CLI installed:

```bash
brew install gh   # one-time
gh auth login     # one-time
# ... then the `gh` commands above
```

Or do it via the web UI: create a public repo named `metacontrol-human-eval`, drag-drop the contents of this folder, then **Settings → Pages → Branch: main, Folder: / (root), Save**.

GitHub usually publishes within 30 seconds. The URL is shown on the Pages settings page.

## Sharing the link

The URL format your annotators receive should be:

```
https://<you>.github.io/metacontrol-human-eval/?annotator=THEIR_NAME
```

If you've also deployed the Cloudflare Worker for cloud submission (see `human_eval/backend/`), append the endpoint and shared token so the **Submit to server** button is enabled:

```
https://<you>.github.io/metacontrol-human-eval/?annotator=THEIR_NAME&endpoint=https://metacontrol-eval.<you>.workers.dev&token=<SUBMIT_TOKEN>
```

Without the cloud setup, annotators can still use the **Download JSON** button at the end and email the file back to you. Same scientific quality, just more manual.

## What's in this folder

- `index.html` — the static annotator app (single-file vanilla JS, no build step).
- `subset/items.json` — the 80-item stratified subset (no gold labels — annotators can't peek).

## Privacy note

The static site stores no personal information beyond the annotator name they choose. Time-on-item is tracked in browser memory and submitted as part of the response payload. If cloud submission is enabled, the Worker also stores a SHA-256 hash of the IP for de-dup auditing only — not the IP itself.
