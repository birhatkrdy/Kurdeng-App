import AVFoundation
import SwiftUI
import UIKit

struct TranslateView: View {
    @EnvironmentObject private var store: Store
    @Binding var showWords: Bool
    @AppStorage("from") private var from = "eng_Latn"
    @AppStorage("to") private var to = "badini"
    @State private var text = ""
    @State private var result: Entry?
    @State private var busy = false
    @State private var error: String?
    @State private var toast: String?
    @State private var picking: Side?
    @State private var showAds = false
    @State private var fixing = false
    @State private var job: Task<Void, Never>?
    @FocusState private var focused: Bool

    enum Side: String, Identifiable { case from, to; var id: String { rawValue } }

    var body: some View {
        ScrollView {
            VStack(spacing: 14) {
                header
                AdBox { showAds = true }
                card
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 120)
        }
        .scrollDismissesKeyboard(.interactively)
        .overlay(alignment: .top) { toastView }
        .sheet(item: $picking) { side in
            LanguagePicker(selected: side == .from ? from : to) { choose($0, side) }
                .environment(\.layoutDirection, UI.rtl ? .rightToLeft : .leftToRight)
        }
        .sheet(isPresented: $fixing) {
            if let r = result { FixView(entry: r).environment(\.layoutDirection, UI.rtl ? .rightToLeft : .leftToRight) }
        }
        .sheet(isPresented: $showAds) { AdsView().environment(\.layoutDirection, UI.rtl ? .rightToLeft : .leftToRight) }
        .toolbar {
            ToolbarItemGroup(placement: .keyboard) {
                Spacer()
                Button(T("done")) { focused = false }.font(.kurdeng(16, .medium))
            }
        }
        .onAppear(perform: restore)
    }

    // MARK: parts

    private var header: some View {
        ZStack {
            VStack(spacing: 6) {
                LogoCoin(size: 78)
                Text(T("app.sub")).font(.kurdeng(15, .medium)).foregroundStyle(Theme.mute)
            }
            HStack {
                Spacer()
                Button { Haptic.tap(); showWords = true } label: {
                    VStack(spacing: 4) {
                        Image(systemName: "text.book.closed")
                            .font(.system(size: 20, weight: .medium)).foregroundStyle(.white)
                            .frame(width: 50, height: 50)
                            .background(Circle().fill(Theme.gradient))
                        Text(T("words")).font(.kurdeng(13, .medium)).foregroundStyle(Theme.text)
                    }
                }
                .buttonStyle(Press())
            }
        }
        .padding(.top, 6)
    }

    private var card: some View {
        VStack(spacing: 10) {
            HStack(spacing: 8) {
                langButton(.from)
                Button(action: swap) {
                    Image(systemName: "arrow.left.arrow.right")
                        .font(.system(size: 15, weight: .bold)).foregroundStyle(.white)
                        .frame(width: 42, height: 42)
                        .background(Circle().fill(Theme.gradient))
                }
                .buttonStyle(Press())
                .accessibilityLabel(T("swap"))
                langButton(.to)
            }
            input
            output
        }
        .padding(10)
        .background(RoundedRectangle(cornerRadius: 26, style: .continuous).fill(Theme.card).shadow(color: .black.opacity(0.08), radius: 18, y: 8))
        .overlay(RoundedRectangle(cornerRadius: 26, style: .continuous)
            .stroke(LinearGradient(colors: [Theme.green, Theme.line, Theme.sun], startPoint: .topLeading, endPoint: .bottomTrailing), lineWidth: 1.2))
    }

    private func langButton(_ side: Side) -> some View {
        let lang = Lang.of(side == .from ? from : to)
        return Button { focused = false; picking = side } label: {
            HStack(spacing: 7) {
                FlagView(lang: lang)
                Text(lang.name).font(.kurdeng(16, .medium)).lineLimit(1).minimumScaleFactor(0.7)
                Image(systemName: "chevron.down").font(.system(size: 10, weight: .bold)).foregroundStyle(Theme.mute)
            }
            .foregroundStyle(Theme.text)
            .frame(maxWidth: .infinity, minHeight: 44)
            .background(RoundedRectangle(cornerRadius: 16, style: .continuous).fill(Theme.soft))
        }
        .buttonStyle(Press())
    }

