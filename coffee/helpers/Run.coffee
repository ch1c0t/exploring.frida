global.Run = (path, fn) ->
  context = await RunContext { path, fn }

  await context.run()
  { device, script, pid } = context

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
