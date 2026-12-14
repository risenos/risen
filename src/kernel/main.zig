const BootloaderInfoResponse = extern struct {
    revision: u64,
    name: [*:0]const u8,
    version: [*:0]const u8,
};

const BootloaderInfoRequest = extern struct {
    id: [4]u64,
    revision: u64,
    response: ?*BootloaderInfoResponse,
};

const LimineRequests = extern struct {
    start_marker: [4]u64,
    base_revision: [3]u64,
    bootloader_info: BootloaderInfoRequest,
    end_marker: [2]u64,
};

export var limine_requests: LimineRequests linksection(".limine_requests") = .{
    .start_marker = .{
        0xf6b8f4b39de7d1ae,
        0xfab91a6940fcb9cf,
        0x785c6ed015d3e316,
        0x181e920a7852b9d9,
    },
    .base_revision = .{
        0xf9562b2d5c95a6c8,
        0x6a7b384944536bdc,
        6,
    },
    .bootloader_info = .{
        .id = .{
            0xc7b1dd30df4c8b88,
            0x0a82e883a194f07b,
            0xf55038d8e2a1202f,
            0x279426fcf5f59740,
        },
        .revision = 0,
        .response = null,
    },
    .end_marker = .{
        0xadc0e0531bb10d03,
        0x9572709f31764c62,
    },
};

fn outb(port: u16, value: u8) void {
    asm volatile ("outb %[value], %[port]"
        :
        : [value] "{al}" (value),
          [port] "{dx}" (port),
    );
}

fn inb(port: u16) u8 {
    return asm volatile ("inb %[port], %[ret]"
        : [ret] "={al}" (-> u8),
        : [port] "{dx}" (port),
    );
}

const COM1: u16 = 0x3F8;

fn serialInit() void {
    outb(COM1 + 1, 0x00);
    outb(COM1 + 3, 0x80);
    outb(COM1 + 0, 0x03);
    outb(COM1 + 1, 0x00);
    outb(COM1 + 3, 0x03);
    outb(COM1 + 2, 0xC7);
    outb(COM1 + 4, 0x03);
}

fn serialWriteByte(byte: u8) void {
    while ((inb(COM1 + 5) & 0x20) == 0) {
        // Wait until the UART can accept another byte.
    }

    outb(COM1, byte);
}

fn serialWriteString(message: []const u8) void {
    for (message) |byte| {
        serialWriteByte(byte);
    }
}

fn serialWriteCString(value: [*:0]const u8) void {
    var index: usize = 0;

    while (value[index] != 0) : (index += 1) {
        serialWriteByte(value[index]);
    }
}

/// Risen kernel entry point as described in build.zig file
///
/// Limine transfers execution to this function after loading
/// the kernel and establishing the initial execution environment.
export fn _start() callconv(.c) noreturn {
    // outb(0x3F8, 'R');
    serialInit();

    serialWriteString("\r\n");
    serialWriteString("Welcome to RisenOS!\r\n");

    // Check whether Limine suports our requested base revision.
    // Here the value is set to 0 if the revision that we provided which is 6 was accepted.
    if (limine_requests.base_revision[2] == 0) {
        serialWriteString("Limine base revision: supported\r\n");
    } else {
        serialWriteString("Limine base revision: NOT supported\r\n");
    }

    // Check whether Limine populated our bootloader information request.
    if (limine_requests.bootloader_info.response) |response| {
        serialWriteString("Bootloader name: ");
        serialWriteCString(response.name);

        serialWriteString("\r\nBootloader version: ");
        serialWriteCString(response.version);

        serialWriteString("\r\n");
    } else {
        serialWriteString("Bootloader information unavailable!\r\n");
    }

    while (true) {
        asm volatile ("hlt");
    }
}
