package course::simplegraphdb

/**
 * GraphService wraps graph operations for demo and future UI extension.
 */
public class GraphService {
    private let graph: Graph
    private let storage = GraphStorage()

    public init(graph: Graph) {
        this.graph = graph
    }

    /** Add a vertex through service layer. */
    public func addVertex(id: String): Unit {
        if (graph.addVertex(id)) {
            println("Add vertex: " + id)
        } else {
            println("Vertex already exists: " + id)
        }
    }

    /** Add a labeled edge through service layer. */
    public func addEdge(from: String, to: String, label: String): Unit {
        if (graph.addEdge(from, to, label)) {
            println("Add edge: " + from + " -[" + label + "]-> " + to)
        } else {
            println("Edge already exists: " + from + " -[" + label + "]-> " + to)
        }
    }

    /** Show all neighbors of a vertex. */
    public func showNeighbors(id: String): Unit {
        println("Neighbors of " + id + ": " + formatList(graph.getNeighbors(id)))
    }

    /** Show neighbors filtered by label. */
    public func showNeighborsByLabel(id: String, label: String): Unit {
        println("Neighbors of " + id + " with label " + label + ": " + formatList(graph.getNeighborsByLabel(id, label)))
    }

    /** Show BFS traversal result. */
    public func showBfs(start: String): Unit {
        println("BFS from " + start + ": " + formatPath(graph.bfs(start)))
    }

    /** Show DFS traversal result. */
    public func showDfs(start: String): Unit {
        println("DFS from " + start + ": " + formatPath(graph.dfs(start)))
    }

    /** Show one reachable path. */
    public func showPath(start: String, target: String): Unit {
        println("Path " + start + " to " + target + ": " + formatPath(graph.findPath(start, target)))
    }

    /** Save graph to file. */
    public func save(fileName: String): Unit {
        storage.save(graph, fileName)
        println("Graph saved to " + fileName)
    }

    /** Load graph from file and return new graph. */
    public func load(fileName: String): Graph {
        let loaded = storage.load(fileName)
        println("Graph loaded from " + fileName)
        return loaded
    }

    /** Print full graph structure. */
    public func printGraph(): Unit {
        graph.printGraph()
    }
}
