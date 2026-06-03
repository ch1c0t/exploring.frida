require '@ch1c0t/ext'
frida = require 'frida'

{ compile } = require 'coffeescript'
js = (coffee_string) ->
  compile coffee_string, bare: true

run = ->
  device = await frida.getLocalDevice()
  p device

  pid = await device.spawn ["#{process.cwd()}/bin/hello"]
  p "Spawned target process with PID: #{pid}"
  AtExit -> process.kill pid

  device.on 'output', (_pid, fd, data) =>
    source =
      switch fd
        when 1
          'STDOUT'
        when 2
          'STDERR'
        else
          fd

    text = data.toString 'utf-8'
    p "[PID #{pid}] #{source}: #{text.trim()}"

  session = await device.attach pid
  script = await session.createScript js """
    jsonify = (object) ->
      JSON.stringify object, null, 2

    for m in Process.enumerateModules()
      send m

      if m.name is 'hello'
        f = m.findSymbolByName 'f'
        send f

        main = m.findSymbolByName 'main'
        send main
        Interceptor.attach main,
          onEnter: (args) ->
            console.log "Main reached. Threads active:"
            console.log jsonify Process.enumerateThreads()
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
