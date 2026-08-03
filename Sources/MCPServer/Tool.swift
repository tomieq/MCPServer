import Foundation

struct Tool: Codable {
    let name: String
    let description: String
    let parameters: [ToolParameter]
}


public struct ToolParameter: Codable {
    let type: ValueType // usually .object and empty properties
    let properties: [String: Property] // pair name and type
    let required: [String] // required property names

    public struct Property: Codable {
        let type: ValueType
        let items: ArrayType?
        let description: String
        let enumValues: [String]?
        
        public struct ArrayType: Codable {
            let type: ValueType
            
            public init(type: ValueType) {
                self.type = type
            }
        }

        enum CodingKeys: String, CodingKey {
            case type
            case items
            case description
            case enumValues = "enum"
        }
        
        public init(type: ValueType, items: ArrayType? = nil, description: String, enumValues: [String]? = nil) {
            self.type = type
            self.items = items
            self.description = description
            self.enumValues = enumValues
        }
    }
    
    public init(type: ValueType = .object, properties: [String : Property], required: [String]) {
        self.type = type
        self.properties = properties
        self.required = required
    }
}

public enum ValueType: String, Codable {
    case string
    case integer
    case number // default for Double
    case boolean
    case array
    case object
    case date
    case uuid
    case any
}
