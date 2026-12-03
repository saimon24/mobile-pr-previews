# Vercel previews for a mobile app

Open a pull request, get a QR code, scan it, and that pull request runs in the app already on your phone.
Uses Expo, GitHub Actions and [Codemagic Patch](https://patch.codemagic.io/docs/) (self-hosted).

## You need
- A Patch server ([install guide](https://patch.codemagic.io/docs/install)). Free to self-host up to 1 million monthly users.
- A Mac with Xcode, and a GitHub repo. iOS only for now.

## Set up
1. Create a **separate team** for this on your Patch server. Tokens cover a whole team, so keep other apps out of it. The dashboard can't create one yet. Make a temporary token there (API tokens), then run:
   `curl -X POST <server>/v1/teams -H "Authorization: Bearer $TOKEN" -H "Content-Type: application/json" -d '{"name":"pr-previews-example"}'`
   Delete the temporary token afterwards.
2. Create the app: `npx @codemagic/patch-cli@0.12.0 app create --name PreviewsExample-iOS --platform ios --team <team> --server-url <server>`
3. Fill in `previews.json`. Use your team's name and the app's **Production** deployment key.
4. Make a CI token and save it as the GitHub secret `CODEMAGIC_PATCH_TOKEN`:
   `npx @codemagic/patch-cli@0.12.0 member provision --email ci@example.com --role admin --team <team> --server-url <server>`
5. Build the app in **Release** mode and put it on your phone: `npm ci && npx expo run:ios --configuration Release --device`
6. Run `scripts/after-new-build.sh` once, and again after every new app version.
7. Open a pull request and scan the QR code.

After every new build, re-run the preview job of each open pull request.

The CI token needs the admin role: the developer role may not create a deployment for each PR.

## Limits
- Native changes (a new native package, new permissions) need a new build.
- A pull request's server changes are not deployed.
- Pull requests from forks get no preview: their code must not see your token.
- Never send a preview to real users.

## Use it in your own app
Copy `src/preview.ts`, `previews.json`, `scripts/` and the workflow, then change the link scheme (`prpreviews`).
