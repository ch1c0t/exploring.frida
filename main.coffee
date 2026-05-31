require '@ch1c0t/ext'
frida = require 'frida'

run = ->
  p frida

  device = await frida.getLocalDevice()
  p device

run()
