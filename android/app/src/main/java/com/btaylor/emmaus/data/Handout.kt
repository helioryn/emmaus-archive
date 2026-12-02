package com.btaylor.emmaus.data

import java.time.LocalDate

/**
 * A printable Markdown handout for one chapter: the text, the reader's notes
 * on it, and the translation's credit line. Pure text, so it can be shared,
 * saved, or converted to PDF without the app's storage.
 */
object Handout {
    fun chapter(
        reference: String,
        translationName: String,
        credit: String,
        verses: List<Pair<Int, String>>,
        notes: Map<Int, String>,
        exportedOn: LocalDate
    ): String = buildString {
        appendLine("# $reference")
        appendLine()
        appendLine("*$translationName*")
        appendLine()
        for ((number, text) in verses) {
            appendLine("**$number** ${text.trim()}")
            appendLine()
        }
        if (notes.isNotEmpty()) {
            appendLine("## Notes")
            appendLine()
            for ((number, body) in notes.toSortedMap()) {
                appendLine("- **$number** ${body.trim().replace("\n", " ")}")
            }
            appendLine()
        }
        appendLine("---")
        appendLine()
        if (credit.isNotBlank()) appendLine("Scripture: $credit")
        append("Prepared with Emmaus on $exportedOn.")
    }
}
