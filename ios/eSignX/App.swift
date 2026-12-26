import SwiftUI
import UniformTypeIdentifiers
import ZIPFoundation

@main struct ESignXApp: App {
    var body: some Scene { WindowGroup { ContentView().preferredColorScheme(.dark) } }
}

struct IPAInfo {
    let name, bundle, version, build, minimumOS, signature, profile, fileSize: String
}

struct ContentView: View {
    @State private var picker = false
    @State private var busy = false
    @State private var message = "IPAファイルを選択してください"
    @State private var info: IPAInfo?
    private let apps = ["eSign", "KSign", "SideStore", "LiveContainer"]

    var body: some View {
        NavigationStack {
            ZStack {
                LinearGradient(colors: [Color(red: 0.05, green: 0.09, blue: 0.17), .black],
                               startPoint: .topLeading, endPoint: .bottomTrailing).ignoresSafeArea()
                ScrollView {
                    VStack(alignment: .leading, spacing: 22) {
                        VStack(alignment: .leading, spacing: 8) {
                            HStack {
                                Image(systemName: "signature").font(.system(size: 30)).foregroundStyle(.cyan)
                                Spacer()
                                Text("EARLY ACCESS").font(.caption2.bold()).tracking(1.2)
                                    .padding(8).background(.cyan.opacity(0.15), in: Capsule()).foregroundStyle(.cyan)
                            }
                            Text("eSignX").font(.system(size: 40, weight: .bold, design: .rounded))
                            Text("iPad IPA Manager • v0.3.0").foregroundStyle(.secondary)
                        }.padding(.top, 24)

                        VStack(alignment: .leading, spacing: 12) {
                            heading("IPA ライブラリ", "IPAの基本情報を読み取ります")
                            Button { picker = true } label: {
                                Label("IPAを読み込んで解析", systemImage: "doc.badge.plus")
                                    .font(.headline).frame(maxWidth: .infinity).padding(.vertical, 17)
                                    .background(.cyan.opacity(0.16), in: RoundedRectangle(cornerRadius: 16))
                            }.buttonStyle(.plain).disabled(busy)
                            if busy { ProgressView("解析中…").tint(.cyan) }
                            Text(message).font(.caption).foregroundStyle(.secondary)
                            if let info { infoCard(info) }
                        }

                        VStack(alignment: .leading, spacing: 12) {
                            heading("アプリ管理", "この画面からの自動インストールは未対応")
                            ForEach(apps, id: \.self) { name in
                                HStack {
                                    Image(systemName: "app.fill").foregroundStyle(.cyan)
                                        .frame(width: 42, height: 42)
                                        .background(.white.opacity(0.08), in: RoundedRectangle(cornerRadius: 12))
                                    Text(name).font(.headline)
                                    Spacer()
                                    Text("未確認").font(.caption.bold()).foregroundStyle(.orange)
                                }.padding(13).background(.white.opacity(0.06), in: RoundedRectangle(cornerRadius: 15))
                            }
                        }

                        VStack(alignment: .leading, spacing: 9) {
                            heading("署名と安全性", "Apple Accountの認証情報は扱いません")
                            Label("パスワード・2ファクタ確認コードを収集しません", systemImage: "lock.shield")
                            Label("署名の有効性はこの簡易解析では検証しません", systemImage: "checkmark.shield")
                            Label("再署名・直接インストール機能は未実装です", systemImage: "info.circle")
                        }.font(.footnote).foregroundStyle(.secondary)
                    }.padding(20)
                }
            }
            .toolbar(.hidden, for: .navigationBar)
            .fileImporter(isPresented: $picker,
                          allowedContentTypes: [UTType(filenameExtension: "ipa") ?? .data],
                          allowsMultipleSelection: false) { result in
                switch result {
                case .success(let urls):
                    if let url = urls.first { Task { await inspect(url) } }
                case .failure: message = "ファイルを選択できませんでした"
                }
            }
        }
    }

    private func heading(_ title: String, _ subtitle: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title).font(.title3.bold())
            Text(subtitle).font(.caption).foregroundStyle(.secondary)
        }
    }

    private func infoCard(_ x: IPAInfo) -> some View {
        VStack(alignment: .leading, spacing: 9) {
            Label(x.name, systemImage: "app").font(.headline)
            row("Bundle ID", x.bundle)
            row("Version / Build", "\(x.version) / \(x.build)")
            row("Minimum iOS", x.minimumOS)
            row("ファイルサイズ", x.fileSize)
            row("署名フォルダ", x.signature)
            row("Provisioning Profile", x.profile)
        }.padding(16).frame(maxWidth: .infinity, alignment: .leading)
            .background(.white.opacity(0.07), in: RoundedRectangle(cornerRadius: 16))
    }

    private func row(_ key: String, _ value: String) -> some View {
        HStack(alignment: .top) {
            Text(key).foregroundStyle(.secondary)
            Spacer(minLength: 10)
            Text(value).multilineTextAlignment(.trailing).textSelection(.enabled)
        }.font(.caption)
    }

    @MainActor private func inspect(_ url: URL) async {
        busy = true; info = nil; message = "IPAを解析しています…"
        defer { busy = false }
        let access = url.startAccessingSecurityScopedResource()
        defer { if access { url.stopAccessingSecurityScopedResource() } }
        do {
            let values = try url.resourceValues(forKeys: [.fileSizeKey])
            let archive = try Archive(url: url, accessMode: .read)
            guard let entry = archive.first(where: {
                $0.path.hasPrefix("Payload/") && $0.path.hasSuffix(".app/Info.plist")
            }) else {
                message = "Payload内にInfo.plistが見つかりません"; return
            }
            var data = Data()
            _ = try archive.extract(entry) { data.append($0) }
            guard let plist = try PropertyListSerialization.propertyList(from: data, format: nil) as? [String: Any] else {
                message = "Info.plistを読み取れません"; return
            }
            let prefix = String(entry.path.dropLast("Info.plist".count))
            let signed = archive.contains { $0.path.hasPrefix(prefix + "_CodeSignature/") }
            let profile = archive.contains { $0.path == prefix + "embedded.mobileprovision" }
            info = IPAInfo(
                name: (plist["CFBundleDisplayName"] as? String) ?? (plist["CFBundleName"] as? String) ?? "不明",
                bundle: plist["CFBundleIdentifier"] as? String ?? "不明",
                version: plist["CFBundleShortVersionString"] as? String ?? "不明",
                build: plist["CFBundleVersion"] as? String ?? "不明",
                minimumOS: plist["MinimumOSVersion"] as? String ?? "記載なし",
                signature: signed ? "あり（有効性未検証）" : "なし",
                profile: profile ? "あり（有効性未検証）" : "なし",
                fileSize: ByteCountFormatter.string(fromByteCount: Int64(values.fileSize ?? 0), countStyle: .file)
            )
            message = "解析完了 — 署名の有効性は未検証です"
        } catch {
            message = "解析できませんでした: \(error.localizedDescription)"
        }
    }
}
