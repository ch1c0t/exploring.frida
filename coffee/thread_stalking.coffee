require './helpers'

Run 'bin/hello',
  script: '''
    for m in modules
      if m.name isnt 'hello'
        { base, size } = m
        Stalker.exclude { base, size }

      if m.name is 'hello'
        f = m.findSymbolByName 'f'
        main = m.findSymbolByName 'main'

        Interceptor.attach main,
          onEnter: (args) ->
            p "Main reached. Threads active:"
            o Process.enumerateThreads()

            Stalker.follow @threadId,
              events:
                call: yes
                ret: no
              onReceive: (events) ->
                p 'onReceive events'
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

                      p """
                        call:
                          caller: \#{caller_name} \#{caller_address}
                          target: \#{target_name} \#{target_address}
                          depth: \#{depth}
                      """
                p()
  '''
