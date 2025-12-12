const std = @import("std");
const day01 = @import("day01");
const Allocator = std.mem.Allocator;

pub fn ex01(alloc: Allocator) !void {

    // step 01: reading the input given

    var file = try std.fs.cwd().openFile("./input", .{ .mode = .read_only });
    defer file.close();

    var buf: [1024]u8 = undefined;
    var reader = file.reader(&buf);

    var line_writer = std.Io.Writer.Allocating.init(alloc);
    defer line_writer.deinit();

    // step 02: doing the right sequence and count the number of zeros
    var zero_count: u32 = 0;
    var dial_value: i32 = 50;
    while (reader.interface.streamDelimiter(&line_writer.writer, '\n')) |_| {
        const line = line_writer.written();
        std.debug.print("{s}\n", .{line});

        const val: i32 = try std.fmt.parseInt(i32, line[1..], 10);

        if (line[0] == 'R') {
            dial_value = @mod(dial_value + val, 100);
        } else {
            dial_value = @mod(dial_value - val, 100);
        }

        if (dial_value == 0) {
            zero_count += 1;
        }
        std.debug.print("ex1: dial_value, {d}!\n", .{dial_value});

        line_writer.clearRetainingCapacity(); // empty the line buffer
        reader.interface.toss(1); // skip the newline
    } else |err| if (err != error.EndOfStream) return err;

    // step 03: print number of zeros
    std.debug.print("ex1: zero_count, {d}!\n", .{zero_count});
}

pub fn ex02(alloc: Allocator) !void {

    // step 01: reading the input given

    var file = try std.fs.cwd().openFile("./input", .{ .mode = .read_only });
    defer file.close();

    var buf: [1024]u8 = undefined;
    var reader = file.reader(&buf);

    var line_writer = std.Io.Writer.Allocating.init(alloc);
    defer line_writer.deinit();

    // step 02: doing the right sequence and count the number of zeros
    var zero_count: i32 = 0;
    var dial_value: i32 = 50;
    while (reader.interface.streamDelimiter(&line_writer.writer, '\n')) |_| {
        const line = line_writer.written();
        std.debug.print("{s}\n", .{line});
        const old_dial = dial_value;

        const val: i32 = try std.fmt.parseInt(i32, line[1..], 10);
        std.debug.print("ex2: val, {d}!\n", .{val});
        const turns: i32 = @divFloor(val, 100);

        if (line[0] == 'R') {
            dial_value = @mod(dial_value + val, 100);
            if (old_dial > dial_value and dial_value != 0 and old_dial != 0) {
                zero_count += 1;
            }
        } else {
            dial_value = @mod(dial_value - val, 100);
            if (old_dial < dial_value and dial_value != 0 and old_dial != 0) {
                zero_count += 1;
            }
        }

        zero_count += turns;

        if (dial_value == 0) {
            zero_count += 1;
        }
        std.debug.print("ex2: old_dial, {d}!\n", .{old_dial});
        std.debug.print("ex2: dial_value, {d}!\n", .{dial_value});
        std.debug.print("ex2: turns, {d}!\n", .{turns});
        // step 03: print number of zeros
        std.debug.print("ex2: zero_count, {d}!\n", .{zero_count});

        line_writer.clearRetainingCapacity(); // empty the line buffer
        reader.interface.toss(1); // skip the newline
    } else |err| if (err != error.EndOfStream) return err;

    // step 03: print number of zeros
    std.debug.print("ex2: zero_count, {d}!\n", .{zero_count});
}

pub fn main() !void {
    // Initiate allocator
    var gpa = std.heap.GeneralPurposeAllocator(.{}){};
    defer _ = gpa.deinit();
    const alloc = gpa.allocator();

    //try ex01(alloc);
    try ex02(alloc);
}
