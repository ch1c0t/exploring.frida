function printAllStacktraces() {
  const threads = Process.enumerateThreads();
  
  threads.forEach((thread) => {
    console.log(`\n=== Thread ID: ${thread.id} (State: ${thread.state}) ===`);
    
    // Get the backtrace for the thread's current context
    const backtrace = Thread.backtrace(thread.context, Backtracer.ACCURATE);
    
    backtrace.forEach((addr) => {
      // Resolve memory addresses to function names and file info
      const symbol = DebugSymbol.fromAddress(addr);
      console.log(`  ${addr} | ${symbol}`);
    });
  });
}

// Run the script
setImmediate(printAllStacktraces);
