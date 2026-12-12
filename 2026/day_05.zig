const std = @import("std");

const Kind = enum { append, multiply, divide, replace, octal, backspace };

const Button = struct {
    kind: Kind,
    a: i64 = 0,
    b: i64 = 0,
};

fn parseButtons(input: []const u8, gpa: std.mem.Allocator, out: *std.ArrayList(Button)) !void {
    errdefer out.deinit(gpa);

    var it = std.mem.tokenizeAny(u8, input, " \t\r\n");
    while (it.next()) |token| {
        if (token.len < 3 or token[0] != '[' or token[token.len - 1] != ']') {
            return error.InvalidButton;
        }
        const inner = token[1 .. token.len - 1];

        if (std.mem.eql(u8, inner, "oct")) {
            try out.append(gpa, .{ .kind = .octal });
        } else if (std.mem.eql(u8, inner, "bksp")) {
            try out.append(gpa, .{ .kind = .backspace });
        } else if (inner.len > 0 and (inner[0] == '*' or inner[0] == '/')) {
            const kind: Kind = if (inner[0] == '*') .multiply else .divide;
            try out.append(gpa, .{
                .kind = kind,
                .a = try std.fmt.parseInt(i64, inner[1..], 10),
            });
        } else if (std.mem.indexOf(u8, inner, "->")) |pos| {
            try out.append(gpa, .{
                .kind = .replace,
                .a = try std.fmt.parseInt(i64, inner[0..pos], 10),
                .b = try std.fmt.parseInt(i64, inner[pos + 2 ..], 10),
            });
        } else {
            try out.append(gpa, .{
                .kind = .append,
                .a = try std.fmt.parseInt(i64, inner, 10),
            });
        }
    }
}

fn decimalDigits(value: i64) usize {
    if (value == 0) return 1;
    var v = value;
    var n: usize = 0;
    while (v > 0) : (v = @divTrunc(v, 10)) n += 1;
    return n;
}

fn pow10(power: usize) i64 {
    var result: i64 = 1;
    var i: usize = 0;
    while (i < power) : (i += 1) result *= 10;
    return result;
}

fn replaceDigits(value: i64, a: i64, b: i64) !i64 {
    if (a == b) return value;

    var curBuf: [32]u8 = undefined;
    const cur = try std.fmt.bufPrint(&curBuf, "{d}", .{value});
    var aBuf: [32]u8 = undefined;
    const aStr = try std.fmt.bufPrint(&aBuf, "{d}", .{a});
    var bBuf: [32]u8 = undefined;
    const bStr = try std.fmt.bufPrint(&bBuf, "{d}", .{b});

    var outBuf: [64]u8 = undefined;
    var outLen: usize = 0;
    var i: usize = 0;
    while (i < cur.len) {
        if (i + aStr.len <= cur.len and std.mem.eql(u8, cur[i .. i + aStr.len], aStr)) {
            for (bStr) |ch| {
                outBuf[outLen] = ch;
                outLen += 1;
            }
            i += aStr.len;
        } else {
            outBuf[outLen] = cur[i];
            outLen += 1;
            i += 1;
        }
    }

    return std.fmt.parseInt(i64, outBuf[0..outLen], 10) catch 0;
}

fn octalValue(value: i64) i64 {
    if (value == 0) return 0;

    var tmp: [32]u8 = undefined;
    var idx: usize = tmp.len;
    var v = value;
    while (v > 0) : (v = @divTrunc(v, 8)) {
        idx -= 1;
        tmp[idx] = @intCast(@as(i64, '0') + @mod(v, 8));
    }

    return std.fmt.parseInt(i64, tmp[idx..], 10) catch 0;
}

fn apply(btn: Button, value: i64) !i64 {
    return switch (btn.kind) {
        .append => if (value == 0) btn.a else value * pow10(decimalDigits(btn.a)) + btn.a,
        .multiply => value * btn.a,
        .divide => if (btn.a == 0) value else @divTrunc(value, btn.a),
        .replace => replaceDigits(value, btn.a, btn.b),
        .octal => octalValue(value),
        .backspace => if (value < 10) 0 else @divTrunc(value, 10),
    };
}

pub fn part1(input: []const u8) !?[]const u8 {
    const gpa = std.heap.page_allocator;

    var buttons = std.ArrayList(Button).empty;
    defer buttons.deinit(gpa);
    try parseButtons(input, gpa, &buttons);

    var seen = std.AutoHashMap(i64, bool).init(gpa);
    defer seen.deinit();
    try seen.put(0, true);

    var frontier = std.ArrayList(i64).empty;
    defer frontier.deinit(gpa);
    try frontier.append(gpa, 0);

    var depth: usize = 0;
    while (depth < 3) : (depth += 1) {
        var next = std.ArrayList(i64).empty;
        for (frontier.items) |value| {
            for (buttons.items) |btn| {
                const candidate = try apply(btn, value);
                if (!seen.contains(candidate)) {
                    try seen.put(candidate, true);
                    try next.append(gpa, candidate);
                }
            }
        }
        frontier.deinit(gpa);
        frontier = next;
    }

    var total: i64 = 0;
    var iter = seen.keyIterator();
    while (iter.next()) |key| total += key.*;

    return try std.fmt.allocPrint(gpa, "{d}", .{total});
}

pub fn part2(input: []const u8) !?[]const u8 {
    const gpa = std.heap.page_allocator;

    var buttons = std.ArrayList(Button).empty;
    defer buttons.deinit(gpa);
    try parseButtons(input, gpa, &buttons);

    const max_value: i64 = 9999;
    var seen = [_]bool{false} ** 10000;
    seen[0] = true;

    var queue = std.ArrayList(i64).empty;
    defer queue.deinit(gpa);
    try queue.append(gpa, 0);

    var head: usize = 0;
    while (head < queue.items.len) : (head += 1) {
        const value = queue.items[head];
        for (buttons.items) |btn| {
            const candidate = try apply(btn, value);
            if (candidate > max_value) continue; // button does nothing
            if (!seen[@intCast(candidate)]) {
                seen[@intCast(candidate)] = true;
                try queue.append(gpa, candidate);
            }
        }
    }

    var total: i64 = 0;
    for (seen, 0..) |is_seen, value| {
        if (is_seen) total += @intCast(value);
    }

    return try std.fmt.allocPrint(gpa, "{d}", .{total});
}

test "example" {
    const input = "[9] [*9] [/2] [1->9] [oct] [bksp]";
    try std.testing.expectEqualStrings("4268", (try part1(input)).?);
}

test "single append button" {
    const input = "[9]";
    try std.testing.expectEqualStrings("1107", (try part1(input)).?);
}

test "example part 2" {
    const input = "[9] [*9] [/2] [1->9] [oct] [bksp]";
    try std.testing.expectEqualStrings("35332647", (try part2(input)).?);
}
