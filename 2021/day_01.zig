const std = @import("std");

pub fn part1(input: []const u8) !?[]const u8 {
    const gpa = std.heap.page_allocator;

    var depths = std.ArrayList(i64).empty;
    defer depths.deinit(gpa);

    var it = std.mem.tokenizeAny(u8, input, " \t\r\n");
    while (it.next()) |token| {
        try depths.append(gpa, try std.fmt.parseInt(i64, token, 10));
    }

    var count: u64 = 0;
    var i: usize = 1;
    while (i < depths.items.len) : (i += 1) {
        if (depths.items[i] > depths.items[i - 1]) count += 1;
    }

    return try std.fmt.allocPrint(gpa, "{d}", .{count});
}

pub fn part2(input: []const u8) !?[]const u8 {
    const gpa = std.heap.page_allocator;

    var depths = std.ArrayList(i64).empty;
    defer depths.deinit(gpa);

    var it = std.mem.tokenizeAny(u8, input, " \t\r\n");
    while (it.next()) |token| {
        try depths.append(gpa, try std.fmt.parseInt(i64, token, 10));
    }

    // A three-measurement window increases exactly when the new depth
    // is greater than the depth three measurements back.
    var count: u64 = 0;
    var i: usize = 3;
    while (i < depths.items.len) : (i += 1) {
        if (depths.items[i] > depths.items[i - 3]) count += 1;
    }

    return try std.fmt.allocPrint(gpa, "{d}", .{count});
}

test "examples" {
    const input =
        \\199
        \\200
        \\208
        \\210
        \\200
        \\207
        \\240
        \\269
        \\260
        \\263
    ;
    try std.testing.expectEqualStrings("7", (try part1(input)).?);
    try std.testing.expectEqualStrings("5", (try part2(input)).?);
}
