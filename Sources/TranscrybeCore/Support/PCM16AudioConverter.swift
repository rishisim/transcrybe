import AudioToolbox
import CoreMedia
import Foundation

public enum PCM16AudioConverter {
    public static func makePCM16Data(from sampleBuffer: CMSampleBuffer) -> Data? {
        guard CMSampleBufferDataIsReady(sampleBuffer),
              let formatDescription = CMSampleBufferGetFormatDescription(sampleBuffer),
              let streamDescription = CMAudioFormatDescriptionGetStreamBasicDescription(formatDescription)
        else {
            return nil
        }

        var audioBufferList = AudioBufferList()
        var blockBuffer: CMBlockBuffer?
        let status = CMSampleBufferGetAudioBufferListWithRetainedBlockBuffer(
            sampleBuffer,
            bufferListSizeNeededOut: nil,
            bufferListOut: &audioBufferList,
            bufferListSize: MemoryLayout<AudioBufferList>.size,
            blockBufferAllocator: kCFAllocatorDefault,
            blockBufferMemoryAllocator: kCFAllocatorDefault,
            flags: 0,
            blockBufferOut: &blockBuffer
        )

        guard status == noErr,
              audioBufferList.mNumberBuffers > 0,
              let rawPointer = audioBufferList.mBuffers.mData
        else {
            return nil
        }

        let audioBuffer = audioBufferList.mBuffers
        let rawData = Data(bytes: rawPointer, count: Int(audioBuffer.mDataByteSize))
        return convert(rawData, format: streamDescription.pointee)
    }

    public static func convert(_ rawData: Data, format: AudioStreamBasicDescription) -> Data? {
        guard format.mFormatID == kAudioFormatLinearPCM else {
            return nil
        }

        let flags = format.mFormatFlags
        let isFloat = (flags & kAudioFormatFlagIsFloat) != 0
        let isSignedInteger = (flags & kAudioFormatFlagIsSignedInteger) != 0
        let bits = format.mBitsPerChannel

        if isSignedInteger, bits == 16 {
            return rawData
        }

        if isFloat, bits == 32 {
            return rawData.withUnsafeBytes { buffer in
                let samples = buffer.bindMemory(to: Float32.self)
                var output = Data(capacity: samples.count * MemoryLayout<Int16>.size)
                for sample in samples {
                    let clamped = min(1.0, max(-1.0, sample))
                    var value = Int16((clamped * Float(Int16.max)).rounded()).littleEndian
                    withUnsafeBytes(of: &value) { output.append(contentsOf: $0) }
                }
                return output
            }
        }

        return nil
    }
}
