import ATVRemoteKit
import SwiftUI

struct RemoteView: View {
    let device: DeviceDiscovery.Device
    @StateObject private var viewModel: RemoteViewModel
    @StateObject private var history = LinkHistory.shared
    @Environment(\.scenePhase) private var scenePhase
    @State private var appLinkURL = ""
    @State private var showAppLink = false
    @State private var showTextInput = false
    @State private var searchText = ""
    @ScaledMetric(relativeTo: .body) private var feedbackHeight = 80.0

    init(device: DeviceDiscovery.Device) {
        self.device = device
        let model = RemoteViewModel(host: device.host ?? "")
        #if DEBUG
        if ProcessInfo.processInfo.arguments.contains("--store-screenshots") {
            model.phase = .connected
            model.deviceDescription = "Google TV"
        }
        #endif
        _viewModel = StateObject(wrappedValue: model)
    }

    var body: some View {
        GeometryReader { geometry in
            ScrollView {
                VStack(spacing: 16) {
                    statusView
                    if viewModel.phase == .connected {
                        feedbackView
                        Spacer(minLength: 0)
                        dpadView(diameter: min(96, (geometry.size.width - 56) / 3))
                        systemKeysView
                        volumeView
                        Button {
                            showTextInput = true
                        } label: {
                            Label("文字をTVへ", systemImage: "keyboard")
                                .frame(maxWidth: .infinity, minHeight: 56)
                        }
                        .buttonStyle(RemoteControlStyle())
                        .accessibilityIdentifier("openTextInput")
                        Button {
                            showAppLink = true
                        } label: {
                            HStack {
                                Label {
                                    Text("動画URLをTVへ").foregroundStyle(Color.primary)
                                } icon: {
                                    Image(systemName: "link")
                                }
                                Spacer()
                                Image(systemName: "chevron.right")
                                    .font(.footnote.weight(.semibold))
                            }
                            .padding(.horizontal, 20)
                            .frame(minHeight: 56)
                        }
                        .buttonStyle(RemoteControlStyle())
                        .accessibilityIdentifier("openAppLink")
                    }
                    #if DEBUG
                    if !ProcessInfo.processInfo.arguments.contains("--store-screenshots") {
                        DiagnosticsView()
                    }
                    #endif
                }
                .padding(20)
                .frame(maxWidth: 480)
                .frame(minHeight: geometry.size.height, alignment: .top)
                .frame(maxWidth: .infinity)
            }
        }
        .navigationTitle(device.name)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            if viewModel.phase == .connected {
                Button {
                    viewModel.send(.keycodePower, label: "電源")
                } label: {
                    Image(systemName: "power")
                        .frame(minWidth: 44, minHeight: 44)
                }
                .accessibilityLabel("TVの電源")
                .accessibilityIdentifier("tvPower")
            }
        }
        .sheet(isPresented: $showAppLink) {
            NavigationStack {
                ScrollView {
                    VStack(spacing: 20) {
                        appLinkView
                        resultView
                    }
                    .padding(20)
                }
                .navigationTitle("動画URLをTVへ")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    Button("閉じる") { showAppLink = false }
                }
            }
            .presentationDetents([.medium, .large])
        }
        .sheet(isPresented: $showTextInput) {
            TextInputSheet(viewModel: viewModel, text: $searchText)
        }
        .task {
            #if DEBUG
            if ProcessInfo.processInfo.arguments.contains("--store-screenshots") { return }
            #endif
            await viewModel.connect()
        }
        .onDisappear { viewModel.disconnect() }
        .onChange(of: scenePhase) { _, phase in
            if phase == .active {
                Task { await viewModel.reconnectIfNeeded() }
            } else if phase == .background {
                viewModel.disconnect()
            }
        }
    }

}

