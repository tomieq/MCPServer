//
//  MCPServerConfig.swift
//  MCPServer
// 
//  Created by: tomieq on 27/07/2026
//

public struct MCPServerConfig {
    let serverName: String
    let engines: [Engine]
    
    public init(serverName: String, engines: [Engine]) {
        self.serverName = serverName
        self.engines = engines
    }
}

