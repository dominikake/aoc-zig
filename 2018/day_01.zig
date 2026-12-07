const std = @import("std");

pub fn part1(input: []const u8) !?[]const u8 {
    const gpa = std.heap.page_allocator;

    var it = std.mem.tokenizeAny(u8, input, ",\r\n\t ");
    var sum: i64 = 0;
    while (it.next()) |token| {
        sum += try std.fmt.parseInt(i64, token, 10);
    }

    return try std.fmt.allocPrint(gpa, "{d}", .{sum});
}

pub fn part2(input: []const u8) !?[]const u8 {
    const gpa = std.heap.page_allocator;

    var changes = std.ArrayList(i64).empty;
    defer changes.deinit(gpa);

    var it = std.mem.tokenizeAny(u8, input, ",\r\n\t ");
    while (it.next()) |token| {
        try changes.append(gpa, try std.fmt.parseInt(i64, token, 10));
    }

    if (changes.items.len == 0) return try std.fmt.allocPrint(gpa, "0", .{});

    var seen = std.AutoHashMap(i64, bool).init(gpa);
    defer seen.deinit();
    try seen.put(0, true);

    var frequency: i64 = 0;
    var i: usize = 0;
    var guard: usize = 0;
    const max = changes.items.len * 1_000_000;

    while (guard < max) : (guard += 1) {
        frequency += changes.items[i % changes.items.len];
        const entry = try seen.getOrPut(frequency);
        if (entry.found_existing) {
            return try std.fmt.allocPrint(gpa, "{d}", .{frequency});
        }
        i += 1;
    }

    return null;
}

const Case = struct {
    input: []const u8,
    expected: []const u8,
};

test "part1 examples" {
    const cases = [_]Case{
        .{ .input = "+1, -2, +3, +1", .expected = "3" },
        .{ .input = "+1, +1, +1", .expected = "3" },
        .{ .input = "+1, +1, -2", .expected = "0" },
        .{ .input = "-1, -2, -3", .expected = "-6" },
    };
    for (cases) |c| {
        try std.testing.expectEqualStrings(c.expected, (try part1(c.input)).?);
    }
}

test "part2 example" {
    try std.testing.expectEqualStrings("2", (try part2("+1, -2, +3, +1")).?);
}

test "part2 returns to zero immediately" {
    try std.testing.expectEqualStrings("0", (try part2("+1, -1")).?);
}
