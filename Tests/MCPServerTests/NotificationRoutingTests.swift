import Foundation
import XCTest
import Swifter
@testable import MCPServer

private struct DummyEngine: Engine {
    var instructions: String { "" }
    var tools: [ToolsList.Schema] { [] }
    func canHandle(_ command: String) -> Bool { false }
    func call(_ command: String, request: HttpRequest) throws -> ToolResult {
        throw NSError(domain: "dummy", code: 0)
    }
}

final class NotificationRoutingTests: XCTestCase {
    func testNotificationAndUnknownMethodStatus() throws {
        let server = MCPServer(config: MCPServerConfig(serverName: "T", engines: [DummyEngine()]))
        try server.server.start(18231, forceIPv4: true)
        defer { server.server.stop() }

        let notification = post("/mcp", #"{"jsonrpc":"2.0","method":"notifications/cancelled","params":{"requestId":"x"}}"#)
        XCTAssertEqual(notification.0, 202)

        let unknown = post("/mcp", #"{"jsonrpc":"2.0","id":2,"method":"foo/bar"}"#)
        XCTAssertEqual(unknown.0, 200)
    }

    private func post(_ path: String, _ body: String) -> (Int, String) {
        var request = URLRequest(url: URL(string: "http://127.0.0.1:18231\(path)")!)
        request.httpMethod = "POST"
        request.httpBody = body.data(using: .utf8)
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        let sem = DispatchSemaphore(value: 0)
        var status = -1
        var result = ""
        URLSession.shared.dataTask(with: request) { data, response, _ in
            status = (response as? HTTPURLResponse)?.statusCode ?? -1
            result = String(data: data ?? Data(), encoding: .utf8) ?? ""
            sem.signal()
        }.resume()
        _ = sem.wait(timeout: .now() + 5)
        return (status, result)
    }
}
