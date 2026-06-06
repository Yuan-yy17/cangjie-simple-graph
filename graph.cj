package course::simplegraphdb

import std.collection.*

/**
 * Graph stores vertices and directed labeled edges.
 */
public class Graph {
    private let vertices = HashMap<String, Vertex>()
    private let adjacency = HashMap<String, ArrayList<Edge>>()

    public init() {}

    /** Add a vertex if it does not already exist. */
    public func addVertex(id: String): Bool {
        if (vertices.contains(id)) {
            return false
        }
        vertices.add(id, Vertex(id))
        adjacency.add(id, ArrayList<Edge>())
        return true
    }

    /** Add a vertex with a name property. */
    public func addVertex(id: String, name: String): Bool {
        if (vertices.contains(id)) {
            return false
        }
        vertices.add(id, Vertex(id, name))
        adjacency.add(id, ArrayList<Edge>())
        return true
    }

    /** Set one vertex property. */
    public func setVertexProperty(id: String, key: String, value: String): Bool {
        if (!vertices.contains(id)) {
            return false
        }
        vertices[id].setProperty(key, value)
        return true
    }

    /** Return a vertex by id. */
    public func getVertex(id: String): Option<Vertex> {
        return vertices.get(id)
    }

    /** Remove a vertex and all edges related to it. */
    public func removeVertex(id: String): Bool {
        if (!vertices.contains(id)) {
            return false
        }
        vertices.remove(id)
        adjacency.remove(id)
        for (from in adjacency.keys()) {
            removeEdgesTo(from, id)
        }
        return true
    }

    /** Check whether a vertex exists. */
    public func hasVertex(id: String): Bool {
        return vertices.contains(id)
    }

    /** Return all vertex ids. */
    public func getVertices(): ArrayList<String> {
        let result = ArrayList<String>()
        for (id in vertices.keys()) {
            result.add(id)
        }
        return result
    }

    /** Add a directed edge, creating missing vertices automatically. */
    public func addEdge(from: String, to: String, label: String): Bool {
        if (!hasVertex(from)) {
            addVertex(from)
        }
        if (!hasVertex(to)) {
            addVertex(to)
        }
        let edges = adjacency[from]
        for (edge in edges) {
            if (edge.same(from, to, label)) {
                return false
            }
        }
        edges.add(Edge(from, to, label))
        return true
    }

    /** Remove one directed edge. */
    public func removeEdge(from: String, to: String, label: String): Bool {
        if (!adjacency.contains(from)) {
            return false
        }
        let oldEdges = adjacency[from]
        let newEdges = ArrayList<Edge>()
        var removed = false
        for (edge in oldEdges) {
            if (edge.same(from, to, label)) {
                removed = true
            } else {
                newEdges.add(edge)
            }
        }
        adjacency.add(from, newEdges)
        return removed
    }

    private func removeEdgesTo(from: String, to: String): Unit {
        let oldEdges = adjacency[from]
        let newEdges = ArrayList<Edge>()
        for (edge in oldEdges) {
            if (edge.to != to) {
                newEdges.add(edge)
            }
        }
        adjacency.add(from, newEdges)
    }

    /** Return all neighbor ids of one vertex. */
    public func getNeighbors(id: String): ArrayList<String> {
        let result = ArrayList<String>()
        if (!adjacency.contains(id)) {
            return result
        }
        for (edge in adjacency[id]) {
            result.add(edge.to)
        }
        return result
    }

    /** Return neighbor ids filtered by edge label. */
    public func getNeighborsByLabel(id: String, label: String): ArrayList<String> {
        let result = ArrayList<String>()
        if (!adjacency.contains(id)) {
            return result
        }
        for (edge in adjacency[id]) {
            if (edge.label == label) {
                result.add(edge.to)
            }
        }
        return result
    }

