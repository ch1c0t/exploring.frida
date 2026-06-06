require './helpers'

Run 'bin/hello', ->
  await @createScript '''
    for m in modules
      if m.name is 'hello'
        symbols = m.enumerateSymbols()
        for symbol in symbols
          console.log jsonify symbol
          console.log()
        console.log "The number of symbols: \#{symbols.length}"
  '''
