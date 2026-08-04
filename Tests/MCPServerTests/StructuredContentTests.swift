import Foundation
import XCTest
@testable import MCPServer

final class StructuredContentTests: XCTestCase {
    func testLegacyTextResultOmitsStructuredContent() throws {
        let result = ToolResult(["legacy"])
        let json = try jsonObject(result)

        XCTAssertEqual(json["content"] as? [[String: String]], [["type": "text", "text": "legacy"]])
        XCTAssertNil(json["structuredContent"])
    }

    func testStructuredResultIncludesDataAndTextFallback() throws {
        struct Payload: Encodable { let filepath: String; let truncated: Bool }
        let result = try ToolResult(structuredContent: Payload(filepath: "Source.swift", truncated: false),
                                    text: ["Read Source.swift"])
        let json = try jsonObject(result)

        let structured = try XCTUnwrap(json["structuredContent"] as? [String: Any])
        XCTAssertEqual(structured["filepath"] as? String, "Source.swift")
        XCTAssertEqual(structured["truncated"] as? Bool, false)
        XCTAssertEqual(json["content"] as? [[String: String]], [["type": "text", "text": "Read Source.swift"]])
    }

    func testOutputSchemaIsAdvertisedOnlyWhenProvided() throws {
        let input = ToolParameter(type: .object, properties: [:], required: [])
        let output = ToolParameter(type: .object,
                                   properties: ["ok": .init(type: .boolean, description: "Whether the operation succeeded.")],
                                   required: ["ok"])
        let legacy = ToolsList.Schema("legacy", description: "Legacy tool", inputSchema: input)
        let structured = ToolsList.Schema("structured", description: "Structured tool", inputSchema: input, outputSchema: output)

        XCTAssertNil(try jsonObject(legacy)["outputSchema"])
        let schema = try XCTUnwrap(try jsonObject(structured)["outputSchema"] as? [String: Any])
        XCTAssertEqual(schema["type"] as? String, "object")
        XCTAssertEqual(schema["required"] as? [String], ["ok"])
    }

    private func jsonObject<T: Encodable>(_ value: T) throws -> [String: Any] {
        try XCTUnwrap(JSONSerialization.jsonObject(with: JSONEncoder().encode(value)) as? [String: Any])
    }
}
