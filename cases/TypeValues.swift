import CryptoKit
import Foundation
import UniformTypeIdentifiers

func show(_ name: String, _ value: Any) { print("\(name): \(value)") }
func hex<Bytes: Sequence>(_ bytes: Bytes) -> String where Bytes.Element == UInt8 { bytes.map { String(format: "%02x", $0) }.joined() }

print("# types by file extension")
for name in ["txt", "TXT", "png", "jpg", "jpeg", "heic", "gif", "svg", "pdf", "json", "csv", "html", "xml", "zip", "mp3", "m4a", "wav", "mp4", "mov", "swift", "md", "rtf", "plist"] {
    let type = UTType(filenameExtension: name)
    show(name, "\(type?.identifier ?? "nil") \(type?.preferredMIMEType ?? "nil") \(type?.preferredFilenameExtension ?? "nil")")
}
let unknown = UTType(filenameExtension: "nosuchthing")
show("unknown", "\(unknown != nil) dynamic \(unknown?.isDynamic ?? false) declared \(unknown?.isDeclared ?? false)")
show("png as text", UTType(filenameExtension: "png", conformingTo: .text)?.isDynamic as Any)

print("# types by MIME type and name")
for name in ["image/png", "image/jpeg", "text/plain", "application/json", "video/mp4", "audio/mpeg"] { show(name, UTType(mimeType: name)?.identifier ?? "nil") }
for name in ["public.png", "public.nothing", "", "not a type"] { show("name \(name)", UTType(name)?.identifier ?? "nil") }
show("exported", UTType(exportedAs: "com.example.note").identifier)

print("# conformance")
let pairs: [(String, UTType, UTType)] = [
    ("png image", .png, .image), ("png data", .png, .data), ("png png", .png, .png), ("image png", .image, .png), ("json text", .json, .text),
    ("plain text text", .plainText, .text), ("utf8 plain text", .utf8PlainText, .plainText), ("html text", .html, .text), ("pdf data", .pdf, .data),
    ("pdf content", .pdf, .content), ("svg image", .svg, .image), ("movie audiovisual", .movie, .audiovisualContent), ("mp3 audio", .mp3, .audio),
    ("folder directory", .folder, .directory), ("folder data", .folder, .data), ("url data", .url, .data), ("file url url", .fileURL, .url), ("swift source", .swiftSource, .sourceCode),
]
for (name, type, other) in pairs { show(name, "conforms \(type.conforms(to: other)) subtype \(type.isSubtype(of: other)) supertype \(type.isSupertype(of: other))") }

print("# paths")
show("appending", URL(string: "file:///tmp/photo")!.appendingPathExtension(for: .jpeg).lastPathComponent)
show("appending twice", URL(string: "file:///tmp/photo.jpeg")!.appendingPathExtension(for: .jpeg).lastPathComponent)

print("# hashes")
let message = Data("hello".utf8)
show("SHA256", hex(SHA256.hash(data: message)))
show("SHA384", hex(SHA384.hash(data: message)))
show("SHA512", hex(SHA512.hash(data: message)))
show("MD5", hex(Insecure.MD5.hash(data: message)))
show("SHA1", hex(Insecure.SHA1.hash(data: message)))
show("empty", hex(SHA256.hash(data: Data())))
show("as text", SHA256.hash(data: message))
var steps = SHA256()
steps.update(data: Data("hel".utf8))
steps.update(data: Data("lo".utf8))
show("in two steps", steps.finalize() == SHA256.hash(data: message))

print("# keys")
let key = SymmetricKey(data: Data(0..<32))
show("key bits", key.bitCount)
let code = HMAC<SHA256>.authenticationCode(for: message, using: key)
show("HMAC", hex(code))
show("HMAC valid", HMAC<SHA256>.isValidAuthenticationCode(code, authenticating: message, using: key))
show("HMAC of other data", HMAC<SHA256>.isValidAuthenticationCode(code, authenticating: Data("Hello".utf8), using: key))
let derived = HKDF<SHA256>.deriveKey(inputKeyMaterial: key, salt: Data("salt".utf8), info: Data("info".utf8), outputByteCount: 16)
show("HKDF", derived.withUnsafeBytes { hex($0) })

print("# sealed boxes")
do {
    let box = try AES.GCM.seal(message, using: key, nonce: AES.GCM.Nonce(data: Data(0..<12)))
    show("AES", "\(hex(box.ciphertext)) tag \(hex(box.tag)) combined \(box.combined?.count ?? 0)")
    show("AES opened", String(decoding: try AES.GCM.open(box, using: key), as: UTF8.self))
    let other = try ChaChaPoly.seal(message, using: key, nonce: ChaChaPoly.Nonce(data: Data(0..<12)))
    show("ChaCha", "\(hex(other.ciphertext)) tag \(hex(other.tag)) combined \(other.combined.count)")
    do { _ = try AES.GCM.open(box, using: SymmetricKey(data: Data(1..<33))) } catch { show("wrong key", error) }
    do { _ = try AES.GCM.seal(message, using: SymmetricKey(data: Data(0..<5))) } catch { show("short key", error) }
    do { _ = try AES.GCM.Nonce(data: Data(0..<4)) } catch { show("short nonce", error) }
} catch { show("failed", error) }

print("# signatures")
do {
    let secret = try P256.Signing.PrivateKey(rawRepresentation: Data(1..<33))
    let signature = try secret.signature(for: message)
    show("P256 sizes", "\(secret.publicKey.rawRepresentation.count) \(secret.publicKey.x963Representation.count) \(signature.rawRepresentation.count)")
    show("P256 valid", secret.publicKey.isValidSignature(signature, for: message))
    show("P256 other data", secret.publicKey.isValidSignature(signature, for: Data("Hello".utf8)))
    let curve = try Curve25519.KeyAgreement.PrivateKey(rawRepresentation: Data(1..<33))
    show("Curve25519 public", hex(curve.publicKey.rawRepresentation))
} catch { show("failed", error) }
