global.Run = (path, fn) ->
  unless path.startsWith '/'
    path = "#{process.cwd()}/#{path}"

  device = await frida.getLocalDevice()
  pid = await device.spawn [path]

  p """
    Spawned target process with
      path: #{path}
      pid: #{pid}
  """
  p()

  AtExit -> process.kill pid

  session = await device.attach pid

  context = RunContext {
    fn
    device
    session
  }

  await context.run()
  { script } = context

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
