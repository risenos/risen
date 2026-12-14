# Contribute to RisenOS

### Do you want to contribute to RisenOS? Then Read on!

## Building from source
### Requirements
* [zig](https://ziglang.org/) version `0.17.1`
* [lamine](https://github.com/Limine-Bootloader/Limine) version `12.11.3`
* [git](https://git-scm.com/) latest version
* Install [QEMU](https://www.qemu.org/) with command `sudo apt install qemu-system-x86`

### Instructions to build
1. Open Terminal(Your preferred choice)
2. Clone repository `https://github.com/risenos/risen` with command `git clone git@github.com:risenos/risen.git`
3. Run command`cd risen`
4. Create ISO using the command `make iso`
5. Boot the ISO using command `make boot`