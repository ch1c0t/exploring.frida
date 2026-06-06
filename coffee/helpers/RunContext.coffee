global.RunContext = bow
  methods:
    createScript: (code) ->
      @script = await @session.createScript Script { code }
      @script
    run: ->
      @fn.call @
  init:
    fn: null
    device: null
    session: null
