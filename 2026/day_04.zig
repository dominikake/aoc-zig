const std = @import("std");

fn minInstructions(barcode: []const u8) usize {
    const len = barcode.len;
    var period: usize = 1;
    while (period <= len) : (period += 1) {
        var ok = true;
        var i: usize = 0;
        while (i < len and ok) : (i += 1) {
            if (barcode[i] == '?') continue;
            var j = i + period;
            while (j < len) : (j += period) {
                if (barcode[j] != '?' and barcode[j] != barcode[i]) {
                    ok = false;
                    break;
                }
            }
        }
        if (ok) return period;
    }
    return len;
}

pub fn part1(input: []const u8) !?[]const u8 {
    const gpa = std.heap.page_allocator;

    var total: u64 = 0;
    var it = std.mem.splitScalar(u8, input, '\n');
    while (it.next()) |raw| {
        const barcode = std.mem.trim(u8, raw, " \r");
        if (barcode.len == 0) continue;
        total += minInstructions(barcode);
    }

    return try std.fmt.allocPrint(gpa, "{d}", .{total});
}

pub fn part2(input: []const u8) !?[]const u8 {
    const gpa = std.heap.page_allocator;

    var barcode = std.ArrayList(u8).empty;
    defer barcode.deinit(gpa);

    for (input) |c| {
        if (c == '\n' or c == '\r' or c == ' ' or c == '\t') continue;
        try barcode.append(gpa, c);
    }

    return try std.fmt.allocPrint(gpa, "{d}", .{minInstructions(barcode.items)});
}

test "example barcodes" {
    const input =
        \\rgbrgbrgbr
        \\?rv
        \\o??v???y
        \\??bg?v??
        \\??b?????
        \\???
    ;
    try std.testing.expectEqualStrings("16", (try part1(input)).?);
}

test "single known color is one instruction" {
    try std.testing.expectEqualStrings("1", (try part1("????b?????")).?);
}

test "part2 example is one barcode" {
    const input =
        \\rro??
        \\?g
        \\?g???
        \\??r?????
        \\??g?
        \\??
        \\yy?v?o
        \\???v
        \\b?g??
        \\?y??v?or
        \\????r?o
        \\??
        \\?????
        \\?r??v?r
    ;
    try std.testing.expectEqualStrings("16", (try part2(input)).?);
}
