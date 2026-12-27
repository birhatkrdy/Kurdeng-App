import Foundation

/// The Kurdeng dictionary: words with Badini meanings, alternatives, pronunciation and example sentences.
final class Lexicon {
    struct Word: Decodable { let e: String; let k: [String]; let a: [String]; let x: [Int]; let i: String }
    private struct File: Decodable { let w: [Word]; let s: [[String]] }

    struct Example: Identifiable { let id: Int; let en: String; let ku: String }
    struct Page {
        let own: String, meaning: String, kurdish: Bool, ipa: String, hint: String
        let more: [(text: String, hint: String)]
        let alts: [String]
        let examples: [Example]
        let marksEn: [String], marksKu: [String]
    }

    static let shared = Lexicon()
    private let words: [Word]
    private let lines: [[String]]
    private var en: [String: [Int]] = [:]
    private var ku: [String: [Int]] = [:]

    private init() {
        guard let u = Bundle.main.url(forResource: "words", withExtension: "json"), let d = try? Data(contentsOf: u),
              let f = try? JSONDecoder().decode(File.self, from: d) else { words = []; lines = []; return }
        words = f.w; lines = f.s
        for (i, w) in words.enumerated() {
            en[Self.head(w.e), default: []].append(i)
            for k in w.k where ku[Self.nk(k)]?.contains(i) != true { ku[Self.nk(k), default: []].append(i) }
        }
    }

    static func isKurdish(_ s: String) -> Bool { s.unicodeScalars.contains { (0x0600...0x06FF).contains($0.value) } }

