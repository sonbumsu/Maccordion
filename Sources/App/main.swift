import AppKit

final class AppDelegate: NSObject, NSApplicationDelegate, NSMenuDelegate {
    private var window: NSWindow!
    private let controller = MaccordionController()
    /// 실행할 때 조용히 확인해서 찾은 새 버전 (있으면 앱 메뉴 맨 위에 보여 준다)
    private var availableRelease: ReleaseInfo?

    func applicationDidFinishLaunching(_ notification: Notification) {
        buildMenu()
        controller.start()

        window = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 820, height: 580),
                          styleMask: [.titled, .closable, .miniaturizable, .resizable],
                          backing: .buffered, defer: false)
        window.title = "맥코디언"
        window.minSize = NSSize(width: 760, height: 540)
        window.contentView = PlayView(controller: controller)
        window.center()
        window.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)

        // 등대: 실행 기록·크래시 수집을 시작하고, 새 버전이 있는지 조용히 확인한다.
        Updates.start()
        Task { @MainActor [weak self] in
            self?.availableRelease = try? await Lighthouse.checkForUpdate()
        }
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool { true }

    func applicationWillTerminate(_ notification: Notification) {
        controller.stop()
    }

    private func buildMenu() {
        let main = NSMenu()
        let appItem = NSMenuItem()
        main.addItem(appItem)
        let appMenu = NSMenu()
        appMenu.delegate = self
        appItem.submenu = appMenu
        NSApp.mainMenu = main
    }

    // 앱 메뉴를 열 때마다 최신 상태로 다시 그린다. 키보드가 건반이라 새 단축키는 두지 않는다.
    func menuNeedsUpdate(_ menu: NSMenu) {
        menu.removeAllItems()

        if let release = availableRelease {
            let item = NSMenuItem(title: "⬆️ 새 버전 \(release.version) 내려받기…",
                                  action: #selector(showAvailableRelease), keyEquivalent: "")
            item.target = self
            menu.addItem(item)
            menu.addItem(.separator())
        }

        let update = NSMenuItem(title: "업데이트 확인…", action: #selector(checkForUpdates), keyEquivalent: "")
        update.target = self
        menu.addItem(update)

        let stats = NSMenuItem(title: "익명 사용 통계 보내기", action: #selector(toggleCollection), keyEquivalent: "")
        stats.target = self
        stats.state = Lighthouse.isCollectionEnabled ? .on : .off
        stats.toolTip = "실행 기록과 크래시 정보를 익명으로 보내 맥코디언을 고치는 데 써요. 끄면 쌓인 기록도 지워요."
        menu.addItem(stats)

        menu.addItem(.separator())
        menu.addItem(withTitle: "맥코디언 종료", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q")
    }

    @objc private func toggleCollection() { Lighthouse.isCollectionEnabled.toggle() }

    @objc private func showAvailableRelease() {
        if let release = availableRelease { Updates.presentNewVersion(release) }
    }

    @objc private func checkForUpdates() {
        Task { @MainActor [weak self] in
            do {
                if let release = try await Lighthouse.checkForUpdate() {
                    self?.availableRelease = release
                    Updates.presentNewVersion(release)
                } else {
                    self?.availableRelease = nil
                    Updates.presentUpToDate()
                }
            } catch {
                Updates.presentCheckFailed(error)
            }
        }
    }
}

let app = NSApplication.shared
let delegate = AppDelegate()
app.delegate = delegate
app.setActivationPolicy(.regular)
app.run()