    private var input: some View {
        VStack(spacing: 8) {
            TextField("", text: $text, prompt: Text(T("ph")).foregroundColor(Theme.mute), axis: .vertical)
                .font(.kurdeng(20))
                .foregroundStyle(Theme.text)
                .lineLimit(4...9)
                .focused($focused)
                .multilineTextAlignment(.leading)
                .environment(\.layoutDirection, rtl(text, fallback: UI.rtl) ? .rightToLeft : .leftToRight)
                .onChange(of: text) { t in
                    if t.count > API.maxChars { text = String(t.prefix(API.maxChars)) }
                    detect(t)
                }
            HStack(spacing: 16) {
                Text(verbatim: "\(text.count) / \(API.maxChars)")
                    .font(.system(size: 12)).foregroundStyle(Theme.mute)
                    .environment(\.layoutDirection, .leftToRight)
                if text.isEmpty {
                    icon("doc.on.clipboard", T("paste")) { if let s = UIPasteboard.general.string { text = s } }
                } else {
                    icon("xmark", T("clear")) { clear() }
                }
                Spacer()
                Button(action: go) {
                    HStack(spacing: 8) {
                        if busy { ProgressView().tint(.white) } else { KMark().frame(width: 18, height: 20) }
                        Text(T("tab.tr")).font(.kurdeng(16, .bold))
                    }
                    .foregroundStyle(.white)
                    .padding(.horizontal, 20).frame(height: 46)
                    .background(Capsule().fill(Theme.gradient))
                }
                .buttonStyle(Press())
                .disabled(busy)
            }
        }
        .padding(8)
    }

    private var output: some View {
        VStack(alignment: .leading, spacing: 14) {
            Group {
                if let error {
                    Text(error).foregroundStyle(.red)
                } else if let result {
                    Text(result.result).foregroundStyle(Theme.text).textSelection(.enabled)
                } else {
                    Text(busy ? T("busy") : T("out")).foregroundStyle(Theme.mute)
                }
            }
            .font(.kurdeng(21, .medium))
            .lineSpacing(6)
            .multilineTextAlignment(.leading)
            .frame(maxWidth: .infinity, minHeight: 84, alignment: .topLeading)
            .environment(\.layoutDirection, outputRTL ? .rightToLeft : .leftToRight)

            if let r = result, error == nil {
                HStack(spacing: 22) {
                    if Speaker.can(r.to) { icon("speaker.wave.2", T("listen")) { Speaker.shared.say(r.result, r.to) } }
                    icon("doc.on.doc", T("copy")) {
                        UIPasteboard.general.string = r.result
                        show(T("copied"))
                    }
                    ShareLink(item: r.result) {
                        Image(systemName: "square.and.arrow.up").font(.system(size: 18)).foregroundStyle(Theme.mute)
                    }
                    .accessibilityLabel(T("share"))
                    icon(store.isStarred(r.id) ? "star.fill" : "star", T("star"), store.isStarred(r.id) ? .yellow : Theme.mute) {
                        store.toggleStar(r.id)
                    }
                    Spacer()
                    icon("pencil", T("fix")) { fixing = true }
                }
            }
        }
        .padding(16)
        .background(RoundedRectangle(cornerRadius: 20, style: .continuous).fill(Theme.soft))
    }

    private func icon(_ name: String, _ label: String, _ color: Color = Theme.mute, _ act: @escaping () -> Void) -> some View {
        Button { Haptic.tap(); act() } label: {
            Image(systemName: name).font(.system(size: 18)).foregroundStyle(color).frame(minWidth: 26, minHeight: 32)
        }
        .buttonStyle(Press())
        .accessibilityLabel(label)
    }

    @ViewBuilder private var toastView: some View {
        if let toast {
            Text(toast).font(.kurdeng(15, .medium)).foregroundStyle(.white)
                .padding(.horizontal, 20).padding(.vertical, 10)
                .background(Capsule().fill(Theme.deep))
                .transition(.move(edge: .top).combined(with: .opacity))
        }
    }

    // MARK: actions

    private var outputRTL: Bool {
        if error == nil, let r = result { return Lang.of(r.to).isRTL }
        return UI.rtl
    }

    private func rtl(_ s: String, fallback: Bool) -> Bool {
        for u in s.unicodeScalars where u.properties.isAlphabetic { return (0x0590...0x08FF).contains(u.value) }
        return fallback
    }

