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
        main = m.findSymbolByName 'main'

        Interceptor.attach main,
          onEnter: (args) ->
            console.log "Main reached. Threads active:"
            console.log jsonify Process.enumerateThreads()

            Process.enumerateThreads
              onMatch: (thread) ->
                console.log "Stalking thread: \#{thread.id}"
                Stalker.follow thread.id,
                  events:
                    call: true
                    ret: false
                    exec: false
                  onReceive: (events) ->
                    console.log Stalker.parse events
              onComplete: ->
                console.log "from onComplete()"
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
