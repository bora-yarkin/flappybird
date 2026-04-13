# Contributing

Thanks for helping improve this project.

## Before You Start

- Search existing issues and pull requests before opening a new one.
- For large gameplay, UI, or dependency changes, open an issue first so we can agree on scope.
- Keep pull requests focused. Small, reviewable changes land faster.

## Local Setup

1. Open `Flappy Bird.xcodeproj` in Xcode.
2. Select the shared `Flappy Bird` scheme.
3. Build and run on an iPhone or iPad simulator, or on a physical device.

The project currently targets iOS 15.6 and uses Swift Package Manager dependencies declared in the Xcode project.

## Development Notes

- Match the existing Swift style unless a file is already being refactored.
- Avoid unrelated formatting-only changes in the same pull request.
- Preserve copyright and license headers in vendored or third-party files.
- Be careful with art, sounds, fonts, and trademarks. Do not add assets you do not have the right to redistribute.

## Suggested Verification

If you can build locally, a good baseline check is:

```sh
xcodebuild \
  -project "Flappy Bird.xcodeproj" \
  -scheme "Flappy Bird" \
  -destination "generic/platform=iOS Simulator" \
  CODE_SIGNING_ALLOWED=NO \
  build
```

If you cannot run the build, say so clearly in your pull request.

## Pull Request Expectations

- Describe the user-visible change and why it is needed.
- Include testing notes, screenshots, or short recordings for UI/gameplay changes when possible.
- Update documentation when behavior, setup, or policy changes.
- Add a changelog entry when the change is notable for users or contributors.

## Licensing

By submitting a contribution, you confirm that you have the right to contribute it and agree that it may be distributed under the repository's project license, GPL-3.0-only, unless a different license notice is explicitly required for the material you are contributing.
