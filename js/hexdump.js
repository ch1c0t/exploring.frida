console.log(hexdump(pointer, {
    offset: 0,       // Byte offset to start dumping from (Default: 0)
    length: 64,      // Total number of bytes to dump (Default: 256)
    header: true,    // Include the column headers rule (Default: true)
    ansi: true       // Enable colorized ANSI escape codes for the terminal (Default: false)
}));
