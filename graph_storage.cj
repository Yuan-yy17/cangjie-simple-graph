package course::simplegraphdb

import std.collection.*
import std.fs.*

/**
 * GraphStorage saves and loads graph data using a plain text format.
 */
public class GraphStorage {
    public init() {}

    /** Save vertices and edges to a text file. */
    public func save(graph: Graph, fileName: String): Unit {
        let lines = ArrayList<String>()
        for (vertexId in graph.getVertices()) {
            var line = "V," + vertexId
            match (graph.getVertex(vertexId)) {
                case Some(vertex) =>
                    for (key in vertex.getProperties().keys()) {
                        if (key != "_id") {
                            line += "," + key + "=" + vertex.getProperties()[key]
                        }
                    }
                case None => ()
            }
            lines.add(line)
        }
        for (edge in graph.getEdges()) {
            lines.add(edge.toLine())
        }
        let content = String.join(lines.toArray(), delimiter: "\n") + "\n"
        File.writeTo(fileName, content.toArray())
    }

    /** Load graph data from a text file. */
    public func load(fileName: String): Graph {
        let graph = Graph()
        let content = String.fromUtf8(File.readFrom(fileName))
        let lines = content.split("\n", removeEmpty: true)
        for (line in lines) {
            let clean = line.trimAscii()
            if (clean.size == 0) {
                continue
            }
            let parts = clean.split(",")
            if (parts.size >= 2 && parts[0] == "V") {
                graph.addVertex(parts[1])
                for (i in 2..parts.size) {
                    let kv = parts[i].split("=", 2)
                    if (kv.size == 2) {
                        graph.setVertexProperty(parts[1], kv[0], kv[1])
                    }
                }
            } else if (parts.size >= 4 && parts[0] == "E") {
                graph.addEdge(parts[1], parts[2], parts[3])
            }
        }
        return graph
    }
}
