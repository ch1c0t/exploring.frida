require './helpers'

Run 'bin/hello', ->
  await @createScript '''
    jsonify = (object) ->
      JSON.stringify object, null, 2

    modules = Process.enumerateModules()

    for m in modules
      if m.name is 'hello'
        symbols = m.enumerateSymbols()
        for symbol in symbols
          console.log jsonify symbol
          console.log()
        console.log "The number of symbols: \#{symbols.length}"
  '''
