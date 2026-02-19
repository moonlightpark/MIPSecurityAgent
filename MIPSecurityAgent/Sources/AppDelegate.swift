import Cocoa

@main
class AppDelegate: NSObject, NSApplicationDelegate {
    var statusItem: NSStatusItem?
    var menu: NSMenu?
    
    func applicationDidFinishLaunching(_ aNotification: Notification) {
        setupMenuBar()
        initializeMIPSDK()
    }
    
    func applicationWillTerminate(_ aNotification: Notification) {
        cleanupMIPSDK()
    }
    
    func applicationSupportsSecureRestorableState(_ app: NSApplication) -> Bool {
        return true
    }
    
    private func setupMenuBar() {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        
        if let button = statusItem?.button {
            button.image = NSImage(systemSymbolName: "lock.shield", accessibilityDescription: "MIP Security Agent")
            button.image?.isTemplate = true
        }
        
        menu = NSMenu()
        
        menu?.addItem(NSMenuItem(title: "보호 상태", action: #selector(showProtectionStatus), keyEquivalent: "s"))
        menu?.addItem(NSMenuItem.separator())
        menu?.addItem(NSMenuItem(title: "파일 보호 적용", action: #selector(protectFile), keyEquivalent: "p"))
        menu?.addItem(NSMenuItem(title: "레이블 확인", action: #selector(checkLabel), keyEquivalent: "l"))
        menu?.addItem(NSMenuItem.separator())
        menu?.addItem(NSMenuItem(title: "설정", action: #selector(openSettings), keyEquivalent: ","))
        menu?.addItem(NSMenuItem.separator())
        menu?.addItem(NSMenuItem(title: "종료", action: #selector(quitApp), keyEquivalent: "q"))
        
        statusItem?.menu = menu
    }
    
    @objc private func showProtectionStatus() {
        let alert = NSAlert()
        alert.messageText = "보호 상태"
        alert.informativeText = "MIP SDK 초기화 완료\n연결 상태: 활성"
        alert.alertStyle = .informational
        alert.addButton(withTitle: "확인")
        alert.runModal()
    }
    
    @objc private func protectFile() {
        let openPanel = NSOpenPanel()
        openPanel.canChooseFiles = true
        openPanel.canChooseDirectories = false
        openPanel.allowsMultipleSelection = false
        openPanel.message = "보호할 파일을 선택하세요"
        
        openPanel.begin { response in
            if response == .OK, let url = openPanel.url {
                self.applyProtectionToFile(url)
            }
        }
    }
    
    @objc private func checkLabel() {
        let openPanel = NSOpenPanel()
        openPanel.canChooseFiles = true
        openPanel.canChooseDirectories = false
        openPanel.allowsMultipleSelection = false
        openPanel.message = "레이블을 확인할 파일을 선택하세요"
        
        openPanel.begin { response in
            if response == .OK, let url = openPanel.url {
                self.checkFileLabel(url)
            }
        }
    }
    
    @objc private func openSettings() {
        let alert = NSAlert()
        alert.messageText = "설정"
        alert.informativeText = "Azure 테넌트 ID 및 클라이언트 ID를 구성하세요."
        alert.alertStyle = .informational
        alert.addButton(withTitle: "확인")
        alert.runModal()
    }
    
    @objc private func quitApp() {
        NSApplication.shared.terminate(nil)
    }
    
    private func initializeMIPSDK() {
        MIPBridge.shared.initialize { success, error in
            DispatchQueue.main.async {
                if success {
                    print("MIP SDK 초기화 성공")
                } else {
                    let alert = NSAlert()
                    alert.messageText = "초기화 실패"
                    alert.informativeText = error ?? "MIP SDK 초기화 중 오류가 발생했습니다."
                    alert.alertStyle = .critical
                    alert.addButton(withTitle: "확인")
                    alert.runModal()
                }
            }
        }
    }
    
    private func cleanupMIPSDK() {
        MIPBridge.shared.cleanup()
    }
    
    private func applyProtectionToFile(_ fileURL: URL) {
        MIPBridge.shared.applyProtection(to: fileURL.path) { success, error in
            DispatchQueue.main.async {
                let alert = NSAlert()
                if success {
                    alert.messageText = "보호 적용 완료"
                    alert.informativeText = "\(fileURL.lastPathComponent)에 보호가 적용되었습니다."
                    alert.alertStyle = .informational
                } else {
                    alert.messageText = "보호 적용 실패"
                    alert.informativeText = error ?? "파일 보호 중 오류가 발생했습니다."
                    alert.alertStyle = .critical
                }
                alert.addButton(withTitle: "확인")
                alert.runModal()
            }
        }
    }
    
    private func checkFileLabel(_ fileURL: URL) {
        MIPBridge.shared.getLabel(for: fileURL.path) { label, error in
            DispatchQueue.main.async {
                let alert = NSAlert()
                if let label = label {
                    alert.messageText = "파일 레이블"
                    alert.informativeText = "레이블: \(label)\n파일: \(fileURL.lastPathComponent)"
                    alert.alertStyle = .informational
                } else {
                    alert.messageText = "레이블 없음"
                    alert.informativeText = error ?? "이 파일에는 레이블이 없습니다."
                    alert.alertStyle = .warning
                }
                alert.addButton(withTitle: "확인")
                alert.runModal()
            }
        }
    }
}
