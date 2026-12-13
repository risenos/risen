var initialized_value: u64 = 42;
var zero_value: u64 = 0;
var uninitialized_value: u64 = undefined;

/// Risen kernel entry point as described in build.zig file
///
/// Limine transfers execution to this function after loading
/// the kernel and establishing the initial execution environment.
export fn _start() callconv(.c) noreturn {
    while (true) {
        asm volatile ("hlt");
    }
}
