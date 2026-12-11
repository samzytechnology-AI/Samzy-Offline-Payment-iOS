# Samzy Offline Payment — iOS

Native SwiftUI companion app by Samzy Technology Limited.

## Scope
- Searchable Nigerian bank/provider directory.
- Local payment preparation and SwiftData history.
- PNG receipt generation and native iOS sharing.
- Explicit payment states. New records are always **Prepared**.
- No USSD automation, no collection of banking PINs/OTPs, and no claim of payment success without independent verification.

## Platform
- iOS 17+
- SwiftUI, SwiftData, Swift Concurrency-compatible architecture.
- XcodeGen project definition in `project.yml`.

## Build
Install Xcode and XcodeGen, then run:

```sh
brew install xcodegen
xcodegen generate
xcodebuild -project SamzyOfflinePayment.xcodeproj -scheme SamzyOfflinePayment -destination 'generic/platform=iOS Simulator' CODE_SIGNING_ALLOWED=NO build
```

GitHub Actions runs an iOS Simulator build and unit tests on macOS.

## Important payment limitation
This app prepares and records payment details. The user must complete payment through their bank's official channel. A locally stored record is not proof that money moved. The current version does not contain a bank/payment-provider API integration.
