const std = @import("std");

pub fn part1(input: []const u8) !?[]const u8 {
    const gpa = std.heap.page_allocator;

    var numbers = std.ArrayList(i64).empty;
    defer numbers.deinit(gpa);

    var it = std.mem.tokenizeAny(u8, input, " \t\r\n");
    while (it.next()) |token| {
        try numbers.append(gpa, try std.fmt.parseInt(i64, token, 10));
    }

    var counts = std.AutoHashMap(i64, usize).init(gpa);
    defer counts.deinit();
    for (numbers.items) |x| {
        const entry = try counts.getOrPut(x);
        if (!entry.found_existing) entry.value_ptr.* = 0;
        entry.value_ptr.* += 1;
    }

    var iter = counts.iterator();
    while (iter.next()) |entry| {
        const x = entry.key_ptr.*;
        const need = 2020 - x;
        if (need == x) {
            if (entry.value_ptr.* >= 2) {
                return try std.fmt.allocPrint(gpa, "{d}", .{x * need});
            }
        } else if (counts.get(need) != null) {
            return try std.fmt.allocPrint(gpa, "{d}", .{x * need});
        }
    }

    return null;
}

pub fn part2(input: []const u8) !?[]const u8 {
    const gpa = std.heap.page_allocator;

    var numbers = std.ArrayList(i64).empty;
    defer numbers.deinit(gpa);

    var it = std.mem.tokenizeAny(u8, input, " \t\r\n");
    while (it.next()) |token| {
        try numbers.append(gpa, try std.fmt.parseInt(i64, token, 10));
    }

    var i: usize = 0;
    while (i + 2 < numbers.items.len) : (i += 1) {
        var j = i + 1;
        while (j + 1 < numbers.items.len) : (j += 1) {
            var k = j + 1;
            while (k < numbers.items.len) : (k += 1) {
                const sum = numbers.items[i] + numbers.items[j] + numbers.items[k];
                if (sum == 2020) {
                    return try std.fmt.allocPrint(
                        gpa,
                        "{d}",
                        .{numbers.items[i] * numbers.items[j] * numbers.items[k]},
                    );
                }
            }
        }
    }

    return null;
}

test "examples" {
    const input = "1721 979 366 299 675 1456";
    try std.testing.expectEqualStrings("514579", (try part1(input)).?);
    try std.testing.expectEqualStrings("241861950", (try part2(input)).?);
}
