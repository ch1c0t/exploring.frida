require '@ch1c0t/ext'

global.frida = require 'frida'

{ compile } = require 'coffeescript'
global.js = (coffee_string) ->
  compile coffee_string, bare: true

require './helpers/Script'
require './helpers/RunContext'
require './helpers/Run'
