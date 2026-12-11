import Foundation

/// Finds the main colour of a garment from a small RGBA image (about 64×64).
///
/// - Transparent pixels (alpha < 128) are ignored — the background of a cut-out.
/// - For photos without cut-out, the outer 15 % on every side is ignored (mostly background).
/// - The remaining pixels are clustered with a small deterministic k-means (k = 3);
///   the centroid of the largest cluster is the result.
public enum DominantColor {
    public static let alphaThreshold: UInt8 = 128
    public static let borderFraction = 0.15
    static let clusterCount = 3
    static let maxIterations = 12

    /// - Parameters:
    ///   - rgba: straight (not premultiplied) RGBA bytes, row-major, `width * height * 4` long.
    ///   - ignoresBorder: `true` for photos without cut-out.
    /// - Returns: `nil` when no usable pixel remains.
    public static func find(rgba: [UInt8], width: Int, height: Int, ignoresBorder: Bool) -> RGBColor? {
        guard width > 0, height > 0, rgba.count >= width * height * 4 else { return nil }

        let insetX = ignoresBorder ? Int((Double(width) * borderFraction).rounded()) : 0
        let insetY = ignoresBorder ? Int((Double(height) * borderFraction).rounded()) : 0

        var samples: [SIMD3<Double>] = []
        samples.reserveCapacity(width * height)
        for y in insetY..<(height - insetY) {
            for x in insetX..<(width - insetX) {
                let i = (y * width + x) * 4
                guard rgba[i + 3] >= alphaThreshold else { continue }
                samples.append(SIMD3(Double(rgba[i]), Double(rgba[i + 1]), Double(rgba[i + 2])) / 255)
            }
        }
        guard !samples.isEmpty else { return nil }

        let centroid = largestCluster(of: samples)
        return RGBColor(red: centroid.x, green: centroid.y, blue: centroid.z)
    }

    /// k-means with fixed seeds: the samples at the 1/6, 3/6 and 5/6 brightness quantiles.
    static func largestCluster(of samples: [SIMD3<Double>]) -> SIMD3<Double> {
        let byBrightness = samples.sorted { $0.sum() < $1.sum() }
        var centroids = (0..<clusterCount).map { k in
            byBrightness[min(byBrightness.count - 1, byBrightness.count * (2 * k + 1) / (2 * clusterCount))]
        }

        var assignment = [Int](repeating: 0, count: samples.count)
        for _ in 0..<maxIterations {
            var changed = false
            for (i, sample) in samples.enumerated() {
                let nearest = centroids.indices.min { distance(sample, centroids[$0]) < distance(sample, centroids[$1]) }!
                if assignment[i] != nearest {
                    assignment[i] = nearest
                    changed = true
                }
            }

            var sums = [SIMD3<Double>](repeating: .zero, count: clusterCount)
            var counts = [Int](repeating: 0, count: clusterCount)
            for (i, sample) in samples.enumerated() {
                sums[assignment[i]] += sample
                counts[assignment[i]] += 1
            }
            for k in 0..<clusterCount where counts[k] > 0 {
                centroids[k] = sums[k] / Double(counts[k])
            }
            if !changed { break }
        }

        var counts = [Int](repeating: 0, count: clusterCount)
        for k in assignment { counts[k] += 1 }
        let largest = counts.indices.max { counts[$0] < counts[$1] }!
        return centroids[largest]
    }

    private static func distance(_ a: SIMD3<Double>, _ b: SIMD3<Double>) -> Double {
        let d = a - b
        return (d * d).sum()
    }
}
