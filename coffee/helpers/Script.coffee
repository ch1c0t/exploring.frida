f 'Script',
  in:
    code: String
  out: ->
    preamble = """
      p = console.log

      jsonify = (object) ->
        JSON.stringify object, null, 2

      o = (object) ->
        p jsonify object
        p()

      modules = Process.enumerateModules()
    """

    js """
    #{preamble}

    #{@code}
    """