extension RemoteView {
    @ViewBuilder
    private var statusView: some View {
        switch viewModel.phase {
        case .idle, .connecting:
            ProgressView("接続中…")
        case .pairingCodeRequired, .pairing:
            VStack(spacing: 12) {
                Text("TVに表示された6桁コードを入力してください")
                TextField("6桁コード", text: $viewModel.pairingCode)
                    .textFieldStyle(.roundedBorder)
                    .textInputAutocapitalization(.characters)
                    .autocorrectionDisabled()
                    .frame(maxWidth: 200)
                Button("ペアリング") {
                    Task { await viewModel.submitPairingCode() }
                }
                .buttonStyle(.borderedProminent)
                .disabled(viewModel.pairingCode.count != 6 || viewModel.phase == .pairing)
                if viewModel.phase == .pairing { ProgressView("ペアリング中…") }
            }
        case .connected:
            VStack(spacing: 4) {
                Label("接続済み", systemImage: "checkmark.circle.fill")
                    .foregroundStyle(.green)
                Text(viewModel.deviceDescription)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                if !viewModel.currentApp.isEmpty {
                    Text(viewModel.currentApp)
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
            }
        case .failed(let message):
            VStack(spacing: 12) {
                Label(message, systemImage: "exclamationmark.triangle")
                    .foregroundStyle(.red)
                Button("再接続") {
                    Task { await viewModel.connect() }
                }
            }
        }
    }

    private var feedbackView: some View {
        ScrollView {
            if viewModel.result != nil {
                resultView
            } else {
                Text("TVに接続しています。")
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
            }
        }
        .frame(height: feedbackHeight)
    }

    private func dpadView(diameter: CGFloat) -> some View {
        VStack(spacing: 8) {
            keyButton("chevron.up", .keycodeDpadUp, label: "上", diameter: diameter)
            HStack(spacing: 8) {
                keyButton("chevron.left", .keycodeDpadLeft, label: "左", diameter: diameter)
                Button {
                    viewModel.send(.keycodeDpadCenter, label: "OK")
                } label: {
                    Text("OK")
                        .font(.title2.weight(.semibold))
                        .lineLimit(1)
                        .minimumScaleFactor(0.5)
                        .frame(width: diameter, height: diameter)
                        .background(Color.accentColor, in: Circle())
                        .foregroundStyle(.white)
                }
                .buttonStyle(RemoteControlStyle(isCircular: true, isPrimary: true))
                .accessibilityLabel("決定")
                keyButton("chevron.right", .keycodeDpadRight, label: "右", diameter: diameter)
            }
            keyButton("chevron.down", .keycodeDpadDown, label: "下", diameter: diameter)
        }
    }

    private var systemKeysView: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 12) { systemButtons }
            VStack(spacing: 12) { systemButtons }
        }
    }

    private var systemButtons: some View {
        Group {
            Button {
                viewModel.send(.keycodeBack, label: "戻る")
            } label: {
                Label {
                    Text("戻る").foregroundStyle(Color.primary)
                } icon: {
                    Image(systemName: "arrow.uturn.backward")
                }
                    .frame(maxWidth: .infinity, minHeight: 56)
                    .padding(.horizontal, 12)
            }
            Button {
                viewModel.send(.keycodeHome, label: "ホーム")
            } label: {
                Label {
                    Text("ホーム").foregroundStyle(Color.primary)
                } icon: {
                    Image(systemName: "house")
                }
                    .frame(maxWidth: .infinity, minHeight: 56)
                    .padding(.horizontal, 12)
            }
        }
        .font(.headline)
        .buttonStyle(RemoteControlStyle())
    }

    private var appLinkView: some View {
        VStack(spacing: 8) {
            Text("TVに対応アプリがある動画URLを送れます。すべてのURLの再生を保証するものではありません。")
                .font(.body)
                .foregroundStyle(.secondary)
            HStack(spacing: 8) {
                TextField("https://tver.jp/episodes/...", text: $appLinkURL)
                    .accessibilityLabel("動画のURL")
                    .accessibilityIdentifier("appLinkURL")
                    .textFieldStyle(.roundedBorder)
                    .keyboardType(.URL)
                    .autocorrectionDisabled()
                    .textInputAutocapitalization(.never)
                historyMenu
            }
            Button {
                viewModel.launch(appLinkURL)
            } label: {
                Label("TVで開く", systemImage: "play.tv")
                    .frame(maxWidth: .infinity, minHeight: 44)
            }
            .buttonStyle(.borderedProminent)
            .disabled(viewModel.phase != .connected
                || RemoteInput.linkError(appLinkURL.trimmingCharacters(in: .whitespacesAndNewlines)) != nil)
        }
    }

    private var historyMenu: some View {
        Menu {
            if history.items.isEmpty {
                Text("まだ履歴はありません")
            } else {
                Section("送った履歴（タップで入力欄へ）") {
                    ForEach(history.items) { item in
                        Button {
                            appLinkURL = item.url
                        } label: {
                            Text(item.url)
                            Text(item.sentAt.formatted(date: .abbreviated, time: .shortened))
                        }
                    }
                }
                Button("履歴を消去", systemImage: "trash", role: .destructive) {
                    history.clear()
                }
            }
        } label: {
            Image(systemName: "clock.arrow.circlepath")
                .font(.title3)
                .frame(minWidth: 44, minHeight: 44)
                .accessibilityLabel("送った履歴")
        }
    }

    @ViewBuilder
    private var resultView: some View {
        if let result = viewModel.result {
            Label(result.text, systemImage: Self.icon(for: result.kind))
                .font(.callout)
                .foregroundStyle(Self.color(for: result.kind))
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(12)
                .background(Self.color(for: result.kind).opacity(0.12), in: RoundedRectangle(cornerRadius: 10))
                .accessibilityIdentifier("remoteResult")
        }
    }

    private static func icon(for kind: ResultMessage.Kind) -> String {
        switch kind {
        case .info: return "paperplane"
        case .success: return "checkmark.circle.fill"
        case .warning: return "exclamationmark.circle"
        case .failure: return "xmark.octagon.fill"
        }
    }

    private static func color(for kind: ResultMessage.Kind) -> Color {
        switch kind {
        case .info: return .blue
        case .success: return .green
        case .warning: return .orange
        case .failure: return .red
        }
    }

    private func keyButton(
        _ systemImage: String, _ key: Remote_RemoteKeyCode, label: String, diameter: CGFloat = 80
    ) -> some View {
        Button {
            viewModel.send(key, label: label)
        } label: {
            Image(systemName: systemImage)
                .font(.title2.weight(.semibold))
                .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
                .frame(width: diameter, height: diameter)
        }
        .accessibilityLabel(label)
        .buttonStyle(RemoteControlStyle(isCircular: true))
    }

    private var volumeView: some View {
        HStack(spacing: 24) {
            keyButton("speaker.minus", .keycodeVolumeDown, label: "音量を下げる", diameter: 56)
            keyButton("speaker.slash", .keycodeVolumeMute, label: "消音", diameter: 56)
            keyButton("speaker.plus", .keycodeVolumeUp, label: "音量を上げる", diameter: 56)
        }
    }

}

private struct RemoteControlStyle: ButtonStyle {
    var isCircular = false
    var isPrimary = false

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .foregroundStyle(isPrimary ? Color.white : Color.accentColor)
            .background {
                if isCircular {
                    Circle().fill(isPrimary ? Color.accentColor : Color(.secondarySystemBackground))
                } else {
                    Capsule().fill(Color(.secondarySystemBackground))
                }
            }
            .contentShape(Rectangle())
            .opacity(configuration.isPressed ? 0.65 : 1)
    }
}
