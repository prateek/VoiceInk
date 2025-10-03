import Foundation
import NaturalLanguage

public struct TranscriptionFormatter {
    public static func format(_ text: String) -> String {
        let TARGET_WORD_COUNT = 50
        let MAX_SIGNIFICANT_SENTENCES_PER_CHUNK = 4
        let MIN_WORDS_FOR_SIGNIFICANT_SENTENCE = 4

        var finalFormattedText = ""

        let detectedLanguage = NLLanguageRecognizer.dominantLanguage(for: text)
        let tokenizerLanguage = detectedLanguage ?? .english

        let sentenceTokenizer = NLTokenizer(unit: .sentence)
        sentenceTokenizer.string = text
        sentenceTokenizer.setLanguage(tokenizerLanguage)

        var allInputSentences: [String] = []
        sentenceTokenizer.enumerateTokens(in: text.startIndex..<text.endIndex) { sentenceRange, _ in
            let rawSentence = String(text[sentenceRange])
            let trimmed = rawSentence.trimmingCharacters(in: .whitespacesAndNewlines)
            if !trimmed.isEmpty { allInputSentences.append(trimmed) }
            return true
        }

        guard !allInputSentences.isEmpty else { return "" }

        var currentIndex = 0
        while currentIndex < allInputSentences.count {
            var tentativeSentences: [String] = []
            var currentWordCount = 0
            var significantSentenceCount = 0

            for sentenceIndex in currentIndex..<allInputSentences.count {
                let sentence = allInputSentences[sentenceIndex]

                let wordTokenizer = NLTokenizer(unit: .word)
                wordTokenizer.string = sentence
                wordTokenizer.setLanguage(tokenizerLanguage)
                var wordsInSentence = 0
                wordTokenizer.enumerateTokens(in: sentence.startIndex..<sentence.endIndex) { _, _ in
                    wordsInSentence += 1
                    return true
                }

                tentativeSentences.append(sentence)
                currentWordCount += wordsInSentence
                if wordsInSentence >= MIN_WORDS_FOR_SIGNIFICANT_SENTENCE {
                    significantSentenceCount += 1
                }

                if currentWordCount >= TARGET_WORD_COUNT { break }
            }

            var finalSentencesForChunk: [String] = []
            if significantSentenceCount > MAX_SIGNIFICANT_SENTENCES_PER_CHUNK {
                var cappedSignificantCount = 0
                for sentence in tentativeSentences {
                    finalSentencesForChunk.append(sentence)

                    let checkTokenizer = NLTokenizer(unit: .word)
                    checkTokenizer.string = sentence
                    checkTokenizer.setLanguage(tokenizerLanguage)
                    var words = 0
                    checkTokenizer.enumerateTokens(in: sentence.startIndex..<sentence.endIndex) { _, _ in
                        words += 1
                        return true
                    }
                    if words >= MIN_WORDS_FOR_SIGNIFICANT_SENTENCE {
                        cappedSignificantCount += 1
                        if cappedSignificantCount >= MAX_SIGNIFICANT_SENTENCES_PER_CHUNK { break }
                    }
                }
            } else {
                finalSentencesForChunk = tentativeSentences
            }

            if !finalSentencesForChunk.isEmpty {
                let paragraph = finalSentencesForChunk.joined(separator: " ")
                if !finalFormattedText.isEmpty { finalFormattedText += "\n\n" }
                finalFormattedText += paragraph
                currentIndex += finalSentencesForChunk.count
            } else {
                currentIndex += max(1, tentativeSentences.count)
            }
        }

        return finalFormattedText.trimmingCharacters(in: .whitespacesAndNewlines)
    }
}
