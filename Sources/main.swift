import AppKit
import ApplicationServices
import Carbon

private let englishSourceID = "com.apple.keylayout.ABC"
private let holdKey = "HoldConditionEnabled"
private let chordKey = "SimultaneousConditionEnabled"
private let holdDurationKey = "HoldDuration"
private let wonToBacktickKey = "WonToBacktickEnabled"
private let wonSign = "\u{20A9}"
private let fullwidthWonSign = "\u{FFE6}"
private let backtickCharacter: UniChar = 0x0060

private struct ModifierChoice {
    let title: String
    let defaultsKey: String
    let flag: CGEventFlags
    let enabledByDefault: Bool
}

private let modifierChoices = [
    ModifierChoice(title: "⌘ Command", defaultsKey: "ModifierCommandEnabled", flag: .maskCommand, enabledByDefault: true),
    ModifierChoice(title: "⌥ Option", defaultsKey: "ModifierOptionEnabled", flag: .maskAlternate, enabledByDefault: true),
    ModifierChoice(title: "⌃ Control", defaultsKey: "ModifierControlEnabled", flag: .maskControl, enabledByDefault: true),
    ModifierChoice(title: "⇧ Shift", defaultsKey: "ModifierShiftEnabled", flag: .maskShift, enabledByDefault: true),
    ModifierChoice(title: "Fn", defaultsKey: "ModifierFnEnabled", flag: .maskSecondaryFn, enabledByDefault: false),
]

private let allModifierFlags = modifierChoices.reduce(into: CGEventFlags()) { $0.formUnion($1.flag) }
private let backtickBlockedModifiers: CGEventFlags = [
    .maskCommand, .maskAlternate, .maskControl, .maskShift, .maskSecondaryFn,
]
private let keyboardEventMask =
    CGEventMask(1) << CGEventType.flagsChanged.rawValue |
    CGEventMask(1) << CGEventType.keyDown.rawValue |
    CGEventMask(1) << CGEventType.keyUp.rawValue

private enum StatusIconCommand {
    case move(CGFloat, CGFloat)
    case horizontal(CGFloat)
    case vertical(CGFloat)
    case line(CGFloat, CGFloat)
    case quad(CGFloat, CGFloat, CGFloat, CGFloat)
    case close
}

// 04e3a3 template faces in the 18×18 SVG user space. Coordinates are copied from
// Assets/menubar/04e3a3-template.svg and 04e3a3-template-warning.svg.
private let statusIconBack: [StatusIconCommand] = [
    .move(2.0, 1.0),
    .horizontal(16.0),
    .line(17.0, 17.0),
    .horizontal(1.0),
    .close,
]

private let statusIconLetter: [StatusIconCommand] = [
    .move(6.1187920570373535, 10.850000381469727),
    .horizontal(7.475839138031006),
    .line(7.922818660736084, 9.456711769104004),
    .horizontal(10.053020477294922),
    .line(10.516107559204102, 10.850000381469727),
    .horizontal(11.881208419799805),
    .line(9.779194831848145, 4.849999904632568),
    .horizontal(8.168456077575684),
    .close,
    .move(9.734899520874023, 8.494295120239258),
    .horizontal(8.228858947753906),
    .line(8.402013778686523, 7.954698085784912),
    .quad(8.567113876342773, 7.407046794891357, 8.736241340637207, 6.734563827514648),
    .quad(8.844966888427734, 6.299664497375488, 8.961745262145996, 5.812416076660156),
    .quad(9.086577415466309, 6.295637607574463, 9.199328422546387, 6.726510047912598),
    .quad(9.380537033081055, 7.3949666023254395, 9.553690910339355, 7.954698085784912),
    .close,
]

