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
      if m.name isnt 'hello'
        { base, size } = m
        Stalker.exclude { base, size }

      if m.name is 'hello'
        f = m.findSymbolByName 'f'
        main = m.findSymbolByName 'main'

        Interceptor.attach main,
          onEnter: (args) ->
            console.log "Main reached. Threads active:"
            console.log jsonify Process.enumerateThreads()

            Stalker.follow @threadId,
              events:
                call: yes
                ret: no
              onReceive: (events) ->
                console.log 'onReceive events'
                parsed_events = Stalker.parse events,
                  annotate: true
                for event in parsed_events
                  type = event[0]
                  switch type
                    when 'call'
                      caller_address = event[1]
                      target_address = event[2]
                      depth = event[3]

                      caller_name = DebugSymbol.fromAddress(caller_address).name
                      target_name = DebugSymbol.fromAddress(target_address).name

                      console.log """
                        call:
                          caller: \#{caller_name} \#{caller_address}
                          target: \#{target_name} \#{target_address}
                          depth: \#{depth}
                      """
                console.log()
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