    /// Typed Kurdish/Arabic letters while a Latin language is chosen, or the other way round: pick the right side.
    private func detect(_ s: String) {
        guard s.count >= 2, let u = s.unicodeScalars.first(where: { $0.properties.isAlphabetic }) else { return }
        let arabic = (0x0600...0x08FF).contains(u.value), latin = u.value < 0x0250
        let isRTL = Lang.of(from).isRTL
        if arabic && !isRTL {
            if Lang.of(to).isRTL { (from, to) = (to, from) } else { from = "badini" }
        } else if latin && isRTL {
            if Lang.of(to).id.hasSuffix("_Latn") { (from, to) = (to, from) } else { from = "eng_Latn" }
        }
    }

    private func go() {
        let t = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !t.isEmpty else { show(T("empty")); return }
        focused = false
        Haptic.tap()
        busy = true; error = nil; result = nil
        let f = from, g = to
        job?.cancel()
        job = Task {
            do {
                let out = try await API.translate(t, from: f, to: g)
                guard !Task.isCancelled else { return }
                result = store.add(Entry(source: t, result: out, from: f, to: g))
                Haptic.done()
            } catch {
                guard !Task.isCancelled else { return }
                self.error = API.message(error)
            }
            busy = false
        }
    }

    private func clear() {
        job?.cancel()
        text = ""; result = nil; error = nil; busy = false
    }

    private func swap() {
        Haptic.tap()
        job?.cancel(); busy = false
        (from, to) = (to, from)
        if let r = result { text = String(r.result.prefix(API.maxChars)) }
        result = nil; error = nil
    }

    private func choose(_ id: String, _ side: Side) {
        let old = (from, to)
        if side == .from { if id == to { to = from }; from = id } else { if id == from { from = to }; to = id }
        if old != (from, to) { job?.cancel(); busy = false; result = nil; error = nil }
    }

    private func restore() {
        if let e = store.reopen {
            from = e.from; to = e.to; text = e.source; result = e; error = nil
            store.reopen = nil
        } else if text.isEmpty, let demo = UserDefaults.standard.string(forKey: "demoText") {
            text = demo; go()   // only set by the automatic screenshot test
        }
    }

    private func show(_ s: String) {
        withAnimation { toast = s }
        Task {
            try? await Task.sleep(nanoseconds: 1_600_000_000)
            withAnimation { toast = nil }
        }
    }
}

struct LogoCoin: View {
    let size: CGFloat
    @State private var turn = false
    var body: some View {
        Image("Logo").resizable().scaledToFill()
            .frame(width: size, height: size)
            .clipShape(Circle())
            .shadow(color: .black.opacity(0.25), radius: 8, y: 5)
            .rotation3DEffect(.degrees(turn ? 0 : -180), axis: (x: 0, y: 1, z: 0), perspective: 0.5)
            .onAppear { withAnimation(.spring(response: 1.1, dampingFraction: 0.7)) { turn = true } }
            .accessibilityLabel("Kurdeng")
    }
}

struct AdBox: View {
    let open: () -> Void
    @State private var glow = false
    var body: some View {
        Button { Haptic.tap(); open() } label: {
            HStack(spacing: 12) {
                Image(systemName: "megaphone").font(.system(size: 17, weight: .medium)).foregroundStyle(Theme.sun)
                    .frame(width: 42, height: 42)
                    .background(Circle().fill(.white.opacity(0.1)))
                VStack(alignment: .leading, spacing: 3) {
                    Text(T("ad.t")).font(.kurdeng(16, .bold))
                    Text(T("ad.s")).font(.kurdeng(12)).opacity(0.85)
                }
                .multilineTextAlignment(.leading)
                Spacer(minLength: 0)
                Text(T("more")).font(.kurdeng(13, .medium)).foregroundStyle(Theme.deep)
                    .padding(.horizontal, 14).padding(.vertical, 8)
                    .background(Capsule().fill(.white))
            }
            .foregroundStyle(.white)
            .padding(12)
            .background(RoundedRectangle(cornerRadius: 22, style: .continuous)
                .fill(LinearGradient(colors: [Color(red: 0.02, green: 0.19, blue: 0.12), Theme.deep], startPoint: .leading, endPoint: .trailing)))
            .overlay(RoundedRectangle(cornerRadius: 22, style: .continuous).stroke(Theme.green.opacity(glow ? 1 : 0.3), lineWidth: 1.4))
            .shadow(color: Theme.green.opacity(glow ? 0.5 : 0), radius: 10)
        }
        .buttonStyle(Press())
        .onAppear { withAnimation(.easeInOut(duration: 2).repeatForever(autoreverses: true)) { glow = true } }
    }
}

