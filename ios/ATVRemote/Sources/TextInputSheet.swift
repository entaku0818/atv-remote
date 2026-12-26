import SwiftUI

struct TextInputSheet: View {
    @ObservedObject var viewModel: RemoteViewModel
    @Binding var text: String
    @Environment(\.dismiss) private var dismiss
    @FocusState private var searchTextFocused: Bool

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    Text("先にTVで検索欄を選んでください。ここで入力・変換を確定してから送ると、TVの入力欄に文字を挿入します。検索の実行はTV側で操作してください。")
                        .foregroundStyle(.secondary)
                    TextField("番組名や検索したい言葉", text: $text)
                        .lineLimit(1)
                        .textFieldStyle(.roundedBorder)
                        .textInputAutocapitalization(.never)
                        .accessibilityLabel("TVへ送る文字")
                        .accessibilityIdentifier("tvSearchText")
                        .focused($searchTextFocused)
                    Button {
                        searchTextFocused = false
                        Task {
                            await Task.yield()
                            await viewModel.sendText(text)
                        }
                    } label: {
                        Label(viewModel.isSendingText ? "送信中…" : "テレビへ送る", systemImage: "paperplane")
                            .frame(maxWidth: .infinity, minHeight: 44)
                    }
                    .buttonStyle(.borderedProminent)
                    .disabled(viewModel.phase != .connected || viewModel.isSendingText
                        || text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                        || text.utf16.count > 1_000)
                    if text.utf16.count > 1_000 {
                        Text("文字が長すぎます。短くしてから送ってください。")
                            .foregroundStyle(.red)
                    }
                    if let result = viewModel.textInputResult {
                        Label(result.text, systemImage: result.kind == .failure ? "xmark.octagon.fill" : "paperplane")
                            .foregroundStyle(result.kind == .failure ? Color.red : Color.blue)
                            .accessibilityIdentifier("textInputResult")
                    }
                    Text("入力した文字は履歴に保存しません。TVやアプリによって文字入力に対応しない場合があります。")
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                }
                .padding(20)
            }
            .navigationTitle("文字をTVへ")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { Button("閉じる") { dismiss() } }
        }
        .presentationDetents([.large])
    }
}
