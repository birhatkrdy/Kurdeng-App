import SwiftUI
import UIKit

/// The word page: an entry is an open book, the word on one side and its meaning on the other.
struct WordsView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var word = ""
    @State private var page: Lexicon.Page?
    @State private var auto = false
    @State private var guesses: [String] = []
    @State private var all = false
    @State private var busy = false
    @State private var error: String?
    @State private var job: Task<Void, Never>?
    @FocusState private var focused: Bool

    private var idle: Bool { page == nil && !busy && error == nil }
    private var tips: [(word: String, meaning: String)] { focused ? Lexicon.shared.suggest(word) : [] }

    var body: some View {
        ZStack {
            Theme.bg.ignoresSafeArea()
            Silk()
            ScrollView {
                VStack(spacing: 22) {
                    HStack {
                        Button { dismiss() } label: {
                            Label(T("w.back"), systemImage: "arrow.backward").font(.kurdeng(16, .medium)).foregroundStyle(Theme.mute)
                        }
                        .buttonStyle(Press())
                        Spacer()
                    }
                    if idle {
                        Text(T("w.line")).font(.kurdeng(29, .light)).lineSpacing(8).multilineTextAlignment(.center)
                            .foregroundStyle(Theme.text).padding(.top, 24)
                    }
                    search
                    content
                }
                .padding(18)
                .animation(.easeOut(duration: 0.3), value: idle)
            }
            .scrollDismissesKeyboard(.interactively)
        }
        .onAppear {
            if let w = UserDefaults.standard.string(forKey: "demoWord"), word.isEmpty { open(w) }
        }
        .onDisappear { job?.cancel() }
    }

    private var search: some View {
        VStack(spacing: 6) {
            HStack(spacing: 8) {
                TextField("", text: $word, prompt: Text(T("w.ph")).foregroundColor(Theme.mute))
                    .font(.kurdeng(17)).foregroundStyle(Theme.text)
                    .focused($focused).submitLabel(.search).onSubmit { open(word) }
                    .autocorrectionDisabled().textInputAutocapitalization(.never)
                    .padding(.leading, 18)
                if !word.isEmpty {
                    Button { word = ""; reset(); focused = true } label: { Image(systemName: "xmark").foregroundStyle(Theme.mute) }
                        .accessibilityLabel(T("clear"))
                }
                Button { open(word) } label: {
                    Image(systemName: "magnifyingglass").font(.system(size: 17, weight: .bold)).foregroundStyle(.white)
                        .frame(width: 46, height: 46).background(Circle().fill(Theme.gradient))
                }
                .buttonStyle(Press())
                .accessibilityLabel(T("find"))
            }
            .padding(6)
            .background(Capsule().fill(Theme.card))
            .overlay(Capsule().stroke(Theme.green, lineWidth: 1.2))
            if !tips.isEmpty {
                VStack(spacing: 0) {
                    ForEach(tips, id: \.word) { t in
                        Button { open(t.word) } label: {
                            HStack {
                                Text(t.word).font(.kurdeng(16, .medium)).foregroundStyle(Theme.text)
                                Spacer()
                                Text(t.meaning).font(.kurdeng(14)).foregroundStyle(Theme.mute)
                            }
                            .padding(.horizontal, 18).frame(height: 44).contentShape(Rectangle())
                        }
                    }
                }
                .background(RoundedRectangle(cornerRadius: 20, style: .continuous).fill(Theme.card))
                .overlay(RoundedRectangle(cornerRadius: 20, style: .continuous).stroke(Theme.line))
            }
        }
    }

    @ViewBuilder private var content: some View {
        if busy {
            ProgressView().padding(.top, 30)
        } else if let error {
            VStack(spacing: 14) {
                Text(error).font(.kurdeng(16)).foregroundStyle(.red)
                did
            }
        } else if let page {
            book(page).transition(.scale(scale: 0.94).combined(with: .opacity))
        } else {
            WordShow().frame(height: 150)
        }
    }

    private func book(_ p: Lexicon.Page) -> some View {
        VStack(spacing: 0) {
            HStack(spacing: 0) {
                leaf(p.own, kurdish: p.kurdish, green: false, p)
                leaf(p.meaning, kurdish: !p.kurdish, green: true, p)
            }
            .frame(minHeight: 190)
            VStack(spacing: 16) {
                if auto { Text(T("w.auto")).font(.kurdeng(13)).foregroundStyle(Theme.mute).multilineTextAlignment(.center) }
                ForEach(Array(p.more.enumerated()), id: \.offset) { _, m in
                    HStack(spacing: 8) {
                        Text(m.text).font(.kurdeng(19, .medium)).foregroundStyle(Theme.green)
                        if !m.hint.isEmpty { Text(m.hint).font(.kurdeng(13)).foregroundStyle(Theme.mute) }
                    }
                }
                if !p.alts.isEmpty { chips(T("w.alt"), p.alts) }
                did
                ForEach(p.examples.prefix(all ? 20 : 2)) { e in
                    VStack(spacing: 6) {
                        Text(marked(e.en, p.marksEn, false)).frame(maxWidth: .infinity, alignment: .leading)
                            .environment(\.layoutDirection, .leftToRight)
                        Text(marked(e.ku, p.marksKu, true)).frame(maxWidth: .infinity, alignment: .leading)
                            .environment(\.layoutDirection, .rightToLeft)
                        Divider()
                    }
                    .foregroundStyle(Theme.text)
                }
                if !all && p.examples.count > 2 {
                    Button { withAnimation { all = true } } label: {
                        Label(T("w.more"), systemImage: "chevron.down").font(.kurdeng(14, .medium)).foregroundStyle(Theme.green)
                    }
                }
                HStack(spacing: 26) {
                    Button { Haptic.done(); UIPasteboard.general.string = p.own + " = " + p.meaning } label: { Image(systemName: "doc.on.doc") }
                        .accessibilityLabel(T("copy"))
                    ShareLink(item: p.own + " = " + p.meaning) { Image(systemName: "square.and.arrow.up") }
                        .accessibilityLabel(T("share"))
                }
                .font(.system(size: 18)).foregroundStyle(Theme.mute)
            }
            .padding(18)
        }
        .background(Theme.card)
        .clipShape(RoundedRectangle(cornerRadius: 26, style: .continuous))
        .overlay(RoundedRectangle(cornerRadius: 26, style: .continuous).stroke(Theme.line))
    }

    private func leaf(_ t: String, kurdish: Bool, green: Bool, _ p: Lexicon.Page) -> some View {
        VStack(spacing: 8) {
            Text(t).font(.kurdeng(t.count > 14 ? 22 : t.count > 8 ? 28 : 36, green ? .medium : .regular))
                .multilineTextAlignment(.center).minimumScaleFactor(0.5).textSelection(.enabled)
            if !kurdish && !p.ipa.isEmpty {
                Text(verbatim: "/" + p.ipa + "/").font(.system(size: 14)).opacity(0.7).environment(\.layoutDirection, .leftToRight)
            }
            if green && !p.hint.isEmpty { Text(p.hint).font(.kurdeng(13)).opacity(0.75) }
            if !kurdish && Speaker.can("eng_Latn") {
                Button { Haptic.tap(); Speaker.shared.say(t, "eng_Latn") } label: { Image(systemName: "speaker.wave.2").font(.system(size: 17)) }
                    .accessibilityLabel(T("listen")).padding(.top, 6)
            }
        }
        .foregroundStyle(green ? .white : Theme.text)
        .padding(12)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background {
            if green {
                LinearGradient(colors: [Color(red: 0.11, green: 0.62, blue: 0.39), Color(red: 0.02, green: 0.24, blue: 0.14)], startPoint: .topLeading, endPoint: .bottomTrailing)
            } else { Theme.soft }
        }
    }

    @ViewBuilder private var did: some View {
        if !guesses.isEmpty { chips(T("w.mean"), guesses) }
    }

    private func chips(_ title: String, _ list: [String]) -> some View {
        VStack(spacing: 8) {
            Text(title).font(.kurdeng(13)).foregroundStyle(Theme.mute)
            LazyVGrid(columns: [GridItem(.adaptive(minimum: 100), spacing: 8)], spacing: 8) {
                ForEach(list, id: \.self) { a in
                    Button { open(a) } label: {
                        Text(a).font(.kurdeng(15, .medium)).foregroundStyle(Theme.text).lineLimit(1).minimumScaleFactor(0.7)
                            .padding(.horizontal, 12).frame(maxWidth: .infinity, minHeight: 38)
                            .background(Capsule().stroke(Theme.line, lineWidth: 1.2))
                            .contentShape(Capsule())
                    }
                    .buttonStyle(Press())
                }
            }
        }
    }

    private func marked(_ s: String, _ roots: [String], _ kurdish: Bool) -> AttributedString {
        var out = AttributedString()
        for (n, w) in s.split(separator: " ").enumerated() {
            if n > 0 { out += AttributedString(" ") }
            var a = AttributedString(String(w))
            if Lexicon.marks(String(w), roots, kurdish: kurdish) {
                a.font = .kurdeng(16, .bold)
                a.underlineStyle = .single
                a.underlineColor = UIColor(hex: 0xF4B400)
            } else { a.font = .kurdeng(16) }
            out += a
        }
        return out
    }

    private func reset() { job?.cancel(); page = nil; error = nil; busy = false; auto = false; guesses = []; all = false }

    private func open(_ q: String) {
        let w = q.split(whereSeparator: \.isWhitespace).joined(separator: " ")
        guard !w.isEmpty else { return }
        focused = false
        reset()
        word = w
        Haptic.tap()
        if let p = Lexicon.shared.page(w) { withAnimation(.spring(response: 0.45, dampingFraction: 0.8)) { page = p }; return }
        guesses = Lexicon.shared.near(w)
        let k = Lexicon.isKurdish(w)
        busy = true
        job = Task {
            do {
                let out = try await API.translate(w, from: k ? "badini" : "eng_Latn", to: k ? "eng_Latn" : "badini")
                guard !Task.isCancelled else { return }
                busy = false; auto = true
                withAnimation { page = .init(own: w, meaning: out.trimmingCharacters(in: CharacterSet(charactersIn: " .،,؟?!")), kurdish: k, ipa: "", hint: "", more: [], alts: [], examples: [], marksEn: [], marksKu: []) }
            } catch {
                guard !Task.isCancelled else { return }
                busy = false
                self.error = API.message(error)
            }
        }
    }
}

