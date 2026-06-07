Interceptor.attach(Module.findExportByName("libc.so", "write"), {
    onEnter: function (args) {
        var fd = args[0].toInt32();
        
        // Only inspect standard output stream
        if (fd === 1) { 
            var buffer = args[1];
            var len = args[2].toInt32();

            console.log("[*] Intercepted write payload:");
            console.log(hexdump(buffer, { length: len, ansi: true }));
        }
    }
});
