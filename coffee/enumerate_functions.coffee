require './helpers'

Run 'bin/hello',
  script: '''
    for m in modules
      if m.name is 'hello'
        symbols = m.enumerateSymbols()
        functions = symbols.filter (symbol) ->
          symbol.type is 'function'

        for f in functions
          o f

        p "The number of functions: \#{functions.length}"
        p()

        for f in functions
          p f.name
  '''
