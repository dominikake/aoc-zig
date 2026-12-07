const std = @import("std");

fn collectBlockSums(input: []const u8, gpa: std.mem.Allocator, out: *std.ArrayList(i64)) !void {
    var current: i64 = 0;

    var it = std.mem.splitScalar(u8, input, '\n');
    while (it.next()) |raw| {
        const line = std.mem.trim(u8, raw, " \r");
        if (line.len == 0) {
            try out.append(gpa, current);
            current = 0;
        } else {
            current += try std.fmt.parseInt(i64, line, 10);
        }
    }
    try out.append(gpa, current);
}

fn descending(_: void, a: i64, b: i64) bool {
    return a > b;
}

pub fn part1(input: []const u8) !?[]const u8 {
    const gpa = std.heap.page_allocator;

    var sums = std.ArrayList(i64).empty;
    defer sums.deinit(gpa);
    try collectBlockSums(input, gpa, &sums);

    var best: i64 = 0;
    for (sums.items) |sum| {
        if (sum > best) best = sum;
    }

    return try std.fmt.allocPrint(gpa, "{d}", .{best});
}

pub fn part2(input: []const u8) !?[]const u8 {
    const gpa = std.heap.page_allocator;

    var sums = std.ArrayList(i64).empty;
    defer sums.deinit(gpa);
    try collectBlockSums(input, gpa, &sums);

    std.mem.sort(i64, sums.items, {}, descending);

    var total: i64 = 0;
    var i: usize = 0;
    while (i < 3 and i < sums.items.len) : (i += 1) {
        total += sums.items[i];
    }

    return try std.fmt.allocPrint(gpa, "{d}", .{total});
}

test "examples" {
    const input =
        \\1000
        \\2000
        \\3000
        \\
        \\4000
        \\
        \\5000
        \\6000
        \\
        \\7000
        \\8000
        \\9000
        \\
        \\10000
    ;
    try std.testing.expectEqualStrings("24000", (try part1(input)).?);
    try std.testing.expectEqualStrings("45000", (try part2(input)).?);
}
