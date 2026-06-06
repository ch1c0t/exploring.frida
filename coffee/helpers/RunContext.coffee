global.RunContext = bow
  methods:
    createScript: (code) ->
      @script = await @session.createScript js code
      @script
    run: ->
      @fn.call @
  init:
    fn: null
    device: null
    session: null
