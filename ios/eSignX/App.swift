import SwiftUI
import UniformTypeIdentifiers

@main
struct ESignXApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView()
                .preferredColorScheme(.dark)
        }
    }
}

struct ManagedApp: Identifiable {
    let id: String
    let name: String
    let detail: String
}

struct ContentView: View {
    @State private var selectedIPA: URL?
    @State private var showingImporter = false
    @State private var importMessage = "IPAファイルを選択してください"

    private let managedApps = [
        ManagedApp(id: "esign", name: "eSign", detail: "署名アプリの状態管理"),
        ManagedApp(id: "ksign", name: "KSign", detail: "署名アプリの状態管理"),
        ManagedApp(id: "sidestore", name: "SideStore", detail: "サイドロードアプリの状態管理"),
        ManagedApp(id: "livecontainer", name: "LiveContainer", detail: "アプリの状態管理")
    ]

    var body: some View {
        NavigationStack {
            ZStack {
                LinearGradient(
                    colors: [Color(red: 0.06, green: 0.10, blue: 0.19), .black],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()

                ScrollView {
                    VStack(alignment: .leading, spacing: 22) {
                        header

                        VStack(alignment: .leading, spacing: 12) {
                            sectionTitle("IPA ライブラリ", subtitle: "ファイルを選択して基本情報を確認")
                            Button {
                                showingImporter = true
                            } label: {
                                Label("IPAを読み込む", systemImage: "square.and.arrow.down")
                                    .font(.headline)
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 17)
                                    .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 18))
                            }
                            .buttonStyle(.plain)

                            if let selectedIPA {
                                VStack(alignment: .leading, spacing: 8) {
                                    Label(selectedIPA.lastPathComponent, systemImage: "doc.zipper")
                                        .font(.headline)
                                        .lineLimit(2)
                                    Text(importMessage)
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                                .padding(16)
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .background(.white.opacity(0.07), in: RoundedRectangle(cornerRadius: 16))
                            } else {
                                Text(importMessage)
                                    .font(.subheadline)
                                    .foregroundStyle(.secondary)
                            }
                        }

                        VStack(alignment: .leading, spacing: 12) {
                            sectionTitle("アプリ管理", subtitle: "インストール済みかどうかはこの端末上で未確認")
                            ForEach(managedApps) { app in
                                HStack(spacing: 14) {
                                    Image(systemName: "app")
                                        .font(.title2)
                                        .frame(width: 44, height: 44)
                                        .background(.white.opacity(0.09), in: RoundedRectangle(cornerRadius: 12))
                                    VStack(alignment: .leading, spacing: 4) {
                                        Text(app.name).font(.headline)
                                        Text(app.detail).font(.caption).foregroundStyle(.secondary)
                                    }
                                    Spacer()
                                    Text("未確認")
                                        .font(.caption.weight(.semibold))
                                        .foregroundStyle(.orange)
                                }
                                .padding(14)
                                .background(.white.opacity(0.06), in: RoundedRectangle(cornerRadius: 16))
                            }
                        }

                        VStack(alignment: .leading, spacing: 8) {
                            sectionTitle("署名と安全性", subtitle: "アカウント情報は入力しません")
                            Label("Apple Accountのパスワード・確認コードを収集しません", systemImage: "lock.shield")
                            Label("このビルドは署名・再署名・アプリの直接インストールを行いません", systemImage: "info.circle")
                            Label("IPAの読み込みはファイル名とサイズの確認までです", systemImage: "doc.text.magnifyingglass")
                        }
                        .font(.footnote)
                        .foregroundStyle(.secondary)
                    }
                    .padding(20)
                }
            }
            .navigationBarHidden(true)
            .fileImporter(
                isPresented: $showingImporter,
                allowedContentTypes: [UTType(filenameExtension: "ipa") ?? .data],
                allowsMultipleSelection: false
            ) { result in
                switch result {
                case .success(let urls):
                    guard let url = urls.first else { return }
                    let access = url.startAccessingSecurityScopedResource()
                    defer { if access { url.stopAccessingSecurityScopedResource() } }
                    selectedIPA = url
                    let values = try? url.resourceValues(forKeys: [.fileSizeKey])
                    let bytes = values?.fileSize ?? 0
                    importMessage = "読み込み対象を選択しました • \(ByteCountFormatter.string(fromByteCount: Int64(bytes), countStyle: .file))"
                case .failure:
                    importMessage = "ファイルを読み込めませんでした。もう一度選択してください。"
                }
            }
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: "signature")
                    .font(.system(size: 30, weight: .medium))
                    .foregroundStyle(.cyan)
                Spacer()
                Text("PREVIEW")
                    .font(.caption2.weight(.bold))
                    .tracking(1.5)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background(.cyan.opacity(0.15), in: Capsule())
                    .foregroundStyle(.cyan)
            }
            Text("eSignX")
                .font(.system(size: 38, weight: .bold, design: .rounded))
            Text("iPad IPA Manager")
                .font(.title3)
                .foregroundStyle(.secondary)
            Text("Version 0.2.0 • Native iPad app")
                .font(.caption)
                .foregroundStyle(.tertiary)
        }
        .padding(.top, 20)
    }

    private func sectionTitle(_ title: String, subtitle: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title).font(.title3.weight(.semibold))
            Text(subtitle).font(.caption).foregroundStyle(.secondary)
        }
    }
}
