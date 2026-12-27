import Foundation

struct Lang: Identifiable, Hashable {
    let id: String      // code used by the translation API
    let name: String    // name in Badini
    let own: String     // name in the language itself
    let flag: String    // emoji, or "KU" for the drawn Kurdistan flag
    let voice: String?  // speech code, nil when iOS has no such voice

    static let all: [Lang] = [
        .init(id: "badini", name: "بادینی", own: "Badini", flag: "KU", voice: nil),
        .init(id: "kmr_Latn", name: "کرمانجی", own: "Kurmancî", flag: "KU", voice: nil),
        .init(id: "ckb_Arab", name: "سورانی", own: "سۆرانی", flag: "KU", voice: nil),
        .init(id: "eng_Latn", name: "ئینگلیزی", own: "English", flag: "🇬🇧", voice: "en-GB"),
        .init(id: "arb_Arab", name: "عەرەبی", own: "العربية", flag: "🇸🇦", voice: "ar-001"),
        .init(id: "tur_Latn", name: "ترکی", own: "Türkçe", flag: "🇹🇷", voice: "tr-TR"),
        .init(id: "pes_Arab", name: "فارسی", own: "فارسی", flag: "🇮🇷", voice: nil),
        .init(id: "deu_Latn", name: "ئەلمانی", own: "Deutsch", flag: "🇩🇪", voice: "de-DE"),
        .init(id: "fra_Latn", name: "فرەنسی", own: "Français", flag: "🇫🇷", voice: "fr-FR"),
        .init(id: "spa_Latn", name: "ئیسپانی", own: "Español", flag: "🇪🇸", voice: "es-ES"),
        .init(id: "ita_Latn", name: "ئیتالی", own: "Italiano", flag: "🇮🇹", voice: "it-IT"),
        .init(id: "nld_Latn", name: "هولەندی", own: "Nederlands", flag: "🇳🇱", voice: "nl-NL"),
        .init(id: "swe_Latn", name: "سویدی", own: "Svenska", flag: "🇸🇪", voice: "sv-SE"),
        .init(id: "nob_Latn", name: "نەرویجی", own: "Norsk", flag: "🇳🇴", voice: "nb-NO"),
        .init(id: "dan_Latn", name: "دانیمارکی", own: "Dansk", flag: "🇩🇰", voice: "da-DK"),
        .init(id: "fin_Latn", name: "فینلەندی", own: "Suomi", flag: "🇫🇮", voice: "fi-FI"),
        .init(id: "por_Latn", name: "پورتوگالی", own: "Português", flag: "🇵🇹", voice: "pt-PT"),
        .init(id: "ell_Grek", name: "یونانی", own: "Ελληνικά", flag: "🇬🇷", voice: "el-GR"),
        .init(id: "rus_Cyrl", name: "روسی", own: "Русский", flag: "🇷🇺", voice: "ru-RU"),
        .init(id: "ukr_Cyrl", name: "ئوکراینی", own: "Українська", flag: "🇺🇦", voice: "uk-UA"),
        .init(id: "pol_Latn", name: "پولەندی", own: "Polski", flag: "🇵🇱", voice: "pl-PL"),
        .init(id: "ron_Latn", name: "رومانی", own: "Română", flag: "🇷🇴", voice: "ro-RO"),
        .init(id: "hun_Latn", name: "هنگاری", own: "Magyar", flag: "🇭🇺", voice: "hu-HU"),
        .init(id: "ces_Latn", name: "چیکی", own: "Čeština", flag: "🇨🇿", voice: "cs-CZ"),
        .init(id: "bul_Cyrl", name: "بولگاری", own: "Български", flag: "🇧🇬", voice: "bg-BG"),
        .init(id: "hye_Armn", name: "ئەرمەنی", own: "Հայերեն", flag: "🇦🇲", voice: nil),
        .init(id: "kat_Geor", name: "گورجی", own: "ქართული", flag: "🇬🇪", voice: nil),
        .init(id: "azj_Latn", name: "ئازەری", own: "Azərbaycanca", flag: "🇦🇿", voice: nil),
        .init(id: "heb_Hebr", name: "عیبری", own: "עברית", flag: "🇮🇱", voice: "he-IL"),
        .init(id: "urd_Arab", name: "ئوردی", own: "اردو", flag: "🇵🇰", voice: nil),
        .init(id: "hin_Deva", name: "هندی", own: "हिन्दी", flag: "🇮🇳", voice: "hi-IN"),
        .init(id: "zho_Hans", name: "چینی", own: "中文", flag: "🇨🇳", voice: "zh-CN"),
        .init(id: "jpn_Jpan", name: "یابانی", own: "日本語", flag: "🇯🇵", voice: "ja-JP"),
        .init(id: "kor_Hang", name: "کوری", own: "한국어", flag: "🇰🇷", voice: "ko-KR"),
        .init(id: "ind_Latn", name: "ئیندونیزی", own: "Bahasa Indonesia", flag: "🇮🇩", voice: "id-ID"),
        .init(id: "vie_Latn", name: "ڤیتنامی", own: "Tiếng Việt", flag: "🇻🇳", voice: "vi-VN"),
        .init(id: "tha_Thai", name: "تایلەندی", own: "ไทย", flag: "🇹🇭", voice: "th-TH"),
    ]

    static func of(_ id: String) -> Lang { all.first { $0.id == id } ?? all[0] }

    var isRTL: Bool { id == "badini" || id.hasSuffix("_Arab") || id.hasSuffix("_Hebr") }
}
