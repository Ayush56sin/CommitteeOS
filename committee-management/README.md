# CommitteeOS web client

Angular 19 provides the public entry pages and the student, faculty and administrator workspaces. See the [root setup guide](../README.md) to start the API first.

## Development

Use Node.js 22.12 or newer within 22.x. Run these commands inside `committee-management/`.

```sh
npm ci
npm start -- --port 4300
```

Open [the portal](http://localhost:4300). The [development environment](src/environments/environment.ts) targets `http://localhost:8080/api`. If you change the browser's origin, update `FRONTEND_URL` on the API and restart it.

## Where to make changes

- [Application code](src/app/) contains page components, routing and API integrations. Keep permission checks in the API even when the UI hides an action.
- [Public assets](public/) include campus artwork and the student mascot.
- [Build configuration](angular.json) defines environment replacements, styles and bundle budgets.

## Verification

```sh
npm test -- --watch=false --browsers=ChromeHeadless
npm run build
```

Install Chrome for the headless runner. After a change to navigation, test the affected role at desktop and phone widths. Refresh a nested route, check the empty state and confirm that signing out returns to the public pages.

## Hosting

The [production environment](src/environments/environment.prod.ts) uses `/api`. Route `/api` and `/uploads` to the intended backend before applying the Angular fallback to `index.html`. Review the original Render destination in [vercel.json](vercel.json) before deployment. Everything in the client bundle is visible to visitors. Keep database, signing and mail credentials on the server.
