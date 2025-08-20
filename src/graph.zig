const std = @import("std");
const EdgeArray = std.ArrayList(Pair);
const Order = std.math.Order;
const Allocator = std.mem.Allocator;

const Pair = struct {
    distance: usize,
    vertex: usize,
};

pub const PriorityQueue = std.PriorityQueue(Pair, void, cmp);

fn cmp(_: void, a: Pair, b: Pair) Order {
    const dist_a = a.distance;
    const dist_b = b.distance;
    return std.math.order(dist_a, dist_b);
}

pub const Graph = struct {
    adj: []EdgeArray,
    allocator: Allocator,
    const Self = @This();

    pub fn init(allocator: Allocator, vertices: usize) !Self {
        const adj = try allocator.alloc(EdgeArray, vertices);
        for (adj) |*list| {
            list.* = EdgeArray.init(allocator);
        }
        return Self{ .adj = adj, .allocator = allocator };
    }

    pub fn deinit(self: *Self) void {
        for (self.adj) |*list| {
            list.deinit();
        }
        self.allocator.free(self.adj);
    }

    pub fn addEdge(self: *Self, u: usize, v: usize, weight: usize) !void {
        try self.*.adj[u].append(.{ .vertex = v, .distance = weight });
    }

    pub fn getDistance(self: *Self, u: usize, v: usize) usize {
        return self.*.adj[u].items[v].distance;
    }

    pub const Iterator = struct {
        list: *EdgeArray,
        count: usize,

        pub fn next(it: *Iterator) ?Pair {
            if (it.count >= it.list.items.len) return null;
            const neighbour = it.list.items[it.count];
            it.count += 1;
            return neighbour;
        }
    };

    pub fn getAllNeighbours(self: *Self, u: usize) Iterator {
        return Iterator{ .list = &self.adj[u], .count = 0 };
    }
};

test "Priority queue" {
    const allocator = std.testing.allocator;
    var pq = PriorityQueue.init(allocator, {});
    defer pq.deinit();
    // add some elements
    try pq.add(.{ .distance = 10, .vertex = 1 });
    try pq.add(.{ .distance = 3, .vertex = 2 });
    try pq.add(.{ .distance = 7, .vertex = 3 });
    //
    // First pop should be the smallest distance
    const first = pq.remove();
    try std.testing.expectEqual(@as(usize, 3), first.distance);
    try std.testing.expectEqual(@as(usize, 2), first.vertex);

    // Second pop should be next smallest
    const second = pq.remove();
    try std.testing.expectEqual(@as(usize, 7), second.distance);
    try std.testing.expectEqual(@as(usize, 3), second.vertex);

    // Last pop should be the largest
    const third = pq.remove();
    try std.testing.expectEqual(@as(usize, 10), third.distance);
    try std.testing.expectEqual(@as(usize, 1), third.vertex);

    // Priority queue should now be empty
    try std.testing.expectEqual(@as(usize, 0), pq.count());
}
