const std = @import("std");

pub fn part1(input: []const u8) !?[]const u8 {
    const gpa = std.heap.page_allocator;

    var lines = std.ArrayList([]const u8).empty;
    defer lines.deinit(gpa);

    var it = std.mem.tokenizeScalar(u8, input, '\n');
    while (it.next()) |line| {
        const l = if (line.len > 0 and line[line.len - 1] == '\r') line[0 .. line.len - 1] else line;
        try lines.append(gpa, l);
    }

    const rows = lines.items.len;
    const cols = if (rows > 0) lines.items[0].len else 0;

    var count: u64 = 0;
    var r1: usize = 0;
    while (r1 < rows) : (r1 += 1) {
        var r2 = r1 + 1;
        while (r2 < rows) : (r2 += 1) {
            const dr = r2 - r1;
            var col: usize = 0;
            while (col + dr < cols) : (col += 1) {
                if (lines.items[r1][col] == '#' and
                    lines.items[r1][col + dr] == '#' and
                    lines.items[r2][col] == '#' and
                    lines.items[r2][col + dr] == '#')
                {
                    count += 1;
                }
            }
        }
    }

    return try std.fmt.allocPrint(gpa, "{d}", .{count});
}

const Point = struct {
    r: u32,
    c: u32,
};

pub fn part2(input: []const u8) !?[]const u8 {
    const gpa = std.heap.page_allocator;

    var lines = std.ArrayList([]const u8).empty;
    defer lines.deinit(gpa);

    var it = std.mem.tokenizeScalar(u8, input, '\n');
    while (it.next()) |line| {
        const l = if (line.len > 0 and line[line.len - 1] == '\r') line[0 .. line.len - 1] else line;
        try lines.append(gpa, l);
    }

    const rows = lines.items.len;
    const cols = if (rows > 0) lines.items[0].len else 0;

    var cells = std.ArrayList(Point).empty;
    defer cells.deinit(gpa);

    for (lines.items, 0..) |line, r| {
        for (line, 0..) |ch, c| {
            if (ch == '#') try cells.append(gpa, .{ .r = @intCast(r), .c = @intCast(c) });
        }
    }

    var count: u64 = 0;
    var i: usize = 0;
    while (i < cells.items.len) : (i += 1) {
        const p1 = cells.items[i];
        var j = i + 1;
        while (j < cells.items.len) : (j += 1) {
            const p2 = cells.items[j];

            const dr: i64 = @as(i64, p2.r) - @as(i64, p1.r);
            const dc: i64 = @as(i64, p2.c) - @as(i64, p1.c);
            if ((dr & 1) != (dc & 1)) continue;

            const sr: i64 = @as(i64, p1.r) + @as(i64, p2.r);
            const sc: i64 = @as(i64, p1.c) + @as(i64, p2.c);

            // Other two corners of the square whose diagonal is p1-p2.
            const cr1: i64 = @divTrunc(sr - dc, 2);
            const cc1: i64 = @divTrunc(sc + dr, 2);
            const cr2: i64 = @divTrunc(sr + dc, 2);
            const cc2: i64 = @divTrunc(sc - dr, 2);

            if (cr1 < 0 or cr1 >= rows or cr2 < 0 or cr2 >= rows) continue;
            if (cc1 < 0 or cc1 >= cols or cc2 < 0 or cc2 >= cols) continue;

            if (lines.items[@intCast(cr1)][@intCast(cc1)] == '#' and
                lines.items[@intCast(cr2)][@intCast(cc2)] == '#')
            {
                count += 1;
            }
        }
    }

    // Every square was found once per diagonal.
    return try std.fmt.allocPrint(gpa, "{d}", .{count / 2});
}

test "checkerboard has one square" {
    const grid =
        \\#...#
        \\.....
        \\.....
        \\.....
        \\#...#
    ;
    try std.testing.expectEqualStrings("1", (try part1(grid)).?);
}

test "hollow four by four has two squares" {
    const grid =
        \\#..#
        \\.##.
        \\.##.
        \\#..#
    ;
    try std.testing.expectEqualStrings("2", (try part1(grid)).?);
}

test "seven by seven has two squares" {
    const grid =
        \\#...#..
        \\.......
        \\..#...#
        \\.......
        \\#...#..
        \\.......
        \\..#...#
    ;
    try std.testing.expectEqualStrings("2", (try part1(grid)).?);
}

test "five squares" {
    const grid =
        \\#.#.#
        \\.....
        \\#.#.#
        \\.....
        \\#.#.#
    ;
    try std.testing.expectEqualStrings("5", (try part1(grid)).?);
}

test "thirty squares" {
    const grid =
        \\#####
        \\#####
        \\#####
        \\#####
        \\#####
    ;
    try std.testing.expectEqualStrings("30", (try part1(grid)).?);
}

test "part2 checkerboard has one square" {
    const grid =
        \\#...#
        \\.....
        \\.....
        \\.....
        \\#...#
    ;
    try std.testing.expectEqualStrings("1", (try part2(grid)).?);
}

test "part2 five by five pattern has five squares" {
    const grid =
        \\#.###
        \\.##.#
        \\##.##
        \\.#.#.
        \\.##.#
    ;
    try std.testing.expectEqualStrings("5", (try part2(grid)).?);
}

test "part2 seven by seven pattern has six squares" {
    const grid =
        \\#..#..#
        \\.......
        \\.......
        \\#..#..#
        \\.......
        \\.......
        \\#..#..#
    ;
    try std.testing.expectEqualStrings("6", (try part2(grid)).?);
}

test "part2 full seven by seven has 196 squares" {
    const grid =
        \\#######
        \\#######
        \\#######
        \\#######
        \\#######
        \\#######
        \\#######
    ;
    try std.testing.expectEqualStrings("196", (try part2(grid)).?);
}