/// Words that melt into their meaning, one after another.
struct WordShow: View {
    private let pairs = [("friend", "هەڤال"), ("dream", "خەون"), ("mountain", "چیا"), ("love", "ئەڤین"), ("book", "پەرتووک"),
                         ("hope", "هیڤی"), ("beautiful", "جوان"), ("star", "ستێر"), ("freedom", "ئازادی"), ("light", "روناهی")]
    @State private var n = 0
    var body: some View {
        let p = pairs[(n / 2) % pairs.count], kurdish = n % 2 == 1
        Text(kurdish ? p.1 : p.0)
            .font(.kurdeng(66, kurdish ? .regular : .thin))
            .foregroundStyle(kurdish ? Theme.green : Theme.text)
            .minimumScaleFactor(0.5).lineLimit(1)
            .id(n)
            .transition(.asymmetric(insertion: .modifier(active: Melt(on: true), identity: Melt(on: false)),
                                    removal: .modifier(active: Melt(on: true), identity: Melt(on: false))))
            .task {
                while !Task.isCancelled {
                    try? await Task.sleep(nanoseconds: 2_400_000_000)
                    if Task.isCancelled { return }
                    withAnimation(.easeInOut(duration: 0.9)) { n += 1 }
                }
            }
            .accessibilityHidden(true)
    }
}

private struct Melt: ViewModifier {
    let on: Bool
    func body(content: Content) -> some View {
        content.blur(radius: on ? 16 : 0).opacity(on ? 0 : 1).scaleEffect(on ? 1.08 : 1)
    }
}
