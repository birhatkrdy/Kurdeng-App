import SwiftUI

@main
struct KurdengApp: App {
    @StateObject private var store = Store()
    @AppStorage("dark") private var dark = false
    @AppStorage("ui") private var ui = 0

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(store)
                .environment(\.layoutDirection, UI.rtl ? .rightToLeft : .leftToRight)
                .id(ui)
                .preferredColorScheme(dark ? .dark : .light)
                .tint(Theme.green)
        }
    }
}

enum Tab: String { case profile, translate, menu }

struct RootView: View {
    @State private var tab: Tab = Tab(rawValue: UserDefaults.standard.string(forKey: "startTab") ?? "") ?? .translate
    @State private var showWords = UserDefaults.standard.bool(forKey: "startWords")

    var body: some View {
        ZStack(alignment: .bottom) {
            Theme.bg.ignoresSafeArea()
            Silk()
            Group {
                switch tab {
                case .profile: ProfileView()
                case .translate: TranslateView(showWords: $showWords)
                case .menu: MenuView(tab: $tab, showWords: $showWords)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            TabBar(tab: $tab)
        }
        .ignoresSafeArea(.keyboard, edges: .bottom)
        .fullScreenCover(isPresented: $showWords) {
            WordsView().environment(\.layoutDirection, UI.rtl ? .rightToLeft : .leftToRight)
        }
    }
}

struct TabBar: View {
    @Binding var tab: Tab

    var body: some View {
        HStack(alignment: .bottom) {
            side(.profile, "person.crop.circle", T("tab.profile"))
            Button { select(.translate) } label: {
                VStack(spacing: 4) {
                    KMark()
                        .frame(width: 32, height: 34)
                        .frame(width: 64, height: 64)
                        .background(Circle().fill(Theme.gradient))
                        .shadow(color: Theme.green.opacity(0.45), radius: 10, y: 4)
                    Text(T("tab.tr")).font(.kurdeng(12, .medium)).foregroundStyle(Theme.green)
                }
            }
            .frame(maxWidth: .infinity)
            .offset(y: -6)
            side(.menu, "line.3.horizontal", T("tab.menu"))
        }
        .buttonStyle(Press())
        .padding(.horizontal, 14)
        .padding(.bottom, 8)
        .background(
            RoundedRectangle(cornerRadius: 34, style: .continuous)
                .fill(Theme.card)
                .overlay(RoundedRectangle(cornerRadius: 34, style: .continuous).stroke(Theme.line))
                .shadow(color: .black.opacity(0.12), radius: 16, y: 6)
                .frame(height: 70), alignment: .bottom)
        .padding(.horizontal, 24)
        .padding(.bottom, 4)
    }

    private func side(_ t: Tab, _ icon: String, _ title: String) -> some View {
        Button { select(t) } label: {
            VStack(spacing: 5) {
                Image(systemName: icon).font(.system(size: 21, weight: .medium))
                Text(title).font(.kurdeng(12, .medium))
            }
            .foregroundStyle(tab == t ? Theme.green : Theme.mute)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 4)
            .contentShape(Rectangle())
        }
    }

    private func select(_ t: Tab) {
        Haptic.tap()
        withAnimation(.easeOut(duration: 0.2)) { tab = t }
    }
}
