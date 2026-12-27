import Foundation

/// Words of the interface in six languages: Badini, Sorani, English, Arabic, Turkish, Persian.
enum UI {
    static let names = ["بادینی", "سۆرانی", "English", "العربية", "Türkçe", "فارسی"]
    static var index: Int { min(max(UserDefaults.standard.integer(forKey: "ui"), 0), 5) }
    static var rtl: Bool { index != 2 && index != 4 }
    fileprivate static let table: [String: [String]] = [
        "app.sub": ["وەرگێرانا کوردی", "وەرگێڕانی کوردی", "Kurdish translation", "الترجمة الكردية", "Kürtçe çeviri", "ترجمه کردی"],
        "tab.profile": ["پروفایل", "پرۆفایل", "Profile", "الملف", "Profil", "پروفایل"],
        "tab.tr": ["وەرگێران", "وەرگێڕان", "Translate", "ترجمة", "Çeviri", "ترجمه"],
        "tab.menu": ["مینو", "مینیو", "Menu", "القائمة", "Menü", "منو"],
        "words": ["فەرهەنگ", "فەرهەنگ", "Dictionary", "القاموس", "Sözlük", "فرهنگ"],
        "ad.t": ["ریکلاما تە ل ڤێرە", "ڕیکلامی تۆ لێرە", "Your ad here", "إعلانك هنا", "Reklamınız burada", "تبلیغ شما اینجا"],
        "ad.s": ["کارێ خو بگەهینە هەمی بکارئینەرێن Kurdeng.", "کارەکەت بگەیەنە هەموو بەکارهێنەرانی Kurdeng.", "Reach every Kurdeng user.", "أوصل عملك إلى كل مستخدمي Kurdeng.", "İşinizi tüm Kurdeng kullanıcılarına ulaştırın.", "کار خود را به همه کاربران Kurdeng برسانید."],
        "more": ["زێدەتر", "زیاتر", "More", "المزيد", "Daha fazla", "بیشتر"],
        "done": ["تەمام", "تەواو", "Done", "تم", "Tamam", "تمام"],
        "swap": ["گوهۆڕینا زمانان", "گۆڕینی زمانەکان", "Swap languages", "تبديل اللغات", "Dilleri değiştir", "تعویض زبان‌ها"],
        "ph": ["ل ڤێرە بنڤیسە", "لێرە بنووسە", "Type here", "اكتب هنا", "Buraya yazın", "اینجا بنویسید"],
        "out": ["وەرگێران ل ڤێرە دیار دبیت", "وەرگێڕان لێرە دەردەکەوێت", "The translation appears here", "تظهر الترجمة هنا", "Çeviri burada görünür", "ترجمه اینجا نمایش داده می‌شود"],
        "busy": ["وەرگێران بەردەوامە...", "وەرگێڕان بەردەوامە...", "Translating...", "جارٍ الترجمة...", "Çevriliyor...", "در حال ترجمه..."],
        "paste": ["پەیستکرن", "پەیستکردن", "Paste", "لصق", "Yapıştır", "چسباندن"],
        "clear": ["ژێبرن", "سڕینەوە", "Clear", "مسح", "Temizle", "پاک کردن"],
        "listen": ["گوهداری", "گوێگرتن", "Listen", "استماع", "Dinle", "گوش دادن"],
        "copy": ["کوپی بکە", "کۆپی بکە", "Copy", "نسخ", "Kopyala", "کپی"],
        "copied": ["هاتە کوپیکرن", "کۆپی کرا", "Copied", "تم النسخ", "Kopyalandı", "کپی شد"],
        "share": ["پارڤەکرن", "هاوبەشکردن", "Share", "مشاركة", "Paylaş", "اشتراک‌گذاری"],
        "star": ["دلخواز", "دڵخواز", "Favourites", "المفضلة", "Favoriler", "علاقه‌مندی‌ها"],
        "fix": ["راستکرن", "ڕاستکردنەوە", "Correct", "تصحيح", "Düzelt", "اصلاح"],
        "fix.t": ["راستکرنا وەرگێرانێ", "ڕاستکردنەوەی وەرگێڕان", "Correct the translation", "تصحيح الترجمة", "Çeviriyi düzelt", "اصلاح ترجمه"],
        "fix.s": ["وەرگێرانا دروست بنڤیسە. ئەڤە دێ مودێلی ژیرتر کەت", "وەرگێڕانی دروست بنووسە. ئەمە مۆدێلەکە زیرەکتر دەکات", "Write the right translation. It makes the model smarter", "اكتب الترجمة الصحيحة. هذا يجعل النموذج أذكى", "Doğru çeviriyi yazın. Bu, modeli daha akıllı yapar", "ترجمه درست را بنویسید. این مدل را هوشمندتر می‌کند"],
        "send": ["هنارتن", "ناردن", "Send", "إرسال", "Gönder", "ارسال"],
        "nomail": ["ئیمەیل ل ڤی موبایلی نینە. راستکرن هاتە کوپیکرن.", "ئیمەیڵ لەم مۆبایلەدا نییە. ڕاستکردنەوەکە کۆپی کرا.", "No mail app here. The correction was copied.", "لا يوجد بريد هنا. تم نسخ التصحيح.", "Posta uygulaması yok. Düzeltme kopyalandı.", "برنامه ایمیل نیست. اصلاح کپی شد."],
        "empty": ["تێکستەکی بنڤیسە", "دەقێک بنووسە", "Type some text", "اكتب نصًا", "Bir metin yazın", "متنی بنویسید"],
        "off": ["ئینتەرنێت نینە", "ئینتەرنێت نییە", "No internet", "لا يوجد إنترنت", "İnternet yok", "اینترنت نیست"],
        "err": ["خەلەتیەک چێبوو، دیسا تاقی بکە", "هەڵەیەک ڕوویدا، دووبارە هەوڵ بدەرەوە", "Something went wrong, try again", "حدث خطأ، حاول مجددًا", "Bir hata oluştu, tekrar deneyin", "خطایی رخ داد، دوباره تلاش کنید"],
        "find": ["لێگەڕیان...", "گەڕان...", "Search...", "بحث...", "Ara...", "جستجو..."],
        "hist": ["دیروک", "مێژوو", "History", "السجل", "Geçmiş", "تاریخچه"],
        "lang": ["زمانێ ئەپێ", "زمانی ئەپ", "App language", "لغة التطبيق", "Uygulama dili", "زبان برنامه"],
        "dark": ["دوخێ تاری", "دۆخی تاریک", "Dark mode", "الوضع الداكن", "Koyu mod", "حالت تاریک"],
        "ads": ["ریکلام ل سەر Kurdeng", "ڕیکلام لەسەر Kurdeng", "Advertise on Kurdeng", "أعلن على Kurdeng", "Kurdeng'de reklam", "تبلیغ در Kurdeng"],
        "ads.t": ["ریکلامێ خو ل سەر Kurdeng بکە", "ڕیکلامی خۆت لەسەر Kurdeng بکە", "Advertise on Kurdeng", "أعلن على Kurdeng", "Kurdeng'de reklam verin", "در Kurdeng تبلیغ کنید"],
        "ads.s": ["دوکان، کومپانی یان پەیجا خو نیشا خەلکێ کوردستانێ بدە.", "دوکان، کۆمپانیا یان پەیجەکەت پیشانی خەڵکی کوردستان بدە.", "Show your shop, company or page to the people of Kurdistan.", "اعرض متجرك أو شركتك أو صفحتك لأهل كردستان.", "Dükkânınızı, şirketinizi veya sayfanızı Kürdistan halkına gösterin.", "فروشگاه، شرکت یا صفحه خود را به مردم کردستان نشان دهید."],
        "ads.b": ["ل تێلێگرامێ بنڤیسە بو مە", "لە تێلێگرام بۆمان بنووسە", "Write to us on Telegram", "راسلنا على تيليغرام", "Telegram'dan bize yazın", "در تلگرام به ما بنویسید"],
        "priv": ["سیاسەتا نهێنیێ", "سیاسەتی تایبەتمەندی", "Privacy policy", "سياسة الخصوصية", "Gizlilik politikası", "سیاست حریم خصوصی"],
        "terms": ["مەرجێن بکارئینانێ", "مەرجەکانی بەکارهێنان", "Terms of use", "شروط الاستخدام", "Kullanım koşulları", "شرایط استفاده"],
        "about": ["دەربارەی Kurdeng", "دەربارەی Kurdeng", "About Kurdeng", "حول Kurdeng", "Kurdeng hakkında", "درباره Kurdeng"],
        "none": ["هێشتا چ تشت ل ڤێرە نینە", "هێشتا هیچ لێرە نییە", "Nothing here yet", "لا شيء هنا بعد", "Henüz bir şey yok", "هنوز چیزی اینجا نیست"],
        "wipe": ["دیروک هەمی بهێتە ژێبرن؟ دلخواز دێ مینن.", "هەموو مێژوو بسڕێتەوە؟ دڵخوازەکان دەمێننەوە.", "Clear all history? Favourites stay.", "مسح كل السجل؟ ستبقى المفضلة.", "Tüm geçmiş silinsin mi? Favoriler kalır.", "همه تاریخچه پاک شود؟ علاقه‌مندی‌ها می‌مانند."],
        "no": ["نەخێر", "نەخێر", "No", "لا", "Hayır", "نه"],
        "name": ["ناڤێ خو بنڤیسە", "ناوت بنووسە", "Write your name", "اكتب اسمك", "Adınızı yazın", "نام خود را بنویسید"],
        "local": ["ناڤ، دیروک و دلخواز بتنێ ل سەر موبایلا تە دهێنە پاراستن.", "ناو، مێژوو و دڵخواز تەنها لەسەر مۆبایلەکەت دەپارێزرێن.", "Your name, history and favourites are kept only on your phone.", "يُحفظ اسمك وسجلك ومفضلتك على هاتفك فقط.", "Adınız, geçmişiniz ve favorileriniz yalnızca telefonunuzda saklanır.", "نام، تاریخچه و علاقه‌مندی‌ها فقط روی گوشی شما ذخیره می‌شود."],
        "w.line": ["هەر پەیڤەک دەرگەهەکە\nبو جیهانەکا نوی", "هەر وشەیەک دەرگایەکە\nبۆ جیهانێکی نوێ", "Every word is a door\nto a new world", "كل كلمة باب\nإلى عالم جديد", "Her kelime yeni bir dünyaya\naçılan kapıdır", "هر واژه دری است\nبه جهانی نو"],
        "w.ph": ["پەیڤەکێ بنڤیسە، ئینگلیزی یان بادینی", "وشەیەک بنووسە، ئینگلیزی یان بادینی", "Type a word, English or Badini", "اكتب كلمة، بالإنجليزية أو البادينية", "Bir kelime yazın, İngilizce veya Badinice", "واژه‌ای بنویسید، انگلیسی یا بادینی"],
        "w.back": ["زڤرین", "گەڕانەوە", "Back", "رجوع", "Geri", "بازگشت"],
        "w.alt": ["بەدیل", "هاوواتا", "Also", "مرادفات", "Eş anlamlı", "مترادف"],
        "w.more": ["نموونەیێن دی", "نموونەی تر", "More examples", "أمثلة أخرى", "Daha fazla örnek", "مثال‌های بیشتر"],
        "w.auto": ["ئەڤ پەیڤە هێشتا د فەرهەنگێ دا نینە. ئەڤە وەرگێرانا ئوتوماتیکییە.", "ئەم وشەیە هێشتا لە فەرهەنگدا نییە. ئەمە وەرگێڕانی ئۆتۆماتیکییە.", "This word is not in the dictionary yet. This is an automatic translation.", "هذه الكلمة ليست في القاموس بعد. هذه ترجمة آلية.", "Bu kelime henüz sözlükte yok. Bu otomatik bir çeviridir.", "این واژه هنوز در فرهنگ نیست. این ترجمه خودکار است."],
        "w.mean": ["تە ئەڤە دڤێت؟", "مەبەستت ئەمەیە؟", "Did you mean?", "هل تقصد؟", "Bunu mu demek istediniz?", "منظورتان این است؟"],
    ]
}

func T(_ key: String) -> String { UI.table[key]?[UI.index] ?? key }
