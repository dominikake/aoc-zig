const std = @import("std");

fn fuel(mass: i64) i64 {
    return @divTrunc(mass, 3) - 2;
}

pub fn part1(input: []const u8) !?[]const u8 {
    const gpa = std.heap.page_allocator;

    var it = std.mem.tokenizeAny(u8, input, " \t\r\n");
    var total: i64 = 0;
    while (it.next()) |token| {
        total += fuel(try std.fmt.parseInt(i64, token, 10));
    }

    return try std.fmt.allocPrint(gpa, "{d}", .{total});
}

pub fn part2(input: []const u8) !?[]const u8 {
    const gpa = std.heap.page_allocator;

    var it = std.mem.tokenizeAny(u8, input, " \t\r\n");
    var total: i64 = 0;
    while (it.next()) |token| {
        var f = fuel(try std.fmt.parseInt(i64, token, 10));
        while (f > 0) {
            total += f;
            f = fuel(f);
        }
    }

    return try std.fmt.allocPrint(gpa, "{d}", .{total});
}

const Case = struct {
    input: []const u8,
    expected: []const u8,
};

test "part1 examples" {
    const cases = [_]Case{
        .{ .input = "12", .expected = "2" },
        .{ .input = "14", .expected = "2" },
        .{ .input = "1969", .expected = "654" },
        .{ .input = "100756", .expected = "33583" },
    };
    for (cases) |c| {
        try std.testing.expectEqualStrings(c.expected, (try part1(c.input)).?);
    }
}

test "part2 examples" {
    const cases = [_]Case{
        .{ .input = "12", .expected = "2" },
        .{ .input = "14", .expected = "2" },
        .{ .input = "1969", .expected = "966" },
        .{ .input = "100756", .expected = "50346" },
    };
    for (cases) |c| {
        try std.testing.expectEqualStrings(c.expected, (try part2(c.input)).?);
    }
}
