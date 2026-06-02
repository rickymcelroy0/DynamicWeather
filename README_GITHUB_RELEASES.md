# DynamicWeather GitHub Release / Update Workflow

This project is now set up so you can keep the app source on GitHub, publish ZIP/TAR release assets, and let the app check `version.json` for updates.

## 1. Create a GitHub repository

Create a public repository, for example:

```bash
gh repo create YOUR_GITHUB_NAME/DynamicWeather --public --source=. --remote=origin --push
```

A public repo is easiest because the app can read `version.json` without needing a private token.

## 2. Publish an update

From the project folder:

```bash
export GITHUB_OWNER="YOUR_GITHUB_NAME"
export GITHUB_REPO="DynamicWeather"
export GITHUB_BRANCH="main"

./tools/publish_github_release.sh "2.6 beta" 260
```

That script will:

1. Update `version.json`.
2. Point the app updater to your GitHub raw `version.json` URL.
3. Package the app into `dist/DynamicWeather-2.6-beta.zip` and `.tar.gz`.
4. Commit and push your update files.
5. Create or update a GitHub Release and upload the ZIP/TAR files.

GitHub CLI supports creating releases with asset files, and uploading/replacing assets later with `gh release upload --clobber`.

## 3. Download without installing

Anyone can download the latest ZIP without installing:

```bash
./tools/download_latest_release.sh YOUR_GITHUB_NAME DynamicWeather ~/Downloads
```

Or they can download it from the GitHub Releases page.

## 4. How the app updater works

The app checks this raw file:

```text
https://raw.githubusercontent.com/YOUR_GITHUB_NAME/DynamicWeather/main/version.json
```

When `latest_build` is higher than the app's current build, the app shows an update and downloads the `download_url` from `version.json`.

Use GitHub Release asset URLs for `download_url`, not GitHub `blob` page URLs.

## 5. Important release rule

Every update should increase the build number:

```json
"latest_build": 261
```

If the build number does not increase, installed apps will think there is no update.
