import Foundation

struct MIPConfig {
    static let clientId = "YOUR_AZURE_CLIENT_ID"
    static let tenantId = "YOUR_AZURE_TENANT_ID"
    static let appName = "MIP Security Agent"
    static let appVersion = "1.0.0"
    
    static var appInfo: [String: String] {
        return [
            "clientId": clientId,
            "tenantId": tenantId,
            "appName": appName,
            "appVersion": appVersion
        ]
    }
    
    static func isConfigured() -> Bool {
        return !clientId.hasPrefix("YOUR_") && !tenantId.hasPrefix("YOUR_")
    }
}
