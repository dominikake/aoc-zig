const std = @import("std");

fn colorIndex(c: u8) !u8 {
    return switch (c) {
        'r' => 0,
        'o' => 1,
        'y' => 2,
        'g' => 3,
        'b' => 4,
        'v' => 5,
        else => error.InvalidColor,
    };
}

pub fn part1(input: []const u8) !?[]const u8 {
    const gpa = std.heap.page_allocator;

    var pos: u64 = 0; // index within the repeating roygbv cycle
    var total: u64 = 0;

    for (input) |c| {
        if (c == '\n' or c == '\r' or c == ' ' or c == '\t') continue;
        const target = try colorIndex(c);

        var dist: u64 = target + 6 - pos;
        dist %= 6;
        if (dist == 0) dist = 6; // next occurrence, not the current waypoint

        total += dist;
        pos = (pos + dist) % 6;
    }

    return try std.fmt.allocPrint(gpa, "{d}", .{total});
}

pub fn part2(input: []const u8) !?[]const u8 {
    const gpa = std.heap.page_allocator;

    var counts = [6]u32{ 0, 0, 0, 0, 0, 0 };
    var remaining: u64 = 0;

    for (input) |c| {
        if (c == '\n' or c == '\r' or c == ' ' or c == '\t') continue;
        counts[try colorIndex(c)] += 1;
        remaining += 1;
    }

    var pos: u64 = 0;
    var total: u64 = 0;

    while (remaining > 0) {
        var best: u8 = 0;
        var best_dist: u64 = 0;

        for (0..6) |i| {
            if (counts[i] == 0) continue;
            var dist: u64 = i + 6 - pos;
            dist %= 6;
            if (dist == 0) dist = 6;
            if (dist > best_dist) {
                best_dist = dist;
                best = @intCast(i);
            }
        }

        total += best_dist;
        counts[best] -= 1;
        pos = (pos + best_dist) % 6;
        remaining -= 1;
    }

    return try std.fmt.allocPrint(gpa, "{d}", .{total});
}

test "example obbvb" {
    const input = "obbvb";
    try std.testing.expectEqualStrings("16", (try part1(input)).?);
}

test "example roygbv" {
    const input = "roygbv";
    try std.testing.expectEqualStrings("11", (try part1(input)).?);
}

test "example vbgyor" {
    const input = "vbgyor";
    try std.testing.expectEqualStrings("30", (try part1(input)).?);
}

test "example vvvvvv" {
    const input = "vvvvvv";
    try std.testing.expectEqualStrings("35", (try part1(input)).?);
}

test "part2 example rybryb" {
    try std.testing.expectEqualStrings("32", (try part2("rybryb")).?);
}

test "part2 example vrvbvg" {
    try std.testing.expectEqualStrings("33", (try part2("vrvbvg")).?);
}

test "part2 example groovyyoyo" {
    try std.testing.expectEqualStrings("55", (try part2("groovyyoyo")).?);
}

test "part2 example roygbv repeated" {
    try std.testing.expectEqualStrings("103", (try part2("roygbvroygbvroygbv")).?);
}
