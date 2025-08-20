const std = @import("std");
const Dijkstra = @import("graph.zig");
const Graph = Dijkstra.Graph;
const Allocator = std.mem.Allocator;
const INFINITY = std.math.maxInt(usize);
const ArrayList = std.ArrayList;

pub fn main() !void {
    var gpa = std.heap.GeneralPurposeAllocator(.{}).init;
    defer _ = gpa.deinit();

    const allocator = gpa.allocator();
    var dist = ArrayList(usize).init(allocator);
    defer dist.deinit();

    const n: usize = 9;
    const source: usize = 0;
    var pq = Dijkstra.PriorityQueue.init(allocator, {});
    defer pq.deinit();

    var graph = try Graph.init(allocator, n);

    try graph.addEdge(0, 1, 4);
    try graph.addEdge(0, 7, 8);

    try graph.addEdge(1, 0, 4);
    try graph.addEdge(1, 2, 8);
    try graph.addEdge(1, 7, 11);

    try graph.addEdge(2, 1, 8);
    try graph.addEdge(2, 3, 7);
    try graph.addEdge(2, 5, 4);
    try graph.addEdge(2, 8, 2);

    try graph.addEdge(3, 2, 7);
    try graph.addEdge(3, 4, 9);
    try graph.addEdge(3, 5, 14);

    try graph.addEdge(4, 3, 9);
    try graph.addEdge(4, 5, 10);

    try graph.addEdge(5, 2, 4);
    try graph.addEdge(5, 3, 14);
    try graph.addEdge(5, 4, 10);
    try graph.addEdge(5, 6, 2);

    try graph.addEdge(6, 5, 2);
    try graph.addEdge(6, 7, 1);
    try graph.addEdge(6, 8, 6);

    try graph.addEdge(7, 0, 8);
    try graph.addEdge(7, 1, 11);
    try graph.addEdge(7, 6, 1);
    try graph.addEdge(3, 8, 7);

    try graph.addEdge(8, 2, 2);
    try graph.addEdge(8, 6, 6);
    try graph.addEdge(8, 7, 7);

    defer graph.deinit();

    // set all the elements in dist to infinity;
    try dist.resize(n);
    for (dist.items) |*item| item.* = INFINITY;

    dist.items[source] = 0;
    try pq.add(.{ .vertex = source, .distance = 0 });

    while (pq.count() != 0) {
        const current = pq.remove();
        const u = current.vertex;
        if (current.distance > dist.items[u]) continue;
        var neighbours = graph.getAllNeighbours(u);
        while (neighbours.next()) |neighbour| {
            const v = neighbour.vertex;
            const u_v_distace = neighbour.distance;
            if (dist.items[u] + u_v_distace < dist.items[v]) {
                dist.items[v] = dist.items[u] + u_v_distace;
                try pq.add(.{ .distance = dist.items[v], .vertex = v });
            }
        }
    }

    for (dist.items, 0..) |value, i| {
        std.debug.print("vertex : {d} | Distance : {d}\n", .{ i, value });
    }
}
