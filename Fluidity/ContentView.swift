import SwiftUI
import UIKit

struct ContentView: View {
    private enum Phase: Int {
        case idle = 0
        case kaslr = 1
        case exploit = 2
        case find = 3
        case remote = 4        // applying settings... (1/3)
        case done = 5
        case failed = 6
        case remote2 = 7       // applying settings... (2/3)
        case remote3 = 8       // applying settings... (3/3)
    }

    @AppStorage("animEnabled") private var enabled = true
    @AppStorage("animOpenSpeed") private var openSpeed = 0.70
    @AppStorage("animCloseSpeed") private var closeSpeed = 0.70
    @AppStorage("animSyncHome") private var syncHome = true
    @AppStorage("appWallpaperZoomEnabled") private var wallpaperZoomEnabled = true
    @AppStorage("glassRemoveRingShadow") private var removeGlassRingShadow = true
    @AppStorage("glassRemoveHighlights") private var removeGlassHighlights = true
    @AppStorage("notificationIconFlyInDisabled") private var disableNotificationIconFlyIn = false
    @AppStorage("fullBloodedGlass") private var fullBloodedGlass = false
    @AppStorage("controlCenterAnimations") private var enableControlCenterAnimations = true
    @State private var phase: Phase = .idle
    @State private var wallpaperPhase: Phase = .idle
    @State private var glassPhase: Phase = .idle
    @State private var autoRunsRemaining = 0
    @State private var supported = FluidityIsSupportedDevice()
    @State private var showLog = false

    private var isRunning: Bool {
        phase != .idle && phase != .done && phase != .failed
    }

    private var isWallpaperRunning: Bool {
        wallpaperPhase != .idle && wallpaperPhase != .done && wallpaperPhase != .failed
    }

    private var isGlassRunning: Bool {
        glassPhase != .idle && glassPhase != .done && glassPhase != .failed
    }

    private var isBusy: Bool {
        isRunning || isWallpaperRunning || isGlassRunning
    }

    private var progressTitle: String {
        switch phase {
        case .kaslr:
            return "正在绕过 KASLR…"
        case .exploit:
            return "正在执行漏洞利用…"
        case .find:
            return "正在定位 SpringBoard…"
        case .remote, .remote2:
            return "正在应用动画设置…"
        case .remote3:
            return "正在完成…"
        default:
            return ""
        }
    }

    private var actionButtonTitle: String {
        if isRunning { return progressTitle }
        if phase == .failed { return "重试" }
        if phase == .done { return "再次应用" }
        return "应用到 SpringBoard"
    }

    private var statusText: String {
        switch phase {
        case .idle:
            return "就绪。"
        case .failed:
            return "失败 — 如果重试无效，请重启后再试。"
        case .done:
            return "已应用。可继续修改数值并再次应用，无需重启。"
        default:
            return progressTitle
        }
    }

    private var wallpaperProgressTitle: String {
        switch wallpaperPhase {
        case .kaslr:
            return "正在绕过 KASLR…"
        case .exploit:
            return "正在执行漏洞利用…"
        case .find:
            return "正在查找壁纸缩放设置…"
        case .remote, .remote2:
            return "正在应用壁纸缩放…"
        case .remote3:
            return "正在完成…"
        default:
            return ""
        }
    }

    private var wallpaperButtonTitle: String {
        if isWallpaperRunning { return wallpaperProgressTitle }
        if wallpaperPhase == .failed { return "重试" }
        if wallpaperPhase == .done { return "再次应用" }
        return "应用壁纸缩放"
    }

    private var wallpaperStatusText: String {
        switch wallpaperPhase {
        case .idle:
            return "就绪。"
        case .failed:
            return "失败 — 如果重试无效，请重启后再试。"
        case .done:
            return "已应用。可修改开关后再次应用，无需重启。"
        default:
            return wallpaperProgressTitle
        }
    }

    private var glassProgressTitle: String {
        switch glassPhase {
        case .kaslr:
            return "正在绕过 KASLR…"
        case .exploit:
            return "正在执行漏洞利用…"
        case .find:
            return "正在查找玻璃图层…"
        case .remote, .remote2:
            return "正在应用玻璃与通知中心…"
        case .remote3:
            return "正在完成…"
        default:
            return ""
        }
    }

