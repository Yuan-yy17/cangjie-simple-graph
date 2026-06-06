package course::simplegraphdb

/**
 * Edge represents a directed labeled relation.
 */
public class Edge {
    public let from: String
    public let to: String
    public let label: String

    public init(from: String, to: String, label: String) {
        this.from = from
        this.to = to
        this.label = label
    }

    public func same(from: String, to: String, label: String): Bool {
        return this.from == from && this.to == to && this.label == label
    }

    public func toLine(): String {
        return "E," + from + "," + to + "," + label
    }

    public func toString(): String {
        return from + " -[" + label + "]-> " + to
    }
}
