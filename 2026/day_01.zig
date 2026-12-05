const std = @import("std");

const Entry = struct {
    id: u32,
    count: u32,
};

fn lessThanCountDesc(_: void, a: Entry, b: Entry) bool {
    if (a.count != b.count) return a.count > b.count;
    return a.id < b.id;
}

fn lessThanCountAsc(_: void, a: Entry, b: Entry) bool {
    if (a.count != b.count) return a.count < b.count;
    return a.id < b.id;
}

fn collect(input: []const u8, gpa: std.mem.Allocator, list: *std.ArrayList(Entry)) !void {
    var counts = std.AutoHashMap(u32, u32).init(gpa);
    defer counts.deinit();

    var tokens = std.mem.tokenizeAny(u8, input, " \t\r\n");
    while (tokens.next()) |token| {
        const id = try std.fmt.parseInt(u32, token, 10);
        const entry = try counts.getOrPut(id);
        if (!entry.found_existing) entry.value_ptr.* = 0;
        entry.value_ptr.* += 1;
    }

    var iter = counts.iterator();
    while (iter.next()) |entry| {
        try list.append(gpa, .{ .id = entry.key_ptr.*, .count = entry.value_ptr.* });
    }
}

pub fn part1(input: []const u8) !?[]const u8 {
    const gpa = std.heap.page_allocator;

    var list = std.ArrayList(Entry).empty;
    defer list.deinit(gpa);
    try collect(input, gpa, &list);

    std.mem.sort(Entry, list.items, {}, lessThanCountDesc);

    var product: u64 = 1;
    var i: usize = 0;
    while (i < 3 and i < list.items.len) : (i += 1) {
        product *= list.items[i].id;
    }

    return try std.fmt.allocPrint(gpa, "{d}", .{product});
}

pub fn part2(input: []const u8) !?[]const u8 {
    const gpa = std.heap.page_allocator;

    var list = std.ArrayList(Entry).empty;
    defer list.deinit(gpa);
    try collect(input, gpa, &list);

    std.mem.sort(Entry, list.items, {}, lessThanCountAsc);

    var product: u64 = 1;
    var i: usize = 0;
    while (i < 3 and i < list.items.len) : (i += 1) {
        product *= list.items[i].id;
    }

    return try std.fmt.allocPrint(gpa, "{d}", .{product});
}

test "three most common IDs" {
    const input =
        \\57
        \\57
        \\55
        \\57
        \\76
        \\78
        \\57
        \\45
        \\43
        \\78
        \\43
        \\76
        \\43
        \\78
        \\57
        \\45
        \\57
        \\76
        \\43
        \\43
        \\76
    ;

    try std.testing.expectEqualStrings("186276", (try part1(input)).?);
}

test "three least common IDs" {
    const input =
        \\57
        \\57
        \\55
        \\57
        \\76
        \\78
        \\57
        \\45
        \\43
        \\78
        \\43
        \\76
        \\43
        \\78
        \\57
        \\45
        \\57
        \\76
        \\43
        \\43
        \\76
    ;

    try std.testing.expectEqualStrings("193050", (try part2(input)).?);
}
