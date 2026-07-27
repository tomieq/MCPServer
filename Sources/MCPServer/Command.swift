import Foundation

public struct Command<ARGUMENT: Decodable>: Decodable {
    public let id: Int?
    public let method: String
    public let params: Params<ARGUMENT>?
    
    public init(id: Int?, method: String, params: Params<ARGUMENT>?) {
        self.id = id
        self.method = method
        self.params = params
    }

    public struct Params<T: Decodable>: Decodable {
        public let protocolVersion: String?
        public let name: String?
        public let arguments: T?
        
        public init(protocolVersion: String?, name: String?, arguments: T?) {
            self.protocolVersion = protocolVersion
            self.name = name
            self.arguments = arguments
        }
    }
}

struct NoArguments: Decodable {
    
}
