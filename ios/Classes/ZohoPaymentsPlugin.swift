import Flutter
import UIKit
#if canImport(ZohoPayments)
import ZohoPayments
#endif

public class ZohoPaymentsPlugin: NSObject, FlutterPlugin {
    private var pendingResult: FlutterResult?
    private var isPaymentInProgress = false

    private var apiKey: String?
    private var accountId: String?

    #if canImport(ZohoPayments)
    /// One checkout per environment + domain, built on first use.
    private var checkouts: [String: ZohoPaymentsCheckout] = [:]
    #endif

    public static func register(with registrar: FlutterPluginRegistrar) {
        let channel = FlutterMethodChannel(name: "zoho_payments", binaryMessenger: registrar.messenger())
        let instance = ZohoPaymentsPlugin()
        registrar.addMethodCallDelegate(instance, channel: channel)
    }

    public func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        switch call.method {
        case "initialize":
            handleInitialize(call, result: result)
        case "startPayment":
            handleStartPayment(call, result: result)
        default:
            result(FlutterMethodNotImplemented)
        }
    }

    private func handleInitialize(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        guard let args = call.arguments as? [String: Any],
              let apiKey = args["apiKey"] as? String,
              let accountId = args["accountId"] as? String else {
            result(FlutterError(code: "INVALID_ARGUMENTS",
                                message: "apiKey and accountId are required",
                                details: nil))
            return
        }

        self.apiKey = apiKey
        self.accountId = accountId

        #if canImport(ZohoPayments)
        // Checkouts are built with the credentials, so new ones invalidate them.
        checkouts.removeAll()
        // Lazily build per-environment checkout instances during startPayment.
        // We just cache credentials here to mirror the Android contract.
        result(true)
        #else
        result(FlutterError(code: "SDK_MISSING",
                            message: "ZohoPayments iOS SDK is not linked. Add source 'https://github.com/zoho/zpayments-ios-sdk.git' to ios/Podfile and run pod install (see README).",
                            details: nil))
        #endif
    }

    private func handleStartPayment(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        #if canImport(ZohoPayments)
        guard let apiKey = self.apiKey, let accountId = self.accountId else {
            result(FlutterError(code: "NOT_INITIALIZED",
                                message: "initialize() must be called before startPayment()",
                                details: nil))
            return
        }

        guard let args = call.arguments as? [String: Any],
              let paymentSessionId = args["paymentSessionId"] as? String else {
            result(FlutterError(code: "INVALID_ARGUMENTS",
                                message: "paymentSessionId is required",
                                details: nil))
            return
        }

        let description = (args["description"] as? String) ?? ""
        let customerName = (args["customerName"] as? String) ?? ""
        let customerEmail = (args["customerEmail"] as? String) ?? ""
        let customerPhone = (args["customerPhone"] as? String) ?? ""
        let invoiceNumber = (args["invoiceNumber"] as? String) ?? ""
        let referenceNumber = (args["referenceNumber"] as? String) ?? ""
        let environmentString = (args["environment"] as? String) ?? "sandbox"
        let domainString = (args["domain"] as? String) ?? "india"
        let paymentMethodString = args["paymentMethod"] as? String

        guard let viewController = topViewController() else {
            result(FlutterError(code: "NO_VIEW_CONTROLLER",
                                message: "No active UIViewController to present checkout",
                                details: nil))
            return
        }

        let environment: ZohoPaymentsEnvironment = (environmentString == "live") ? .live : .sandbox
        let domain: ZohoPaymentsDomain = (domainString == "us") ? .US : .IN
        let checkout = checkoutInstance(for: environment,
                                        domain: domain,
                                        apiKey: apiKey,
                                        accountId: accountId)

        let options = CheckoutOptions(
            paymentSessionId: paymentSessionId,
            description: description,
            invoiceNumber: invoiceNumber,
            referenceNumber: referenceNumber,
            name: customerName,
            email: customerEmail,
            phone: customerPhone,
            paymentMethod: mapPaymentMethod(paymentMethodString)
        )

        self.pendingResult = result
        self.isPaymentInProgress = true

        DispatchQueue.main.async {
            checkout.open(on: viewController, with: options)
        }
        #else
        result(FlutterError(code: "SDK_MISSING",
                            message: "ZohoPayments iOS SDK is not linked. Add source 'https://github.com/zoho/zpayments-ios-sdk.git' to ios/Podfile and run pod install (see README).",
                            details: nil))
        #endif
    }

    private func topViewController() -> UIViewController? {
        let keyWindow = UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .flatMap { $0.windows }
            .first { $0.isKeyWindow }

        var top = keyWindow?.rootViewController
        while let presented = top?.presentedViewController {
            top = presented
        }
        return top
    }

    #if canImport(ZohoPayments)
    private func checkoutInstance(for environment: ZohoPaymentsEnvironment,
                                  domain: ZohoPaymentsDomain,
                                  apiKey: String,
                                  accountId: String) -> ZohoPaymentsCheckout {
        let key = "\(environment == .live ? "live" : "sandbox")-\(domain == .US ? "us" : "in")"
        if let cached = checkouts[key] { return cached }
        let instance = ZohoPaymentsCheckout(apiKey: apiKey,
                                            accountId: accountId,
                                            domain: domain,
                                            environment: environment,
                                            withCheckoutDelegate: self)
        checkouts[key] = instance
        return instance
    }

    // The iOS SDK's cases are lower camel case (`.card`, `.netBanking`, `.upi`).
    private func mapPaymentMethod(_ value: String?) -> PaymentMethod? {
        switch value {
        case "card": return .card
        case "netBanking": return .netBanking
        case "upi": return .upi
        default: return nil
        }
    }
    #endif
}

#if canImport(ZohoPayments)
extension ZohoPaymentsPlugin: ZohoPaymentsCheckoutDelegate {
    public func onPaymentSuccess(object: PaymentSuccessObject) {
        guard isPaymentInProgress, let pending = pendingResult else { return }
        let payload: [String: Any?] = [
            "status": "success",
            "paymentId": object.paymentId,
            "signature": object.signature,
            "mandateId": object.mandateId
        ]
        pending(payload)
        pendingResult = nil
        isPaymentInProgress = false
    }

    public func onPaymentFailure(object: PaymentFailureObject) {
        guard isPaymentInProgress, let pending = pendingResult else { return }
        let message = object.message
        let isCancellation = "\(object.code) \(message)".lowercased().contains("cancel")
        let payload: [String: Any?] = [
            "status": isCancellation ? "cancelled" : "failure",
            "errorCode": object.code,
            "errorMessage": message
        ]
        pending(payload)
        pendingResult = nil
        isPaymentInProgress = false
    }
}
#endif
