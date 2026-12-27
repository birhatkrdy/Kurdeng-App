import SwiftUI

private let site = "https://wargeran.com"

struct Row: View {
    let icon: String
    let title: String
    var detail: String?
    var body: some View {
        HStack(spacing: 14) {
            Image(systemName: icon).font(.system(size: 17, weight: .medium)).foregroundStyle(Theme.green).frame(width: 26)
            Text(title).font(.kurdeng(16, .medium)).foregroundStyle(Theme.text)
            Spacer()
            if let detail { Text(detail).font(.system(size: 13)).foregroundStyle(Theme.mute) }
            Image(systemName: "chevron.forward").font(.system(size: 11, weight: .bold)).foregroundStyle(Theme.mute)
        }
        .frame(height: 52).padding(.horizontal, 16).contentShape(Rectangle())
    }
}

struct Card<Content: View>: View {
    @ViewBuilder var content: Content
    var body: some View {
        VStack(spacing: 0) { content }
            .background(RoundedRectangle(cornerRadius: 22, style: .continuous).fill(Theme.card))
            .overlay(RoundedRectangle(cornerRadius: 22, style: .continuous).stroke(Theme.line))
    }
}

struct MenuView: View {
    @Binding var tab: Tab
    @Binding var showWords: Bool
    @AppStorage("dark") private var dark = false
    @AppStorage("ui") private var ui = 0
    @State private var list: ListKind?
    @State private var showAds = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                Text(T("tab.menu")).font(.kurdeng(26, .bold)).foregroundStyle(Theme.text)
                Card {
                    Button { showWords = true } label: { Row(icon: "text.book.closed", title: T("words")) }
                    Divider()
                    Button { list = .history } label: { Row(icon: "clock.arrow.circlepath", title: T("hist")) }
                    Divider()
                    Button { list = .starred } label: { Row(icon: "star", title: T("star")) }
                }
                Card {
                    HStack(spacing: 14) {
                        Image(systemName: "globe").font(.system(size: 17, weight: .medium)).foregroundStyle(Theme.green).frame(width: 26)
                        Text(T("lang")).font(.kurdeng(16, .medium)).foregroundStyle(Theme.text)
                        Spacer()
                        Picker("", selection: $ui) {
                            ForEach(0..<UI.names.count, id: \.self) { Text(UI.names[$0]).tag($0) }
                        }
                        .labelsHidden()
                    }
                    .padding(.horizontal, 16).frame(height: 52)
                    Divider()
                    Toggle(isOn: $dark) {
                        HStack(spacing: 14) {
                            Image(systemName: "moon").font(.system(size: 17, weight: .medium)).foregroundStyle(Theme.green).frame(width: 26)
                            Text(T("dark")).font(.kurdeng(16, .medium)).foregroundStyle(Theme.text)
                        }
                    }
                    .padding(.horizontal, 16).frame(height: 52)
                    Divider()
                    Button { showAds = true } label: { Row(icon: "megaphone", title: T("ads")) }
                    Divider()
                    link("camera", "Instagram", "https://www.instagram.com/kurdeng.web", "@kurdeng.web")
                }
                Card {
                    link("lock.shield", T("priv"), site + "/privacy")
                    Divider()
                    link("doc.text", T("terms"), site + "/terms")
                    Divider()
                    link("info.circle", T("about"), site + "/about")
                }
            }
            .buttonStyle(Press())
            .padding(.horizontal, 16).padding(.top, 12).padding(.bottom, 120)
        }
        .sheet(item: $list) { kind in
            EntryList(kind: kind) { tab = .translate }.environment(\.layoutDirection, UI.rtl ? .rightToLeft : .leftToRight)
        }
        .sheet(isPresented: $showAds) { AdsView().environment(\.layoutDirection, UI.rtl ? .rightToLeft : .leftToRight) }
    }

    private func link(_ icon: String, _ title: String, _ url: String, _ detail: String? = nil) -> some View {
        Link(destination: URL(string: url)!) { Row(icon: icon, title: title, detail: detail) }
    }
}

enum ListKind: String, Identifiable { case history, starred; var id: String { rawValue } }

struct EntryList: View {
    let kind: ListKind
    let opened: () -> Void
    @EnvironmentObject private var store: Store
    @Environment(\.dismiss) private var dismiss
    @State private var confirm = false

    private var items: [Entry] { kind == .history ? store.entries : store.starred }

