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
        
        public init(_ name: String, description: String, inputSchema: ToolParameter) {
            self.name = name
            self.description = description
            self.inputSchema = inputSchema
        }
        
        public init(_ name: CustomStringConvertible, description: String, inputSchema: ToolParameter) {
            self.name = name.description
            self.description = description
            self.inputSchema = inputSchema
        }
    }
    
    public init(_ tools: [Schema]) {
        self.tools = tools
    }
}
