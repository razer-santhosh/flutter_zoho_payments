Pod::Spec.new do |s|
  s.name             = 'flutter_zoho_payments'
  s.version          = '0.4.0'
  s.summary          = 'Flutter plugin for Zoho Payments SDK (iOS).'
  s.description      = <<-DESC
Flutter plugin that bridges the native Zoho Payments iOS SDK (ZohoPayments)
into Flutter apps. The native SDK comes from Zoho's CocoaPods source
(ZohoPayments-pod); the host app's Podfile must list that source.
                       DESC
  s.homepage         = 'https://github.com/razer-santhosh/flutter_zoho_payments'
  s.license          = { :file => '../LICENSE' }
  s.author           = { 'razer-santhosh' => 'noreply@example.com' }
  s.source           = { :path => '.' }
  s.source_files     = 'Classes/**/*'
  s.dependency 'Flutter'
  # From Zoho's spec repo, https://github.com/zoho/zpayments-ios-sdk.git,
  # which the host Podfile has to list as a `source` (see README).
  s.dependency 'ZohoPayments-pod', '~> 1.0.5'
  s.platform         = :ios, '15.6'
  s.pod_target_xcconfig = { 'DEFINES_MODULE' => 'YES' }
  s.swift_version    = '5.0'
end
