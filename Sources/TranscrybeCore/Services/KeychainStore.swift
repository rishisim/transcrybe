import Foundation
import Security

public final class KeychainStore: @unchecked Sendable {
    private let service: String
    private let account: String

    public init(
        service: String = "com.rishisim.Transcrybe",
        account: String = "openai-api-key"
    ) {
        self.service = service
        self.account = account
    }

    public func saveAPIKey(_ apiKey: String) throws {
        let value = apiKey.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !value.isEmpty else {
            throw KeychainStoreError.emptyValue
        }

        let data = Data(value.utf8)
        SecItemDelete(baseQuery as CFDictionary)

        var query = baseQuery
        query[kSecValueData as String] = data
        query[kSecAttrAccessible as String] = kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly

        let status = SecItemAdd(query as CFDictionary, nil)
        guard status == errSecSuccess else {
            throw KeychainStoreError.osStatus(status)
        }
    }

    public func loadAPIKey() throws -> String? {
        var query = baseQuery
        query[kSecReturnData as String] = true
        query[kSecMatchLimit as String] = kSecMatchLimitOne

        var item: CFTypeRef?
        let status = SecItemCopyMatching(query as CFDictionary, &item)
        if status == errSecItemNotFound {
            return nil
        }
        guard status == errSecSuccess else {
            throw KeychainStoreError.osStatus(status)
        }
        guard let data = item as? Data else {
            throw KeychainStoreError.invalidData
        }
        return String(data: data, encoding: .utf8)
    }

    public func deleteAPIKey() throws {
        let status = SecItemDelete(baseQuery as CFDictionary)
        guard status == errSecSuccess || status == errSecItemNotFound else {
            throw KeychainStoreError.osStatus(status)
        }
    }

    private var baseQuery: [String: Any] {
        [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: account,
        ]
    }
}

public enum KeychainStoreError: LocalizedError, Sendable {
    case emptyValue
    case invalidData
    case osStatus(OSStatus)

    public var errorDescription: String? {
        switch self {
        case .emptyValue:
            "Enter an OpenAI API key before saving."
        case .invalidData:
            "The saved API key could not be decoded."
        case .osStatus(let status):
            "Keychain returned OSStatus \(status)."
        }
    }
}
