import Foundation

/// A printable Markdown handout for one chapter: the text, the reader's notes on
/// it, and the translation's credit. Mirrors android/.../data/Handout.kt.
enum Handout {
    static func chapter(
        reference: String,
        translationName: String,
        credit: String,
        verses: [(number: Int, text: String)],
        notes: [Int: String],
        exportedOn: Date
    ) -> String {
        var out = ""
        out += "# \(reference)\n\n"
        out += "*\(translationName)*\n\n"
        for verse in verses {
            out += "**\(verse.number)** \(verse.text.trimmingCharacters(in: .whitespacesAndNewlines))\n\n"
        }
        if !notes.isEmpty {
            out += "## Notes\n\n"
            for number in notes.keys.sorted() {
                let body = (notes[number] ?? "").trimmingCharacters(in: .whitespacesAndNewlines)
                    .replacingOccurrences(of: "\n", with: " ")
                out += "- **\(number)** \(body)\n"
            }
            out += "\n"
        }
        out += "---\n\n"
        if !credit.isEmpty { out += "Scripture: \(credit)\n" }
        out += "Prepared with Emmaus on \(dayString(exportedOn))."
        return out
    }

    private static func dayString(_ date: Date) -> String {
        let f = DateFormatter()
        f.locale = Locale(identifier: "en_US_POSIX")
        f.dateFormat = "yyyy-MM-dd"
        return f.string(from: date)
    }
}
