import Foundation
import Swifter
import Logger
import Dispatch
import MCPServer


#if os(Linux)
setvbuf(stdout, nil, _IONBF, 0)
#endif

let logger = Logger("Demo")
let mcp = MCPServer(config: MCPServerConfig(serverName: "SampleMCP", engines: [
    PetEngine()
]))

try mcp.server.start(8080, forceIPv4: true)
logger.i("Server started on port \(try mcp.server.port)")

RunLoop.main.run()
