{ compile } = require 'coffeescript'
global.js = (coffee_string) ->
  compile coffee_string, bare: true

global.jsonify = (object) ->
  JSON.stringify object, null, 2

global.o = (object) ->
  p jsonify object
  p()
