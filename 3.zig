const std = @import("std");

const input = @embedFile("input_3");
const tree: u8 = '#';
const width = (std.mem.findScalar(u8, input, '\n') orelse @compileError("no newline")) + 1;

fn part1(io: std.Io) void {
    const start = std.Io.Timestamp.now(io, .awake);

    var square_count: usize = 0;
    var tree_idx: ?usize = std.mem.findScalar(u8, input, tree);
    while (tree_idx != null) : (tree_idx = std.mem.findScalarPos(u8, input, tree_idx.? + 1, tree)) {
        const start_x = tree_idx.? % width;
        var x: usize = 1;

        while (start_x + x < (width - 1)) : (x += 1) {
            if (tree_idx.? + (x * width) >= input.len) break;
            if (input[tree_idx.? + x] != tree) continue;

            if (input[tree_idx.? + (x * width)] == tree and input[tree_idx.? + x + (x * width)] == tree) {
                square_count += 1;
            }
        }
    }

    const end = std.Io.Timestamp.now(io, .awake);
    std.debug.print("nanoseconds taken for part 1: {any}\n", .{end.toNanoseconds() - start.toNanoseconds()});

    std.debug.print("aligned square count: {d}\n", .{square_count});
}

fn part2(io: std.Io) void {
    const start = std.Io.Timestamp.now(io, .awake);

    var unaligned_square_count: usize = 0;
    var tree_idx: ?usize = std.mem.findScalar(u8, input, tree);
    while (tree_idx != null) : (tree_idx = std.mem.findScalarPos(u8, input, tree_idx.? + 1, tree)) {
        const start_x = tree_idx.? % width;
        const start_y = tree_idx.? / width;
        var x: usize = 1;
        var y: usize = 0;

        while (start_y + y < (width - 1)) : ({
            y += 1;
            x = 1;
        }) {
            if (@as(i32, @intCast(start_x)) - @as(i32, @intCast(y)) < 0) break;
            while (start_x + x < (width - 1)) : (x += 1) {
                if (tree_idx.? + x + (y * width) + (x * width) >= input.len) break;
                if (input[tree_idx.? + x + (y * width)] != tree) continue;

                if (input[tree_idx.? + (x * width) - y] == tree and input[tree_idx.? + x + (y * width) + (x * width) - y] == tree) {
                    unaligned_square_count += 1;
                }
            }
        }
    }

    const end = std.Io.Timestamp.now(io, .awake);
    std.debug.print("nanoseconds taken for part 2: {any}\n", .{end.toNanoseconds() - start.toNanoseconds()});

    std.debug.print("aligned and unaligned square count: {d}\n", .{unaligned_square_count});
}

pub fn main(init: std.process.Init) !void {
    const io = init.io;
    part1(io);
    part2(io);
}
