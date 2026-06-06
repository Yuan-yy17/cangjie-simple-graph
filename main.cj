package course::simplegraphdb

func buildMythGraph(): Graph {
    let graph = Graph()
    graph.addVertex("Chaos", "Chaos")
    graph.addVertex("Gaia", "Gaia")
    graph.addVertex("Uranus", "Uranus")
    graph.addVertex("Cronus", "Cronus")
    graph.addVertex("Rhea", "Rhea")
    graph.addVertex("Zeus", "Zeus")
    graph.addVertex("Hera", "Hera")
    graph.addVertex("Ares", "Ares")
    graph.addVertex("Athena", "Athena")
    graph.addVertex("Apollo", "Apollo")
    graph.addVertex("Artemis", "Artemis")
    graph.addVertex("Leto", "Leto")

    graph.setVertexProperty("Zeus", "domain", "sky")
    graph.setVertexProperty("Poseidon", "domain", "sea")
    graph.setVertexProperty("Ares", "domain", "war")
    graph.setVertexProperty("Athena", "domain", "wisdom")
    graph.setVertexProperty("Apollo", "domain", "sun")
    graph.setVertexProperty("Artemis", "domain", "moon")

    graph.addEdge("Gaia", "Chaos", "parent")
    graph.addEdge("Uranus", "Gaia", "parent")
    graph.addEdge("Cronus", "Gaia", "parent")
    graph.addEdge("Cronus", "Uranus", "parent")
    graph.addEdge("Rhea", "Gaia", "parent")
    graph.addEdge("Rhea", "Uranus", "parent")
    graph.addEdge("Zeus", "Cronus", "parent")
    graph.addEdge("Zeus", "Rhea", "parent")
    graph.addEdge("Hera", "Cronus", "parent")
    graph.addEdge("Hera", "Rhea", "parent")
    graph.addEdge("Ares", "Zeus", "parent")
    graph.addEdge("Ares", "Hera", "parent")
    graph.addEdge("Athena", "Zeus", "parent")
    graph.addEdge("Apollo", "Zeus", "parent")
    graph.addEdge("Apollo", "Leto", "parent")
    graph.addEdge("Artemis", "Zeus", "parent")
    graph.addEdge("Artemis", "Leto", "parent")
    graph.addEdge("Zeus", "Hera", "spouse")
    graph.addEdge("Hera", "Zeus", "spouse")

    return graph
}

main(): Int64 {
    println("==== Cangjie Dagoba Demo ====")

    let graph = buildMythGraph()
    let service = GraphService(graph)

    println("\n1. Full graph")
    service.printGraph()

    println("\n2. Dagoba style: g.v(\"Zeus\").out(\"parent\").property(\"name\").run()")
    println(formatList(graph.query().v("Zeus").out("parent").property("name").run()))

    println("\n3. Dagoba style: Zeus siblings")
    let siblings = graph.query()
        .v("Zeus")
        .asName("me")
        .out("parent")
        .inV("parent")
        .exceptName("me")
        .unique()
        .property("name")
        .run()
    println(formatList(siblings))

    println("\n4. Dagoba style: Ares grandparents")
    println(formatList(graph.query().v("Ares").parents().parents().unique().property("name").run()))

    println("\n5. Dagoba style: merge parent and grandparent")
    let ancestors = graph.query()
        .v("Ares")
        .parents()
        .asName("parent")
        .parents()
        .asName("grandparent")
        .merge(["parent", "grandparent"])
        .unique()
        .property("name")
        .run()
    println(formatList(ancestors))

    println("\n6. Dagoba style: filter and take")
    println(formatList(graph.query().v().filter("domain", "war").property("name").take(1).run()))

    println("\n7. Dagoba style: back to an alias")
    let backResult = graph.query()
        .v("Ares")
        .asName("start")
        .parents()
        .parents()
        .back("start")
        .property("name")
        .unique()
        .run()
    println(formatList(backResult))

    println("\n8. Keep original project features")
    service.showNeighbors("Zeus")
    service.showNeighborsByLabel("Zeus", "parent")
    service.showBfs("Ares")
    service.showDfs("Ares")
    service.showPath("Ares", "Chaos")
    service.save("graph.txt")

    let loaded = service.load("graph.txt")
    println("Loaded query: " + formatList(loaded.query().v("Ares").parents().property("name").run()))

    println("\n==== Demo Finished ====")
    return 0
}
