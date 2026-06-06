require './helpers'

run = ->
  device = await frida.getLocalDevice()
  pid = await device.spawn ["#{process.cwd()}/bin/hello"]
  p "Spawned target process with PID: #{pid}"
  AtExit -> process.kill pid

  session = await device.attach pid
  script = await session.createScript js '''
    jsonify = (object) ->
      JSON.stringify object, null, 2

    modules = Process.enumerateModules()

    for m in modules
      if m.name is 'hello'
        symbols = m.enumerateSymbols()
        for symbol in symbols
          console.log jsonify symbol
          console.log()
        console.log "The number of symbols: \#{symbols.length}"

  '''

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
