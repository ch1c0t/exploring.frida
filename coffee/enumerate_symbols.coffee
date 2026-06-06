require './helpers'

Run 'bin/hello', ->
  await @createScript '''
    for m in modules
      if m.name is 'hello'
        symbols = m.enumerateSymbols()
        for symbol in symbols
          o symbol
        p "The number of symbols: \#{symbols.length}"
  '''