    /// Spelling differences that must not stop a search.
    static func nk(_ s: String) -> String {
        var o = ""
        for c in s.lowercased().unicodeScalars {
            switch c.value {
            case 0x064A, 0x0649: o += "ی"
            case 0x0643: o += "ک"
            case 0x06B5: o += "ل"
            case 0x0695: o += "ر"
            case 0x06C6: o += "و"
            case 0x06BE: o += "ه"
            case 0x0629: o += "ە"
            case 0x200C, 0x200D, 0x0640, 0x064B...0x065F: break
            default: o.unicodeScalars.append(c.properties.isAlphabetic || ("0"..."9").contains(Character(c)) ? c : " ")
            }
        }
        return squeeze(o.replacingOccurrences(of: "وو", with: "و"))
    }
    static func ne(_ s: String) -> String {
        squeeze(String(s.lowercased().replacingOccurrences(of: "’", with: "'").map { ("a"..."z").contains($0) || $0 == "'" || $0 == "-" ? $0 : " " }))
    }
    private static func squeeze(_ s: String) -> String { s.split(separator: " ").joined(separator: " ") }
    static func base(_ e: String) -> String {
        e.replacingOccurrences(of: #"\s*\([^)]*\)"#, with: "", options: .regularExpression).trimmingCharacters(in: .whitespaces)
    }
    private static func note(_ e: String) -> String {
        guard let a = e.firstIndex(of: "("), let b = e.firstIndex(of: ")"), a < b else { return "" }
        return String(e[e.index(after: a)..<b])
    }
    static func head(_ e: String) -> String { dropTo(ne(base(e))) }
    private static func dropTo(_ s: String) -> String { s.hasPrefix("to ") ? String(s.dropFirst(3)) : s }

    private static let irregular: [String: String] = {
        let t = "went gone:go came:come saw seen:see said:say gave given:give took taken:take bought:buy sold:sell found:find lost:lose wrote written:write spoke spoken:speak ate eaten:eat drank drunk:drink slept:sleep woke woken:wake knew known:know understood:understand taught:teach ran:run sat:sit stood:stand brought:bring sent:send drove driven:drive flew flown:fly swam:swim sang sung:sing thought:think forgot forgotten:forget began begun:begin fell fallen:fall paid:pay built:build broke:break threw thrown:throw stole stolen:steal made:make felt:feel wore worn:wear grew grown:grow left:leave became:become hid:hide bit bitten:bite fought:fight met:meet heard:hear children:child men:man women:woman feet:foot teeth:tooth mice:mouse knives:knife lives:life leaves:leaf wolves:wolf wives:wife told:tell drew drawn:draw spent:spend had has:have was were is are am been:be"
        var m: [String: String] = [:], wait: [String] = []
        for p in t.split(separator: " ") {
            let b = p.split(separator: ":").map(String.init)
            wait.append(b[0])
            if b.count == 2 { wait.forEach { m[$0] = b[1] }; wait = [] }
        }
        return m
    }()

    private func enForms(_ q: String) -> [String] {
        var w = q
        for p in ["to ", "a ", "an ", "the "] where w.hasPrefix(p) { w = String(w.dropFirst(p.count)); break }
        var o = [q, w]
        if let b = Self.irregular[w] { o.append(b) }
        guard w.count > 3 else { return o }
        for (end, add) in [("ies", "y"), ("ied", "y"), ("es", ""), ("s", ""), ("ed", ""), ("ed", "e"), ("ing", ""), ("ing", "e")] where w.hasSuffix(end) && !(end == "s" && w.hasSuffix("ss")) {
            let b = String(w.dropLast(end.count))
            o.append(b + add)
            if end == "ed" || end == "ing", let l = b.last, b.dropLast().last == l { o.append(String(b.dropLast())) }
        }
        return o
    }
    private func kuForms(_ q: String) -> [String] {
        var o = [q]
        for x in ["ەکێ", "ەکا", "ەکی", "ەک", "یێن", "ێن", "یان", "ان", "یا", "یێ", "ا", "ێ", "ی", "ە"] where q.count - x.count >= 2 && q.hasSuffix(x) {
            let b = String(q.dropLast(x.count))
            o += [b, b + "ە", b + "ی"]
        }
        return o
    }

    func page(_ q: String) -> Page? {
        let k = Self.isKurdish(q)
        let hit = k ? kuForms(Self.nk(q)).lazy.compactMap { self.ku[$0] }.first : enForms(Self.ne(q)).lazy.compactMap { self.en[$0] }.first
        guard var list = hit else { return nil }
        let nq = Self.ne(q)
        func rank(_ i: Int) -> Int {
            let w = words[i]
            if k { return (w.k.contains(q) ? 0 : 20) - w.x.count }
            return (Self.ne(Self.base(w.e)) == nq ? 0 : 20) + (Self.note(w.e).isEmpty ? 0 : 10) - w.x.count
        }
        list = Array(list.sorted { rank($0) < rank($1) }.prefix(4))
        let first = words[list[0]]
        let own = k ? (first.k.first { Self.nk($0) == Self.nk(q) } ?? first.k[0]) : Self.base(first.e)
        func mean(_ i: Int) -> String { k ? Self.base(words[i].e) : words[i].k.joined(separator: "، ") }
        var alts: [String] = []
        for i in list { for a in (k ? words[i].k.filter { $0 != own } : []) + words[i].a where !alts.contains(a) { alts.append(a) } }
        var ex: [Example] = []
        for (n, i) in list.enumerated() {
            for x in words[i].x.prefix(n == 0 ? 4 : 1) where x < lines.count && !ex.contains(where: { $0.id == x }) {
                ex.append(Example(id: x, en: lines[x][0], ku: lines[x][1]))
            }
        }
        return Page(own: own, meaning: mean(list[0]), kurdish: k, ipa: first.i, hint: Self.note(first.e),
                    more: list.dropFirst().map { (mean($0), Self.note(words[$0].e)) }, alts: Array(alts.prefix(6)), examples: ex,
                    marksEn: list.map { String(Self.head(words[$0].e).split(separator: " ").first ?? "") }.filter { $0.count > 1 },
                    marksKu: list.flatMap { words[$0].k }.compactMap(Self.root))
    }

    private static func root(_ k: String) -> String? {
        let skip: Set<String> = ["کرن", "بون", "دان", "ب", "ل", "بێ", "لێ", "ژێ", "پێ"]
        guard let w = nk(k).split(separator: " ").map(String.init).first(where: { !skip.contains($0) }) else { return nil }
        return w.count > 4 ? String(w.dropLast()) : w
    }

    /// Is this word of a sentence a form of the searched word?
    static func marks(_ word: String, _ roots: [String], kurdish: Bool) -> Bool {
        let c = kurdish ? nk(word) : ne(word)
        guard !c.isEmpty else { return false }
        return roots.contains { r in
            if kurdish { return c.hasPrefix(r) || (r.count > 3 && c.contains(r)) }
            let stem = r.hasSuffix("e") || r.hasSuffix("y") ? String(r.dropLast()) : r
            return c == r || irregular[c] == r || (r.count > 2 && c.hasPrefix(stem) && c.count - r.count <= 4)
        }
    }

    func suggest(_ q: String) -> [(word: String, meaning: String)] {
        let k = Self.isKurdish(q), n = k ? Self.nk(q) : Self.dropTo(Self.ne(q)), map = k ? ku : en
        guard !n.isEmpty else { return [] }
        let keys = map.keys.filter { $0.hasPrefix(n) }.sorted { ($0.count, $0) < ($1.count, $1) }.prefix(6)
        return keys.compactMap { row($0, k) }
    }

    func near(_ q: String) -> [String] {
        let k = Self.isKurdish(q), n = Array(k ? Self.nk(q) : Self.dropTo(Self.ne(q)))
        guard n.count >= 3 else { return [] }
        let limit = n.count > 6 ? 2 : 1
        return (k ? ku : en).keys.map { ($0, Self.distance(n, Array($0), limit)) }.filter { $0.1 <= limit }
            .sorted { ($0.1, $0.0) < ($1.1, $1.0) }.prefix(4).compactMap { row($0.0, k)?.word }
    }

    private func row(_ key: String, _ k: Bool) -> (word: String, meaning: String)? {
        guard let i = (k ? ku : en)[key]?.first else { return nil }
        let w = words[i], e = Self.base(w.e)
        return k ? (w.k.first { Self.nk($0) == key } ?? w.k[0], e) : (e, w.k[0])
    }

    private static func distance(_ a: [Character], _ b: [Character], _ limit: Int) -> Int {
        if abs(a.count - b.count) > limit { return 9 }
        var p = Array(0...b.count)
        for i in 0..<a.count {
            var c = [i + 1]
            for j in 0..<b.count { c.append(min(p[j + 1] + 1, c[j] + 1, p[j] + (a[i] == b[j] ? 0 : 1))) }
            p = c
        }
        return p[b.count]
    }
}
