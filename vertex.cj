package course::simplegraphdb

import std.collection.*

/**
 * Vertex represents one graph node with string properties.
 */
public class Vertex {
    public let id: String
    private let properties = HashMap<String, String>()

    public init(id: String) {
        this.id = id
        setProperty("_id", id)
    }

    public init(id: String, name: String) {
        this(id)
        setProperty("name", name)
    }

    /** Set or replace one vertex property. */
    public func setProperty(key: String, value: String): Unit {
        properties.add(key, value)
    }

    /** Read one vertex property. */
    public func getProperty(key: String): Option<String> {
        return properties.get(key)
    }

    /** Check whether the vertex has a property value. */
    public func hasProperty(key: String, value: String): Bool {
        match (properties.get(key)) {
            case Some(actual) => actual == value
            case None => false
        }
    }

    /** Return all properties for display and storage. */
    public func getProperties(): HashMap<String, String> {
        return properties
    }
}
