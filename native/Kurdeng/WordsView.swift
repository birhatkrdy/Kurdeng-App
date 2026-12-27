import SwiftUI
import UIKit

/// Single-word dictionary: English <-> Badini, with the same word in other languages.
struct WordsView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var word = ""
    @State private var asked = ""
    @State private var askedKurdish = false
    @State private var main: String?
    @State private var others: [String: String] = [:]
    @State private var busy = false
    @State private var error: String?
    @State private var job: Task<Void, Never>?
    @FocusState private var focused: Bool

    private let extra = ["kmr_Latn", "ckb_Arab", "arb_Arab", "tur_Latn"]

    var body: some View {
        ZStack {
            Theme.bg.ignoresSafeArea()
            ScrollView {
                VStack(spacing: 26) {
                    HStack {
                        Button { dismiss() } label: {
                            Label("زڤرین", systemImage: "arrow.backward").font(.kurdeng(16, .medium)).foregroundStyle(Theme.mute)
                        }
                        .buttonStyle(Press())
                        Spacer()
                    }
                    Text("هەر پەیڤەک دەرگەهەکە\nبو جیهانەکا نوی")
                        .font(.kurdeng(27)).lineSpacing(8).multilineTextAlignment(.center).foregroundStyle(Theme.text)
                    search
                    content
                }
                .padding(20)
            }
            .scrollDismissesKeyboard(.interactively)
        }
        .onAppear {
            if let w = UserDefaults.standard.string(forKey: "demoWord"), word.isEmpty { word = w; go() }
        }
        .onDisappear { job?.cancel() }
    }

    private var search: some View {
        HStack(spacing: 8) {
            TextField("", text: $word, prompt: Text("پەیڤەکێ بنڤیسە، ئینگلیزی یان بادینی").foregroundColor(Theme.mute))
                .font(.kurdeng(16)).foregroundStyle(Theme.text)
                .focused($focused).submitLabel(.search).onSubmit(go)
                .autocorrectionDisabled().textInputAutocapitalization(.never)
                .padding(.leading, 18)
            Button(action: go) {
                Image(systemName: "magnifyingglass").font(.system(size: 17, weight: .bold)).foregroundStyle(.white)
                    .frame(width: 46, height: 46).background(Circle().fill(Theme.gradient))
            }
            .buttonStyle(Press())
            .accessibilityLabel("لێگەڕیان")
        }
        .padding(6)
        .background(Capsule().fill(Theme.card))
        .overlay(Capsule().stroke(Theme.green, lineWidth: 1.2))
    }

    @ViewBuilder private var content: some View {
        if busy {
            ProgressView().padding(.top, 30)
        } else if let error {
            Text(error).font(.kurdeng(16)).foregroundStyle(.red)
        } else if let main {
            VStack(spacing: 18) {
                Text(asked).font(.kurdeng(16)).foregroundStyle(Theme.mute)
                Text(main).font(.kurdeng(42, .bold)).foregroundStyle(Theme.green)
                    .multilineTextAlignment(.center).minimumScaleFactor(0.5).textSelection(.enabled)
                HStack(spacing: 26) {
                    Button { Haptic.tap(); UIPasteboard.general.string = main } label: { Image(systemName: "doc.on.doc") }
                        .accessibilityLabel("کوپی بکە")
                    if Speaker.can("eng_Latn") {
                        Button { Speaker.shared.say(askedKurdish ? main : asked, "eng_Latn") } label: { Image(systemName: "speaker.wave.2") }
                            .accessibilityLabel("گوهداری")
                    }
                }
                .font(.system(size: 19)).foregroundStyle(Theme.mute)
                if !others.isEmpty {
                    VStack(spacing: 0) {
                        Text("ب زمانێن دی").font(.kurdeng(15, .bold)).foregroundStyle(Theme.text)
                            .frame(maxWidth: .infinity, alignment: .leading).padding(.bottom, 8)
                        ForEach(extra.filter { others[$0] != nil }, id: \.self) { code in
                            HStack(spacing: 10) {
                                FlagView(lang: Lang.of(code))
                                Text(Lang.of(code).name).font(.kurdeng(14)).foregroundStyle(Theme.mute)
                                Spacer()
                                Text(others[code] ?? "").font(.kurdeng(17, .medium)).foregroundStyle(Theme.text)
                            }
                            .padding(.vertical, 11)
                            if code != extra.last { Divider() }
                        }
                    }
                    .padding(16)
                    .background(RoundedRectangle(cornerRadius: 20, style: .continuous).fill(Theme.soft))
                }
            }
            .transition(.opacity.combined(with: .scale(scale: 0.96)))
        }
    }

    private func go() {
        let w = word.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !w.isEmpty else { return }
        focused = false
        job?.cancel()
        let kurdish = w.unicodeScalars.contains { (0x0600...0x06FF).contains($0.value) }
        let from = kurdish ? "badini" : "eng_Latn"
        busy = true; error = nil; main = nil; others = [:]
        asked = w; askedKurdish = kurdish
        job = Task {
            do {
                let out = try await API.translate(w, from: from, to: kurdish ? "eng_Latn" : "badini")
                guard !Task.isCancelled else { return }
                busy = false
                withAnimation(.easeOut(duration: 0.35)) { main = out }
                for code in extra {
                    let t = try? await API.translate(w, from: from, to: code)
                    guard !Task.isCancelled else { return }
                    if let t { withAnimation { others[code] = t } }
                }
            } catch {
                guard !Task.isCancelled else { return }
                busy = false
                self.error = API.message(error)
            }
        }
    }
}
