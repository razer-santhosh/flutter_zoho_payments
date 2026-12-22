# Changelog

## 0.4.0 - 2026-11-30

### Changed
- Android: Zoho native SDK `paymentsdk` 1.0.0 → **1.0.6** (Zoho's latest). Brings Zoho's 1.0.3 object callbacks, 1.0.5's restriction of payment redirects to Zoho domains, and 1.0.6's edge-to-edge checkout and back handling.
- Android: the plugin compiles against API 35, and apps using it need `compileSdk` 35 or later, because 1.0.6 depends on `androidx.core` 1.16.
- iOS: the native SDK now comes from Zoho's CocoaPods source as `ZohoPayments-pod` (~> 1.0.5), so there is no Swift Package to add by hand. The host `Podfile` must list `source 'https://github.com/zoho/zpayments-ios-sdk.git'` (plus the default CDN source), and the minimum iOS is now **15.6**. Remove the Swift Package added for 0.3.x (see README).

### Added
- `PaymentRequest.invoiceNumber`, `PaymentRequest.referenceNumber` and `PaymentRequest.domain` (`ZohoDomain.india` by default, or `ZohoDomain.us`).
- `PaymentResult.mandateId` (UPI AutoPay) and Zoho's `errorCode` on failures, on both platforms.

### Fixed
- iOS: payment method preselection used `.CARD` / `.NET_BANKING` / `.UPI`; the SDK's cases are `.card` / `.netBanking` / `.upi`.
- iOS: the "SDK not linked" error now points to the CocoaPods source instead of the old Swift Package.
- README: states that this is a community plugin, not affiliated with Zoho.

### Known issues
- Bank Transfer: tapping **Download challan** in the Android checkout shows a black screen, then the SDK reports success before any money has moved. This is a Zoho SDK bug, present up to 1.0.6, and has been reported to Zoho. Verify every payment on your backend. See README → Known issues.

## 0.3.0 - 2026-05-02

### Added
- iOS support (iOS 15+) via the native ZohoPayments Swift SDK.
- Swift plugin (`ZohoPaymentsPlugin`) bridging the same `zoho_payments` MethodChannel — Dart API unchanged.
- iOS setup instructions in README (Swift Package Manager dependency on `https://github.com/zoho/zpayments-ios-sdk`).

## 0.2.6 - 2026-01-01

### Added
- Added demo video and screenshots to README for better documentation
- Enhanced visual documentation with example images

## 0.2.5 - 2026-01-01

### Changed
- Updated version to 0.2.5

## 0.2.4 - 2026-01-01

### Fixed
- Fixed Dart formatting issues in exceptions.dart and payment_request.dart
- Improved code formatting compliance for pub.dev scoring

## 0.2.3 - 2025-12-28

### Changed
- Migrated all build.gradle files to Kotlin DSL (build.gradle.kts)
- Modernized build configuration with type-safe Kotlin syntax
- Updated documentation to support both Groovy and Kotlin DSL
- Fixed circular import in main library file

## 0.2.2 - 2025-12-28

### Fixed
- Added Zoho Maven repository (https://maven.zohodl.com) to plugin build configuration
- Resolved SDK dependency resolution issues
- Updated documentation with repository setup instructions

## 0.2.1 - 2025-12-28

### Fixed
- Added missing `registerWith()` static method for Dart-only plugin registration
- Fixed duplicate class definition
- Resolved plugin initialization issues

## 0.2.0 - 2025-12-28

### Added
- Environment configuration support (sandbox/live) as parameter
- Lifecycle observer for better back button handling during payment
- Default to sandbox environment for safety

### Changed
- Package name from com.yourcompany to com.flutter
- Environment is now configurable per payment request

## 0.1.0 - 2025-12-28

### Initial Release
- Android platform support for Zoho Payments SDK
- Support for UPI, Card, and Net Banking payment methods
- Initialize SDK with API key and Account ID
- Start payment flow with customizable payment request
- Comprehensive error handling and result callbacks
- Type-safe Dart API with null safety support
- Example application demonstrating usage