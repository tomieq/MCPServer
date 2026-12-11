import Foundation
import Swifter
import Logger
import SwiftExtensions

public final class MCPServer {
    public let server: HttpServer
    private let logger = Logger(MCPServer.self)
    private let mcp: ModelContextProtocol
    
    public init(config: MCPServerConfig, server: HttpServer? = nil) {
        self.mcp = ModelContextProtocol(config: config)
        self.server = server ?? HttpServer()
        self.server.name = config.serverName
        self.server.middleware.append { [unowned self] request, header in
            logger.d("Request \(request.id) \(request.method) \(request.path) from \(request.clientIP ?? "")")
            request.onFinished { [unowned self] summary in
                logger.d("Request \(summary.requestID) finished with \(summary.responseCode) [\(summary.responseSize)] in \(String(format: "%.3f", summary.durationInSeconds)) seconds")
            }
            return nil
        }
        self.server.post["/"] = { _, _ in
                .ok(.json(MCPError(jsonrpc: "2.0", id: nil,
                                   error: .init(code: -32601, message: "Method not found")
                                  )
                ))
        }
        self.server.post["/mcp"] = { [unowned self] request, _ in
            logger.d("body: \n\(request.body.string?.prettyJSON ?? "nil")")
            let command: Command<NoArguments> = try request.body.decode()
            
            if command.method.hasPrefix("notifications/") {
                logger.d("notification: \(command.method)")
                return .accepted(nil)
            }
            
            logger.d("command: \(command.method) \(command.params?.name ?? "")")
            
            switch command.method {
            case "initialize":
                let response = mcp.initialize(id: command.id.or(0))
                logger.d("response: \(response.json ?? "nil")")
                return .ok(.json(response))
            case "notifications/initialized":
                return .accepted(nil)
            case "tools/list":
                let response = mcp.list(id: command.id.or(0))
                logger.d("response: \(response.json ?? "nil")")
                return .ok(.json(response))
            case "tools/call":
                let response = try mcp.call(id: command.id.or(0),
                                            name: command.params?.name ?? "",
                                            request: request,
                )
                logger.d(response.json ?? "nil")
                return .ok(.json(response))
            default:
                break
            }
            return .ok(.json(MCPError(jsonrpc: "2.0", id: command.id,
                                      error: .init(code: -32601, message: "Method not found"))))
        }
    }
}
