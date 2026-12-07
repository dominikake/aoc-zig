const std = @import("std");

const number_words = [_][]const u8{
    "one", "two",   "three", "four", "five",
    "six", "seven", "eight", "nine",
};

fn digitValue(c: u8) ?u8 {
    if (c >= '0' and c <= '9') return c - '0';
    return null;
}

fn findNumber(line: []const u8, from_start: bool, use_words: bool) !u8 {
    if (from_start) {
        var i: usize = 0;
        while (i < line.len) : (i += 1) {
            if (digitValue(line[i])) |d| return d;
            if (use_words) {
                for (number_words, 1..) |word, value| {
                    if (i + word.len <= line.len and std.mem.eql(u8, line[i .. i + word.len], word)) {
                        return @intCast(value);
                    }
                }
            }
        }
    } else {
        var i: usize = line.len;
        while (i > 0) {
            i -= 1;
            if (digitValue(line[i])) |d| return d;
            if (use_words) {
                for (number_words, 1..) |word, value| {
                    if (i + word.len <= line.len and std.mem.eql(u8, line[i .. i + word.len], word)) {
                        return @intCast(value);
                    }
                }
            }
        }
    }
    return error.NoNumber;
}

fn solve(input: []const u8, use_words: bool) !?[]const u8 {
    const gpa = std.heap.page_allocator;

    var lines = std.ArrayList([]const u8).empty;
    defer lines.deinit(gpa);

    var it = std.mem.tokenizeScalar(u8, input, '\n');
    while (it.next()) |raw| {
        const line = std.mem.trim(u8, raw, "\r");
        if (line.len == 0) continue;
        try lines.append(gpa, line);
    }

    var total: u64 = 0;
    for (lines.items) |line| {
        const first = try findNumber(line, true, use_words);
        const last = try findNumber(line, false, use_words);
        total += first * 10 + last;
    }

    return try std.fmt.allocPrint(gpa, "{d}", .{total});
}

pub fn part1(input: []const u8) !?[]const u8 {
    return solve(input, false);
}

pub fn part2(input: []const u8) !?[]const u8 {
    return solve(input, true);
}

test "part1 examples" {
    const input =
        \\1abc2
        \\pqr3stu8vwx
        \\a1b2c3d4e5f
        \\treb7uchet
    ;
    try std.testing.expectEqualStrings("142", (try part1(input)).?);
}

test "part2 examples" {
    const input =
        \\two1nine
        \\eightwothree
        \\abcone2threexyz
        \\xtwone3four
        \\4nineeightseven2
        \\zoneight234
        \\7pqrstsixteen
    ;
    try std.testing.expectEqualStrings("281", (try part2(input)).?);
}
