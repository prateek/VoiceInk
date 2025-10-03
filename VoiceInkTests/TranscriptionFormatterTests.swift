import Testing
@testable import VoiceInk

struct TranscriptionFormatterTests {
    
    @Test func splitsIntoChunksByMaxSignificantSentences() async throws {
        // 10 sentences, each >= 4 words (significant)
        let sentence = "This is a significant sentence with many words."
        let input = Array(repeating: sentence, count: 10).joined(separator: " ")
        
        let formatted = TranscriptionFormatter.format(input)
        
        // Expect paragraphs separated by blank lines, with max 4 significant sentences per chunk
        let paragraphs = formatted.split(separator: "\n\n").map(String.init)
        #expect(paragraphs.count == 3) // 4 + 4 + 2 sentences
        
        // Basic sanity: each paragraph should end with a period from the joined sentences
        #expect(paragraphs.allSatisfy { $0.hasSuffix(".") })
    }
    
    @Test func trimsWhitespaceAndNewlines() async throws {
        let input = "\n  Hello world.  This is another sentence.  \n\n"
        let formatted = TranscriptionFormatter.format(input)
        #expect(!formatted.hasPrefix("\n"))
        #expect(!formatted.hasSuffix("\n"))
        #expect(formatted.contains("Hello world."))
    }
}
