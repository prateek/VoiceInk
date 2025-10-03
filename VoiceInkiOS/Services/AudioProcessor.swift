import Foundation
import AVFoundation
import Accelerate

class AudioProcessor {
    private let sampleRate: Double = 16000
    private let frameLength = 512
    private var audioBuffer: [Float] = []
    
    func processAudioBuffer(_ buffer: AVAudioPCMBuffer) -> [Float] {
        guard let channelData = buffer.floatChannelData else { return [] }
        
        let channelCount = Int(buffer.format.channelCount)
        let frameCount = Int(buffer.frameLength)
        
        var processedData: [Float] = []
        
        // Convert to mono if needed
        if channelCount == 2 {
            var monoData = [Float](repeating: 0, count: frameCount)
            for frame in 0..<frameCount {
                monoData[frame] = (channelData[0][frame] + channelData[1][frame]) / 2.0
            }
            processedData = monoData
        } else {
            processedData = Array(UnsafeBufferPointer(start: channelData[0], count: frameCount))
        }
        
        // Apply noise gate
        let noiseGate = applyNoiseGate(to: processedData, threshold: 0.01)
        
        // Normalize audio
        let normalized = normalizeAudio(noiseGate)
        
        return normalized
    }
    
    private func applyNoiseGate(to audio: [Float], threshold: Float) -> [Float] {
        return audio.map { abs($0) > threshold ? $0 : 0 }
    }
    
    private func normalizeAudio(_ audio: [Float]) -> [Float] {
        guard !audio.isEmpty else { return audio }
        
        var maxValue: Float = 0
        vDSP_maxv(audio, 1, &maxValue, vDSP_Length(audio.count))
        
        guard maxValue > 0 else { return audio }
        
        var normalizedAudio = [Float](repeating: 0, count: audio.count)
        var scale = 1.0 / maxValue
        vDSP_vsmul(audio, 1, &scale, &normalizedAudio, 1, vDSP_Length(audio.count))
        
        return normalizedAudio
    }
    
    func calculateRMS(from buffer: [Float]) -> Float {
        guard !buffer.isEmpty else { return 0 }
        
        var rms: Float = 0
        vDSP_rmsqv(buffer, 1, &rms, vDSP_Length(buffer.count))
        
        return rms
    }
    
    func detectSilence(in buffer: [Float], threshold: Float = 0.01, duration: TimeInterval = 1.0) -> Bool {
        let rms = calculateRMS(from: buffer)
        return rms < threshold
    }
}