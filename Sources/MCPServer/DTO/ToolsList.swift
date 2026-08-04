//
//  ToolsList.swift
//  MCPServer
//
//  Created by: tomieq on 13/02/2026
//
import Foundation

public struct ToolsList: Codable {
    let tools: [Schema]

    public struct Schema: Codable {
        let name: String
        let description: String
        let inputSchema: ToolParameter
        let outputSchema: ToolParameter?

        /// Creates a tool definition. Omitting outputSchema preserves legacy MCP tool-list output.
        public init(_ name: String,
                    description: String,
                    inputSchema: ToolParameter,
                    outputSchema: ToolParameter? = nil) {
            self.name = name
            self.description = description
            self.inputSchema = inputSchema
            self.outputSchema = outputSchema
        }

        public init(_ name: CustomStringConvertible,
                    description: String,
                    inputSchema: ToolParameter,
                    outputSchema: ToolParameter? = nil) {
            self.name = name.description
            self.description = description
            self.inputSchema = inputSchema
            self.outputSchema = outputSchema
        }

        enum CodingKeys: String, CodingKey {
            case name
            case description
            case inputSchema
            case outputSchema
        }

        public func encode(to encoder: Encoder) throws {
            var container = encoder.container(keyedBy: CodingKeys.self)
            try container.encode(name, forKey: .name)
            try container.encode(description, forKey: .description)
            try container.encode(inputSchema, forKey: .inputSchema)
            try container.encodeIfPresent(outputSchema, forKey: .outputSchema)
        }

        public init(from decoder: Decoder) throws {
            let container = try decoder.container(keyedBy: CodingKeys.self)
            self.name = try container.decode(String.self, forKey: .name)
            self.description = try container.decode(String.self, forKey: .description)
            self.inputSchema = try container.decode(ToolParameter.self, forKey: .inputSchema)
            self.outputSchema = try container.decodeIfPresent(ToolParameter.self, forKey: .outputSchema)
        }
    }

    public init(_ tools: [Schema]) {
        self.tools = tools
    }
}