@MainActor
final class Speaker {
    static let shared = Speaker()
    private let synth = AVSpeechSynthesizer()

    static func can(_ lang: String) -> Bool {
        guard let v = Lang.of(lang).voice else { return false }
        return AVSpeechSynthesisVoice(language: v) != nil
    }

    func say(_ text: String, _ lang: String) {
        if synth.isSpeaking { synth.stopSpeaking(at: .immediate); return }
        guard let v = Lang.of(lang).voice else { return }
        try? AVAudioSession.sharedInstance().setCategory(.playback, options: .duckOthers)
        let u = AVSpeechUtterance(string: text)
        u.voice = AVSpeechSynthesisVoice(language: v)
        synth.speak(u)
    }
}

struct LanguagePicker: View {
    let selected: String
    let pick: (String) -> Void
    @Environment(\.dismiss) private var dismiss
    @State private var q = ""

    private var list: [Lang] {
        q.isEmpty ? Lang.all : Lang.all.filter { $0.name.contains(q) || $0.own.localizedCaseInsensitiveContains(q) }
    }

    var body: some View {
        VStack(spacing: 0) {
            TextField("", text: $q, prompt: Text(T("find")).foregroundColor(Theme.mute))
                .font(.kurdeng(17)).padding(13)
                .background(RoundedRectangle(cornerRadius: 16).fill(Theme.soft))
                .padding(16)
            ScrollView {
                LazyVStack(spacing: 4) {
                    ForEach(list) { l in
                        Button { Haptic.tap(); pick(l.id); dismiss() } label: {
                            HStack(spacing: 12) {
                                FlagView(lang: l)
                                Text(l.name).font(.kurdeng(17, .medium)).foregroundStyle(Theme.text)
                                Text(l.own).font(.system(size: 13)).foregroundStyle(Theme.mute)
                                Spacer()
                                if l.id == selected { Image(systemName: "checkmark").foregroundStyle(Theme.green) }
                            }
                            .padding(.horizontal, 14).frame(height: 50)
                            .background(RoundedRectangle(cornerRadius: 14).fill(l.id == selected ? Theme.soft : .clear))
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(Press())
                    }
                }
                .padding(.horizontal, 12)
            }
        }
        .padding(.top, 8)
        .background(Theme.bg.ignoresSafeArea())
        .presentationDetents([.medium, .large])
        .presentationDragIndicator(.visible)
    }
}

/// A better translation, sent to the Kurdeng team by e-mail.
struct FixView: View {
    let entry: Entry
    @Environment(\.dismiss) private var dismiss
    @Environment(\.openURL) private var openURL
    @State private var text = ""
    @State private var note: String?

    var body: some View {
        VStack(spacing: 14) {
            Text(T("fix.t")).font(.kurdeng(20, .bold)).foregroundStyle(Theme.text).padding(.top, 28)
            Text(T("fix.s")).font(.kurdeng(14)).foregroundStyle(Theme.mute).multilineTextAlignment(.center)
            Text(entry.source).font(.kurdeng(15)).foregroundStyle(Theme.mute).lineLimit(3)
            TextField("", text: $text, axis: .vertical).lineLimit(3...6)
                .font(.kurdeng(18)).foregroundStyle(Theme.text).padding(14)
                .background(RoundedRectangle(cornerRadius: 18).fill(Theme.soft))
            if let note { Text(note).font(.kurdeng(13)).foregroundStyle(Theme.green) }
            Button(action: send) {
                Text(T("send")).font(.kurdeng(17, .bold)).foregroundStyle(.white)
                    .frame(maxWidth: .infinity, minHeight: 50).background(Capsule().fill(Theme.gradient))
            }
            .buttonStyle(Press())
            .disabled(text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            Spacer()
        }
        .padding(.horizontal, 22)
        .background(Theme.bg.ignoresSafeArea())
        .presentationDetents([.medium, .large])
        .onAppear { text = entry.result }
    }

    private func send() {
        let body = "\(entry.from) > \(entry.to)\n\n\(entry.source)\n\n- \(entry.result)\n+ \(text)"
        var c = URLComponents()
        c.scheme = "mailto"; c.path = "kurdingair@gmail.com"
        c.queryItems = [URLQueryItem(name: "subject", value: "Kurdeng correction"), URLQueryItem(name: "body", value: body)]
        guard let url = c.url else { return }
        openURL(url) { ok in
            if ok { dismiss() } else { UIPasteboard.general.string = body; note = T("nomail") }
        }
    }
}
