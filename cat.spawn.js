const frida = require('frida');

async function main() {
    // 1. Get the local device backend
    const device = await frida.getLocalDevice();

    // 2. Spawn the Linux process with optional arguments and environment variables
    const pid = await device.spawn([`${process.cwd()}/bin/hello`], {
        env: { 'MY_ENV_VAR': 'value' },
        stdio: 'pipe'
    });

    console.log(`[*] Process spawned with PID: ${pid}`);

    // 3. Attach to the newly created process session
    const session = await device.attach(pid);

    // 4. Define and create your JavaScript instrumentation script
    const source = `
        var m = Process.getModuleByName('hello');
        var f = m.findExportByName('f');
        Interceptor.attach(f, {
            onEnter(args) {
                console.log('[*] f() called with path: ' + args[0].readUtf8String());
            }
        });
    `;
    const script = await session.createScript(source);

    // Handle messages sent from the Frida agent script
    script.message.connect((message, data) => {
        if (message.type === 'send') {
            console.log(`[Agent] ${message.payload}`);
        } else if (message.type === 'error') {
            console.error(`[Error] ${message.stack}`);
        }
    });

    // 5. Load the instrumentation into the memory space
    await script.load();

    // 6. Resume the process thread to start execution
    await device.resume(pid);
    console.log('[*] Process resumed');
}

main().catch(console.error);