    private var glassButtonTitle: String {
        if isGlassRunning { return glassProgressTitle }
        if glassPhase == .failed { return "重试" }
        if glassPhase == .done { return "再次应用" }
        return "应用玻璃与通知中心"
    }

    private var glassStatusText: String {
        switch glassPhase {
        case .idle:
            return "就绪。"
        case .failed:
            return "失败 — 如果重试无效，请重启后再试。"
        case .done:
            return "已应用。可修改选项后再次应用，无需重启。"
        default:
            return glassProgressTitle
        }
    }

    var body: some View {
        Form {
            Section {
                HStack(spacing: 14) {
                    ZStack {
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .fill(
                                LinearGradient(
                                    colors: [.cyan, .blue],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                        Image(systemName: "drop.fill")
                            .font(.system(size: 25, weight: .semibold))
                            .foregroundStyle(.white)
                    }
                    .frame(width: 52, height: 52)

                    VStack(alignment: .leading, spacing: 2) {
                        Text("Fluidity")
                            .font(.title2.weight(.bold))
                        Text("SpringBoard 动画、壁纸缩放与液态玻璃设置")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                    }
                }
                .padding(.vertical, 2)
            }

            if !supported {
                Section {
                    Label("设备或系统版本不受支持", systemImage: "exclamationmark.triangle.fill")
                        .foregroundStyle(.orange)
                    Text("Fluidity 支持 iPhone19,4 / 24A94425、iPhone19,2 / 24A446、iPhone18,1 / 24B156 和 iPhone16,2 / 24A446。")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                } header: {
                    Text("兼容性")
                }
            }

            Section {
                Toggle("启用动画速度调整", isOn: $enabled)
                    .disabled(isBusy)

                speedSlider(title: "打开动画速度", value: $openSpeed)

                speedSlider(title: "关闭动画速度", value: $closeSpeed)

                Toggle("同步主屏幕与壁纸动画", isOn: $syncHome)
                    .disabled(isBusy || !enabled)

                Button(action: runAnimationSpeed) {
                    HStack(spacing: 8) {
                        if isRunning {
                            ProgressView()
                                .controlSize(.small)
                                .tint(.white)
                        }
                        Text(actionButtonTitle)
                            .fontWeight(.semibold)
                    }
                    .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.large)
                .disabled(isBusy || !supported)

                if phase != .idle {
                    statusView(phase, statusText)
                    Button {
                        showLog = true
                    } label: {
                        Label("查看日志", systemImage: "doc.text.magnifyingglass")
                    }
                }
            } header: {
                Text("应用动画速度")
            } footer: {
                Text("1.00 为原生速度。数值越小，应用打开/关闭动画越慢、更平滑；数值越大越快。设置会自动保存。\n通过 RemoteCall 实时应用到 SpringBoard，无需注销重启；Fluidity 保持打开时可重复应用。")
            }

            Section {
                Toggle("打开/关闭应用时启用壁纸缩放", isOn: $wallpaperZoomEnabled)
                    .disabled(isBusy)

                Button(action: runWallpaperZoom) {
                    HStack(spacing: 8) {
                        if isWallpaperRunning {
                            ProgressView()
                                .controlSize(.small)
                                .tint(.white)
                        }
                        Text(wallpaperButtonTitle)
                            .fontWeight(.semibold)
                    }
                    .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.large)
                .disabled(isBusy || !supported)

                if wallpaperPhase != .idle {
                    statusView(wallpaperPhase, wallpaperStatusText)
                    Button {
                        showLog = true
                    } label: {
                        Label("查看日志", systemImage: "doc.text.magnifyingglass")
                    }
                }
            } header: {
                Text("应用切换壁纸缩放")
            } footer: {
                Text("开启：恢复打开/关闭应用时的壁纸缩放（1.20×）。关闭：使用当前 iOS 版本默认的无缩放值（1.00×）。仅影响打开/关闭应用时的壁纸缩放，不改变主屏幕或锁屏静态壁纸的大小。\n通过 RemoteCall 实时应用到 SpringBoard，无需注销重启。")
            }

            Section {
                Toggle("去除黑边（环形阴影）", isOn: $removeGlassRingShadow)
                    .disabled(isBusy)

                Toggle("去除高光", isOn: $removeGlassHighlights)
                    .disabled(isBusy)

                Toggle("关闭通知中心图标飞入动画", isOn: $disableNotificationIconFlyIn)
                    .disabled(isBusy)

                Toggle("满血液态玻璃（Beta 1 风格）", isOn: $fullBloodedGlass)
                    .disabled(isBusy)

                Toggle("开启控制中心背景下沉（实验性）", isOn: $enableControlCenterAnimations)
                    .disabled(isBusy)

                Button(action: runGlassCleanup) {
                    HStack(spacing: 8) {
                        if isGlassRunning {
                            ProgressView()
                                .controlSize(.small)
                                .tint(.white)
                        }
                        Text(glassButtonTitle)
                            .fontWeight(.semibold)
                    }
                    .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.large)
                .disabled(isBusy || !supported)

                if glassPhase != .idle {
                    statusView(glassPhase, glassStatusText)
                    Button {
                        showLog = true
                    } label: {
                        Label("查看日志", systemImage: "doc.text.magnifyingglass")
                    }
                }
            } header: {
                Text("液态玻璃与通知中心")
            } footer: {
                Text("通过 RemoteCall 实时调整 SpringBoard 的液态玻璃与通知中心设置：\n• 去除黑边/高光：清理当前玻璃图层的环形阴影、Key/Fill 与玻璃高光。\n• 关闭图标飞入：关闭通知中心收起时桌面图标再次飞入的动画；关闭开关后再次应用即可恢复。\n• 满血液态玻璃：切换系统的 Liquid Glass 外观并去除染色，近似 iOS 26 beta 1 效果；关闭开关不会自动还原系统默认外观。\n• 控制中心动画：仅启用背景 material 的 zoom/alpha 设置；全局 transition hook 已移除以避免 SpringBoard 卡死，按钮渐变暂未恢复。\n重启或 SpringBoard 重建图层后，可能需要重新应用。")
            }
        }
        .navigationTitle("Fluidity")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {
            supported = FluidityIsSupportedDevice()
            applyArgumentOverrides()
            if CommandLine.arguments.contains("--auto-run") {
                // Give the first frame a moment to render before starting.
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                    runAnimationSpeed()
                }
            }
        }
        .sheet(isPresented: $showLog) {
            LogView()
        }
    }

    private func speedSlider(title: String, value: Binding<Double>) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(title)
                Spacer()
                Text(String(format: "%.2fx", value.wrappedValue))
                    .monospacedDigit()
                    .foregroundStyle(.secondary)
            }
            Slider(value: value, in: 0.25...2.0, step: 0.05)
                .disabled(isBusy || !enabled)
        }
    }

    private func statusView(_ state: Phase, _ text: String) -> some View {
        HStack(spacing: 8) {
            if state == .failed {
                Image(systemName: "xmark.circle.fill")
                    .foregroundStyle(.red)
            } else if state == .done {
                Image(systemName: "checkmark.circle.fill")
                    .foregroundStyle(.green)
            } else {
                ProgressView()
                    .controlSize(.small)
            }
            Text(text)
                .foregroundStyle(state == .failed ? .red : .primary)
        }
    }

    private func applyArgumentOverrides() {
        let arguments = CommandLine.arguments
        func value(after prefix: String) -> String? {
            for argument in arguments where argument.hasPrefix(prefix) {
                return String(argument.dropFirst(prefix.count))
            }
            return nil
        }
        if let text = value(after: "--anim-enabled=") {
            enabled = (text as NSString).boolValue
        }
        if let text = value(after: "--anim-open="), let parsed = Double(text) {
            openSpeed = min(max(parsed, 0.15), 3.0)
        }
        if let text = value(after: "--anim-close="), let parsed = Double(text) {
            closeSpeed = min(max(parsed, 0.15), 3.0)
        }
        if let text = value(after: "--anim-sync=") {
            syncHome = (text as NSString).boolValue
        }
        if let text = value(after: "--anim-runs="), let parsed = Int(text), parsed > 0 {
            autoRunsRemaining = parsed - 1
        }
        if let text = value(after: "--wallpaper-enabled=") {
            wallpaperZoomEnabled = (text as NSString).boolValue
        }
        if let text = value(after: "--glass-ring=") {
            removeGlassRingShadow = (text as NSString).boolValue
        }
        if let text = value(after: "--glass-highlights=") {
            removeGlassHighlights = (text as NSString).boolValue
        }
        if let text = value(after: "--icon-flyin-disabled=") {
            disableNotificationIconFlyIn = (text as NSString).boolValue
        }
        if let text = value(after: "--full-glass=") {
            fullBloodedGlass = (text as NSString).boolValue
        }
        if let text = value(after: "--cc-animations=") {
            enableControlCenterAnimations = (text as NSString).boolValue
        }
    }

    private func finishPhase(_ newPhase: FluidityPhase) {
        guard let mapped = Phase(rawValue: Int(newPhase.rawValue)) else { return }
        phase = mapped
        if mapped == .failed {
            UIApplication.shared.isIdleTimerDisabled = false
        } else if mapped == .done {
            UIApplication.shared.isIdleTimerDisabled = false
            if autoRunsRemaining > 0 {
                autoRunsRemaining -= 1
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                    runAnimationSpeed()
                }
            }
        }
    }

    private func runAnimationSpeed() {
        guard !isBusy, supported else { return }
        phase = .kaslr
        showLog = false
        UIApplication.shared.isIdleTimerDisabled = true
        FluidityApplyAnimationSpeed(enabled, openSpeed, closeSpeed, syncHome) { newPhase in
            DispatchQueue.main.async {
                finishPhase(newPhase)
            }
        }
    }

    private func finishWallpaperPhase(_ newPhase: FluidityPhase) {
        guard let mapped = Phase(rawValue: Int(newPhase.rawValue)) else { return }
        wallpaperPhase = mapped
        if mapped == .failed || mapped == .done {
            UIApplication.shared.isIdleTimerDisabled = false
        }
    }

    private func runWallpaperZoom() {
        guard !isBusy, supported else { return }
        wallpaperPhase = .kaslr
        showLog = false
        UIApplication.shared.isIdleTimerDisabled = true
        FluidityApplyWallpaperZoom(wallpaperZoomEnabled) { newPhase in
            DispatchQueue.main.async {
                finishWallpaperPhase(newPhase)
            }
        }
    }

    private func finishGlassPhase(_ newPhase: FluidityPhase) {
        guard let mapped = Phase(rawValue: Int(newPhase.rawValue)) else { return }
        glassPhase = mapped
        if mapped == .failed || mapped == .done {
            UIApplication.shared.isIdleTimerDisabled = false
        }
    }

    private func runGlassCleanup() {
        guard !isBusy, supported else { return }
        glassPhase = .kaslr
        showLog = false
        UIApplication.shared.isIdleTimerDisabled = true
        FluidityApplyGlassCleanup(removeGlassRingShadow, removeGlassHighlights,
                                  disableNotificationIconFlyIn, fullBloodedGlass,
                                  enableControlCenterAnimations) { newPhase in
            DispatchQueue.main.async {
                finishGlassPhase(newPhase)
            }
        }
    }
}

private struct LogView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var logText = ""

    var body: some View {
        NavigationStack {
            Group {
                if logText.isEmpty {
                    ContentUnavailableView(
                        "暂无日志",
                        systemImage: "doc.text",
                        description: Text("执行一次应用后会生成日志。")
                    )
                } else {
                    ScrollView {
                        Text(logText)
                            .font(.system(.caption, design: .monospaced))
                            .textSelection(.enabled)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding()
                    }
                }
            }
            .navigationTitle("Fluidity 日志")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("完成") {
                        dismiss()
                    }
                }
            }
            .onAppear(perform: loadLog)
        }
    }

    private func loadLog() {
        let url = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
            .appendingPathComponent("Fluidity.log")
        logText = (try? String(contentsOf: url, encoding: .utf8)) ?? ""
    }
}