private let statusIconWarning: [StatusIconCommand] = [
    .move(8.357454299926758, 9.060386657714844),
    .horizontal(9.638319969177246),
    .line(9.740182876586914, 4.385000228881836),
    .horizontal(8.257704734802246),
    .close,
    .move(9.001056671142578, 11.3149995803833),
    .quad(9.36240005493164, 11.3149995803833, 9.58863115310669, 11.098872184753418),
    .quad(9.814862251281738, 10.882744789123535, 9.814862251281738, 10.538393020629883),
    .quad(9.814862251281738, 10.19192886352539, 9.58863115310669, 9.97580099105835),
    .quad(9.36240005493164, 9.759673118591309, 9.001056671142578, 9.759673118591309),
    .quad(8.642192840576172, 9.759673118591309, 8.413665294647217, 9.97580099105835),
    .quad(8.185137748718262, 10.19192886352539, 8.185137748718262, 10.538393020629883),
    .quad(8.185137748718262, 10.882744789123535, 8.413665294647217, 11.098872184753418),
    .quad(8.642192840576172, 11.3149995803833, 9.001056671142578, 11.3149995803833),
    .close,
]

private let statusIconFront: [StatusIconCommand] = [
    .move(4.0, 3.0),
    .vertical(12.0),
    .quad(9.0, 13.399999618530273, 14.0, 12.0),
    .vertical(3.0),
    .line(16.0, 1.0),
    .line(17.0, 17.0),
    .horizontal(1.0),
    .line(2.0, 1.0),
    .close,
]

private let statusIconSides: [StatusIconCommand] = [
    .move(4.0, 3.0),
    .vertical(12.0),
    .line(1.0, 17.0),
    .line(2.0, 1.0),
    .close,
    .move(17.0, 17.0),
    .line(14.0, 12.0),
    .vertical(3.0),
    .line(16.0, 1.0),
    .close,
]

private let statusIconTop: [StatusIconCommand] = [
    .move(4.0, 3.0),
    .quad(9.0, 4.400000095367432, 14.0, 3.0),
    .vertical(12.0),
    .quad(9.0, 13.399999618530273, 4.0, 12.0),
    .close,
]

private func statusIconPath(_ commands: [StatusIconCommand]) -> NSBezierPath {
    let path = NSBezierPath()
    var current = CGPoint.zero
    for command in commands {
        switch command {
        case let .move(x, y):
            current = CGPoint(x: x, y: y)
            path.move(to: current)
        case let .horizontal(x):
            current.x = x
            path.line(to: current)
        case let .vertical(y):
            current.y = y
            path.line(to: current)
        case let .line(x, y):
            current = CGPoint(x: x, y: y)
            path.line(to: current)
        case let .quad(cx, cy, x, y):
            let control = CGPoint(x: cx, y: cy)
            let end = CGPoint(x: x, y: y)
            let twoThirds = CGFloat(2) / CGFloat(3)
            // A quadratic is exactly representable as a cubic.
            path.curve(
                to: end,
                controlPoint1: CGPoint(
                    x: current.x + twoThirds * (control.x - current.x),
                    y: current.y + twoThirds * (control.y - current.y)
                ),
                controlPoint2: CGPoint(
                    x: end.x + twoThirds * (control.x - end.x),
                    y: end.y + twoThirds * (control.y - end.y)
                )
            )
            current = end
        case .close:
            path.close()
        }
    }
    path.windingRule = .evenOdd
    return path
}

private func fillStatusIcon(_ commands: [StatusIconCommand], alpha: CGFloat) {
    NSColor.black.withAlphaComponent(alpha).setFill()
    statusIconPath(commands).fill()
}

private func makeStatusIcon(warning: Bool) -> NSImage {
    let size = NSSize(width: 18, height: 18)
    // The block redraws in the destination backing scale, so the same 18 pt
    // paths are rasterized at 18 px (@1x) and 36 px (@2x).
    let image = NSImage(size: size, flipped: false) { rect in
        guard let context = NSGraphicsContext.current?.cgContext else { return false }
        context.saveGState()
        // SVG user space has its origin at the top left.
        context.translateBy(x: rect.minX, y: rect.maxY)
        context.scaleBy(x: rect.width / 18, y: -(rect.height / 18))
        let glyph = warning ? statusIconWarning : statusIconLetter
        fillStatusIcon(statusIconBack + glyph, alpha: 0.45)
        fillStatusIcon(statusIconFront, alpha: 0.2727)
        fillStatusIcon(statusIconSides, alpha: 0.55)
        fillStatusIcon(statusIconTop + glyph, alpha: 1)
        context.restoreGState()
        return true
    }
    image.isTemplate = true
    image.accessibilityDescription = warning ? "abcz, 확인 필요" : "abcz"
    return image
}