    /** Return outgoing neighbors, optionally filtered by label. */
    public func getOutgoing(id: String, label: String): ArrayList<String> {
        if (label == "") {
            return getNeighbors(id)
        }
        return getNeighborsByLabel(id, label)
    }

    /** Return incoming neighbors, optionally filtered by label. */
    public func getIncoming(id: String, label: String): ArrayList<String> {
        let result = ArrayList<String>()
        for (edge in getEdges()) {
            if (edge.to == id && (label == "" || edge.label == label)) {
                result.add(edge.from)
            }
        }
        return result
    }

    /** Create a Dagoba-style query from this graph. */
    public func query(): GraphQuery {
        return GraphQuery(this)
    }

    /** Breadth-first traversal from start vertex. */
    public func bfs(start: String): ArrayList<String> {
        let order = ArrayList<String>()
        if (!hasVertex(start)) {
            return order
        }
        let visited = HashMap<String, Bool>()
        let queue = ArrayList<String>()
        visited.add(start, true)
        queue.add(start)
        var head = 0
        while (head < queue.size) {
            let current = queue[head]
            head++
            order.add(current)
            for (next in getNeighbors(current)) {
                if (!visited.contains(next)) {
                    visited.add(next, true)
                    queue.add(next)
                }
            }
        }
        return order
    }

    /** Depth-first traversal from start vertex. */
    public func dfs(start: String): ArrayList<String> {
        let order = ArrayList<String>()
        let visited = HashMap<String, Bool>()
        dfsVisit(start, visited, order)
        return order
    }

    private func dfsVisit(current: String, visited: HashMap<String, Bool>, order: ArrayList<String>): Unit {
        if (!hasVertex(current) || visited.contains(current)) {
            return
        }
        visited.add(current, true)
        order.add(current)
        for (next in getNeighbors(current)) {
            dfsVisit(next, visited, order)
        }
    }

    /** Find one reachable path between two vertices by BFS. */
    public func findPath(start: String, target: String): ArrayList<String> {
        let path = ArrayList<String>()
        if (!hasVertex(start) || !hasVertex(target)) {
            return path
        }
        let visited = HashMap<String, Bool>()
        let parent = HashMap<String, String>()
        let queue = ArrayList<String>()
        visited.add(start, true)
        queue.add(start)
        var head = 0
        var found = false
        while (head < queue.size && !found) {
            let current = queue[head]
            head++
            if (current == target) {
                found = true
                break
            }
            for (next in getNeighbors(current)) {
                if (!visited.contains(next)) {
                    visited.add(next, true)
                    parent.add(next, current)
                    queue.add(next)
                }
            }
        }
        if (!visited.contains(target)) {
            return path
        }
        var current = target
        let reversed = ArrayList<String>()
        reversed.add(current)
        while (current != start) {
            current = parent[current]
            reversed.add(current)
        }
        var i = reversed.size - 1
        while (i >= 0) {
            path.add(reversed[i])
            if (i == 0) {
                break
            }
            i--
        }
        return path
    }

    /** Return all edges in the graph. */
    public func getEdges(): ArrayList<Edge> {
        let result = ArrayList<Edge>()
        for (from in adjacency.keys()) {
            for (edge in adjacency[from]) {
                result.add(edge)
            }
        }
        return result
    }

    /** Print vertices and outgoing edges. */
    public func printGraph(): Unit {
        println("Vertices: " + formatList(getVertices()))
        println("Edges:")
        for (edge in getEdges()) {
            println("  " + edge.toString())
        }
    }
}

/** Format a string list as A -> B -> C. */
public func formatPath(items: ArrayList<String>): String {
    if (items.size == 0) {
        return "(empty)"
    }
    return String.join(items.toArray(), delimiter: " -> ")
}

/** Format a string list as [A, B, C]. */
public func formatList(items: ArrayList<String>): String {
    if (items.size == 0) {
        return "[]"
    }
    return "[" + String.join(items.toArray(), delimiter: ", ") + "]"
}
