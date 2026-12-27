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
                .environment(\.layoutDirection, .rightToLeft)
        }
        .sheet(isPresented: $showAds) { AdsView().environment(\.layoutDirection, .rightToLeft) }
        .toolbar {
            ToolbarItemGroup(placement: .keyboard) {
                Spacer()
                Button("تەمام") { focused = false }.font(.kurdeng(16, .medium))
            }
        }
        .onAppear(perform: restore)
    }

    // MARK: parts

    private var header: some View {
        ZStack {
            VStack(spacing: 6) {
                LogoCoin(size: 78)
                Text("وەرگێرانا کوردی").font(.kurdeng(15, .medium)).foregroundStyle(Theme.mute)
            }
            HStack {
                Spacer()
                Button { Haptic.tap(); showWords = true } label: {
                    VStack(spacing: 4) {
                        Image(systemName: "text.book.closed")
                            .font(.system(size: 20, weight: .medium)).foregroundStyle(.white)
                            .frame(width: 50, height: 50)
                            .background(Circle().fill(Theme.gradient))
                        Text("فەرهەنگ").font(.kurdeng(13, .medium)).foregroundStyle(Theme.text)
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
                .accessibilityLabel("گوهۆڕینا زمانان")
                langButton(.to)
            }
            input
            output
        }
        .padding(10)
        .background(RoundedRectangle(cornerRadius: 26, style: .continuous).fill(Theme.card))
        .overlay(RoundedRectangle(cornerRadius: 26, style: .continuous)
            .stroke(LinearGradient(colors: [Theme.green, Theme.line, Theme.sun], startPoint: .topLeading, endPoint: .bottomTrailing), lineWidth: 1.2))
        .shadow(color: .black.opacity(0.08), radius: 18, y: 8)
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
            TextField("", text: $text, prompt: Text("ل ڤێرە بنڤیسە").foregroundColor(Theme.mute), axis: .vertical)
                .font(.kurdeng(20))
                .foregroundStyle(Theme.text)
                .lineLimit(4...9)
                .focused($focused)
                .multilineTextAlignment(.leading)
                .environment(\.layoutDirection, rtl(text, fallback: Lang.of(from).isRTL) ? .rightToLeft : .leftToRight)
                .onChange(of: text) { t in
                    if t.count > API.maxChars { text = String(t.prefix(API.maxChars)) }
                }
            HStack(spacing: 16) {
                Text(verbatim: "\(text.count) / \(API.maxChars)")
                    .font(.system(size: 12)).foregroundStyle(Theme.mute)
                    .environment(\.layoutDirection, .leftToRight)
                if text.isEmpty {
                    icon("doc.on.clipboard", "پەیستکرن") { if let s = UIPasteboard.general.string { text = s } }
                } else {
                    icon("xmark", "ژێبرن") { clear() }
                }
                Spacer()
                Button(action: go) {
                    HStack(spacing: 8) {
                        if busy { ProgressView().tint(.white) } else { KMark().frame(width: 18, height: 20) }
                        Text("وەرگێران").font(.kurdeng(16, .bold))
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
                    Text(busy ? "وەرگێران بەردەوامە..." : "وەرگێران ل ڤێرە دیار دبیت").foregroundStyle(Theme.mute)
                }
            }
            .font(.kurdeng(21, .medium))
            .lineSpacing(6)
            .multilineTextAlignment(.leading)
            .frame(maxWidth: .infinity, minHeight: 84, alignment: .topLeading)
            .environment(\.layoutDirection, outputRTL ? .rightToLeft : .leftToRight)

            if let r = result, error == nil {
                HStack(spacing: 22) {
                    if Speaker.can(r.to) { icon("speaker.wave.2", "گوهداری") { Speaker.shared.say(r.result, r.to) } }
                    icon("doc.on.doc", "کوپی بکە") {
                        UIPasteboard.general.string = r.result
                        show("هاتە کوپیکرن")
                    }
                    ShareLink(item: r.result) {
                        Image(systemName: "square.and.arrow.up").font(.system(size: 18)).foregroundStyle(Theme.mute)
                    }
                    .accessibilityLabel("پارڤەکرن")
                    icon(store.isStarred(r.id) ? "star.fill" : "star", "دلخواز بکە", store.isStarred(r.id) ? .yellow : Theme.mute) {
                        store.toggleStar(r.id)
                    }
                    Spacer()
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
        return true
    }

    private func rtl(_ s: String, fallback: Bool) -> Bool {
        for u in s.unicodeScalars where u.properties.isAlphabetic { return (0x0590...0x08FF).contains(u.value) }
        return fallback
    }

    private func go() {
        let t = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !t.isEmpty else { show("تێکستەکی بنڤیسە"); return }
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
            .overlay(Circle().stroke(Color(red: 0.25, green: 0.31, blue: 0.38), lineWidth: 2))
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
                    Text("ریکلاما تە ل ڤێرە").font(.kurdeng(16, .bold))
                    Text("کارێ خو بگەهینە هەمی بکارئینەرێن Kurdeng.").font(.kurdeng(12)).opacity(0.85)
                }
                .multilineTextAlignment(.leading)
                Spacer(minLength: 0)
                Text("زێدەتر").font(.kurdeng(13, .medium)).foregroundStyle(Theme.deep)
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
            TextField("", text: $q, prompt: Text("لێگەڕیان...").foregroundColor(Theme.mute))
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