private let tapCallback: CGEventTapCallBack = { _, type, event, info in
    guard let info else { return Unmanaged.passUnretained(event) }
    return Unmanaged<AppDelegate>.fromOpaque(info).takeUnretainedValue()
        .handle(type: type, event: event)
}

final class AppDelegate: NSObject, NSApplicationDelegate {
    private var statusItem: NSStatusItem!
    private var settingsWindow: NSWindow?
    private var holdToggle: NSButton?
    private var chordToggle: NSButton?
    private var modifierToggles: [NSButton] = []
    private var durationStepper: NSStepper?
    private var durationLabel: NSTextField?
    private var wonToggle: NSButton?
    private var backtickRestoreSource: TISInputSource?
    private var backtickOverrideKeyCode: CGKeyCode?
    private var backtickRestoreTimer: Timer?
    private var eventTap: CFMachPort?
    private var runLoopSource: CFRunLoopSource?
    private var permissionTimer: Timer?
    private var holdTimers: [UInt64: Timer] = [:]
    private var latestFlags: CGEventFlags = []
    private var triggered = false
    private var suppressUntilReleased = false
    private var inputSourceWarning: String?

    func applicationDidFinishLaunching(_ notification: Notification) {
        var defaults: [String: Any] = [
            holdKey: true,
            chordKey: true,
            holdDurationKey: 1.0,
            wonToBacktickKey: false,
        ]
        for modifier in modifierChoices {
            defaults[modifier.defaultsKey] = modifier.enabledByDefault
        }
        UserDefaults.standard.register(defaults: defaults)
        makeMenu()
        AXIsProcessTrustedWithOptions([
            kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String: true
        ] as CFDictionary)
        startWhenAuthorized()
    }

    func applicationWillTerminate(_ notification: Notification) { stopTap() }

