const std = @import("std");

fn ascending(_: void, a: i64, b: i64) bool {
    return a < b;
}

pub fn part1(input: []const u8) !?[]const u8 {
    const gpa = std.heap.page_allocator;

    var numbers = std.ArrayList(i64).empty;
    defer numbers.deinit(gpa);

    var it = std.mem.tokenizeAny(u8, input, " \t\r\n");
    while (it.next()) |token| {
        try numbers.append(gpa, try std.fmt.parseInt(i64, token, 10));
    }

    var left = std.ArrayList(i64).empty;
    defer left.deinit(gpa);
    var right = std.ArrayList(i64).empty;
    defer right.deinit(gpa);

    for (numbers.items, 0..) |x, i| {
        if (i % 2 == 0) {
            try left.append(gpa, x);
        } else {
            try right.append(gpa, x);
        }
    }

    std.mem.sort(i64, left.items, {}, ascending);
    std.mem.sort(i64, right.items, {}, ascending);

    var total: i64 = 0;
    for (left.items, 0..) |a, i| {
        const diff = a - right.items[i];
        total += if (diff < 0) -diff else diff;
    }

    return try std.fmt.allocPrint(gpa, "{d}", .{total});
}

pub fn part2(input: []const u8) !?[]const u8 {
    const gpa = std.heap.page_allocator;

    var numbers = std.ArrayList(i64).empty;
    defer numbers.deinit(gpa);

    var it = std.mem.tokenizeAny(u8, input, " \t\r\n");
    while (it.next()) |token| {
        try numbers.append(gpa, try std.fmt.parseInt(i64, token, 10));
    }

    var left = std.ArrayList(i64).empty;
    defer left.deinit(gpa);
    var counts = std.AutoHashMap(i64, usize).init(gpa);
    defer counts.deinit();

    for (numbers.items, 0..) |x, i| {
        if (i % 2 == 0) {
            try left.append(gpa, x);
        } else {
            const entry = try counts.getOrPut(x);
            if (!entry.found_existing) entry.value_ptr.* = 0;
            entry.value_ptr.* += 1;
        }
    }

    var total: i64 = 0;
    for (left.items) |x| {
        if (counts.get(x)) |count| {
            total += x * @as(i64, @intCast(count));
        }
    }

    return try std.fmt.allocPrint(gpa, "{d}", .{total});
}

test "examples" {
    const input =
        \\3   4
        \\4   3
        \\2   5
        \\1   3
        \\3   9
        \\3   3
    ;
    try std.testing.expectEqualStrings("11", (try part1(input)).?);
    try std.testing.expectEqualStrings("31", (try part2(input)).?);
}
