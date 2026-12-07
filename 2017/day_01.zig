const std = @import("std");

pub fn part1(input: []const u8) !?[]const u8 {
    const gpa = std.heap.page_allocator;

    var digits = std.ArrayList(u8).empty;
    defer digits.deinit(gpa);

    for (input) |c| {
        if (c >= '0' and c <= '9') try digits.append(gpa, c);
    }

    const n = digits.items.len;
    if (n == 0) return try std.fmt.allocPrint(gpa, "0", .{});

    var sum: u64 = 0;
    var i: usize = 0;
    while (i < n) : (i += 1) {
        if (digits.items[i] == digits.items[(i + 1) % n]) {
            sum += digits.items[i] - '0';
        }
    }

    return try std.fmt.allocPrint(gpa, "{d}", .{sum});
}

pub fn part2(input: []const u8) !?[]const u8 {
    const gpa = std.heap.page_allocator;

    var digits = std.ArrayList(u8).empty;
    defer digits.deinit(gpa);

    for (input) |c| {
        if (c >= '0' and c <= '9') try digits.append(gpa, c);
    }

    const n = digits.items.len;
    const half = n / 2;
    if (half == 0) return try std.fmt.allocPrint(gpa, "0", .{});

    var sum: u64 = 0;
    var i: usize = 0;
    while (i < n) : (i += 1) {
        if (digits.items[i] == digits.items[(i + half) % n]) {
            sum += digits.items[i] - '0';
        }
    }

    return try std.fmt.allocPrint(gpa, "{d}", .{sum});
}

const Case = struct {
    input: []const u8,
    expected: []const u8,
};

test "part1 examples" {
    const cases = [_]Case{
        .{ .input = "1122", .expected = "3" },
        .{ .input = "1111", .expected = "4" },
        .{ .input = "1234", .expected = "0" },
        .{ .input = "91212129", .expected = "9" },
    };
    for (cases) |c| {
        try std.testing.expectEqualStrings(c.expected, (try part1(c.input)).?);
    }
}

test "part2 example" {
    try std.testing.expectEqualStrings("12", (try part2("123123")).?);
}