    private func makeMenu() {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
        statusItem.button?.image = makeStatusIcon(warning: false)
        statusItem.button?.imagePosition = .imageOnly
        statusItem.button?.imageScaling = .scaleProportionallyDown
        statusItem.button?.toolTip = "abcz(에이비씨지) — ABC 입력 전환"
        let menu = NSMenu()
        let state = NSMenuItem(title: "시작 중…", action: nil, keyEquivalent: "")
        state.tag = 100
        state.isEnabled = false
        menu.addItem(state)
        menu.addItem(.separator())
        addMenuItem("전환 조건 설정…", action: #selector(openSettings(_:)), key: ",", to: menu)
        addMenuItem("손쉬운 사용 설정 열기", action: #selector(openAccessibility(_:)), to: menu)
        menu.addItem(.separator())
        addMenuItem("abcz 종료", action: #selector(quit(_:)), key: "q", to: menu)
        statusItem.menu = menu
    }

    private func addMenuItem(_ title: String, action: Selector, key: String = "", to menu: NSMenu) {
        let item = NSMenuItem(title: title, action: action, keyEquivalent: key)
        item.target = self
        menu.addItem(item)
    }

    private func setStatus(_ text: String, active: Bool) {
        statusItem.menu?.item(withTag: 100)?.title = text
        statusItem.button?.image = makeStatusIcon(warning: !active)
    }

    private func updateStatus() {
        if let inputSourceWarning {
            setStatus(inputSourceWarning, active: false)
            return
        }
        let duration = configuredHoldDuration()
        let selectedNames = selectedModifiers().map(\.title)
        var conditions: [String] = []
        if UserDefaults.standard.bool(forKey: holdKey) {
            conditions.append(String(format: "선택한 키 1개를 %.1f초 유지", duration))
        }
        if UserDefaults.standard.bool(forKey: chordKey) {
            conditions.append("선택한 키 2개를 동시에 입력")
        }
        let backtickEnabled = UserDefaults.standard.bool(forKey: wonToBacktickKey)
        if backtickEnabled { conditions.append("한글 입력 중 ₩ 대신 백쿼트") }
        guard !conditions.isEmpty, backtickEnabled || !selectedNames.isEmpty else {
            setStatus("동작 중 — 활성화된 ABC 전환 조건 없음", active: true)
            return
        }
        setStatus(
            "동작 중 — 대상: " + selectedNames.joined(separator: ", ") +
            "\n• " + conditions.joined(separator: "\n• "),
            active: true
        )
    }

    private func selectedModifiers() -> [ModifierChoice] {
        modifierChoices.filter { UserDefaults.standard.bool(forKey: $0.defaultsKey) }
    }

    private func configuredHoldDuration() -> TimeInterval {
        min(5, max(0.5, UserDefaults.standard.double(forKey: holdDurationKey)))
    }

    private func startWhenAuthorized() {
        if AXIsProcessTrusted() {
            if eventTap == nil { startTap() }
        } else {
            if eventTap != nil { stopTap() }
            setStatus("권한 허용 후 자동으로 시작됩니다", active: false)
        }
        if permissionTimer == nil {
            permissionTimer = .scheduledTimer(withTimeInterval: 1, repeats: true) { [weak self] _ in
                self?.startWhenAuthorized()
            }
        }
    }

    private func startTap() {
        guard eventTap == nil else { return }
        eventTap = CGEvent.tapCreate(
            tap: .cgSessionEventTap,
            place: .headInsertEventTap,
            options: .defaultTap,
            eventsOfInterest: keyboardEventMask,
            callback: tapCallback,
            userInfo: Unmanaged.passUnretained(self).toOpaque()
        )
        guard let eventTap else {
            setStatus("키보드 감시 시작 실패 — 권한을 확인하세요", active: false)
            return
        }
        runLoopSource = CFMachPortCreateRunLoopSource(kCFAllocatorDefault, eventTap, 0)
        CFRunLoopAddSource(CFRunLoopGetMain(), runLoopSource, .commonModes)
        CGEvent.tapEnable(tap: eventTap, enable: true)
        updateStatus()
    }

    fileprivate func handle(type: CGEventType, event: CGEvent) -> Unmanaged<CGEvent>? {
        if type == .tapDisabledByTimeout || type == .tapDisabledByUserInput {
            resetGestureState()
            if let eventTap { CGEvent.tapEnable(tap: eventTap, enable: true) }
            return Unmanaged.passUnretained(event)
        }
        if type == .keyDown || type == .keyUp {
            return replaceWonSignIfNeeded(type: type, event: event)
        }
        guard type == .flagsChanged else { return Unmanaged.passUnretained(event) }
        latestFlags = event.flags
        if suppressUntilReleased {
            if event.flags.intersection(allModifierFlags).isEmpty {
                suppressUntilReleased = false
                triggered = false
            }
            return Unmanaged.passUnretained(event)
        }

        let holdEnabled = UserDefaults.standard.bool(forKey: holdKey)
        let selected = selectedModifiers()
        let selectedKeys = Set(selected.map(\.defaultsKey))
        for modifier in modifierChoices {
            let key = modifier.flag.rawValue
            if holdEnabled && selectedKeys.contains(modifier.defaultsKey) &&
                event.flags.contains(modifier.flag) && holdTimers[key] == nil && !triggered {
                let timer = Timer(timeInterval: configuredHoldDuration(), repeats: false) { [weak self] _ in
                    self?.held(key)
                }
                holdTimers[key] = timer
                RunLoop.main.add(timer, forMode: .common)
            } else if (!selectedKeys.contains(modifier.defaultsKey) || !event.flags.contains(modifier.flag)),
                      let timer = holdTimers[key] {
                timer.invalidate()
                holdTimers.removeValue(forKey: key)
            }
        }

        let count = selected.filter { event.flags.contains($0.flag) }.count
        if UserDefaults.standard.bool(forKey: chordKey) && !triggered && count >= 2 {
            triggered = selectABC()
            cancelTimers()
        } else if event.flags.intersection(allModifierFlags).isEmpty {
            triggered = false
        }
        return Unmanaged.passUnretained(event)
    }

    private func held(_ key: UInt64) {
        holdTimers.removeValue(forKey: key)
        let modifierIsSelected = selectedModifiers().contains { $0.flag.rawValue == key }
        if UserDefaults.standard.bool(forKey: holdKey) && modifierIsSelected &&
            !triggered && latestFlags.contains(CGEventFlags(rawValue: key)) {
            triggered = selectABC()
            cancelTimers()
        }
    }

    private func cancelTimers() {
        holdTimers.values.forEach { $0.invalidate() }
        holdTimers.removeAll()
    }

    private func resetGestureState() {
        let keepForcedABC = triggered
        cancelTimers()
        latestFlags = []
        triggered = false
        suppressUntilReleased = false
        if keepForcedABC {
            backtickRestoreSource = nil
            backtickOverrideKeyCode = nil
            backtickRestoreTimer?.invalidate()
            backtickRestoreTimer = nil
        } else {
            restoreBacktickInputSource()
        }
    }

    // Korean layouts produce ₩ for the unshifted grave key and ~ for Shift+that key.
    // Only the unshifted won character is rewritten. Modifier shortcuts stay on the
    // flagsChanged path, which continues to force ABC.
    private func replaceWonSignIfNeeded(type: CGEventType, event: CGEvent) -> Unmanaged<CGEvent>? {
        let pass = Unmanaged.passUnretained(event)
        let overrideActive = backtickRestoreSource != nil
        guard UserDefaults.standard.bool(forKey: wonToBacktickKey) || overrideActive else { return pass }

        let keyCode = CGKeyCode(truncatingIfNeeded: event.getIntegerValueField(.keyboardEventKeycode))
        if let overrideKey = backtickOverrideKeyCode, overrideKey != keyCode {
            // The backtick press already committed the syllable by selecting ABC.
            // Restore Korean before this later character is delivered.
            finishBacktickOverride()
        }
        if backtickOverrideKeyCode == keyCode {
            setBacktick(event)
            if type == .keyUp {
                finishBacktickOverride()
            } else {
                scheduleBacktickRestore()
            }
            return pass
        }
        guard type == .keyDown,
              event.flags.intersection(backtickBlockedModifiers).isEmpty,
              producesWonSign(keyCode: keyCode, event: event),
              let current = TISCopyCurrentKeyboardInputSource()?.takeRetainedValue(),
              isKoreanInputSource(current) else {
            return pass
        }

        backtickRestoreSource = current
        backtickOverrideKeyCode = keyCode
        _ = selectABCQuietly()
        scheduleBacktickRestore()
        setBacktick(event)
        return pass
    }

    private func producesWonSign(keyCode: CGKeyCode, event: CGEvent) -> Bool {
        // Prefer the current layout's unshifted character so ISO/JIS keys are
        // recognized by what they produce, not by ANSI keycode 50 alone.
        // macOS Korean layouts produce "~" when this key is shifted; events with
        // Shift (or Command, Option, Control, or Fn) are excluded by the caller.
        if let translated = translatedCharacter(keyCode: keyCode, modifierState: 0), isWonSign(translated) {
            return true
        }
        return isWonSign(eventText(event))
    }

    private func isWonSign(_ text: String) -> Bool {
        text == wonSign || text == fullwidthWonSign
    }

    private func eventText(_ event: CGEvent) -> String {
        var length = 0
        var buffer = [UniChar](repeating: 0, count: 8)
        event.keyboardGetUnicodeString(
            maxStringLength: buffer.count,
            actualStringLength: &length,
            unicodeString: &buffer
        )
        guard length > 0, length <= buffer.count else { return "" }
        return String(utf16CodeUnits: buffer, count: length)
    }

    private func setBacktick(_ event: CGEvent) {
        var characters = [backtickCharacter]
        event.keyboardSetUnicodeString(stringLength: characters.count, unicodeString: &characters)
    }

    private func translatedCharacter(keyCode: CGKeyCode, modifierState: UInt32) -> String? {
        guard let layout = TISCopyCurrentKeyboardLayoutInputSource()?.takeRetainedValue(),
              let rawLayout = TISGetInputSourceProperty(layout, kTISPropertyUnicodeKeyLayoutData) else {
            return nil
        }
        let data = Unmanaged<CFData>.fromOpaque(rawLayout).takeUnretainedValue() as Data
        return data.withUnsafeBytes { buffer -> String? in
            guard let base = buffer.baseAddress?.assumingMemoryBound(to: UCKeyboardLayout.self) else { return nil }
            var deadKeyState: UInt32 = 0
            var characters = [UniChar](repeating: 0, count: 4)
            var length: Int = 0
            let status = UCKeyTranslate(
                base,
                keyCode,
                UInt16(kUCKeyActionDown),
                modifierState,
                UInt32(LMGetKbdType()),
                OptionBits(kUCKeyTranslateNoDeadKeysMask),
                &deadKeyState,
                characters.count,
                &length,
                &characters
            )
            guard status == noErr, length > 0, Int(length) <= characters.count else { return nil }
            return String(utf16CodeUnits: characters, count: Int(length))
        }
    }

    private func isKoreanInputSource(_ source: TISInputSource) -> Bool {
        if let rawID = TISGetInputSourceProperty(source, kTISPropertyInputSourceID) {
            let id = Unmanaged<CFString>.fromOpaque(rawID).takeUnretainedValue() as String
            if id.range(of: "Korean", options: .caseInsensitive) != nil { return true }
        }
        guard let rawLanguages = TISGetInputSourceProperty(source, kTISPropertyInputSourceLanguages) else {
            return false
        }
        let languages = Unmanaged<CFArray>.fromOpaque(rawLanguages).takeUnretainedValue() as NSArray
        for case let language as String in languages {
            if language == "ko" || language.hasPrefix("ko-") || language.hasPrefix("ko_") { return true }
        }
        return false
    }

    private func currentInputSourceIsABC() -> Bool {
        guard let source = TISCopyCurrentKeyboardInputSource()?.takeRetainedValue(),
              let rawID = TISGetInputSourceProperty(source, kTISPropertyInputSourceID) else {
            return false
        }
        let id = Unmanaged<CFString>.fromOpaque(rawID).takeUnretainedValue() as String
        return id == englishSourceID
    }

    @discardableResult
    private func selectABCQuietly() -> Bool {
        let filter = [kTISPropertyInputSourceID as String: englishSourceID]
        guard let result = TISCreateInputSourceList(filter as CFDictionary, false) else { return false }
        let sources = result.takeRetainedValue() as NSArray
        // Conditional casts to CoreFoundation types are rejected by the compiler; the list only holds input sources.
        guard let firstObject = sources.firstObject else { return false }
        let source = firstObject as! TISInputSource
        return TISSelectInputSource(source) == noErr
    }

    private func scheduleBacktickRestore() {
        backtickRestoreTimer?.invalidate()
        let timer = Timer(timeInterval: 1.5, repeats: false) { [weak self] _ in
            self?.finishBacktickOverride()
        }
        backtickRestoreTimer = timer
        RunLoop.main.add(timer, forMode: .common)
    }

    private func finishBacktickOverride() {
        if triggered {
            // The modifier gesture already selected ABC and should keep it.
            backtickRestoreSource = nil
            backtickOverrideKeyCode = nil
            backtickRestoreTimer?.invalidate()
            backtickRestoreTimer = nil
            return
        }
        restoreBacktickInputSource()
    }

    private func restoreBacktickInputSource() {
        let source = backtickRestoreSource
        backtickRestoreSource = nil
        backtickOverrideKeyCode = nil
        backtickRestoreTimer?.invalidate()
        backtickRestoreTimer = nil
        guard let source, currentInputSourceIsABC() else { return }
        TISSelectInputSource(source)
    }

    @discardableResult
    private func selectABC() -> Bool {
        let filter = [kTISPropertyInputSourceID as String: englishSourceID]
        guard let result = TISCreateInputSourceList(filter as CFDictionary, false) else {
            let warning = "ABC 입력 소스를 찾을 수 없습니다"
            inputSourceWarning = warning
            setStatus(warning, active: false)
            return false
        }
        let sources = result.takeRetainedValue() as NSArray
        // Conditional casts to CoreFoundation types are rejected by the compiler; the list only holds input sources.
        guard let firstObject = sources.firstObject else {
            let warning = "ABC 입력 소스를 찾을 수 없습니다"
            inputSourceWarning = warning
            setStatus(warning, active: false)
            return false
        }
        let source = firstObject as! TISInputSource
        if TISSelectInputSource(source) != noErr {
            let warning = "ABC 입력 소스 전환 실패"
            inputSourceWarning = warning
            setStatus(warning, active: false)
            return false
        }
        inputSourceWarning = nil
        updateStatus()
        return true
    }

    private func stopTap() {
        resetGestureState()
        if let eventTap { CGEvent.tapEnable(tap: eventTap, enable: false) }
        if let runLoopSource { CFRunLoopRemoveSource(CFRunLoopGetMain(), runLoopSource, .commonModes) }
        runLoopSource = nil
        eventTap = nil
    }

    @objc private func openAccessibility(_ sender: Any?) {
        NSWorkspace.shared.open(URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility")!)
    }

    @objc private func openSettings(_ sender: Any?) {
        if settingsWindow == nil { makeSettingsWindow() }
        holdToggle?.state = UserDefaults.standard.bool(forKey: holdKey) ? .on : .off
        chordToggle?.state = UserDefaults.standard.bool(forKey: chordKey) ? .on : .off
        wonToggle?.state = UserDefaults.standard.bool(forKey: wonToBacktickKey) ? .on : .off
        for (index, toggle) in modifierToggles.enumerated() {
            toggle.state = UserDefaults.standard.bool(forKey: modifierChoices[index].defaultsKey) ? .on : .off
        }
        durationStepper?.doubleValue = configuredHoldDuration()
        updateDurationLabel()
        NSApp.activate(ignoringOtherApps: true)
        settingsWindow?.makeKeyAndOrderFront(nil)
    }

    private func makeSettingsWindow() {
        let window = NSWindow(contentRect: NSRect(x: 0, y: 0, width: 560, height: 470),
                              styleMask: [.titled, .closable], backing: .buffered, defer: false)
        window.title = "abcz 설정"
        window.isReleasedWhenClosed = false
        let title = NSTextField(labelWithString: "ABC 전환 조건")
        title.font = .boldSystemFont(ofSize: 16)
        let detail = NSTextField(labelWithString: "사용할 조건을 선택하세요. 변경 내용은 즉시 적용되고 재실행 후에도 유지됩니다.")
        detail.textColor = .secondaryLabelColor
        detail.maximumNumberOfLines = 2
        let modifierTitle = NSTextField(labelWithString: "대상 특수키")
        modifierTitle.font = .systemFont(ofSize: 13, weight: .semibold)
        let modifierButtons = modifierChoices.enumerated().map { index, modifier in
            let button = NSButton(
                checkboxWithTitle: modifier.title,
                target: self,
                action: #selector(modifierChanged(_:))
            )
            button.tag = index
            if modifier.flag == .maskSecondaryFn {
                button.toolTip = "일부 키보드에서는 Fn/Globe 키가 감지되지 않을 수 있습니다."
            }
            return button
        }
        modifierToggles = modifierButtons
        let modifierStack = NSStackView(views: modifierButtons)
        modifierStack.orientation = .horizontal
        modifierStack.spacing = 14

        let conditionTitle = NSTextField(labelWithString: "전환 방식")
        conditionTitle.font = .systemFont(ofSize: 13, weight: .semibold)
        let hold = NSButton(
            checkboxWithTitle: "선택한 특수키 1개를 설정 시간 동안 유지",
            target: self,
            action: #selector(conditionChanged(_:))
        )
        hold.tag = 1
        let chord = NSButton(
            checkboxWithTitle: "선택한 특수키 2개를 동시에 입력",
            target: self,
            action: #selector(conditionChanged(_:))
        )
        chord.tag = 2
        holdToggle = hold
        chordToggle = chord

        let inputTitle = NSTextField(labelWithString: "한글 입력")
        inputTitle.font = .systemFont(ofSize: 13, weight: .semibold)
        let won = NSButton(
            checkboxWithTitle: "한글 입력 중 ₩ 대신 백쿼트(`) 입력",
            target: self,
            action: #selector(wonToBacktickChanged(_:))
        )
        won.toolTip = "While a Korean input source is active, type ` instead of ₩. Shift still types ~."
        wonToggle = won
        let wonDetail = NSTextField(wrappingLabelWithString: "Shift와 함께 누르면 ~가 유지됩니다. Command, Option, Control, Fn 단축키와 한글이 아닌 입력 소스는 바꾸지 않습니다. 기본값은 꺼져 있습니다.")
        wonDetail.textColor = .secondaryLabelColor
        wonDetail.maximumNumberOfLines = 3
        wonDetail.preferredMaxLayoutWidth = 512

        let durationTitle = NSTextField(labelWithString: "누르고 있기")
        let duration = NSStepper()
        duration.minValue = 0.5
        duration.maxValue = 5.0
        duration.increment = 0.1
        duration.valueWraps = false
        duration.target = self
        duration.action = #selector(durationChanged(_:))
        durationStepper = duration
        let durationValue = NSTextField(labelWithString: "")
        durationValue.font = .monospacedDigitSystemFont(ofSize: 13, weight: .medium)
        durationValue.alignment = .right
        durationValue.widthAnchor.constraint(equalToConstant: 42).isActive = true
        durationLabel = durationValue
        let durationStack = NSStackView(views: [durationTitle, durationValue, duration])
        durationStack.orientation = .horizontal
        durationStack.spacing = 8

        let stack = NSStackView(views: [
            title,
            detail,
            modifierTitle,
            modifierStack,
            conditionTitle,
            hold,
            durationStack,
            chord,
            inputTitle,
            won,
            wonDetail,
        ])
        stack.orientation = .vertical
        stack.alignment = .leading
        stack.spacing = 10
        stack.setCustomSpacing(16, after: detail)
        stack.setCustomSpacing(14, after: modifierStack)
        stack.setCustomSpacing(16, after: chord)
        stack.translatesAutoresizingMaskIntoConstraints = false
        window.contentView?.addSubview(stack)
        guard let content = window.contentView else { return }
        NSLayoutConstraint.activate([
            stack.leadingAnchor.constraint(equalTo: content.leadingAnchor, constant: 24),
            stack.trailingAnchor.constraint(equalTo: content.trailingAnchor, constant: -24),
            stack.topAnchor.constraint(equalTo: content.topAnchor, constant: 24),
        ])
        window.center()
        settingsWindow = window
    }

    @objc private func conditionChanged(_ sender: NSButton) {
        UserDefaults.standard.set(sender.state == .on, forKey: sender.tag == 1 ? holdKey : chordKey)
        settingsDidChange()
    }

    @objc private func modifierChanged(_ sender: NSButton) {
        guard modifierChoices.indices.contains(sender.tag) else { return }
        UserDefaults.standard.set(
            sender.state == .on,
            forKey: modifierChoices[sender.tag].defaultsKey
        )
        settingsDidChange()
    }

    @objc private func durationChanged(_ sender: NSStepper) {
        let rounded = (sender.doubleValue * 10).rounded() / 10
        sender.doubleValue = rounded
        UserDefaults.standard.set(rounded, forKey: holdDurationKey)
        updateDurationLabel()
        settingsDidChange()
    }

    @objc private func wonToBacktickChanged(_ sender: NSButton) {
        UserDefaults.standard.set(sender.state == .on, forKey: wonToBacktickKey)
        if sender.state != .on { finishBacktickOverride() }
        updateStatus()
    }

    private func updateDurationLabel() {
        durationLabel?.stringValue = String(format: "%.1f초", configuredHoldDuration())
    }

    private func settingsDidChange() {
        cancelTimers()
        triggered = false
        suppressUntilReleased = !latestFlags.intersection(allModifierFlags).isEmpty
        updateStatus()
    }

    @objc private func quit(_ sender: Any?) { NSApp.terminate(nil) }
}

let app = NSApplication.shared
let delegate = AppDelegate()
app.delegate = delegate
app.setActivationPolicy(.accessory)
app.run()
