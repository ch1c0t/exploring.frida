require '@ch1c0t/ext'
frida = require 'frida'

{ compile } = require 'coffeescript'
js = (coffee_string) ->
  compile coffee_string, bare: true

run = ->
  device = await frida.getLocalDevice()
  pid = await device.spawn ["#{process.cwd()}/bin/hello"]
  p "Spawned target process with PID: #{pid}"
  AtExit -> process.kill pid

  session = await device.attach pid
  script = await session.createScript js """
    jsonify = (object) ->
      JSON.stringify object, null, 2

    for m in Process.enumerateModules()
      if m.name is 'hello'
        f = m.findSymbolByName 'f'
        Interceptor.attach f,
          onEnter: (args) ->
            console.log('[*] Intercepted target function f! Dumping all threads...')

        main = m.findSymbolByName 'main'
        Interceptor.attach main,
          onEnter: (args) ->
            console.log('Main reached.')

            threads = Process.enumerateThreads()
            for thread in threads
              console.log "Thread ID: \#{thread.id}"
              trace = Thread.backtrace(thread.context, Backtracer.ACCURATE)
              console.log(trace.map(DebugSymbol.fromAddress).join("\n"))
  """

  script.message.connect (message, data) ->
    switch message.type
      when 'send'
        p "[Agent] #{message.payload}"
        p message.payload
        p()
      when 'error'
        p "[Error] #{message.stack}"

  await script.load()
  await device.resume pid

run()
