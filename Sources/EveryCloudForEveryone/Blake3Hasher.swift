import Foundation

/// Deprecated compatibility alias. The implementation is SHA-256, not BLAKE3.
@available(*, deprecated, message: "This is SHA-256, not BLAKE3. Use SHA256Hasher.")
public typealias Blake3Hasher = SHA256Hasher
