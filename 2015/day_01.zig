const std = @import("std");

fn apply(floor: i32, c: u8) !i32 {
    return switch (c) {
        '(' => floor + 1,
        ')' => floor - 1,
        '\n', '\r', ' ', '\t' => floor,
        else => error.InvalidCharacter,
    };
}

pub fn part1(input: []const u8) !?[]const u8 {
    const gpa = std.heap.page_allocator;

    var floor: i32 = 0;
    for (input) |c| floor = try apply(floor, c);

    return try std.fmt.allocPrint(gpa, "{d}", .{floor});
}

pub fn part2(input: []const u8) !?[]const u8 {
    const gpa = std.heap.page_allocator;

    var floor: i32 = 0;
    var instruction: usize = 0;

    for (input) |c| {
        if (c == '\n' or c == '\r' or c == ' ' or c == '\t') continue;
        instruction += 1;
        floor = try apply(floor, c);
        if (floor == -1) {
            return try std.fmt.allocPrint(gpa, "{d}", .{instruction});
        }
    }

    return null;
}

const Case = struct {
    input: []const u8,
    expected: []const u8,
};

test "part1 examples" {
    const cases = [_]Case{
        .{ .input = "(())", .expected = "0" },
        .{ .input = "()()", .expected = "0" },
        .{ .input = "(((", .expected = "3" },
        .{ .input = "(()((", .expected = "3" },
        .{ .input = "))(((((", .expected = "3" },
        .{ .input = "())", .expected = "-1" },
        .{ .input = "))(", .expected = "-1" },
        .{ .input = ")))", .expected = "-3" },
        .{ .input = ")())())", .expected = "-3" },
    };
    for (cases) |c| {
        const result = try part1(c.input);
        try std.testing.expectEqualStrings(c.expected, result.?);
    }
}

test "part2 examples" {
    const cases = [_]Case{
        .{ .input = "())", .expected = "3" },
        .{ .input = "))(", .expected = "1" },
        .{ .input = ")((", .expected = "1" },
    };
    for (cases) |c| {
        const result = try part2(c.input);
        try std.testing.expectEqualStrings(c.expected, result.?);
    }
}

test "part2 never reaches the basement" {
    const result = try part2("(((");
    try std.testing.expect(result == null);
}
