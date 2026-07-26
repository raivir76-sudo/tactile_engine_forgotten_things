# Public Web and Download Links

This project includes an automated pipeline that publishes:
- Flutter web app (Chrome-friendly)
- Download page with APK and AAB links

## 1) Push To GitHub
1. Create a GitHub repository named tactile_engine_forgotten_things.
2. Push this project to the main branch.
3. In GitHub repository settings:
   - Open Settings -> Pages
   - Set source to GitHub Actions

## 2) Run The Workflow
- Go to Actions -> Release Web and Android -> Run workflow
- After success, GitHub Pages publishes your app.

## 3) Shareable Links
If your GitHub username is USERNAME and repo is tactile_engine_forgotten_things:
- Web app: https://USERNAME.github.io/tactile_engine_forgotten_things/
- Download page: https://USERNAME.github.io/tactile_engine_forgotten_things/downloads/
- Direct APK: https://USERNAME.github.io/tactile_engine_forgotten_things/downloads/app-release.apk
- Direct AAB: https://USERNAME.github.io/tactile_engine_forgotten_things/downloads/app-release.aab

## 4) Local Test Links (Before Publishing)
From project root run:

```powershell
./scripts/local_release_links.ps1
```

Then open:
- http://localhost:8080/
- http://localhost:8080/downloads/

## Store Notes
- Upload app-release.aab to Google Play Console for production.
- APK is for direct download/testing and is not the Play Store submission artifact.
- For iOS App Store release, build from macOS and upload IPA via Xcode/Transporter.
