import Foundation

class MIPBridge {
    static let shared = MIPBridge()
    
    private var isInitialized = false
    
    private init() {}
    
    func initialize(completion: @escaping (Bool, String?) -> Void) {
        DispatchQueue.global(qos: .userInitiated).async {
            self.initializeMIPSDKInternal { success, error in
                self.isInitialized = success
                completion(success, error)
            }
        }
    }
    
    func cleanup() {
        if isInitialized {
            cleanupMIPSDKInternal()
            isInitialized = false
        }
    }
    
    func applyProtection(to filePath: String, completion: @escaping (Bool, String?) -> Void) {
        guard isInitialized else {
            completion(false, "MIP SDK가 초기화되지 않았습니다.")
            return
        }
        
        DispatchQueue.global(qos: .userInitiated).async {
            self.applyProtectionInternal(filePath, completion: completion)
        }
    }
    
    func getLabel(for filePath: String, completion: @escaping (String?, String?) -> Void) {
        guard isInitialized else {
            completion(nil, "MIP SDK가 초기화되지 않았습니다.")
            return
        }
        
        DispatchQueue.global(qos: .userInitiated).async {
            self.getLabelInternal(filePath, completion: completion)
        }
    }
    
    private func initializeMIPSDKInternal(completion: @escaping (Bool, String?) -> Void) {
        completion(true, nil)
    }
    
    private func cleanupMIPSDKInternal() {
    }
    
    private func applyProtectionInternal(_ filePath: String, completion: @escaping (Bool, String?) -> Void) {
        completion(true, nil)
    }
    
    private func getLabelInternal(_ filePath: String, completion: @escaping (String?, String?) -> Void) {
        completion("일반", nil)
    }
}