    var body: some View {
        VStack(spacing: 0) {
            HStack {
                Text(kind == .history ? T("hist") : T("star")).font(.kurdeng(22, .bold)).foregroundStyle(Theme.text)
                Spacer()
                if kind == .history && !items.isEmpty {
                    Button(T("clear")) { confirm = true }.font(.kurdeng(15, .medium)).foregroundStyle(.red)
                }
            }
            .padding(20)
            if items.isEmpty {
                Spacer()
                Image(systemName: kind == .history ? "clock" : "star").font(.system(size: 38)).foregroundStyle(Theme.mute)
                Text(T("none")).font(.kurdeng(16)).foregroundStyle(Theme.mute).padding(.top, 12)
                Spacer()
            } else {
                List {
                    ForEach(items) { e in
                        Button { store.reopen = e; dismiss(); opened() } label: {
                            VStack(alignment: .leading, spacing: 6) {
                                Text(e.source).font(.kurdeng(14)).foregroundStyle(Theme.mute).lineLimit(2)
                                Text(e.result).font(.kurdeng(17, .medium)).foregroundStyle(Theme.text).lineLimit(3)
                                Text(Lang.of(e.from).name + " ← " + Lang.of(e.to).name).font(.kurdeng(12)).foregroundStyle(Theme.green)
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                        }
                        .listRowBackground(Theme.bg)
                        .swipeActions {
                            Button(role: .destructive) { store.delete(e.id) } label: { Image(systemName: "trash") }
                            Button { store.toggleStar(e.id) } label: { Image(systemName: "star") }.tint(.yellow)
                        }
                    }
                }
                .listStyle(.plain).scrollContentBackground(.hidden)
            }
        }
        .frame(maxWidth: .infinity)
        .background(Theme.bg.ignoresSafeArea())
        .presentationDragIndicator(.visible)
        .confirmationDialog(T("wipe"), isPresented: $confirm, titleVisibility: .visible) {
            Button(T("clear"), role: .destructive) { store.clearHistory() }
            Button(T("no"), role: .cancel) {}
        }
    }
}

struct AdsView: View {
    var body: some View {
        VStack(spacing: 18) {
            Image(systemName: "megaphone").font(.system(size: 40)).foregroundStyle(Theme.green).padding(.top, 34)
            Text(T("ads.t")).font(.kurdeng(21, .bold)).foregroundStyle(Theme.text)
            Text(T("ads.s"))
                .font(.kurdeng(16)).foregroundStyle(Theme.mute).multilineTextAlignment(.center)
            Link(destination: URL(string: "https://t.me/birhatkrd")!) {
                Label(T("ads.b"), systemImage: "paperplane.fill")
                    .font(.kurdeng(16, .bold)).foregroundStyle(.white)
                    .frame(maxWidth: .infinity, minHeight: 52)
                    .background(Capsule().fill(Theme.gradient))
            }
            .buttonStyle(Press())
            Spacer()
        }
        .padding(.horizontal, 24)
        .frame(maxWidth: .infinity)
        .background(Theme.bg.ignoresSafeArea())
        .presentationDetents([.medium])
        .presentationDragIndicator(.visible)
    }
}

struct ProfileView: View {
    @EnvironmentObject private var store: Store
    @AppStorage("name") private var name = ""

    var body: some View {
        ScrollView {
            VStack(spacing: 18) {
                Image(systemName: "person.crop.circle.fill").font(.system(size: 84)).foregroundStyle(Theme.green).padding(.top, 24)
                TextField("", text: $name, prompt: Text(T("name")).foregroundColor(Theme.mute))
                    .font(.kurdeng(21, .bold)).foregroundStyle(Theme.text).multilineTextAlignment(.center)
                HStack(spacing: 12) {
                    stat(store.entries.count, T("tab.tr"))
                    stat(store.starred.count, T("star"))
                }
                Text(T("local"))
                    .font(.kurdeng(13)).foregroundStyle(Theme.mute).multilineTextAlignment(.center)
            }
            .padding(.horizontal, 16).padding(.bottom, 120)
        }
        .scrollDismissesKeyboard(.interactively)
    }

    private func stat(_ n: Int, _ title: String) -> some View {
        VStack(spacing: 4) {
            Text(verbatim: "\(n)").font(.kurdeng(28, .bold)).foregroundStyle(Theme.green)
            Text(title).font(.kurdeng(14)).foregroundStyle(Theme.mute)
        }
        .frame(maxWidth: .infinity).padding(.vertical, 18)
        .background(RoundedRectangle(cornerRadius: 22, style: .continuous).fill(Theme.soft))
    }
}
