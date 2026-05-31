const frida = require('frida');
const fs = require('fs');

async function main() {
  // 1. Get the target device (e.g., local system or USB device)
  const device = await frida.getLocalDevice();

  // 2. Spawn the process (can be an executable path, or a package name for mobile apps)
  // To pass arguments, use: device.spawn(['/path/to/binary', 'arg1', 'arg2'])
  const pid = await device.spawn('/path/to/executable');
  console.log(`Spawned target process with PID: ${pid}`);

  // 3. Attach to the paused process
  const session = await device.attach(pid);

  // 4. Create and load the instrumentation script
  const source = fs.readFileSync('agent.js', 'utf8');
  const script = await session.createScript(source);
  
  // Listen for messages sent from the agent.js script via send()
  script.message.connect((message, data) => {
    console.log('Message from agent:', message);
  });

  await script.load();

  // 5. Resume the process to start execution with hooks active
  await device.resume(pid);
}

main().catch(console.error);
