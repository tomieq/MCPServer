//
//  ToolResult.swift
//  MCPServer
//
//  Created by: tomieq on 13/02/2026
//
import Foundation

public struct ToolResult: Codable {
    let content: [Content]
    let structuredContent: JSONValue?

    /// Preserves the legacy text-only MCP result behavior.
    public init(_ values: [String]) {
        self.content = values.map { Content(type: "text", text: $0) }
        self.structuredContent = nil
    }

    /// Creates an MCP result with structured content and optional text fallback content.
    public init(structuredContent: JSONValue, text: [String] = []) {
        self.content = text.map { Content(type: "text", text: $0) }
        self.structuredContent = structuredContent
    }

    /// Encodes a Codable value as MCP structured content and optional text fallback content.
    public init<T: Encodable>(structuredContent: T, text: [String] = []) throws {
        self.init(structuredContent: try JSONValue(encoding: structuredContent), text: text)
    }

    enum CodingKeys: String, CodingKey {
        case content
        case structuredContent
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(content, forKey: .content)
        try container.encodeIfPresent(structuredContent, forKey: .structuredContent)
    }

    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.content = try container.decode([Content].self, forKey: .content)
        self.structuredContent = try container.decodeIfPresent(JSONValue.self, forKey: .structuredContent)
    }

    struct Content: Codable {
        let type: String
        let text: String
    }
}
