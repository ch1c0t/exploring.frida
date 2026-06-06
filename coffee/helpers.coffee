require '@ch1c0t/ext'

global.frida = require 'frida'

{ compile } = require 'coffeescript'
global.js = (coffee_string) ->
  compile coffee_string, bare: true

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

  AtExit -> process.kill pid

  session = await device.attach pid

  context = {
    device
    session
    createScript: (code) =>
      @script = await session.createScript js code
  }

  await fn.call context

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
