package course::simplegraphdb

import std.collection.*

/**
 * QueryItem is the Cangjie version of Dagoba's gremlin.
 */
public class QueryItem {
    public let vertexId: String
    public let result: String
    public let marks: HashMap<String, String>

    public init(vertexId: String) {
        this.vertexId = vertexId
        this.result = vertexId
        this.marks = HashMap<String, String>()
    }

    public init(vertexId: String, result: String, marks: HashMap<String, String>) {
        this.vertexId = vertexId
        this.result = result
        this.marks = marks
    }

    /** Clone item and move it to another vertex. */
    public func moveTo(nextId: String): QueryItem {
        return QueryItem(nextId, nextId, cloneMarks())
    }

    /** Clone item and replace its result value. */
    public func withResult(value: String): QueryItem {
        return QueryItem(vertexId, value, cloneMarks())
    }

    /** Store one alias on the current item. */
    public func mark(name: String): QueryItem {
        let copied = cloneMarks()
        copied.add(name, vertexId)
        return QueryItem(vertexId, result, copied)
    }

    private func cloneMarks(): HashMap<String, String> {
        let copied = HashMap<String, String>()
        for (key in marks.keys()) {
            copied.add(key, marks[key])
        }
        return copied
    }
}

/**
 * GraphQuery implements the Dagoba-style chained query API.
 */
public class GraphQuery {
    private let graph: Graph
    private var items = ArrayList<QueryItem>()

    public init(graph: Graph) {
        this.graph = graph
    }

    private init(graph: Graph, items: ArrayList<QueryItem>) {
        this.graph = graph
        this.items = items
    }

    /** Start query from all vertices. Equivalent to Dagoba g.v(). */
    public func v(): GraphQuery {
        let next = ArrayList<QueryItem>()
        for (id in graph.getVertices()) {
            next.add(QueryItem(id))
        }
        return GraphQuery(graph, next)
    }

    /** Start query from one vertex id. Equivalent to Dagoba g.v(id). */
    public func v(id: String): GraphQuery {
        let next = ArrayList<QueryItem>()
        if (graph.hasVertex(id)) {
            next.add(QueryItem(id))
        }
        return GraphQuery(graph, next)
    }

    /** Traverse outgoing edges without label filtering. */
    public func out(): GraphQuery {
        return out("")
    }

    /** Traverse outgoing edges with optional label filtering. */
    public func out(label: String): GraphQuery {
        let next = ArrayList<QueryItem>()
        for (item in items) {
            for (id in graph.getOutgoing(item.vertexId, label)) {
                next.add(item.moveTo(id))
            }
        }
        return GraphQuery(graph, next)
    }

    /** Traverse incoming edges without label filtering. */
    public func inV(): GraphQuery {
        return inV("")
    }

    /** Traverse incoming edges with optional label filtering. */
    public func inV(label: String): GraphQuery {
        let next = ArrayList<QueryItem>()
        for (item in items) {
            for (id in graph.getIncoming(item.vertexId, label)) {
                next.add(item.moveTo(id))
            }
        }
        return GraphQuery(graph, next)
    }

    /** Alias for family-style graphs where outgoing parent edges point to parents. */
    public func parents(): GraphQuery {
        return out("parent")
    }

    /** Alias for family-style graphs where incoming parent edges point to children. */
    public func children(): GraphQuery {
        return inV("parent")
    }

    /** Keep only the first visit of each vertex. */
    public func unique(): GraphQuery {
        let seen = HashMap<String, Bool>()
        let next = ArrayList<QueryItem>()
        for (item in items) {
            if (!seen.contains(item.vertexId)) {
                seen.add(item.vertexId, true)
                next.add(item)
            }
        }
        return GraphQuery(graph, next)
    }

    /** Filter vertices by one string property. */
    public func filter(key: String, value: String): GraphQuery {
        let next = ArrayList<QueryItem>()
        for (item in items) {
            match (graph.getVertex(item.vertexId)) {
                case Some(vertex) =>
                    if (vertex.hasProperty(key, value)) {
                        next.add(item)
                    }
                case None => ()
            }
        }
        return GraphQuery(graph, next)
    }

    /** Extract one property as the result value. */
    public func property(key: String): GraphQuery {
        let next = ArrayList<QueryItem>()
        for (item in items) {
            match (graph.getVertex(item.vertexId)) {
                case Some(vertex) =>
                    match (vertex.getProperty(key)) {
                        case Some(value) => next.add(item.withResult(value))
                        case None => ()
                    }
                case None => ()
            }
        }
        return GraphQuery(graph, next)
    }

    /** Take the first count results. */
    public func take(count: Int64): GraphQuery {
        let next = ArrayList<QueryItem>()
        var i = 0
        for (item in items) {
            if (i >= count) {
                break
            }
            next.add(item)
            i++
        }
        return GraphQuery(graph, next)
    }

    /** Mark the current vertex with an alias name. */
    public func asName(name: String): GraphQuery {
        let next = ArrayList<QueryItem>()
        for (item in items) {
            next.add(item.mark(name))
        }
        return GraphQuery(graph, next)
    }

    /** Merge several aliases into the result stream. */
    public func merge(names: Array<String>): GraphQuery {
        let next = ArrayList<QueryItem>()
        for (item in items) {
            for (name in names) {
                if (item.marks.contains(name)) {
                    next.add(item.moveTo(item.marks[name]))
                }
            }
        }
        return GraphQuery(graph, next)
    }

    /** Drop items whose current vertex equals a named alias. */
    public func exceptName(name: String): GraphQuery {
        let next = ArrayList<QueryItem>()
        for (item in items) {
            if (!item.marks.contains(name) || item.vertexId != item.marks[name]) {
                next.add(item)
            }
        }
        return GraphQuery(graph, next)
    }

    /** Jump back to a named alias. */
    public func back(name: String): GraphQuery {
        let next = ArrayList<QueryItem>()
        for (item in items) {
            if (item.marks.contains(name)) {
                next.add(item.moveTo(item.marks[name]))
            }
        }
        return GraphQuery(graph, next)
    }

    /** Return current vertex ids. */
    public func run(): ArrayList<String> {
        let result = ArrayList<String>()
        for (item in items) {
            result.add(item.result)
        }
        return result
    }

    /** Return full vertices for callers that need properties. */
    public func runVertices(): ArrayList<Vertex> {
        let result = ArrayList<Vertex>()
        for (item in items) {
            match (graph.getVertex(item.vertexId)) {
                case Some(vertex) => result.add(vertex)
                case None => ()
            }
        }
        return result
    }
}
