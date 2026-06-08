require './helpers'

Run 'bin/hello',
  script: '''
    rpc.exports =
      add: (a, b) ->
        a + b
      modules: ->
        modules
  '''
  after_load: ->
    sum = await @script.exports.add 1, 1
    p "Sum: #{sum}"
    
    modules = await @script.exports.modules()
    p "Modules:"
    o modules
