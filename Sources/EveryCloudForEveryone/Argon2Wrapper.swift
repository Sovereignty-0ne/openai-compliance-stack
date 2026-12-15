import Foundation

/// Deprecated compatibility alias. The implementation is Scrypt, not Argon2id.
@available(*, deprecated, message: "This is Scrypt, not Argon2id. Use ScryptWrapper.")
public typealias Argon2Wrapper = ScryptWrapper
